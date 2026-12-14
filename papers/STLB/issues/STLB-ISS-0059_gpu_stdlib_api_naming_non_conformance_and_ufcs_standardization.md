---
id: "STLB-ISS-0059"
type: "ISSUE"
domain: "STLB"
title: "GPU standard library API naming non-conformance, lack of concise UFCS methods, and namespace standardization"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-11-11"
updated: "2026-11-11"
owners:
  - "stdlib"
components:
  - "stdlib-gpu"
  - "metal"
  - "public-api"
  - "naming"
related:
  issues: []
  plans:
    - "STLB-PLN-0050"
  reports:
    - "STLB-RPT-0052"
supersedes: null
superseded_by: null
tags:
  - "gpu"
  - "ufcs"
  - "naming"
  - "clean-code"
  - "vir-spc-0020"
---

# STLB-ISS-0059 — GPU standard library API naming non-conformance, lack of concise UFCS methods, and namespace standardization

## 1. Summary

The public API of the Vir GPU compute standard library (`stdlib/vir/gpu/gpu.vri` and `stdlib/vir/gpu/metal.vri`) exhibits pervasive naming non-conformance against the Vir API Naming Standard (`VIR-SPC-0020`) and the clean code guidelines (`vir-clean-code`):

1. **Procedural C-Style `snake_case` in Public Functions**: All primary API functions (`gpu_alloc`, `gpu_free`, `gpu_init`, `gpu_shutdown`, `gpu_buffer_from_host_ptr`, `gpu_q8_gemv_f64_ext`, `metal_alloc_buffer_no_copy`) use `snake_case`, in direct violation of `VIR-SPC-0020 §1.4` ("Không sử dụng snake_case cho public API mới") and `§2`.
2. **`UPPER_SNAKE_CASE` in Constants**: Constants such as `GPU_HOST_PAGE_BYTES`, `GPU_METAL`, `GPU_CUDA` violate `VIR-SPC-0020 §2` and `§6` ("Không sử dụng UPPER_SNAKE_CASE cho constant mới; constant từ hai từ trở lên bắt buộc dùng camelCase").
3. **Absence of Uniform Function Call Syntax (UFCS) on `GpuBuffer`**: Operations on GPU buffers require awkward procedural wrapper calls with address-of passing (`gpu_copy_to(&buf, ...)`, `gpu_copy_from(...)`, `gpu_free(&buf)`, `gpu_q8_gemv_f64_ext(&matrix, ...)`). In idiomatic Vir, `GpuBuffer` should act as the receiver entity (`buf.upload(...)`, `buf.download(...)`, `buf.free()`, `matrix.gemv(...)`).
4. **Lack of Standard Namespace Architecture**: Unlike canonical Vir stdlib modules (`fs` in `vir.fs`, `time` in `vir.time`, `env` in `vir.env`), GPU capabilities are exposed as loose global procedures with redundant `gpu_` prefixes rather than a cohesive `gpu` namespace (`var gpu: GpuNamespace`).
5. **Verbosity of Mechanical CamelCase**: Simply converting procedural names to camelCase (`gpuBufferFromHostPointer`, `gpuQ8GemvF64Ext`) produces excessively long and unnatural identifiers. The API must adopt single-word English verbs per `VIR-SPC-0020 §3.1` (e.g. `gpu.wrap`, `gpu.alloc`, `buf.upload`, `buf.download`, `matrix.gemv`).

## 2. Context

During initial implementation of the GPU subsystem and subsequent remediation of Float64 execution, APIs were authored following CUDA C and Vulkan C ABI naming conventions. The recent addition of `gpu_buffer_from_host_ptr` and `gpu_q8_gemv_f64_ext` prolonged this pattern.

`VIR-SPC-0020` mandates:
- Single-word verbs (`wrap`, `alloc`, `free`, `upload`, `download`, `sync`).
- `camelCase` for composite identifiers.
- Entity methods and UFCS (`receiver.operation(arguments)`).
- Elimination of redundant module prefixes when accessed via namespace or receiver.

## 3. Expected Behavior

### 3.1 GpuNamespace Pattern
The standard library should expose `var gpu: GpuNamespace` with concise methods:
- `gpu.init() -> bool`
- `gpu.shutdown()`
- `gpu.isAvailable() -> bool`
- `gpu.alloc(size: int) -> GpuBuffer`
- `gpu.wrap(hostPtr: ptr, size: int) -> GpuBuffer` (concise replacement for `gpu_buffer_from_host_ptr`)
- `gpu.hostPageSize: int` (clean camelCase constant replacing `GPU_HOST_PAGE_BYTES`)

### 3.2 UFCS Methods on `GpuBuffer`
`entity GpuBuffer` should expose direct methods:
- `buf.free()`
- `buf.upload(hostPtr: ptr, bytes: int) -> int` (replaces `gpu_copy_to`)
- `buf.download(hostPtr: ptr, bytes: int) -> int` (replaces `gpu_copy_from`)
- `buf.copyTo(dst: &GpuBuffer, bytes: int) -> int` (replaces `gpu_buffer_copy`)
- `matrix.gemv(offset: int, act: &GpuBuffer, out: &GpuBuffer, rows: int, cols: int, stride: int) -> int` (replaces `gpu_q8_gemv_f64_ext`)
- `matrix.gemv(act: &GpuBuffer, out: &GpuBuffer, rows: int, cols: int, stride: int) -> int` (replaces `gpu_q8_gemv_f64`)

### 3.3 Backward Compatibility
Legacy procedural names (`gpu_alloc`, `gpu_buffer_from_host_ptr`, `gpu_q8_gemv_f64_ext`, `GPU_HOST_PAGE_BYTES`) must remain exported as backward-compatibility aliases so existing test suites and tools continue compiling without disruption.

## 4. Actual Behavior

Existing code requires cumbersome, procedural C-style calls:
```vir
g_model_buf = gpu_buffer_from_host_ptr(modelBase, wrapBytes)
g_act_buf = gpu_alloc(maxInputDim * 8)
g_out_buf = gpu_alloc(maxOutputDim * 8)
gpu_copy_to(&g_act_buf, act, inputDim * 8)
gpu_q8_gemv_f64_ext(&g_model_buf, offset, &g_act_buf, &g_out_buf, outputDim, inputDim, stride)
gpu_copy_from(output, &g_out_buf, outputDim * 8)
```
This violates `VIR-SPC-0020` and fails clean-code quality standards.

## 5. Reproduction

Compile any downstream consumer such as `Gemma-Vir/src/kernel/linear.vri` using legacy calls. The code relies on snake_case functions:
```sh
./bin/virc tests/gpu/test_gpu_runtime_smoke.vri -o bin/test_smoke && ./bin/test_smoke
```
While functional, attempting to use idiomatic Vir UFCS `buf.upload(...)` fails with `E2001` or `E3021`.

## 6. Evidence

1. Source audit of `stdlib/vir/gpu/gpu.vri` revealed 100% of public exports using snake_case and UPPER_SNAKE_CASE.
2. `Gemma-Vir/src/kernel/linear.vri` used verbose procedural wrappers rather than direct UFCS methods on `GpuBuffer`.
3. `VIR-SPC-0020 §1.4` and `§2` explicitly forbid snake_case in canonical Vir standard library APIs.

## 7. Scope

### Affected
- `stdlib/vir/gpu/gpu.vri`: `GpuNamespace`, `GpuBuffer` method additions, `hostPageSize` constant, aliases.
- `stdlib/vir/gpu/metal.vri`: camelCase alignment for provider functions.
- Downstream consumer: `Gemma-Vir/src/kernel/linear.vri`.
- Tests: New UFCS verification suite `tests/gpu/test_gpu_ufcs_api_parity.vri`.

### Not Affected
- Low-level Metal runtime C FFI symbols (`metal_init`, `metal_alloc_buffer`).
- Numerical accuracy of Metal kernels.

## 8. Impact

Without standardization, GPU programming in Vir feels alien compared to the rest of the stdlib (`vir.fs`, `vir.time`, `vir.collections`). With standardization, code becomes idiomatic, concise, and clean.

## 9. Preliminary Analysis

1. A singleton namespace entity `GpuNamespace` provides zero-cost encapsulation matching standard library conventions.
2. UFCS methods on `GpuBuffer` can be mapped directly to existing implementation functions without runtime overhead.
3. Keeping backward-compatible aliases preserves existing tests while enabling progressive migration.

## 10. Acceptance Criteria

- [x] **AC 1 (Namespace Definition)**: `GpuNamespace` and `var gpu: GpuNamespace` defined in `stdlib/vir/gpu/gpu.vri` with `init`, `shutdown`, `isAvailable`, `alloc`, `wrap`, and `hostPageSize`.
- [x] **AC 2 (GpuBuffer UFCS Methods)**: `GpuBuffer` provides `free`, `upload`, `download`, `copyTo`, and `gemv` methods complying with `VIR-SPC-0020 §7`.
- [x] **AC 3 (Backward Compatibility)**: All existing procedural functions and constants remain exported as non-breaking aliases; all prior test suites pass with 0 regressions.
- [x] **AC 4 (Consumer Adoption)**: `Gemma-Vir` (`src/kernel/linear.vri`) migrated to the concise UFCS API (`gpu.wrap`, `gpu.alloc`, `buf.upload`, `matrix.gemv`, `buf.download`).
- [x] **AC 5 (Parity Test Suite)**: Dedicated test suite `tests/gpu/test_gpu_ufcs_api_parity.vri` verifies all UFCS methods on Apple Silicon hardware with exit code 0.

## 11. Related Papers

### Issues
- None.

### Plans
- `STLB-PLN-0050` — GPU stdlib API standardization plan.

### Reports
- `STLB-RPT-0052` — GPU stdlib API standardization report.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-11 | Created issue to standardize GPU stdlib API naming and introduce concise UFCS methods under VIR-SPC-0020. |
| 2026-11-11 | Completed implementation and verified via STLB-RPT-0052. Status OPEN -> CLOSED. |
