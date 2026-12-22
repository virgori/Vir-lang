---
id: "VIRC-RPT-0203"
type: "REPORT"
domain: "VIRC"
title: "Verification of ARM64 SDOT i8x32 Intrinsic and Metal 4-Row simd_sum + Async Q8_0 GEMV Dispatch"
status: "ACCEPTED"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "@antigravity"
components:
  - "compiler/backend/arm64"
  - "compiler/lower/lir_to_mc"
  - "stdlib/vir/gpu"
related:
  issues:
    - "VIRC-ISS-0195"
  plans:
    - "VIRC-PLN-0172"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "arm64"
  - "sdot"
  - "metal"
  - "gpu"
  - "verification"
---

# VIRC-RPT-0203 — Verification of ARM64 SDOT i8x32 Intrinsic and Metal 4-Row simd_sum + Async Q8_0 GEMV Dispatch

## 1. Executive Summary

Added `native_sdot_i8x32` (`virc 2026.2.116`) and upgraded `stdlib/vir/gpu` Metal Q8_0 GEMV to 4-row `simd_sum` with async dispatch. Verified 3-stage bit-exact self-host bootstrap, unit tests, `vm.vri` regression checks (`-O0..-O3`), and live Gemma-2 2B-it Q8_0 benchmarks on Apple M2.

## 2. Source Issues

- `VIRC-ISS-0195`

## 3. Source Plans

- `VIRC-PLN-0172`

## 4. Implementation Summary

- Implemented `native_sdot_i8x32(a_ptr, b_ptr) -> int` end-to-end in `virc 2026.2.116` (ARM64 hardware `sdot.4s` + x86-64 portable fallback).
- Upgraded `stdlib/vir/gpu/metal.vri` to 4 rows per 32-lane simdgroup with `simd_sum` and added `metal_dispatch_q8_gemv_f64_async` / `metal_cmd_wait`.
- Exposed `GpuBuffer.gemvAsync` and `gpu.wait` in `stdlib/vir/gpu/gpu.vri`.

## 5. Changes by Component

- `compiler/src/frontend/parser/builtins.vri`, `compiler/src/semantic/{symbols/builtins.vri,typecheck/inference.vri}`, `compiler/src/lower/ast_to_mir/builder.vri`
- `compiler/src/ir/mc/{mc.vri,mc_verify.vri,mc_printer/inst_arm64_hi.vri}`
- `compiler/src/backend/mc_encoder_arm64/inst.vri`
- `compiler/src/lower/lir_to_mc/{arm64,x86_64}/intrinsics_builtin.vri`
- `compiler/src/main/driver/config.vri`, `compiler/generated/virc.vri`
- `stdlib/vir/gpu/{metal.vri,gpu.vri}`

## 6. Deviations from Plan

None.

## 7. Verification

- **3-stage self-host bootstrap (`virc 2026.2.116`, `-O2 -j 8`):** `cmp -s virc_s2_116_raw virc_s3_116_raw` -> `BIT_EXACT_OK` (6,270,980 bytes code).
- **`benchmarks/suite/vm/vm.vri` (`-O0..-O3`):** `1679159690` across all 4 optimization levels.
- **`native_sdot_i8x32` unit test (`/tmp/test_sdot.vri`):** exact signed `i8` dot products (`-48`, `320000`, `-520192`); `otool -tvj` verified `sdot.4s v2, v0, v1`, `addv.4s s2, v2`, `smov.s x0, v2[0]`.
- **VirAI Gemma-2 2B-it Q8_0 on Apple M2 (`Hi, say hello in 5 words.` -> `Hello! 👋`):**
  - CPU 1T: `44.10 s` -> **`10.80 s`** (**4.08x** faster)
  - CPU 4T: `8.93 s` -> **`2.01 s`** (**4.44x** faster)
  - CPU 8T: `7.85 s` -> **`2.01 s`** (**3.91x** faster; **21.9x** vs baseline 1T)
  - Metal GPU-only: `16.52 s` -> **`6.06 s`** (**2.73x** faster)
  - Longer 40-word generation (`Write a short 40-word story about a cat.`): CPU SDOT 8T **`5.01 s` (~13.0 tok/s)**, Smart Hybrid CPU+GPU **`6.08 s` (~11.0 tok/s)**, GPU-only **`11.29 s` (~5.8 tok/s)**.

## 8. Acceptance Criteria

- [x] `native_sdot_i8x32` emits hardware `sdot.4s` on ARM64 and passes unit tests.
- [x] `stdlib/vir/gpu` supports 4-row `simd_sum` Metal Q8_0 GEMV and async dispatch.
- [x] 3-stage bit-exact self-host bootstrap and `vm.vri` pass.

## 9. Known Limitations

On Apple M2 unified memory (100 GB/s shared LPDDR5), 8 CPU SDOT threads already approach memory bandwidth saturation, so pure CPU SDOT slightly outperforms Hybrid on M2; Hybrid is most beneficial on higher-bandwidth or discrete-GPU systems.

## 10. Remaining Work

None for this issue.

## 11. Conclusion

`READY_FOR_CLOSE`

## 12. Related Papers

- Issue: `VIRC-ISS-0195`
- Plan: `VIRC-PLN-0172`

## 13. Revision History

- 2026-12-22: Created and accepted.
