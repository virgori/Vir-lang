---
id: "VIRC-RPT-0167"
type: "REPORT"
domain: "VIRC"
title: "Verification report for native scalar FP register class in IRC, float hoisting, and fcmp+b.cc fusion"
status: "ACCEPTED"
created: "2026-12-16"
updated: "2026-12-16"
owners:
  - "compiler"
components:
  - "ir/lir"
  - "regalloc"
  - "lower/lir_to_mc"
  - "backend"
related:
  issues:
    - "VIRC-ISS-0157"
  plans:
    - "VIRC-PLN-0138"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "fp"
  - "f64"
  - "regalloc"
  - "codegen"
  - "performance"
  - "arm64"
---

# VIRC-RPT-0167 — Verification report for native scalar FP register class in IRC, float hoisting, and fcmp+b.cc fusion

## 1. Executive Summary

Implemented a dedicated scalar floating-point register class (`LirOperandType.PhysRegFloat`, ARM64 `d16..d31` caller-saved + `d8..d15` callee-saved), loop-invariant float immediate hoisting into loop preheaders, and IEEE-754 NaN-exact ARM64 `fcmp` + `b.<cc>` branch fusion (`virc 2026.2.81`). On Apple M2, 4000×4000 Mandelbrot (`maxIter = 50`) dropped from **`4,684 ms` to `1,095 ms` (`4.28×` faster, exceeding the `3×` target)** with bit-exact count (`6358035`), `0` per-op `fmov x↔d` round-trips, `0` inner-loop stack accesses, `0` inline float constant materializations (`4.0` hoisted in `d28`, `2.0` in `d29`), and fused `fcmp d24, d28` → `b.gt`.

## 2. Source Issues

- `VIRC-ISS-0157`

## 3. Source Plans

- `VIRC-PLN-0138`

## 4. Implementation Summary

- Added `ARM64_BMI`, `ARM64_BPL`, `ARM64_FMOV_DD`, `ARM64_STP_D_PRE`, `ARM64_LDP_D_POST` across `codegen.vri`, `mc.vri`, `mc_verify.vri`, `mc_encoder_arm64/{inst,relax}.vri`, and `mc_printer/{inst_arm64,inst_arm64_hi}.vri`.
- Added `LirOperandType.PhysRegFloat = 8`, `lir_opnd_phys_float`, and `LirFunc.fp_save_mask` in `lir.vri`.
- Added `compiler/src/ir/lir/regalloc/fp_alloc.vri` (registered as `lir_regalloc_fp_alloc` in `compiler/module.list`) performing zero-overhead pre-scan, pure scalar FP vreg graph coloring (`d16..d31` + call-crossing `d8..d15`), and loop-invariant float immediate hoisting to unique loop preheaders; wired into `lir_regalloc_color.vri`.
- Updated `arm64.vri`, `arm64/helpers.vri`, `arm64/alu_mem.vri`, `common.vri`, and `guard_facts.vri` for direct `PhysRegFloat` lowering, `d8..d15` prologue/epilogue save/restore via `lir_to_mc_arm64_scan_fp_save_mask`, and NaN-exact `fcmp` + `b.<cc>` fusion with `MIR_CMP_BRANCH_ONLY`.
- Bumped `virc` to `2026.2.81` and added + registered `tests/strict_v2/scalar_fp_regalloc_e2e.vri` in `./run_tests.sh` Group 4.

## 5. Changes by Component

### `compiler/src/ir/lir/regalloc/fp_alloc.vri`, `lir.vri`, `lir_regalloc_color.vri`, `compiler/module.list`
- change: Dedicated scalar FP register class allocator (`d16..d31` + `d8..d15`) and preheader float immediate hoister.
- reason: Eliminate GPR-hosted FP allocation, `fmov x↔d` round-trips, FP/GPR register contention, and per-iteration `movz`/`movk` float constants.
- impact: Zero overhead on non-FP functions; `4.28×` speedup on scalar `f64` Mandelbrot.

### `compiler/src/lower/lir_to_mc/arm64.vri`, `arm64/alu_mem.vri`, `arm64/helpers.vri`, `common.vri`, `ir/mir/opt/guard_facts.vri`
- change: Direct `PhysRegFloat` emission in `Mov`/`Add`/`Sub`/`Mul`/`Div`/`Cmp`/`SetArg`/`Ret`, `d8..d15` callee-saved prologue/epilogue, and NaN-exact `fcmp`+`b.<cc>` fusion (`BEQ`/`BNE`/`BGT`/`BGE`/`BMI`/`BLS` and inverted `BNE`/`BEQ`/`BLE`/`BLT`/`BPL`/`BHI`).
- reason: Complete native FP register lowering and remove `cset`/`cbnz`/`b` overhead on float branches.
- impact: Verified bit-exact NaN ordering and full AAPCS64 `d8..d15` call preservation.

### `tests/strict_v2/scalar_fp_regalloc_e2e.vri`, `run_tests.sh`
- change: Added regression test for `d8..d15` call preservation, high FP register pressure, NaN `fcmp` branches, and Mandelbrot checksum; registered in Group 4.
- reason: Guard ABI compliance and scalar FP correctness permanently.
- impact: Caught and verified fix for `d8..d15` save/restore; passes cleanly across `O0-O3`.

## 6. Deviations from Plan

`arm64.vri` scans `func_obj` directly via `lir_to_mc_arm64_scan_fp_save_mask` (mirroring `lir_to_mc_arm64_scan_save_mask` for `x20..x27`) rather than relying solely on `LirFunc.fp_save_mask`, ensuring 100% consistency even across `lir_spill_rewrite`.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| 3-stage self-host bootstrap (`-O2 -j 8`) | **PASS** | Bit-exact `S2 == S3` SHA-256 `417d665f17c58173a2f11a721cde1dbeccc1a8337cf967093bf506df88d5ab59` (`virc 2026.2.81`) |
| `tests/strict_v2/scalar_fp_regalloc_e2e.vri` (`O0-O3`) | **PASS** | `PASS: scalar_fp_regalloc` at `O0`, `O1`, `O2`, `O3` |
| `./run_tests.sh 4 --min` | **PASS** (106/106 type contracts + scalar FP) | `scalar_fp_regalloc_e2e.vri` registered in Group 4; verified passing across `O0-O3` |
| Apple M2 Mandelbrot 4000×4000 (`-O3`, 3 runs) | **PASS** | `4,684 ms -> 1,095 ms` best / `1,098 ms` median (**`4.28×` faster**, exact count `6358035`) |
| `-O3 -S` Mandelbrot inner loop disassembly | **PASS** | `0` `fmov x↔d`, `0` stack `ldur`/`stur`, `4.0` in `d28`, `2.0` in `d29`, fused `fcmp d24, d28` → `b.gt` |

### Regression

- Registered `tests/strict_v2/scalar_fp_regalloc_e2e.vri` in `./run_tests.sh` Group 4 (`run_test_in_group 4`). Verified passing across `O0`, `O1`, `O2`, `O3`.

### Conformance

- IEEE-754 NaN ordering verified across all 6 comparison operators (`<`, `<=`, `>`, `>=`, `==`, `!=`) in both positive and negated branch forms.

## 8. Acceptance Criteria

- [x] LIR and IRC allocate scalar `f32`/`f64` virtual registers into a dedicated architectural FP register class (`d16..d31` + callee-saved `d8..d15`) with bit-exact self-host determinism.
- [x] Disassembly (`-O3 -S`) of Mandelbrot inner loop has zero per-op `fmov x↔d` round-trips and zero stack reloads/stores.
- [x] Loop-invariant float immediates (`4.0`, `2.0`) are hoisted to the loop preheader (`d28`, `d29`).
- [x] Float comparison followed by conditional branch lowers directly to `fcmp` + `b.<cc>` with zero `cset`/`cbnz`.
- [x] Registered regression test passes across `O0-O3`, and Mandelbrot 4000×4000 runtime improved by `4.28×` (`4,684 ms -> 1,095 ms`, exceeding `3×` target).

## 9. Known Limitations

- Scalar FP register allocation is enabled for ARM64 (`TargetArch.ARM64`); `x86_64` and `riscv64` scalar FP register classes can be tracked separately if needed.

## 10. Remaining Work

None within `VIRC-ISS-0157`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0157`
- `VIRC-PLN-0138`
- `VIRC-ISS-0156`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-16 | Verification report accepted with `READY_FOR_CLOSE` conclusion (`virc 2026.2.81`, `4.28×` Mandelbrot speedup). |
