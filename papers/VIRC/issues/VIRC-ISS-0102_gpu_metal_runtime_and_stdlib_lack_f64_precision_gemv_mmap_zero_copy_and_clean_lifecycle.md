---
id: "VIRC-ISS-0102"
type: "ISSUE"
domain: "VIRC"
title: "GPU Metal runtime and stdlib lack f64 precision GEMV, mmap zero-copy buffer wrapping, and clean device lifecycle"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-11-10"
updated: "2026-11-12"
owners:
  - "compiler"
  - "stdlib"
components:
  - "gpu-backend"
  - "metal"
  - "runtime"
  - "stdlib-gpu"
  - "tensor"
  - "inference-dispatch"
related:
  issues:
    - "VIRC-ISS-0106"
  plans:
    - "VIRC-PLN-0089"
  reports:
    - "VIRC-RPT-0109"
supersedes: null
superseded_by: null
tags:
  - "gemma"
  - "gpu"
  - "metal"
  - "f64"
  - "zero-copy"
  - "capability-gap"
---

# VIRC-ISS-0102 — GPU Metal runtime and stdlib lack f64 precision GEMV, mmap zero-copy buffer wrapping, and clean device lifecycle

## 1. Summary

During downstream integration of the standard library GPU compute abstraction (`stdlib/vir/gpu` and `stdlib/vir/gpu/metal.vri`) into the production LLM runtime `Gemma-Vir` (Google Gemma 2B autoregressive inference) on Apple Silicon macOS ARM64, integration was halted per strict architectural guidelines: **the application runtime must not absorb or implement driver/library responsibilities**.

Four specific library-layer gaps and defects were identified in `stdlib/vir/gpu`:

1. **Precision Mismatch (Lack of `f64` GEMV)**: `gpu_q8_gemv` and `q8_0_gemv_metal` in `stdlib/vir/gpu/metal.vri` only accept 32-bit `float` (`f32`) activations and output vectors (`cols * 4`, `rows * 4`). `Gemma-Vir` uses `f64` (Float64) throughout its entire inference pipeline (`actBufferA`, `actBufferB`, `normAct`, `scoresBuf`, `kv_cache`). The library provides neither `f64` GEMV kernels nor GPU-accelerated precision conversion routines.
2. **Missing Zero-Copy Buffer Wrapping (`newBufferWithBytesNoCopy`)**: The 2.92 GB model weights (`models/gemma_2b_q8.vwm`) are mapped into user space via `sys_mmap`. `stdlib/vir/gpu` only provides `gpu_alloc(size)` (`[MTLDevice newBufferWithLength:options:]`) which creates an empty buffer. It lacks an API to wrap existing file-backed mapped memory into an `MTLBuffer` via Apple Metal's `newBufferWithBytesNoCopy:length:options:deallocator:`.
3. **Lifecycle Over-Release Defect (`metal_shutdown`)**: `metal_shutdown()` in `stdlib/vir/gpu/metal.vri` calls `objc_msgSend(device_ptr, sel_release)` on the system default device returned by `MTLCreateSystemDefaultDevice()`. Because Apple manages this singleton, invoking `release` causes macOS to trap on an over-release violation with hardware breakpoint signal `SIGTRAP` (exit code 133) upon process termination.
4. **Absence of Transformer Neural Network GPU Primitives**: `stdlib/vir/gpu/kernels.vri` lacks basic GPU primitives required by LLM blocks (Gemma unit-offset RMSNorm, RoPE, GeGLU, Causal Multi-Head Attention), requiring 126 individual CPU-GPU synchronizations (`waitUntilCompleted`) per token if only GEMV is offloaded.

## 2. Context

`VIRC-ISS-0092` verified the initial Metal compute provider on Apple Silicon M2, establishing numerical parity and bounds checking across 9 gates in `tests/gpu/test_gpu_q8_gemv_comprehensive_matrix.vri` for synthetic single-matrix GEMV using Float32 vectors.

However, real-world autoregressive model inference engines (`Gemma-Vir`) require:
- Gigabyte-scale weight tensors backed by zero-copy file mmap to avoid duplicating GBs of RAM.
- Consistent numerical precision matching the model's activation representations (`f64`).
- Clean process shutdown without hardware traps (`SIGTRAP 133`).

Adhering to Vir's architectural boundary principles, downstream application runtimes MUST NOT embed ad-hoc Objective-C FFI bindings or precision conversion shims. These capabilities must be grounded, implemented, and verified directly within the Vir standard library (`stdlib/vir/gpu`).

## 3. Expected Behavior

### 3.1 Dual-Precision or `f64` Q8_0 GEMV Kernel
- `stdlib/vir/gpu/metal.vri` and `stdlib/vir/gpu/gpu.vri` MUST provide support for 64-bit floating point activations and output vectors.
- A dedicated kernel `q8_0_gemv_f64_metal` (or a type-parameterized dispatch) MUST accept:
  - `device const uchar* matrix`: Q8_0 quantized weight blocks (8-byte f64 scale + 32-byte int8).
  - `device const double* activations`: 64-bit floating point activations (`cols * 8` bytes).
  - `device double* output`: 64-bit floating point output vector (`rows * 8` bytes).
- Standard library façade `gpu_q8_gemv_f64` (and `gpu_q8_gemv_f64_ext`) MUST enforce bounds against `cols * 8` and `rows * 8`.

### 3.2 Zero-Copy Mmap Buffer Wrapping (`gpu_buffer_from_host_ptr`)
- `stdlib/vir/gpu` MUST expose a verified function to wrap host-allocated / mmapped memory into a `GpuBuffer`:
  ```vir
  func gpu_buffer_from_host_ptr(host_ptr: ptr, size: int) -> GpuBuffer
  ```
- In `metal.vri`, this delegates to `[MTLDevice newBufferWithBytesNoCopy:length:options:deallocator:]`:
  - Enforces page-alignment constraint (Apple Silicon page size is 16,384 bytes; pointer must be page-aligned).
  - Uses `MTLResourceStorageModeShared` (options = 0) with a null deallocator (`0 as ptr`), transferring no deallocation ownership to Metal.
- This permits zero-copy binding of 2.92 GB `.vwm` files directly to GPU shaders without memory copying.

### 3.3 Safe Device Lifecycle Teardown
- `metal_shutdown()` in `stdlib/vir/gpu/metal.vri` MUST release only objects created and owned by the runtime:
  - Release pipeline state (`pipeline_ptr`).
  - Release command queue (`queue_ptr`).
  - Reset device pointer (`device_ptr = 0 as ptr`) WITHOUT invoking `[device_ptr release]`.
- All GPU smoke, matrix, and downstream tests MUST exit cleanly with code 0 without triggering `SIGTRAP` (133).

### 3.4 Roadmap for Transformer GPU Primitives
- Standard library compute kernel repository (`stdlib/vir/gpu/kernels.vri`) should define standard MSL kernels for:
  - Gemma RMSNorm: $y_i = (1 + \gamma_i) \cdot \frac{x_i}{\sqrt{\frac{1}{d}\sum x_k^2 + \epsilon}}$
  - RoPE (Rotary Position Embedding): In-place paired complex rotation with precomputed sin/cos.
  - GeGLU: $y = (x_{\text{gate}} \cdot \text{sigmoid}(1.702 \cdot x_{\text{gate}})) \odot x_{\text{up}}$

## 4. Actual Behavior

1. **Precision Rejection**: Calling `gpu_q8_gemv` with `Gemma-Vir` activation buffer of size $2048 \times 8$ (16,384 bytes) and output buffer of size $2048 \times 8$ bytes fails with output truncation or size check rejection, because `gpu.vri:398` and `gpu.vri:406` strictly demand `cols * 4` and `rows * 4`.
2. **Missing Mmap Wrapping**: There is no function in `stdlib/vir/gpu` to obtain an `MTLBuffer` from an existing `mmap` base pointer. The consumer is forced to either remain on CPU or implement non-standard FFI inside application code.
3. **Exit Crash on Shutdown**: Executing `gpu_shutdown()` in `test_gpu_runtime_smoke.vri` or any application using `metal_shutdown()` terminates with:
   ```
   Command exited with code 133 (SIGTRAP)
   ```
   due to over-release of `MTLCreateSystemDefaultDevice()`.

## 5. Reproduction

### Precision & Buffer Bounds
```sh
cd /Users/gengyang/Vir-3.0
# Observe that gpu.vri rejects buffers sized for f64 (cols * 8):
grep -n "cols \* 4" stdlib/vir/gpu/gpu.vri
grep -n "rows \* 4" stdlib/vir/gpu/gpu.vri
```

### Shutdown SIGTRAP 133
```sh
cd /Users/gengyang/Vir-3.0
./bin/virc tests/gpu/test_gpu_runtime_smoke.vri -o /tmp/vir_smoke && /tmp/vir_smoke
# Output:
# === Test 5: Resource Deallocation & Subsystem Shutdown ===
# [Process terminates with exit code 133]
```

## 6. Evidence

- `stdlib/vir/gpu/metal.vri:180-225`: `q8_0_gemv_metal` shader hardcoded to `const float* activations` and `float* output`.
- `stdlib/vir/gpu/metal.vri:261-264`: `metal_shutdown()` unconditionally calls `[g_metal_device.device_ptr release]`.
- `stdlib/vir/gpu/gpu.vri:398, 406`: `total_act_bytes = cols * 4`, `total_out_bytes = rows * 4`.
- `Gemma-Vir/src/session/session.vri`: `InferenceSession` operates on `f64` pointers via `loadF64` and `storeF64`.
- `Gemma-Vir/src/arch/gemma/layer.vri`: Transformer block allocates scratch buffers at `8 bytes per float`.

## 7. Scope

### Affected
- `stdlib/vir/gpu/metal.vri`: MSL kernel sources, selector registration (`newBufferWithBytesNoCopy:length:options:deallocator:`), buffer wrapping functions, `metal_shutdown` release logic.
- `stdlib/vir/gpu/gpu.vri`: Public interface additions (`gpu_buffer_from_host_ptr`, `gpu_q8_gemv_f64`), bounds validation for 64-bit float payloads.
- `stdlib/vir/gpu/kernels.vri`: Precision constants and transformer kernel definitions.

### Not Affected
- CPU inference kernels (`neon_gemv.vri`, `neon_rmsnorm.vri`).
- Model container file format (`.vwm` v2 specification).
- Vulkan compute provider (`vulkan.vri` is tracked independently under `VIRC-ISS-0098`).

## 8. Impact

Without resolving this issue in the standard library:
- Downstream LLM runtimes are blocked from utilizing Apple Silicon GPU hardware acceleration while preserving the clean separation between library and runtime logic.
- Consumers cannot utilize zero-copy file-mapped weights without duplicating multi-gigabyte memory footprints in RAM.
- Any process using the Metal GPU subsystem crashes on exit with `SIGTRAP 133`.

## 9. Preliminary Analysis

- CONFIRMED: `metal_shutdown` invokes `objc_msgSend(device_ptr, sel_release)` on `MTLCreateSystemDefaultDevice()`, which triggers an OS-level assertion failure / `SIGTRAP` upon process exit.
- CONFIRMED: `stdlib/vir/gpu/metal.vri` lacks `newBufferWithBytesNoCopy` selector and zero-copy host pointer wrapping.
- CONFIRMED: Current Metal shader kernels only process single-precision `float` (f32) activation buffers, whereas `Gemma-Vir` uses `f64`.
- HYPOTHESIS: Providing `newBufferWithBytesNoCopy` in `metal.vri`, `gpu_buffer_from_host_ptr` in `gpu.vri`, and an `f64` dot-product GEMV kernel will enable downstream consumer integration without modifying application-level boundaries.

## 10. Acceptance Criteria

- [x] **AC 1 (Safe Lifecycle Shutdown)**: `metal_shutdown()` in `stdlib/vir/gpu/metal.vri` removed the over-release call on `g_metal_device.device_ptr`. `test_gpu_runtime_smoke.vri` executes completely through `gpu_shutdown()` and exits cleanly with code 0.
- [x] **AC 2 (Zero-Copy Mmap Buffer Wrapping)**: `stdlib/vir/gpu/metal.vri` implements `metal_alloc_buffer_no_copy` using `newBufferWithBytesNoCopy:length:options:deallocator:`. `gpu.vri` exposes `gpu_buffer_from_host_ptr(ptr, size)`. Verified by allocating page-aligned memory and validating that the GPU reads weights from, and writes results to, host-owned mmap pages (exact-match test, `verify_zero_copy_gemv`). Misaligned pointers, non-page-multiple lengths and non-aliasing buffers are rejected fail-closed.
- [x] **AC 3 (f64 Precision Q8_0 GEMV Kernel)**: MSL shader library includes a verified `q8_0_gemv_f64_metal` kernel reading `f64` activations and writing `f64` results (IEEE-754 binary64 storage ABI). Apple GPUs have no FP64 ALU and MSL rejects `double`, so arithmetic is performed in binary32 on chip; precision contract is documented in VIRC-RPT-0109 §9. `gpu_q8_gemv_f64` and `gpu_q8_gemv_f64_ext` enforce `cols * 8` and `rows * 8` buffer capacities.
- [x] **AC 4 (Numerical Parity Gate)**: An automated verification gate (`tests/gpu/test_gpu_q8_gemv_f64_parity.vri`) validates exact value equality (binary64 decoded with integer arithmetic) between `gpu_q8_gemv_f64` and an exact integer reference across 1x32, 4x64, 7x50, 8x128+offset, 67x100 and 256x2048 shapes (O0–O3). Inputs are integer-valued with power-of-two scales so f32 arithmetic is exact; non-exact inputs are covered by the documented precision contract, not by this gate.
- [x] **AC 5 (Clean Consumer Integration)**: `stdlib/vir/gpu` exports `gpu_q8_gemv_f64`, `gpu_q8_gemv_f64_ext`, and `gpu_buffer_from_host_ptr` purely via public API without embedding FFI, Objective-C selectors, or driver workarounds in application repositories. Verified in `Gemma-Vir/src/kernel/linear.vri`: it only calls `gpu_init`, `gpu_buffer_from_host_ptr`, `gpu_alloc`, `gpu_copy_to/from`, `gpu_q8_gemv_f64_ext`, `gpu_shutdown`; any rejection stops the runtime with a diagnostic (exit 3), no CPU fallback.

## 11. Related Papers

- `VIRC-ISS-0092`: Initial Metal runtime compute and inference dispatch on Apple Silicon.
- `VIRC-ISS-0098`: Cross-platform Vulkan runtime and compute dispatch.
- `VIRC-PLN-0089`: GPU Metal f64 GEMV, zero copy buffer wrapping, and clean lifecycle remediation plan.
- `VIRC-RPT-0109`: GPU Metal f64 GEMV, zero copy buffer wrapping, and clean lifecycle verification report.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-10 | Opened following Gemma-Vir downstream integration audit. Identified f64 precision absence, missing mmap zero-copy buffer wrapping, lifecycle over-release SIGTRAP 133 defect, and Transformer kernel gaps in stdlib. |
| 2026-11-10 | Closed following full implementation under VIRC-PLN-0089 and verification under VIRC-RPT-0109 (test_gpu_q8_gemv_f64_parity.vri PASS exit code 0). |
| 2026-11-11 | Independent re-verification. Original f64 gate only compared zero/non-zero; replaced by exact-value comparison and added zero-copy GEMV and alignment gates. New gate exposed a library defect: `gpu_buffer_from_host_ptr` accepted misaligned pointers/lengths (Metal on this host does not reject them); fixed fail-closed in `metal_alloc_buffer_no_copy` (page alignment + aliasing check) and `GPU_HOST_PAGE_BYTES` exported. AC3 wording corrected (binary64 storage ABI, binary32 arithmetic). AC5 verified via Gemma-Vir integration. |
| 2026-11-12 | Linked VIRC-ISS-0106 |
