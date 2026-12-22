---
id: "VIRC-PLN-0172"
type: "PLAN"
domain: "VIRC"
title: "ARM64 SDOT i8x32 Intrinsic and Metal 4-Row simd_sum + Async Q8_0 GEMV Dispatch"
status: "COMPLETED"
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
  plans: []
  reports:
    - "VIRC-RPT-0203"
supersedes: null
superseded_by: null
tags:
  - "arm64"
  - "sdot"
  - "metal"
  - "gpu"
  - "performance"
---

# VIRC-PLN-0172 — ARM64 SDOT i8x32 Intrinsic and Metal 4-Row simd_sum + Async Q8_0 GEMV Dispatch

## 1. Objective

Accelerate Q8_0 GEMV on both ARM64 CPU (via hardware `sdot.4s` 32-byte signed int8 dot product) and Apple Metal GPU (via 4-row simdgroup `simd_sum` shader + non-blocking async command buffer dispatch for simultaneous CPU+GPU execution).

## 2. Source Issues

- `VIRC-ISS-0195`

## 3. Scope

Compiler frontend/semantic/MIR/MC/ARM64+x86-64 lowering for `native_sdot_i8x32` and `stdlib/vir/gpu/{metal.vri,gpu.vri}`.

## 4. Current Architecture

- No int8 dot-product intrinsic in `virc`.
- `q8_0_gemv_f64_metal` launches 1 thread per output row and blocks synchronously in `metal_dispatch_q8_gemv_f64`.

## 5. Proposed Architecture

- `native_sdot_i8x32(a_ptr, b_ptr) -> int` (`BuiltinId.SdotI8x32 = 108`, `MCOpcode.ARM64_SDOT_I8X32 = 372`): 9-instruction ARM64 NEON/DotProd sequence (`movi.4s`, `ldr q0/q1`, `sdot.4s`, `ldr q0/q1 #16`, `sdot.4s`, `addv.4s`, `smov.s`) and portable 32-byte x86-64 loop.
- Metal `q8_0_gemv_f64_metal`: 4 rows per 32-lane simdgroup with `simd_sum` and async `gemvAsync` / `gpu.wait(cmd)`.

## 6. Design Decisions

- Keeping `native_sdot_i8x32` as a 2-pointer 32-byte block intrinsic matches Q8_0's exact 32-element block size without requiring vector types in the surface language.
- Returning the retained `MTLCommandBuffer` pointer from `gemvAsync` and releasing it inside `metal_cmd_wait` avoids memory leaks while enabling zero-copy CPU+GPU overlap.

## 7. Implementation Plan

1. Wire `native_sdot_i8x32` across parser builtins, symbol table, type inference, AST-to-MIR builder, MC opcode/verifier/printer, ARM64 encoder, ARM64 lowering, and x86-64 lowering.
2. Upgrade `stdlib/vir/gpu/metal.vri` and `stdlib/vir/gpu/gpu.vri` with 4-row `simd_sum` and async dispatch.
3. Bump `virc` to `2026.2.116`, run `sync_virc.py`, and complete 3-stage bit-exact self-host bootstrap.

## 8. Compatibility

Fully backward compatible; existing `GpuBuffer.gemv` remains synchronous and unchanged in signature.

## 9. Migration

None required; callers opt into `native_sdot_i8x32` and `gemvAsync` as needed.

## 10. Validation Plan

- 3-stage bit-exact self-host bootstrap (`cmp -s virc_s2_raw virc_s3_raw`).
- `benchmarks/suite/vm/vm.vri` at `-O0..-O3` (`1679159690`).
- Signed `i8` dot-product unit test + `otool -tvj` verification of `sdot.4s`.
- Live VirAI Gemma-2 2B-it Q8_0 benchmarks across CPU SDOT, GPU-only, and Hybrid.

## 11. Risks

ARM64 `sdot` requires ARMv8.2-A DotProd (present on all Apple Silicon M1–M4 and modern ARM64 servers).

## 12. Rollback Strategy

Revert the single `VIRC-ISS-0195` commit to restore `virc 2026.2.115` and the 1-thread-per-row Metal shader.

## 13. Exit Criteria

All validation checks pass with 0 errors and verified speedups on Apple M2.

## 14. Related Papers

- Issue: `VIRC-ISS-0195`
- Report: `VIRC-RPT-0203`

## 15. Revision History

- 2026-12-22: Created and completed.
