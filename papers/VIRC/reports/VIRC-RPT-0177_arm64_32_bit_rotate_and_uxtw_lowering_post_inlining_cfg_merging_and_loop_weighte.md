---
id: "VIRC-RPT-0177"
type: "REPORT"
domain: "VIRC"
title: "ARM64 32-bit Rotate and UXTW Lowering, Post-Inlining CFG Merging, and Loop-Weighted Spill Costs"
status: "ACCEPTED"
created: "2026-12-17"
updated: "2026-12-17"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "ir/lir"
  - "ir/mc"
  - "backend/codegen"
  - "backend/opt_backend"
  - "lower/lir_to_mc"
related:
  issues:
    - "VIRC-ISS-0168"
  plans:
    - "VIRC-PLN-0147"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "arm64"
  - "bitwise"
  - "rotate"
  - "cfg"
  - "regalloc"
---

# VIRC-RPT-0177 — ARM64 32-bit Rotate and UXTW Lowering, Post-Inlining CFG Merging, and Loop-Weighted Spill Costs

## 1. Executive Summary

Implemented `VIRC-ISS-0168` in `virc 2026.2.90` with full 3-stage bit-exact self-host bootstrap (`9,807,492` bytes machine code, `-288,523` bytes vs `2026.2.89`) and `45/45` Group 6 PASS. On the SHA-256 (`1,000,000` blocks = 64 MB, Apple M2, `-O3`) benchmark, Vir improved from `651.32 ms` (`2.60×` vs Clang) to **`300.62 ms` median / `300.16 ms` min** (**`2.17×` speedup**, `1.24×` vs `clang++ -O3` `241.81 ms`), emitting `10` hardware `ror w`, `15` `uxtw`, cutting `#65535` masks from `60` to `10`, and merging the 14-block compression loop into a single basic block.

## 2. Source Issues

- `VIRC-ISS-0168`

## 3. Source Plans

- `VIRC-PLN-0147`

## 4. Implementation Summary

1. **ARM64 `ROR` & `UXTW` MC/Encoder/Peephole Support**: Added `MCOpcode.ARM64_ROR_W_IMM = 360` and `MCOpcode.ARM64_ROR_X_IMM = 361` (`extr` bit-exact encodings `arm64_ror_imm32` / `arm64_ror_imm64`), lowered `LirOp.And` with `0xFFFFFFFF` directly to `ARM64_UXTW`, and added `arm64_peep_fold_rotates` (Pattern 5e) in `peephole.vri` folding both 32-bit `(x >> n) | uxtw(x << (32 - n))` and 64-bit `(x >> n) | (x << (64 - n))` plus dead shift/mask pruning.
2. **Post-Inlining MIR Linear CFG Block Merging**: Added `mir_opt_merge_linear_blocks` in `compiler/src/ir/mir/opt/cfg.vri` (called after post-inline and final CFG simplification followed by `mir_refresh_cfg`), merging single-predecessor unconditional-branch chains `A -> B`, preserving implicit fallthrough edges, and pruning stale folded-branch PHI entries on retargeting while keeping block vector indices stable. Updated `lir_is_pure_fail_block` in `compiler/src/backend/opt_backend.vri` so LIR TCO recognizes direct `MIR_INTR_THROW`/`MIR_INTR_ERX` propagation blocks once intermediate trampolines are merged away.
3. **Loop-Depth-Weighted IRC Spill Cost**: Fixed block-ID-to-index back-edge depth mapping (`bid_to_idx`) in `compiler/src/ir/lir/lir_regalloc_color.vri`, scaled loop weights by `16^depth`, balanced bitwise/shift operand weights, and summed `vreg_weight` across `irc_combine` coalescing.

## 5. Changes by Component

### `compiler/src/ir/mc/` & `compiler/src/backend/`

- change: Added `ARM64_ROR_W_IMM`, `ARM64_ROR_X_IMM`, `arm64_ror_imm64`, encoder/printer/verifier wiring, and `MIR_INTR_THROW`/`MIR_INTR_ERX` recognition in `lir_is_pure_fail_block`.
- reason: Emit native ARM64 32/64-bit hardware rotates and keep TCO intact after trampoline merging.
- impact: All 10 SHA-256 rotates lower to `ror w`; all 16/16 TCO contract tests pass.

### `compiler/src/lower/lir_to_mc/arm64/`

- change: Lowered `LirOp.And` with `0xFFFFFFFF` to `ARM64_UXTW` in `alu_mem.vri` and added `arm64_peep_fold_rotates` in `peephole.vri`.
- reason: Eliminate 3-instruction `movz`/`movk`/`and` masks and 6-instruction rotate expansions.
- impact: `#65535` masks dropped `60 -> 10`; `ror` rose `0 -> 10`; `uxtw` rose `0 -> 15`.

### `compiler/src/ir/mir/opt/cfg.vri` & `compiler/src/ir/mir/mir_opt_pipeline.vri`

- change: Added `mir_opt_merge_linear_blocks` with stale-PHI pruning and fallthrough preservation, invoked with `mir_refresh_cfg`.
- reason: Post-inlining created straight-line empty jump chains blocking single-BB optimizations.
- impact: SHA-256 compression loop merged from 14 blocks to 1 block; self-host compiler shrank `-288,523` bytes.

### `compiler/src/ir/lir/lir_regalloc_color.vri`

- change: Fixed `block_depths` back-edge indexing (`bid_to_idx`), scaled loop weights (`16^depth`), balanced bitwise weights, and accumulated `vreg_weight` on `irc_combine`.
- reason: Loop-depth weights previously misindexed block IDs and lost weight when coalescing.
- impact: Inner-loop `a`/`e` stay register-resident and `_main` spills dropped `77 -> 66`.

### `tests/strict_v2/arm64_ror_uxtw_and_cfg_merge_e2e.vri` & `run_tests.sh`

- change: Added registered Group 6 E2E regression test covering `uxtw`, 32-bit/64-bit `ror`, post-inline CFG merging, and nested-loop allocation.
- reason: Guard correctness across `-O0`, `-O2`, `-O3`.
- impact: Verified bit-exact `95886151` across all optimization levels.

## 6. Deviations from Plan

Kept absorbed blocks empty in-place without deleting/renumbering `blocks` indices in `mir_opt_merge_linear_blocks` so MIR/LIR block-index invariants stay intact across all passes (absorbed empty blocks emit 0 machine instructions). Added a 3-line `lir_is_pure_fail_block` update in `opt_backend.vri` so LIR TCO recognizes directly-reached `MIR_INTR_THROW` blocks once intermediate trampolines are merged.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| 3-stage self-host bootstrap (`virc 2026.2.90`) | PASS | `cmp -s ./bin/virc_s2 ./bin/virc_s3` bit-exact (`9,807,492` bytes code, `-288,523` bytes vs `2026.2.89`) |
| `tests/strict_v2/arm64_ror_uxtw_and_cfg_merge_e2e.vri` (`-O0/-O2/-O3`) | PASS | Identical output `95886151`, exit `0` across all opt levels |
| `./run_tests.sh 6` (incl. 16/16 TCO + 6/6 PARAMEDGE + new E2E) | PASS | `45/45 PASS (100%)` |
| SHA-256 `1,000,000` blocks (`-O3`, Apple M2, 1 warmup + 6 interleaved) | PASS | Bit-exact `394436047 \| 1652673552 \| 573606844`; `300.62 ms` median (`300.16 ms` min), `2.17×` speedup vs `651.32 ms`, `1.24×` vs `clang++ -O3` (`241.81 ms`) |

### Regression

- Group 6: `45/45 PASS` (0 regressions).
- Self-host compiler builds bit-exact in 3 stages with zero new warnings.

### Conformance

- `ror w` clears upper 32 bits as required by 32-bit rotate semantics; `uxtw` preserves unsigned 32-bit mask semantics; `ror x` preserves full 64-bit rotate semantics.

## 8. Acceptance Criteria

- [x] `x bit_and 0xFFFFFFFF` lowers to a single `uxtw` on ARM64 without `movz`/`movk` materialization (`uxtw count: 15`, `#65535`: `60 -> 10`).
- [x] Constant-shift 32-bit and 64-bit rotate idioms lower to single hardware `ror w` / `ror x` instructions on ARM64 with verified bit-exact semantics (`ror count: 0 -> 10`, E2E verified across `-O0/-O2/-O3`).
- [x] Post-inlining CFG simplification merges trivial single-predecessor unconditional-branch chains and eliminates empty post-inline jumps before LIR/MC lowering (SHA-256 compression loop merged to 1 block).
- [x] IRC spill-cost selection incorporates accurate loop nesting depth and coalesced weight accumulation (`_main` spills `77 -> 66`, hot inner-loop variables prioritized).
- [x] Registered regression test passes under `./run_tests.sh 6` (`45/45`), 3-stage self-host bootstrap is bit-exact, and SHA-256 (`1M` blocks) achieves `2.17×` speedup (`300.62 ms` vs `651.32 ms`, exceeding `>= 1.8×`).

## 9. Known Limitations

- `x86_64` and `riscv64` rotate/mask lowering remain untouched (out of scope for this ARM64 issue).
- In very high-pressure outer+inner loop nests (>20 simultaneously live variables), some inner-loop variables may still spill in IRC Round 0 before outer-loop variables are rewritten.

## 10. Remaining Work

None within `VIRC-ISS-0168`. Follow-up ARM64 backend issues `VIRC-ISS-0169`..`VIRC-ISS-0173` track FP round-trips, multi-block inlining, bottom-tested loops, entity SROA, and multi-load SIMD vectorization.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0168`
- `VIRC-PLN-0147`
- `VIRC-ISS-0165`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-17 | Completed verification and accepted `VIRC-RPT-0177` for `VIRC-ISS-0168` (`virc 2026.2.90`). |
