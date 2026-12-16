---
id: "VIRC-RPT-0168"
type: "REPORT"
domain: "VIRC"
title: "Verification report for MIR loop bounds-check elimination and ARM64 strided-loop indexed addressing"
status: "ACCEPTED"
created: "2026-12-16"
updated: "2026-12-16"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "lower/ast_to_mir"
  - "lower/lir_to_mc"
  - "backend"
related:
  issues:
    - "VIRC-ISS-0158"
  plans:
    - "VIRC-PLN-0139"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "bce"
  - "bounds-check"
  - "loops"
  - "codegen"
  - "performance"
  - "arm64"
---

# VIRC-RPT-0168 — Verification report for MIR loop bounds-check elimination and ARM64 strided-loop indexed addressing

## 1. Executive Summary

Implemented MIR loop bounds-check elimination (`compiler/src/ir/mir/opt/loop_bce.vri`) and direct ARM64 typed byte/word memory lowering + register-indexed addressing (`ldrb`/`strb [xBase, xIdx]`) (`virc 2026.2.82`). In Sieve `-O3 -S`, the inner marking loop shrank from 9 instructions to 6 instructions (`ldrb w24, [x23, x21]` and `strb w9, [x23, x20]`, eliminating all `mov x0`/`mov x1`/`add x9` ABI shuffles); in `_bce_safe_sum`, both `i < 0` and `i >= n` bounds comparisons were eliminated while unproven out-of-bounds checks (`bce_unproven_oob_preserved`) remained 100% intact. Self-host compile time also improved (`3,299 ms -> 2,909 ms` frontend+semantic) with bit-exact 3-stage bootstrap.

## 2. Source Issues

- `VIRC-ISS-0158`

## 3. Source Plans

- `VIRC-PLN-0139`

## 4. Implementation Summary

- Added `lowerArm64ReadByte`, `lowerArm64WriteByte`, and `lowerArm64WriteWord` in `compiler/src/lower/ast_to_mir/calls.vri` for ARM64 `read_byte` (`bid 5/10`), `write_byte` (`bid 6`), and `write_word` (`bid 8/47`).
- Wired `ARM64_LDRB_REG` (`76`) and `ARM64_STRB_REG` (`77`) in `mc_encoder_arm64/inst.vri`, `mc_printer/inst_arm64_hi.vri`, and added dead-address marking in `lir_regalloc_color.vri` + `tryArm64IndexedByteLoad`/`tryArm64IndexedByteStore` folding in `arm64/alu_mem.vri`.
- Added `compiler/src/ir/mir/opt/loop_bce.vri` (registered as `mir_opt_loop_bce` in `compiler/module.list` and invoked at `-O2`/`-O3` in `mir_opt_pipeline.vri`).
- Bumped `virc` to `2026.2.82`, completed 3-stage bit-exact bootstrap, and added + registered `tests/strict_v2/loop_bce_and_indexed_e2e.vri` in `./run_tests.sh` Group 4.

## 5. Changes by Component

### `compiler/src/lower/ast_to_mir/calls.vri`, `lir_regalloc_color.vri`, `lower/lir_to_mc/arm64/alu_mem.vri`, `mc_encoder_arm64/inst.vri`, `mc_printer/inst_arm64_hi.vri`
- change: Lowered `read_byte`/`write_byte`/`write_word` to typed MIR `Add`+`Load`/`Store` on ARM64, marked last-use store address registers via `final_intervals`, and folded `add + ldrb/strb` into `ARM64_LDRB_REG`/`ARM64_STRB_REG`.
- reason: Eliminate fixed `x0`/`x1`/`x2` ABI shuffles and separate base+index `add` instructions inside strided loops.
- impact: Sieve inner loop reduced from 9 to 6 instructions (`ldrb w24, [x23, x21]`, `strb w9, [x23, x20]`); self-host frontend+semantic improved from `3.30 s` to `2.91 s`.

### `compiler/src/ir/mir/opt/loop_bce.vri`, `compiler/src/ir/mir/mir_opt_pipeline.vri`, `compiler/module.list`
- change: Added `mirOptLoopBoundsCheckElim` proving `0 <= iv < bound` / `0 <= iv <= bound` for canonical positive-stride loops and folding redundant bounds comparisons to `0`/`1`.
- reason: Eliminate provably-redundant loop bounds checks while keeping all unproven out-of-bounds traps intact.
- impact: Verified `i < 0` and `i >= n` comparisons eliminated in `_bce_safe_sum` at `-O3` while `bce_unproven_oob_preserved` still traps cleanly.

### `tests/strict_v2/loop_bce_and_indexed_e2e.vri`, `run_tests.sh`
- change: Added positive BCE, negative OOB preservation, and Sieve 100k indexed-addressing regression test registered in Group 4.
- reason: Guard both soundness (OOB preservation) and optimization correctness across `O0-O3`.
- impact: Passes across `O0`, `O1`, `O2`, `O3`.

## 6. Deviations from Plan

- `ARM64_LDRB_REG` (`76`) and `ARM64_STRB_REG` (`77`) already existed in `mc.vri` and were reused directly rather than allocating new enum IDs.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| 3-stage self-host bootstrap (`-O2 -j 8`) | **PASS** | Bit-exact `S2 == S3` SHA-256 `1bcb83278f181387efd121e5c1d0eda14cf4620394133c2562589033708ea6be` (`virc 2026.2.82`) |
| `tests/strict_v2/loop_bce_and_indexed_e2e.vri` (`O0-O3`) | **PASS** | `PASS: loop_bce_and_indexed` at `O0`, `O1`, `O2`, `O3` |
| `_sieve` `-O3 -S` disassembly | **PASS** | `ldrb w24, [x23, x21]` and `strb w9, [x23, x20]` with 0 `mov x0`/`mov x1`/`add x9` |
| `_bce_safe_sum` `-O3 -S` disassembly | **PASS** | `cmp x24, #0` deleted and `cmp x24, x25` folded to `movz x25, #0` |
| Self-host compile speed | **PASS** | Frontend+semantic improved `3,299 ms -> 2,909 ms` (`-11.8%`) |

### Regression

- Registered `tests/strict_v2/loop_bce_and_indexed_e2e.vri` in `./run_tests.sh` Group 4 (`run_test_in_group 4`), covering positive BCE, negative OOB preservation, and strided indexed byte access.

### Conformance

- Negative OOB check (`bce_unproven_oob_preserved(buf, 64, 70) == -1`) verified across `O0-O3`.

## 8. Acceptance Criteria

- [x] MIR loop range analysis (`loop_bce.vri`) eliminates provably-safe loop bounds checks while preserving exact out-of-bounds behavior for unproven accesses.
- [x] `-O3 -S` disassembly of strided `write_byte`/`read_byte` loops (Sieve) eliminates redundant `mov x0`/`mov x1`/`add x9` and folds base+index addressing into `ldrb`/`strb [xBase, xIdx]`.
- [x] Positive BCE/addressing and negative OOB preservation regression tests are registered in `./run_tests.sh` and pass across `O0-O3`.
- [x] Measurable codegen/runtime improvement with faster self-host compilation (`2,909 ms`) and bit-exact 3-stage determinism.

## 9. Known Limitations

- Loop BCE currently handles single-entry natural loops with non-negative constant initializers and unit-stride (or constant positive-stride with constant bound) induction phis; symbolic `init >= 0` propagation and preheader range-check hoisting for unproven bounds can be extended incrementally.

## 10. Remaining Work

None within `VIRC-ISS-0158`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0158`
- `VIRC-PLN-0139`
- `VIRC-ISS-0145`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-16 | Verification report accepted with `READY_FOR_CLOSE` conclusion (`virc 2026.2.82`). |
