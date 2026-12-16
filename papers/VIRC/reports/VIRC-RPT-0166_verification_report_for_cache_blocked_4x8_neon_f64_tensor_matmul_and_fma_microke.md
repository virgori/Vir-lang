---
id: "VIRC-RPT-0166"
type: "REPORT"
domain: "VIRC"
title: "Verification report for cache-blocked 4x8 NEON f64 tensor matmul and FMA microkernel"
status: "ACCEPTED"
created: "2026-12-16"
updated: "2026-12-16"
owners:
  - "compiler"
components:
  - "lower/lir_codegen/rt_stubs_math"
  - "tensor"
  - "simd"
related:
  issues:
    - "VIRC-ISS-0159"
  plans:
    - "VIRC-PLN-0137"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "matmul"
  - "tensor"
  - "fma"
  - "simd"
  - "cache-blocking"
  - "arm64"
---

# VIRC-RPT-0166 — Verification report for cache-blocked 4x8 NEON f64 tensor matmul and FMA microkernel

## 1. Executive Summary

Replaced the unblocked `1×4` `i-j-k` ARM64 NEON `f64` matmul/FMA kernel with a modular, cache-blocked (`KC = 64`, `NC = 64`), `4×8` register-tiled microkernel (`16` caller-saved `v2d` accumulators `v16..v31`, `0` integer `mul` instructions in inner `k` loops, strict sequential `k = 0..K-1` FMA accumulation) in `compiler/src/lower/lir_codegen/rt_stubs_math/matmul_f64_neon.vri` (`virc 2026.2.80`). On Apple M2 `1024×1024` `f64`, `tensor **` improved from `340 ms` (`6.32 GFLOP/s`) to **`75 ms` median / `73 ms` best (`29.42 GFLOP/s`, `4.53×` faster)** and `tensor ><` improved from `342 ms` to **`73 ms` median / `72 ms` best (`29.83 GFLOP/s`, `4.68×` faster)** — exceeding `2.5×` target and outperforming naive `clang -O3` (`170 ms`) by `~2.3×` with bit-exact checksum (`1171800`).

## 2. Source Issues

- `VIRC-ISS-0159`

## 3. Source Plans

- `VIRC-PLN-0137`

## 4. Implementation Summary

- Added `compiler/src/lower/lir_codegen/rt_stubs_math/matmul_f64_neon.vri` (registered as `lir_codegen_rt_stubs_math_matmul_f64_neon` in `compiler/module.list`) with modular emitters: `emit_f64_zero_c_when_k0`, `emit_f64_4x8_tile`, `emit_f64_1row_range`, and `emit_arm64_matmul_f64_neon_kernel`.
- Wired `compiler/src/lower/lir_codegen/rt_stubs_math/matmul.vri` to include `lir_codegen_rt_stubs_math_matmul_f64_neon` and removed the old 135-line unblocked `1×4` kernel.
- Bumped `virc` version to `2026.2.80` in `compiler/src/main/driver/config.vri` and completed 3-stage bit-exact self-host bootstrap.
- Added and registered `tests/strict_v2/tensor_f64_matmul_tiled_e2e.vri` in `./run_tests.sh` Group 26.

## 5. Changes by Component

### `compiler/src/lower/lir_codegen/rt_stubs_math/matmul_f64_neon.vri`, `matmul.vri`, `compiler/module.list`
- change: Replaced unblocked `1×4` `i-j-k` NEON `f64` kernel with `KC=64, NC=64` cache-blocked `4×8` register-tiled microkernel + pointer-increment `1×4`/`1×2`/`1×1` tails and `K == 0` zeroing guard.
- reason: Eliminate 8 KB `B` cache thrashing, eliminate 2 `mul` instructions per inner `k` iteration, and saturate Apple Silicon NEON FMA pipelines using 16 caller-saved `v16..v31` accumulators.
- impact: `4.53×–4.68×` speedup on `1024×1024` `f64` `tensor **` and `tensor ><`, bit-exact FMA rounding preserved.

### `tests/strict_v2/tensor_f64_matmul_tiled_e2e.vri`, `run_tests.sh`
- change: Added end-to-end correctness regression test covering `1×1`, `3×5×7`, `5×9×13`, and `65×67×69` (crossing `KC=64`, `NC=64`, `4`-row, and `8`-col boundaries) for both `**` and `><`, registered in Group 26 of `run_tests.sh`.
- reason: Guard tile boundaries, odd/rectangular tails, and FMA exactness permanently.
- impact: Verified passing at `O0`, `O1`, `O2`, `O3` and inside `./run_tests.sh 26`.

## 6. Deviations from Plan

No material deviations from `VIRC-PLN-0137`.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| 3-stage self-host bootstrap (`-O2 -j 8`) | **PASS** | Bit-exact `S2 == S3` SHA-256 `1bf64cb5895fdc22de86d0cd0156cf6f7e99ca7c718974702d69c7221c0321e7` (`virc 2026.2.80`) |
| `tests/strict_v2/tensor_f64_matmul_tiled_e2e.vri` (`O0-O3`) | **PASS** | `PASS: tensor_f64_matmul_tiled` at `O0`, `O1`, `O2`, `O3` |
| `./run_tests.sh 26 --min` | **PASS** (tensor/FMA/AI) | `312/313 PASS` (`fma_f64_cancellation_e2e`, `tensor_f64_matmul_tiled_e2e`, `fma_tensor_e2e`, `fma_float_rectangular_e2e`, `test_float_matmul_e2e`, all 54×4 AI + 11×4 Q8_0 contracts PASS; 1 unrelated pre-existing `test_print_c.vri`) |
| Apple M2 `1024×1024` `f64` benchmark (5 runs, warm) | **PASS** | `tensor **`: `340 ms -> 75 ms` median (`73 ms` best, `29.42 GFLOP/s`, `4.53×`); `tensor ><`: `342 ms -> 73 ms` median (`72 ms` best, `29.83 GFLOP/s`, `4.68×`); bit-exact checksum `1171800` |

### Regression

- Registered `tests/strict_v2/tensor_f64_matmul_tiled_e2e.vri` in `./run_tests.sh` Group 26 (`run_test_in_group 26`). Executed and verified passing inside `./run_tests.sh 26 --min` and standalone across `O0-O3`.

### Conformance

- Single-rounding FMA contract (`tests/strict_v2/fma_f64_cancellation_e2e.vri`) and rectangular float FMA (`tests/strict_v2/fma_float_rectangular_e2e.vri`) passed cleanly.

## 8. Acceptance Criteria

- [x] `emit_arm64_matmul_f64_neon_kernel` eliminates integer `mul` instructions from inner `k` loops, implements `KC=64, NC=64` cache-blocked `4×8` register tiling, and passes square, rectangular, small, and odd-dimension tests.
- [x] Single-rounding FMA contract (`fma_f64_cancellation_e2e.vri`) and all existing `tensor` `**` / `><` tests pass with zero regressions.
- [x] `1024×1024` `f64` `tensor **` (`75 ms`, `28.6–29.4 GFLOP/s`) and `tensor ><` (`73 ms`, `29.4–29.8 GFLOP/s`) improve by `4.53×–4.68×` (well above `2.5×` / `<= 140 ms` target and `2.3×` faster than naive `clang -O3`).
- [x] Registered regression test passes under `./run_tests.sh 26`.

## 9. Known Limitations

- `x86_64` and `riscv64` dense `f64` matmul stubs were outside the scope of `VIRC-ISS-0159` and remain unchanged.
- Unrelated pre-existing `tests/test_print_c.vri` failure in Group 26 is unaffected by this change.

## 10. Remaining Work

None within `VIRC-ISS-0159`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0159`
- `VIRC-PLN-0137`
- `VIRC-ISS-0017`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-16 | Verification report accepted with `READY_FOR_CLOSE` conclusion (`virc 2026.2.80`, `4.53×–4.68×` speedup on `1024×1024` `f64`). |
