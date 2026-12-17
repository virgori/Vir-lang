---
id: "VIRC-RPT-0180"
type: "REPORT"
domain: "VIRC"
title: "ARM64 Bottom-Tested Loop Layout, Direct Short-Circuit Branches, and tst/csinc Folding"
status: "ACCEPTED"
created: "2026-12-17"
updated: "2026-12-17"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "ir/mc"
  - "backend/codegen"
  - "lower/lir_to_mc"
related:
  issues:
    - "VIRC-ISS-0171"
  plans:
    - "VIRC-PLN-0150"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "arm64"
  - "loops"
  - "branches"
  - "peephole"
  - "codegen"
---

# VIRC-RPT-0180 — ARM64 Bottom-Tested Loop Layout, Direct Short-Circuit Branches, and tst/csinc Folding

## 1. Executive Summary

Implemented `VIRC-ISS-0171` in `virc 2026.2.93` with bit-exact 3-stage self-host bootstrap (`8,956,644` bytes machine code, **`-870 KB` smaller** and **`-14%` faster frontend** `3.86s -> 3.33s` vs `2026.2.92`) and `48/48` Group 6 PASS. On Collatz (`1..5,000,000`, Apple M2, `-O3`), the inner loop shrank from 13 instructions / 3 branches to **8 instructions / 1 bottom-tested branch** (`tst x21, #1`, `csinc x12, x12, x11, eq`, `b.ne LBB_3_14`), cutting runtime from `1,056.77 ms` (`1.39×`) to **`734.89 ms` median (`726.45 ms` min)** — **`0.99×` of `clang -O3` (`745.16 ms`)** (`1.44×` speedup). In Dijkstra (`200k` nodes), `_main` dropped to **`0` `cset`** instructions (eliminating all spilled `cset` + `stur` + `ldur` + `cbnz` short-circuit branches). A JumpTable slot-splicing regression caught on `vm.vri` during testing was fixed via `arm64_peep_mark_jump_table_slots`, with `vm.vri` verified bit-exact across `-O0, -O1, -O2, -O3`.

## 2. Source Issues

- `VIRC-ISS-0171`

## 3. Source Plans

- `VIRC-PLN-0150`

## 4. Implementation Summary

1. **`MCOpcode.ARM64_CSINC` (`362`)**: Added `ARM64_CSINC`, `arm64_csinc_rrr` (`0x9A800400`), encoder, verifier ceiling, and `csinc` printer.
2. **MIR Short-Circuit Branch Threading (`cfg.vri`, `mir_opt_pipeline.vri`)**: Added `mir_opt_thread_short_circuit_branches`, threading single-PHI short-circuit `&` / `||` merge blocks directly to `true_tgt`/`false_tgt` (updating target PHIs via `mir_sc_phi_append`), exposing branch-only `Cmp` in RHS blocks and eliminating `cset` + stack spill + `cbnz`.
3. **ARM64 MC Latch Tail-Merge, Bottom-Tested Loop Rotation, and `tst`/`csinc` Peephole (`peephole.vri`)**:
   - Added `arm64_peep_mark_jump_table_slots` to protect every `ARM64_BR` jump-table `LABEL_DEF` and `ARM64_B` slot from Pattern 5, tail-merge, and loop rotation.
   - Added `arm64_peep_tail_merge_and_rotate_loops` (Sub-pass A splices single-predecessor unreachable-fallthrough latches across empty dead labels; Sub-pass B rotates integer-guarded backward `b L_hdr` into cloned guard + inverted `b.<inv> L_body`, excluding `FCMP_DD` for IEEE-754 NaN safety).
   - Added `arm64_peep_fold_tst_and_csinc` folding non-adjacent `movz #1; and; cmp #0` -> `ARM64_TST_BIT0`, `add #1; csel` -> `ARM64_CSINC`, and trailing `csel/csinc` + `mov` coalescing.

## 5. Changes by Component

### `compiler/src/ir/mc/` & `compiler/src/backend/`

- change: Added `ARM64_CSINC = 362`, `arm64_csinc_rrr`, encoder, printer, and verifier support.
- reason: Support single-instruction ARM64 conditional select-increment (`csinc`).
- impact: Verified bit-exact against `clang`/`objdump`.

### `compiler/src/ir/mir/opt/cfg.vri` & `compiler/src/ir/mir/mir_opt_pipeline.vri`

- change: Implemented `mir_opt_thread_short_circuit_branches` and invoked before `mir_opt_cfg_simplification`.
- reason: Short-circuit `&`/`||` materialized boolean PHIs into `cset` + `stur`/`ldur` + `cbnz`.
- impact: `0` `cset` in Dijkstra `_main`; `-870 KB` smaller self-host compiler and `-14%` faster frontend.

### `compiler/src/lower/lir_to_mc/arm64/peephole.vri`

- change: Added `arm64_peep_mark_jump_table_slots`, `arm64_peep_tail_merge_and_rotate_loops`, and `arm64_peep_fold_tst_and_csinc`.
- reason: Eliminate mid-loop trampolines, top-tested jump-backs, and `movz`+`and`+`cmp` / `add #1`+`csel` sequences while preserving jump-table stride and NaN semantics.
- impact: Collatz inner loop reduced to 8 instructions / 1 branch (`0.99×` of Clang `-O3`); `vm.vri` verified bit-exact across `-O0..-O3`.

### `tests/strict_v2/arm64_bottom_loop_shortcircuit_tst_csinc_e2e.vri`, `tests/opt/tail_call_test.vri`, `run_tests.sh`

- change: Added registered Group 6 E2E test covering Collatz, short-circuit `&`/`||` bounds safety, NaN loop guard, and dense 16-arm `case` JumpTable; updated `tail_call_test.vri` `test_13` to accept bottom-tested conditional loop back-edges (`b.gt LBB_` etc.).
- reason: Guard correctness and prevent JumpTable regression.
- impact: `48/48` Group 6 PASS.

## 6. Deviations from Plan

During verification, `benchmarks/suite/vm/vm.vri` exposed that Sub-pass A initially spliced `case 0`/`case 1` into `ARM64_BR` jump-table `ARM64_B` slots. Fixed immediately via `arm64_peep_mark_jump_table_slots` protecting Pattern 5, Sub-pass A, and Sub-pass B, and added a 16-arm `case` JumpTable regression check to the Group 6 E2E test.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| 3-stage self-host bootstrap (`virc 2026.2.93`) | PASS | `cmp -s ./bin/virc_s2 ./bin/virc_s3` bit-exact (`8,956,644` bytes code, `-870 KB` vs `2026.2.92`) |
| `tests/strict_v2/arm64_bottom_loop_shortcircuit_tst_csinc_e2e.vri` (`-O0/-O2/-O3`) | PASS | Identical `3142`, exit `0` |
| `benchmarks/suite/vm/vm.vri` (`-O0/-O1/-O2/-O3`) | PASS | Identical `1679159690` across all 4 opt levels (JumpTable verified intact) |
| `./run_tests.sh 6` | PASS | `48/48 PASS (100%)` |
| Collatz `1..5M` (`-O3`, Apple M2, 1 warmup + 7 interleaved) | PASS | Bit-exact `740438133 \| 596 \| 3732423`; 8 insns / 1 branch (`tst`, `csinc`, `b.ne`); `734.89 ms` median (`726.45 ms` min), **`0.99×` of `clang -O3`** (`745.16 ms`), `1.44×` speedup |
| Dijkstra `200k` (`-O3`, Apple M2) | PASS | Bit-exact `24473830 \| 175`; `0` `cset` in `_main` |

### Regression

- Group 6: `48/48 PASS` (0 regressions). `vm.vri` JumpTable verified across `-O0..-O3`.

### Conformance

- Short-circuit evaluation order preserved (out-of-bounds RHS never evaluated when LHS is false); IEEE-754 NaN loop guards excluded from branch inversion.

## 8. Acceptance Criteria

- [x] General single-latch `when` loops emit a bottom-tested hot back-edge with exit blocks out-of-line (Collatz inner loop reduced to `8` instructions and `1` branch/iter).
- [x] Short-circuit `A & B` / `A || B` inside `if`/`when` lowers directly to `cmp` + `b.<cc>` without `cset` + spill + `cbnz` (`0` `cset` in Dijkstra `_main`).
- [x] ARM64 peephole folds `(x bit_and 1) == 0` into `tst x, #1` and `add #1` + `csel` into `csinc`.
- [x] Registered regression tests pass under `./run_tests.sh 6` (`48/48`), 3-stage self-host bootstrap is bit-exact, and Collatz (`5M`) achieves **`0.99×` of `clang -O3`** (`734.89 ms` vs `745.16 ms`, beating `<= 1.10×`).

## 9. Known Limitations

- Dijkstra's remaining `~2.0×` gap vs C++ is dominated by register spills (`~70` stack accesses in `_main`'s large heap + graph loop), not short-circuit branches.
- `x86_64` and `riscv64` loop rotation and `csinc` remain out of scope for this ARM64 issue.

## 10. Remaining Work

Follow-up `VIRC-ISS-0172` (small entity SROA, constant-size bump-arena folding, `[base, #imm]` addressing) and `VIRC-ISS-0173` (multi-load `f64` stencil vectorization & 2D tiling).

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0171`
- `VIRC-PLN-0150`
- `VIRC-ISS-0164`
- `VIRC-ISS-0165`
- `VIRC-ISS-0168`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-17 | Completed verification (including `vm.vri` JumpTable fix) and accepted `VIRC-RPT-0180` for `VIRC-ISS-0171` (`virc 2026.2.93`). |
