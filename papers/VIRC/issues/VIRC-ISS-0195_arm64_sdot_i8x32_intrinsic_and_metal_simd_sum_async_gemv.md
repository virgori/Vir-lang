---
id: "VIRC-ISS-0195"
type: "ISSUE"
domain: "VIRC"
title: "ARM64 SDOT i8x32 intrinsic and Metal 4-row simd_sum + async Q8_0 GEMV dispatch"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "@antigravity"
components:
  - "compiler/backend/arm64"
  - "compiler/lower/lir_to_mc"
  - "stdlib/vir/gpu"
related:
  issues: []
  plans:
    - "VIRC-PLN-0172"
  reports:
    - "VIRC-RPT-0203"
supersedes: null
superseded_by: null
tags:
  - "arm64"
  - "sdot"
  - "simd"
  - "metal"
  - "gpu"
  - "performance"
---

# VIRC-ISS-0195 — ARM64 SDOT i8x32 intrinsic and Metal 4-row simd_sum + async Q8_0 GEMV dispatch

## 1. Summary

Quantized Q8_0 matrix-vector multiplication (GEMV) in VirAI was bottlenecked on both CPU (scalar byte-unpacking of 32 int8 weights per block) and Apple Metal GPU (1 thread per output row without simdgroup reduction, plus synchronous-only dispatch preventing concurrent CPU+GPU hybrid execution).

## 2. Context

On Apple M2 running Gemma-2 2B-it Q8_0 (`Hi, say hello in 5 words.`, 22 prefill + decode tokens), scalar CPU 8-thread (`7.85 s`) outperformed Metal GPU (`16.52 s`), and CPU 1-thread took `44.10 s`.

## 3. Expected Behavior

- Compiler provides `native_sdot_i8x32(a_ptr, b_ptr) -> int` emitting hardware ARM64 NEON/DotProd `sdot.4s` instructions (with portable x86-64 fallback).
- `stdlib/vir/gpu/metal.vri` dispatches 4 rows per 32-lane simdgroup with `simd_sum` reduction and exposes non-blocking `gemvAsync` + `gpu.wait(cmd)` for simultaneous CPU+GPU hybrid execution.

## 4. Actual Behavior

- No `native_sdot_i8x32` intrinsic existed; Q8_0 kernels had to unpack 32 int8 bytes per block with scalar shifts/masks/casts.
- `q8_0_gemv_f64_metal` used 1 thread per row with synchronous `waitUntilCompleted`.

## 5. Reproduction

Run VirAI Gemma-2 2B-it Q8_0 on Apple M2 with `--cpu --threads 8` vs default Metal GPU on `Hi, say hello in 5 words.\n/exit\n`.

## 6. Evidence

Baseline Apple M2 timings: CPU 1T `44.10 s`, CPU 8T `7.85 s`, Metal GPU `16.52 s`.

## 7. Scope

- `compiler/src/{frontend,semantic,lower,ir,backend}` for `native_sdot_i8x32` (`BuiltinId.SdotI8x32 = 108`, `MCOpcode.ARM64_SDOT_I8X32 = 372`).
- `stdlib/vir/gpu/{metal.vri,gpu.vri}` for 4-row `simd_sum` shader and async dispatch API.

## 8. Impact

Enables 4x+ CPU Q8_0 GEMV speedup via hardware `sdot.4s`, 2.7x faster Metal Q8_0 GEMV, and simultaneous CPU+GPU hybrid execution.

## 9. Preliminary Analysis

Each 40-byte Q8_0 block holds `[scale: f64, 32 x i8]`. Quantizing activations once to Q8_0 allows two 128-bit `sdot.4s` instructions + `addv.4s` + `smov.s` to replace ~90 scalar instructions per block. On Metal, 32-lane simdgroup reduction amortizes activation loads across 4 rows and coalesces 32-byte reads.

## 10. Acceptance Criteria

- [x] `native_sdot_i8x32` emits hardware `sdot.4s` on ARM64 and passes exact signed `i8` dot-product unit tests.
- [x] `stdlib/vir/gpu` supports 4-row `simd_sum` Metal Q8_0 GEMV and non-blocking `gemvAsync` + `gpu.wait`.
- [x] 3-stage bit-exact self-host bootstrap (`virc 2026.2.116`) and `vm.vri -O0..-O3` pass.

## 11. Related Papers

- Plan: `VIRC-PLN-0172`
- Report: `VIRC-RPT-0203`

## 12. Revision History

- 2026-12-22: Opened and closed upon verification in `VIRC-RPT-0203`.
