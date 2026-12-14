---
id: "VIRC-PLN-0089"
type: "PLAN"
domain: "VIRC"
title: "GPU Metal f64 GEMV, zero copy buffer wrapping, and clean lifecycle remediation plan"
status: "APPROVED"
created: "2026-11-10"
updated: "2026-11-10"
owners:
  - "compiler"
  - "stdlib"
components:
  - "gpu-backend"
  - "metal"
  - "runtime"
  - "stdlib-gpu"
related:
  issues:
    - "VIRC-ISS-0102"
  plans: []
  reports:
    - "VIRC-RPT-0109"
supersedes: null
superseded_by: null
tags:
  - "gpu"
  - "metal"
  - "f64"
  - "zero-copy"
---

# VIRC-PLN-0089 — GPU Metal f64 GEMV, zero copy buffer wrapping, and clean lifecycle remediation plan

## 1. Objective

Resolve the capability gaps and defects identified in `VIRC-ISS-0102` across `stdlib/vir/gpu/metal.vri` and `stdlib/vir/gpu/gpu.vri`:
1. Implement zero-copy wrapping of host/mmap memory into GPU buffers via `gpu_buffer_from_host_ptr` backed by `newBufferWithBytesNoCopy:length:options:deallocator:`.
2. Provide double-precision Float64 activation and output support for Q8_0 matrix-vector multiplication (`gpu_q8_gemv_f64` and `gpu_q8_gemv_f64_ext`) under Apple Silicon hardware constraints.
3. Fix the lifecycle termination trap (`SIGTRAP 133`) in `metal_shutdown()` by respecting system singleton device ownership.
4. Establish comprehensive automated test coverage for f64 GEMV parity, zero-copy buffer validation, and fail-closed bounds checking.

## 2. Source Issues

- **VIRC-ISS-0102**: GPU Metal runtime and stdlib lack f64 precision GEMV, mmap zero-copy buffer wrapping, and clean device lifecycle.

## 3. Scope

### In Scope
- `stdlib/vir/gpu/metal.vri`: Selector registration, `metal_alloc_buffer_no_copy`, `q8_0_gemv_f64_metal` shader kernel with bit-pattern f64/f32 conversion, pipeline caching, safe shutdown without releasing singleton device.
- `stdlib/vir/gpu/gpu.vri`: `gpu_buffer_from_host_ptr`, `gpu_q8_gemv_f64`, `gpu_q8_gemv_f64_ext`, export list updates.
- Test suite: `tests/gpu/test_gpu_q8_gemv_f64_parity.vri` covering zero-copy wrapping, multi-shape numerical parity, fail-closed bounds checking, and clean teardown.

### Out of Scope
- Higher-level fused transformer kernels (RMSNorm, RoPE, GeGLU, FlashAttention); tracked under subsequent engine milestones.
- Vulkan host-pointer zero-copy extension (`VK_EXT_external_memory_host`).

## 4. Current Architecture

`stdlib/vir/gpu` previously provided `gpu_alloc` which allocates blank unified buffers, and `gpu_q8_gemv` which strictly enforces 4-byte float activations and outputs (`cols * 4`, `rows * 4`). Calling `metal_shutdown()` invoked `[device_ptr release]` on `MTLCreateSystemDefaultDevice()`, triggering a fatal `SIGTRAP 133` upon program exit. Additionally, Apple Silicon Metal Shading Language strictly prohibits the `double` keyword, producing compilation errors if standard FP64 types are emitted in MSL.

## 5. Proposed Architecture

1. **Zero-Copy Memory Wrapping**:
   - Register selector `newBufferWithBytesNoCopy:length:options:deallocator:`.
   - Wrap existing page-aligned pointers into an `MTLBuffer` with `MTLResourceStorageModeShared` (options = 0) and null deallocator (`0 as ptr`), transferring no deallocation ownership to Metal.
2. **Apple Silicon Hardware Float64 Emulation**:
   - In MSL, bind activations as `device const ulong* activations` (`cols * 8` bytes) and output as `device ulong* output` (`rows * 8` bytes).
   - Unpack 64-bit IEEE-754 floats to 32-bit floats on chip via bit manipulation `f64_bits_to_f32(ulong u)`.
   - Perform inner vector-matrix dot product in SIMD units, scale, and pack the 32-bit float accumulation back into 64-bit IEEE-754 float bits via `f32_to_f64_bits(float f)`.
   - Enforce `cols * 8` and `rows * 8` buffer size validation at the standard library boundary.
3. **Clean Teardown**:
   - In `metal_shutdown()`, release compiled compute pipelines (`g_metal_q8_pipeline`, `g_metal_q8_f64_pipeline`) and the command queue (`queue_ptr`), but reset `device_ptr` to 0 without invoking `[device_ptr release]`.

## 6. Design Decisions

- **Decision 1: MSL IEEE-754 Bit Conversion vs Hardware Float64**: Apple Silicon M-series hardware does not support FP64 arithmetic in its shader cores, and MSL rejects `double`. Bit-conversion in shader allows zero-overhead host interface compatibility for models with f64 activations while executing natively at full FP32 ALU throughput.
- **Decision 2: Null Deallocator for Zero-Copy**: The Metal buffer wrapper must not assume heap ownership of the underlying mapped memory (`options=0, deallocator=0`). Memory lifecycle remains managed by the host arena or `sys_munmap`.

## 7. Implementation Plan

1. Register `newBufferWithBytesNoCopy:length:options:deallocator:` selector in `metal.vri`.
2. Implement `metal_alloc_buffer_no_copy` in `metal.vri`.
3. Add `f32_to_f64_bits` helper and `q8_0_gemv_f64_metal` shader kernel to MSL source in `metal.vri`.
4. Implement `metal_get_q8_f64_pipeline`, `metal_dispatch_q8_gemv_f64_ext`, and `metal_dispatch_q8_gemv_f64`.
5. Update `metal_shutdown()` to release f64 pipeline and protect device pointer.
6. Implement `gpu_buffer_from_host_ptr`, `gpu_q8_gemv_f64_ext`, and `gpu_q8_gemv_f64` in `gpu.vri`.
7. Author comprehensive verification test `tests/gpu/test_gpu_q8_gemv_f64_parity.vri`.

## 8. Compatibility

Zero breaking changes to existing APIs. All existing `gpu_q8_gemv` and `gpu_alloc` calls remain intact and functionally identical. The f64 interfaces are additive.

## 9. Migration

Downstream LLM runtimes (e.g. `Gemma-Vir`) can immediately switch activation GEMV dispatch to `gpu_q8_gemv_f64` without allocating temporary f32 conversion buffers on CPU or GPU.

## 10. Validation Plan

- Execute `tests/gpu/test_gpu_q8_gemv_f64_parity.vri` and assert 100% pass across:
  - Page-aligned mmap wrapping and content equality.
  - Multi-shape f64 GEMV parity against double-precision CPU reference.
  - Fail-closed bounds checking for under-allocated buffers and negative offsets.
  - Clean process exit code 0.
- Re-run `tests/gpu/test_gpu_runtime_smoke.vri` and `tests/gpu/test_gpu_q8_gemv_comprehensive_matrix.vri`.

## 11. Risks

- **Page Alignment Requirement**: `newBufferWithBytesNoCopy` requires the host pointer to be page-aligned (16 KB on Apple Silicon). If misaligned memory is passed, Metal returns null.
- **Mitigation**: `gpu_buffer_from_host_ptr` checks for null buffer return and returns a safe null descriptor, preventing panics or memory corruption.

## 12. Rollback Strategy

Revert changes to `stdlib/vir/gpu/metal.vri` and `stdlib/vir/gpu/gpu.vri` using `git checkout`.

## 13. Exit Criteria

- [x] Zero-copy buffer wrapping implemented and verified.
- [x] Float64-ABI activation/output GEMV verified by exact value comparison against an exact integer reference (binary32 arithmetic; not bit-identical to the f64 CPU kernel).
- [x] Clean GPU subsystem shutdown verified with exit code 0.
- [x] All existing GPU test suites remain 100% passing.

## 14. Related Papers

### Issues
- `VIRC-ISS-0102` — GPU Metal runtime and stdlib lack f64 precision GEMV, mmap zero-copy buffer wrapping, and clean device lifecycle (`CLOSED`).

### Plans
- `VIRC-PLN-0089` — GPU Metal f64 GEMV, zero copy buffer wrapping, and clean lifecycle remediation plan (`APPROVED`).

### Reports
- `VIRC-RPT-0109` — GPU Metal f64 GEMV, zero copy buffer wrapping, and clean lifecycle verification report (`ACCEPTED`).

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-10 | Initial implementation plan authored and approved. |
| 2026-11-11 | Exit criteria wording corrected; `GPU_HOST_PAGE_BYTES` and fail-closed alignment/aliasing enforcement added to scope after re-verification (see VIRC-RPT-0109 §7.1). |
