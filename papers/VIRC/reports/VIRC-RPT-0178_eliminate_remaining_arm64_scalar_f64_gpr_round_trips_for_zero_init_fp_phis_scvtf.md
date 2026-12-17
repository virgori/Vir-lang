---
id: "VIRC-RPT-0178"
type: "REPORT"
domain: "VIRC"
title: "Eliminate Remaining ARM64 Scalar f64 GPR Round-Trips for Zero-Init FP PHIs, scvtf, and Indexed f64 Loads"
status: "ACCEPTED"
created: "2026-12-17"
updated: "2026-12-17"
owners:
  - "compiler"
components:
  - "ir/lir"
  - "regalloc"
  - "lower/lir_to_mc"
related:
  issues:
    - "VIRC-ISS-0169"
  plans:
    - "VIRC-PLN-0148"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "arm64"
  - "f64"
  - "fp"
  - "regalloc"
  - "codegen"
---

# VIRC-RPT-0178 — Eliminate Remaining ARM64 Scalar f64 GPR Round-Trips for Zero-Init FP PHIs, scvtf, and Indexed f64 Loads

## 1. Executive Summary

Implemented `VIRC-ISS-0169` in `virc 2026.2.91` with bit-exact 3-stage self-host bootstrap (`9,814,228` bytes machine code) and `46/46` Group 6 PASS. On Spectral Norm (`N = 2000`, `spectral_inline.vri`, Apple M2, `-O3`), inner-loop `fmov d↔x` dropped from `5` to **`0`**, scaled-index `ldr/str d, [base, idx, lsl #3]` lowered directly (`2` in `_multAv`), and runtime plunged from `1,151.07 ms` to **`146.87 ms` median (`145.56 ms` min)** — a **`7.84×` speedup** and **`0.79×` of `clang -O3` (`186.06 ms`)** (faster than Clang `-O3`).

## 2. Source Issues

- `VIRC-ISS-0169`

## 3. Source Plans

- `VIRC-PLN-0148`

## 4. Implementation Summary

1. **FP Register Class Propagation (`fp_alloc.vri`)**: Extended `lir_allocate_fp_registers` Pass 1 to keep 64-bit `LirOp.Load` (`aux == 0 || aux == 8`) destinations, 64-bit `LirOp.Store` (`aux == 0 || aux == 8`) value operands (`src1`), `MIR_INTR_CAST` `int -> f64` destinations (`scvtf`), and `MIR_INTR_CAST` `f64 -> int` sources (`fcvtzs`) in the scalar FP register class, plus iterative `LirOp.Mov` FP-class propagation so `0.0`-initialized loop accumulators (`var sum: f64 = 0.0`) remain in `d*` registers across PHIs.
2. **Direct FP Cast Lowering (`intrinsics_core.vri`)**: Lowered `MIR_INTR_CAST` `int -> f64` directly to `ARM64_SCVTF_DX(d_dst, x_src)` when `is_fp_reg(d) == 1` and `f64 -> int` directly from `d_src` when `is_fp_reg(s1) == 1`.
3. **Direct FP Load/Store & Scaled-Index Peephole (`alu_mem.vri`, `peephole.vri`)**: Emitted `ARM64_LDR_D_UOFF` / `ARM64_STR_D_UOFF` directly for 64-bit `Load`/`Store` with FP operands, extended `arm64_peep_fold_scaled_lsl3` to fold offset-0 `ARM64_LDR_D_UOFF`/`ARM64_STR_D_UOFF` into `ARM64_LDR_D_REG_LSL3`/`ARM64_STR_D_REG_LSL3` (preserving `lsl3` tracking across FP ops), and widened dead `lsl`/`add` pruning depth to 4.

## 5. Changes by Component

### `compiler/src/ir/lir/regalloc/fp_alloc.vri`

- change: Permitted 64-bit `Load`/`Store` FP data operands and `MIR_INTR_CAST` (`int ↔ f64`) FP endpoints in `fp_alloc`, plus `Mov` chain FP propagation.
- reason: Previously `Store`, `Load`, and `MIR_INTR_CAST` disqualified FP VRegs (`fp_ok = 0`), forcing `0.0` PHIs and array loads/stores back into GPRs.
- impact: All `f64` loop state (`sum`, `denom`, `v[j]`, `prod`) stays in `d16..d20` with 0 `fmov d↔x`.

### `compiler/src/lower/lir_to_mc/arm64/intrinsics_core.vri`

- change: Added direct `PhysRegFloat` paths in `MIR_INTR_CAST` for `int -> f64` (`scvtf d_dst, x_src`) and `f64 -> int`.
- reason: Avoid `scvtf d0, x; fmov x, d0; fmov d, x` round-trips.
- impact: Emits single `scvtf d17, x25` in `_multAv`.

### `compiler/src/lower/lir_to_mc/arm64/alu_mem.vri` & `peephole.vri`

- change: Emitted `ARM64_LDR_D_UOFF` / `ARM64_STR_D_UOFF` for FP 64-bit `Load`/`Store` and folded them into `ARM64_LDR_D_REG_LSL3` / `ARM64_STR_D_REG_LSL3` in `arm64_peep_fold_scaled_lsl3`.
- reason: Eliminate `ldr x; fmov d, x` and `fmov x, d; str x` on indexed `f64` arrays.
- impact: `_multAv` emits `ldr d17, [x22, x24, lsl #3]` and `str d16, [x21, x20, lsl #3]`.

### `tests/strict_v2/arm64_fp_phi_scvtf_indexed_mem_e2e.vri` & `run_tests.sh`

- change: Added registered Group 6 E2E test verifying `0.0` FP PHI accumulation, `int as f64`, `f64 as int`, and indexed `native_load/store of (f64)`.
- reason: Guard correctness across `-O0`, `-O2`, `-O3`.
- impact: Bit-exact `7429848 / 2311195 / 31561` across all opt levels.

## 6. Deviations from Plan

No material deviations from the approved plan.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| 3-stage self-host bootstrap (`virc 2026.2.91`) | PASS | `cmp -s ./bin/virc_s2 ./bin/virc_s3` bit-exact (`9,814,228` bytes code) |
| `tests/strict_v2/arm64_fp_phi_scvtf_indexed_mem_e2e.vri` (`-O0/-O2/-O3`) | PASS | Identical `7429848 / 2311195 / 31561`, exit `0` |
| `./run_tests.sh 6` | PASS | `46/46 PASS (100%)` |
| Spectral Norm `N = 2000` (`spectral_inline.vri`, Apple M2, `-O3`, 1 warmup + 7 interleaved) | PASS | Bit-exact `1274224152`; `0` `fmov` in `LBB_4_7`; `146.87 ms` median (`145.56 ms` min), **`7.84×` speedup** vs `1151.07 ms`, **`0.79×` of `clang -O3`** (`186.06 ms`) |

### Regression

- Group 6: `46/46 PASS` (0 regressions).

### Conformance

- Integer-casted or bit-manipulated 64-bit loads/stores remain disqualified from FP register class (`fp_ok = 0`) and stay in GPRs.

## 8. Acceptance Criteria

- [x] `var sum: f64 = 0.0` loop accumulators allocate to FP `d` registers (`d16`) with `0` `fmov d↔x` inside the reduction loop.
- [x] `scvtf` (`int as f64`) writes directly to an FP `d` destination VReg (`scvtf d17, x25`) with zero round-trips.
- [x] Scaled-index `native_load of (f64)` and `native_store of (f64)` lower directly to `ldr d, [base, idx, lsl #3]` / `str d, [base, idx, lsl #3]` on ARM64 (`2` in `_multAv`).
- [x] Registered regression test passes under `./run_tests.sh 6`, 3-stage self-host bootstrap is bit-exact, Spectral Norm output is `1274224152`, and inlined Spectral Norm achieves **`7.84×` speedup** (`146.87 ms` vs `1151.07 ms`, far exceeding `>= 3.5×`).

## 9. Known Limitations

- Non-inlined `spectral.vri` still calls `evalA` per iteration until `VIRC-ISS-0170` extends the MIR inliner to `f64`-returning leaf functions.

## 10. Remaining Work

Tracked in `VIRC-ISS-0170` (inlining `evalA` and small multi-block helpers).

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0169`
- `VIRC-PLN-0148`
- `VIRC-ISS-0157`
- `VIRC-ISS-0167`
- `VIRC-ISS-0170`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-17 | Completed verification and accepted `VIRC-RPT-0178` for `VIRC-ISS-0169` (`virc 2026.2.91`). |
