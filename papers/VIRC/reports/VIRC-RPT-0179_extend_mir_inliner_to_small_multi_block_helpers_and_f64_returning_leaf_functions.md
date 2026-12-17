---
id: "VIRC-RPT-0179"
type: "REPORT"
domain: "VIRC"
title: "Extend MIR Inliner to Small Multi-Block Helpers and f64-Returning Leaf Functions"
status: "ACCEPTED"
created: "2026-12-17"
updated: "2026-12-17"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "opt/inlining"
related:
  issues:
    - "VIRC-ISS-0170"
  plans:
    - "VIRC-PLN-0149"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "inlining"
  - "mir"
  - "ipo"
  - "performance"
---

# VIRC-RPT-0179 — Extend MIR Inliner to Small Multi-Block Helpers and f64-Returning Leaf Functions

## 1. Executive Summary

Implemented `VIRC-ISS-0170` in `virc 2026.2.92` with 3-stage bit-exact self-host bootstrap (`9,774,724` bytes machine code, `-39,504` bytes vs `2026.2.91`, zero compile-time regression) and `47/47` Group 6 PASS. Both `evalA` in unmodified Spectral Norm (`0` `bl _evalA`) and `eqSlice` in Word Count (`0` `bl _eqSlice`) now inline automatically at `-O2`/`-O3`. Combined with `VIRC-ISS-0169`, unmodified Spectral Norm (`N = 2000`, Apple M2) plunged from `1,227.04 ms` to **`147.79 ms` median (`147.18 ms` min)** — an **`8.30×` speedup** and **`0.80×` of `clang -O3` (`184.18 ms`)**.

## 2. Source Issues

- `VIRC-ISS-0170`

## 3. Source Plans

- `VIRC-PLN-0149`

## 4. Implementation Summary

1. **Packed Intrinsic Mask Fix (`inlining.vri`)**: Masked packed intrinsic IDs (`let base_ik = ik and 255`) in `mir_inline_intrinsic_safe` so `MIR_INTR_CAST` (`0x4002010E` for `as f64`), `MIR_INTR_BIT_EXTRACT`, and `MIR_INTR_BIT_INSERT` are accepted as safe inlineable intrinsics, unlocking straight-line `f64` leaf inlining (`evalA`).
2. **Multi-Block Leaf CFG Inliner (`inlining.vri`)**: Added `mir_callee_multi_block_eligible` (BFS reachability from `entry_idx`, `<= 12` blocks, `<= 40` real instructions, zero `Call`/`JumpTable`, safe intrinsics, entry block PHI-free) and `mir_opt_inline_multi_block_at` (splits caller block into prefix + continuation `cont_b`, retargets caller PHIs `b_idx -> cont_idx`, preserves caller fallthrough edges, clones reachable callee blocks with remapped VRegs/targets/PHIs, wires single or multi-return values into `call_dst`, and updates `mir_func_next_block_id`). Updated `mir_opt_inlining` to walk newly appended continuation blocks cleanly with a per-function cap (`64`).
3. **Post-Inlining CFG Refresh (`mir_opt_pipeline.vri`)**: Refreshed CFG immediately after `mir_opt_inlining` whenever blocks were appended so downstream constant/copy propagation, branch folding, and `mir_opt_merge_linear_blocks` operate on up-to-date dominators and edges.

## 5. Changes by Component

### `compiler/src/ir/mir/opt/inlining.vri`

- change: Fixed `MIR_INTR_CAST` packed-kind check and implemented `mir_callee_multi_block_eligible` + `mir_opt_inline_multi_block_at`.
- reason: `evalA` failed on packed `MIR_INTR_CAST`, and `eqSlice`/`clamp`/`min`/`max` were rejected by the single-block branchless restriction.
- impact: `0` `bl _evalA` in `spectral.vri`, `0` `bl _eqSlice` in `wordcount.vri`, self-host binary `-39.5 KB`.

### `compiler/src/ir/mir/mir_opt_pipeline.vri`

- change: Added conditional `mir_refresh_cfg` right after `mir_opt_inlining` when block count changes.
- reason: Keep dominator/predecessor metadata sound for subsequent passes after multi-block inlining.
- impact: Clean 3-stage bit-exact bootstrap and MIR/LIR verification.

### `tests/strict_v2/mir_inline_multiblock_and_f64_leaf_e2e.vri` & `run_tests.sh`

- change: Added registered Group 6 E2E regression test covering `f64` leaf (`evalTerm`), multi-return `if` (`clampInt`), early-return loop (`eqBytes`), and recursion guard (`factRec`).
- reason: Verify semantics across `-O0`, `-O2`, `-O3`.
- impact: Bit-exact `6045360` across all opt levels.

## 6. Deviations from Plan

No material deviations from the approved plan.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| 3-stage self-host bootstrap (`virc 2026.2.92`) | PASS | `cmp -s ./bin/virc_s2 ./bin/virc_s3` bit-exact (`9,774,724` bytes code, `-39,504` bytes vs `2026.2.91`) |
| `tests/strict_v2/mir_inline_multiblock_and_f64_leaf_e2e.vri` (`-O0/-O2/-O3`) | PASS | Identical `6045360`, exit `0` |
| `./run_tests.sh 6` | PASS | `47/47 PASS (100%)` |
| Spectral Norm `N = 2000` (unmodified `spectral.vri`, Apple M2, `-O3`, 1 warmup + 7 interleaved) | PASS | `bl _evalA calls: 0`; bit-exact `1274224152`; `147.79 ms` median (`147.18 ms` min), **`8.30×` speedup** vs `1227.04 ms`, **`0.80×` of `clang -O3`** (`184.18 ms`) |
| Word Count `32 MB` (`wordcount.vri`, Apple M2, `-O3`) | PASS | `bl _eqSlice calls: 0`; bit-exact `6101505 \| 42705 \| 4032`; `236.31 ms` (remaining bottleneck is `_main` byte-scanner spills & short-circuit `cset`, tracked in `VIRC-ISS-0171`) |

### Regression

- Group 6: `47/47 PASS` (0 regressions).

### Conformance

- Recursive functions (`factRec`) remain excluded from unbounded inlining; caller block-splitting preserves fallthrough and PHI invariants.

## 8. Acceptance Criteria

- [x] `evalA` in Spectral Norm (`N = 2000`) is automatically inlined into `multAv` and `multAtv` at `-O2`/`-O3` (`0` occurrences of `bl _evalA`), preserving exact `F64` types.
- [x] Small multi-block leaf helpers (`eqSlice`, `clampInt`, `eqBytes`) are safely inlined at `-O2`/`-O3` with sound block-ID/PHI remapping (`0` occurrences of `bl _eqSlice`).
- [x] Multi-block inlining passes MIR/LIR verifiers, 3-stage bit-exact self-host bootstrap, and registered Group 6 positive/negative regression tests (`47/47 PASS`).
- [x] Spectral Norm achieves **`8.30×` speedup** (`1227.04 ms -> 147.79 ms`, beating Clang `-O3`) with zero self-host compile-time regression and `-39.5 KB` smaller compiler binary.

## 9. Known Limitations

- Word Count (`32 MB`) runtime remains dominated by `_main`'s outer byte-scanning loop (`71` spills and short-circuit `cset` branches) even after `eqSlice` is completely inlined; loop layout and short-circuit branch lowering are tracked in `VIRC-ISS-0171`.
- Non-leaf helpers containing nested calls (`MirOp.Call`) are not yet inlined in a single pass.

## 10. Remaining Work

Tracked in `VIRC-ISS-0171` (bottom-tested loops & direct short-circuit branches) and `VIRC-ISS-0172` (small entity SROA across inlined helpers).

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0170`
- `VIRC-PLN-0149`
- `VIRC-ISS-0168`
- `VIRC-ISS-0169`
- `VIRC-ISS-0171`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-17 | Completed verification and accepted `VIRC-RPT-0179` for `VIRC-ISS-0170` (`virc 2026.2.92`). |
