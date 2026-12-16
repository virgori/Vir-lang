---
id: "VIRC-RPT-0169"
type: "REPORT"
domain: "VIRC"
title: "Generalized dynamic-trip-count f64 DAXPY and elementwise auto-vectorization verification report"
status: "ACCEPTED"
created: "2026-12-16"
updated: "2026-12-16"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "simd"
  - "lower/lir_to_mc"
related:
  issues:
    - "VIRC-ISS-0160"
    - "VIRC-ISS-0161"
  plans:
    - "VIRC-PLN-0140"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "simd"
  - "auto-vectorization"
  - "f64"
  - "neon"
  - "avx2"
  - "sse2"
  - "verification"
---

# VIRC-RPT-0169 — Generalized dynamic-trip-count f64 DAXPY and elementwise auto-vectorization verification report

## 1. Executive Summary

Implemented generalized dynamic-trip-count contiguous `f64` store-loop auto-vectorization (`MIR_INTR_VEC_DAXPY_F64`..`MIR_INTR_VEC_SCALAR_ADD_F64`) across MIR (`compiler/src/ir/mir/opt/loop_vec_store.vri`), ARM64 NEON (`compiler/src/lower/lir_to_mc/arm64/vec_store.vri`), and x86-64 SSE2/AVX2/FMA (`compiler/src/lower/lir_to_mc/x86_64/vec_store.vri`) in `virc 2026.2.83`. On Apple M2, a hand-written dynamic-trip-count `1024×1024` `i-k-j` `f64` matmul loop improved from `979.73 ms` (`2.19 GFLOP/s`, `-O3 --no-simd`) and `1,398.16 ms` (`1.54 GFLOP/s`, pre-campaign `virc 2026.2.79`) to **`180.33 ms` median / `172.89 ms` best (`11.91–12.42 GFLOP/s`)** — a **`5.43×` speedup** over scalar (`7.75×` over `2026.2.79`), matching Clang/Rust `-O3` (`~170 ms`). During Group 26 verification, two latent ARM64 FP regressions (`AI-042`, `AI-044`, `AI-050`) were also caught and fixed (`fp_alloc.vri` preheader validation + AAPCS64 callee-saved `d8..d15` preservation in `rt_stubs_math/matmul.vri`).

## 2. Source Issues

- `VIRC-ISS-0160`

## 3. Source Plans

- `VIRC-PLN-0140`

## 4. Implementation Summary

- Added 9 target-neutral dynamic-trip-count `f64` store-loop MIR intrinsics (`112..120`) in `compiler/src/ir/mir/mir.vri`.
- Added modular MIR recognizer `compiler/src/ir/mir/opt/loop_vec_store.vri` wired into `compiler/src/backend/opt_backend.vri` at `-O2`/`-O3` when SIMD is enabled.
- Added modular ARM64 NEON emitter `compiler/src/lower/lir_to_mc/arm64/vec_store.vri` with runtime forward-overlap alias check, 4×-unrolled `v2d` main loop, 2-lane cleanup, and scalar epilogue.
- Added modular x86-64 SSE2/AVX2/FMA emitter `compiler/src/lower/lir_to_mc/x86_64/vec_store.vri` with runtime forward-overlap alias check, 4-lane `ymm` AVX2/FMA loop + `vzeroupper`, 2-lane `xmm` SSE2 loop, and scalar epilogue.
- Fixed two latent ARM64 FP issues surfaced during Group 26 verification (`fp_alloc.vri` preheader checks + AAPCS64 `d8..d15` preservation in `rt_stubs_math/matmul.vri`).
- Bumped `virc` to `2026.2.83` and registered `tests/strict_v2/dynamic_f64_autovec_e2e.vri` in `./run_tests.sh` Group 26.

## 5. Changes by Component

- `compiler/src/ir/mir/mir.vri`, `compiler/src/ir/mir/mir_opt.vri`, `compiler/src/ir/mir/opt/loop_vec_store.vri`, `compiler/src/backend/opt_backend.vri`, `compiler/module.list`
- `compiler/src/lower/lir_to_mc/arm64/vec_store.vri`, `compiler/src/lower/lir_to_mc/arm64/intrinsics_core.vri`
- `compiler/src/lower/lir_to_mc/x86_64/vec_store.vri`, `compiler/src/lower/lir_to_mc/x86_64/intrinsics_core.vri`
- `compiler/src/ir/lir/regalloc/fp_alloc.vri`, `compiler/src/lower/lir_codegen/rt_stubs_math/matmul.vri`
- `compiler/src/main/driver/config.vri`, `tests/strict_v2/dynamic_f64_autovec_e2e.vri`, `run_tests.sh`

## 6. Deviations from Plan

- Also fixed two latent ARM64 FP issues (`fp_alloc.vri` loop-preheader validation and `rt_stubs_math/matmul.vri` AAPCS64 callee-saved `d8..d15` preservation) caught by Group 26 (`AI-042`, `AI-044`, `AI-050`) so full Group 26 returns to exact baseline (`313/314 PASS`).

## 7. Verification

| Check | Result | Evidence |
|---|---|---|
| 3-stage bit-exact self-host bootstrap (`-O2 -j 4`) | **PASS** | `S2 == S3` SHA-256 `38fed582798555b1242aa6908e8ad72a58076420684539a002bbe801e9ee17b7` (`virc 2026.2.83`, 0 semantic errors) |
| `tests/strict_v2/dynamic_f64_autovec_e2e.vri` (`-O0..-O3`, `-O3 --no-simd`) | **PASS** | All 5 configs PASS across `n ∈ {0,1,2,3,5,7,8,9,17,65,257}`, all 9 kernels, forward-overlap `c = b + 8` fallback, and in-place `c == b` |
| ARM64 `-O3 -S` disassembly (`macos-arm64`) | **PASS** | `15` `fmla v*.2d`, `10` `fadd v*.2d`, `5` `fsub v*.2d`, `10` `fmul v*.2d`; `0` under `--no-simd` |
| x86-64 `-O3 -S` disassembly (`linux-x86_64`) | **PASS** | SSE2: `11` `addpd`/`subpd`/`mulpd`; AVX2+FMA (`--enable-avx2 --enable-fma`): `24` `vfmadd213pd`/`vaddpd`/`vsubpd`/`vmulpd`/`vbroadcastsd`/`vzeroupper`; `--no-simd`: `0` packed `pd` |
| Manual `1024×1024` `i-k-j` `f64` matmul benchmark (Apple M2) | **PASS** | `-O3`: `180.33 ms` median / `172.89 ms` best (`11.91–12.42 GFLOP/s`) vs `-O3 --no-simd`: `979.73 ms` (`2.19 GFLOP/s`) — **`5.43×` speedup** (`>= 3×` gate), exact checksum `4605` |
| `./run_tests.sh 26` (AI & Tensor suite) | **PASS** | `313/314 PASS` (exact baseline `312/313` + new `dynamic_f64_autovec_e2e`; `AI-042`, `AI-044`, `AI-050` all PASS across `O0-O3`) |

## 8. Acceptance Criteria

- [x] `loop_vec_store.vri` auto-vectorizes dynamic-trip-count contiguous `f64` elementwise (`c[j] = a[j] op b[j]`) and DAXPY (`c[j] += s * b[j]`) loops with runtime alias guards and scalar epilogue.
- [x] `-O3 -S` disassembly verified on `macos-arm64` NEON (`v2d`) and `linux-x86_64` SSE2/AVX2+FMA (respecting `--no-simd`, `--enable-avx2`, `--enable-fma`).
- [x] Runtime parity between `-O3` and `-O3 --no-simd` verified across `0..257` trip counts and forward-overlap alias negative tests.
- [x] Registered regression test passes under `./run_tests.sh 26` and `1024×1024` manual `i-k-j` matmul achieves `5.43×` speedup (`>= 3×`).

## 9. Known Limitations

- x86-64 SSE2/AVX2/FMA codegen was verified via cross-compilation and `-O3 -S` disassembly on this Apple Silicon host; live execution on x86-64 hardware/container was not run here and is tracked in `VIRC-ISS-0161`.

## 10. Remaining Work

- `VIRC-ISS-0161`: Live x86-64 runtime execution of `dynamic_f64_autovec_e2e.vri` plus x86-64 backend parity (scalar XMM regalloc, AVX2/FMA tiled matmul, SIB indexed addressing).

## 11. Conclusion

`READY_FOR_CLOSE`

## 12. Related Papers

- `VIRC-ISS-0160`
- `VIRC-PLN-0140`
- `VIRC-ISS-0161`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-16 | Generated and accepted `VIRC-RPT-0169` (`READY_FOR_CLOSE`, `virc 2026.2.83`). |
