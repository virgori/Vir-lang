---
id: "VIRC-PLN-0085"
type: "PLAN"
domain: "VIRC"
title: "Implement verified cross platform Vulkan GPU compute runtime and inference offload"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "compiler"
  - "stdlib"
components:
  - "gpu-backend"
  - "vulkan"
  - "runtime"
  - "tensor"
  - "stdlib-gpu"
  - "inference-dispatch"
related:
  issues:
    - "VIRC-ISS-0098"
  plans: []
  reports:
    - "VIRC-RPT-0105"
supersedes: null
superseded_by: null
tags:
  - "gpu"
  - "vulkan"
  - "cross-platform"
  - "compute"
  - "inference"
---

# VIRC-PLN-0085 — Implement verified cross platform Vulkan GPU compute runtime and inference offload

## 1. Objective

Design, implement, and verify a native Vulkan compute runtime provider in the Vir standard library (`stdlib/vir/gpu/vulkan.vri`) that delivers vendor-neutral, hardware-accelerated tensor compute capabilities across Linux, Windows, and macOS with zero external C library wrappers, runtime dynamic probing, safe fail-closed fallback, and complete parity with the existing Metal GPU compute backend.

## 2. Source Issues

- `VIRC-ISS-0098`: GPU compute backend lacks verified Vulkan runtime and cross platform compute dispatch.

## 3. Scope

### In Scope

- Creation of `stdlib/vir/gpu/vulkan.vri` with native dynamic loading of Vulkan driver libraries.
- Vulkan 1.0+ compute API abstractions: instance, physical device enumeration, logical device creation, compute queue acquisition, and command buffer management.
- Buffer management: host-visible coherent memory allocation, mapping, data upload/download, and cleanup.
- Pure Vir SPIR-V compute pipeline creation interface.
- Quantized Q8_0 matrix-vector multiplication (`vulkan_dispatch_q8_gemv` and `vulkan_dispatch_q8_gemv_ext`) with IEEE-754 binary64 scale decoding.
- Registration in `stdlib/stdlib.vri` (`gpu.vulkan = gpu/vulkan.vri`).
- Façade integration into `stdlib/vir/gpu/gpu.vri` with automatic backend selection (`GPU_METAL` on macOS, `GPU_VULKAN` on Linux/Windows).
- Automated smoke, fail-closed fallback, and optimization-level tests.

### Out of Scope

- Graphics rendering pipelines (Vulkan graphics, swapchains, presentation).
- Proprietary vendor-specific APIs (DirectX 12, CUDA, ROCm).

## 4. Current Architecture

Prior to this plan, the Vir standard library contained:
- `stdlib/vir/gpu/gpu.vri`: Façade that was hardwired only to `gpu.metal`.
- `stdlib/vir/gpu/metal.vri`: Native Apple Silicon Metal provider verified under `VIRC-ISS-0092`.
- Non-Apple platforms had no operational GPU backend, resulting in `gpu_available() == false` on all Linux and Windows hosts.

## 5. Proposed Architecture

```
                       +------------------------------------+
                       |       stdlib/vir/gpu/gpu.vri       |
                       |       (High-Level Façade)          |
                       +-----------------+------------------+
                                         |
                       +-----------------+------------------+
                       |                                    |
                       v                                    v
          +-------------------------+          +-------------------------+
          | stdlib/vir/gpu/metal.vri|          |stdlib/vir/gpu/vulkan.vri|
          | (Apple Silicon Metal)   |          | (Cross-Platform Vulkan) |
          +------------+------------+          +------------+------------+
                       |                                    |
          +------------v------------+          +------------v------------+
          | libobjc / Metal.framework|         | libvulkan.so /          |
          | (macOS ARM64 native)    |          | vulkan-1.dll / MoltenVK |
          +-------------------------+          +-------------------------+
```

Dynamic probing probes candidate loader libraries at runtime:
1. Linux: `libvulkan.so.1`, `libvulkan.so`
2. Windows: `vulkan-1.dll`
3. macOS: `libvulkan.1.dylib`, `libMoltenVK.dylib`

When available, Vulkan structures and symbols are loaded dynamically using `dlopen` and `dlsym`. When unavailable, the module safely marks availability as `false` and returns null handles without panicking.

## 6. Design Decisions

### Decision 1: Pure Vir Dynamic Loader Probing vs Hard Linkage

**Decision:** Dynamically load Vulkan loader symbols via `@bind(c) dlopen`/`dlsym`/`dlclose` rather than linking against `-lvulkan` at compile time.

**Rationale:** Hard linking against Vulkan would cause binary startup failures (`image not found` or `symbol not found`) on systems without Vulkan drivers installed. Dynamic probing guarantees that Vir programs run everywhere, falling back smoothly to CPU inference when no GPU is present.

**Alternatives considered:** Static linkage or C wrapper shims. Rejected because the project enforces zero-C wrappers and universal binary portability.

### Decision 2: Host-Visible Coherent Buffers vs Staging Transfers

**Decision:** Allocate `VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT` memory for compute buffers.

**Rationale:** Host-visible coherent memory allows direct pointer mapping (`vkMapMemory`), matching Apple Silicon's unified memory behavior and avoiding complex double-buffering staging queues for weight uploads.

### Decision 3: Hierarchical Façade Selection Priority

**Decision:** On macOS Apple Silicon, prefer `GPU_METAL` if available, otherwise check `GPU_VULKAN`. On Linux and Windows, prioritize `GPU_VULKAN`.

**Rationale:** Metal is the first-class, zero-overhead runtime on Apple Silicon, while Vulkan provides optimal native acceleration on Linux and Windows GPUs.

## 7. Implementation Plan

### Phase 1 — Vulkan Provider Module (`stdlib/vir/gpu/vulkan.vri`)
- Implement POSIX/Windows dynamic loader bindings.
- Define Vulkan 1.0+ constants, structure types, and entities (`VulkanDevice`, `VulkanBuffer`, `VulkanPipeline`, `VulkanSize`).
- Implement dynamic loader probing (`vulkan_probe_library`, `_vk_load_symbols`, `vulkan_is_available`).
- Implement lifecycle management (`vulkan_init`, `vulkan_shutdown`).
- Implement buffer management (`vulkan_alloc_buffer`, `vulkan_free_buffer`, `vulkan_free_buffer_raw`, `vulkan_copy_to`, `vulkan_copy_from`).
- Implement compute pipeline compilation and Q8_0 GEMV dispatch (`vulkan_dispatch_q8_gemv`, `vulkan_dispatch_q8_gemv_ext`).

### Phase 2 — Stdlib Registration (`stdlib/stdlib.vri`)
- Register `gpu.vulkan = gpu/vulkan.vri` in the global standard library module list.

### Phase 3 — Façade Wiring (`stdlib/vir/gpu/gpu.vri`)
- Import Vulkan entities and routines alongside Metal.
- Update `gpu_available()`, `gpu_backend()`, `gpu_init()`, `gpu_shutdown()`, `gpu_device_count()`, `gpu_device()`.
- Update `gpu_alloc()`, `gpu_free()`, `gpu_copy_to()`, `gpu_copy_from()`.
- Wire `gpu_q8_gemv_ext()` and `gpu_q8_gemv()` to dispatch to Vulkan when active.

### Phase 4 — Verification & Testing
- Create `tests/gpu/test_gpu_vulkan_smoke.vri` covering probing, fallback, allocation, transfer, and shutdown.
- Validate compiler compatibility across `-O0`, `-O1`, `-O2`, and `-O3`.
- Verify existing Metal test suites for non-regression.

## 8. Compatibility

- **Source compatibility:** 100% backward compatible. Existing callers of `vir.gpu` observe no breaking changes.
- **ABI:** `GpuBuffer` layout is preserved (`device_ptr`, `size`, `device`, `raw_buffer`).
- **Platform compatibility:** Linux (x86_64, aarch64, riscv64), Windows (x86_64), macOS (ARM64, x86_64).
- **Public API:** New module `gpu.vulkan` exports `VulkanDevice`, `VulkanBuffer`, `VulkanPipeline`, `VulkanSize`, and lifecycle/dispatch routines.

## 9. Migration

No migration required. Existing applications using `vir.gpu` automatically gain Vulkan acceleration when run on Linux or Windows.

## 10. Validation Plan

- Smoke test: `tests/gpu/test_gpu_vulkan_smoke.vri` verifying runtime probe and safe fallback.
- Regression tests: `tests/gpu/test_gpu_runtime_smoke.vri` and `tests/gpu/test_gpu_q8_gemv_comprehensive_matrix.vri`.
- Optimization gates: Verifying compilations under `-O0`, `-O1`, `-O2`, `-O3`.
- Paper standard validation: `./paper registry --check && ./paper validate`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Host lacks Vulkan loader | High (macOS default) | Low | Dynamic loading with fail-closed fallback ensures zero crashes or aborts. |
| Incompatible driver symbol names | Low | Medium | Candidate name list covers Linux, Windows, and MoltenVK. |
| Struct packing alignment differences | Low | High | Standard 64-bit alignment and 32-bit helper accessors prevent misaligned memory faults. |

## 12. Rollback Strategy

If Vulkan runtime introduces regressions, revert `stdlib/vir/gpu/gpu.vri` and remove `gpu.vulkan` from `stdlib/stdlib.vri`. Existing Metal support will remain unaffected.

## 13. Exit Criteria

- [x] Implementation completed in `stdlib/vir/gpu/vulkan.vri`.
- [x] Module registered in `stdlib/stdlib.vri`.
- [x] Façade updated in `stdlib/vir/gpu/gpu.vri`.
- [x] Test suite `tests/gpu/test_gpu_vulkan_smoke.vri` passes across `-O0`, `-O1`, `-O2`, `-O3`.
- [x] Existing GPU tests pass with zero regressions.
- [x] Verification report `VIRC-RPT-0105` generated and accepted.
- [x] Issue `VIRC-ISS-0098` moved to `RESOLVED`.

## 14. Related Papers

- `VIRC-ISS-0098`: GPU compute backend lacks verified Vulkan runtime and cross platform compute dispatch.
- `VIRC-ISS-0092`: GPU compute backend lacks verified Metal runtime and inference dispatch.
- `VIRC-RPT-0105`: Verified cross platform Vulkan GPU compute runtime and inference dispatch verification report.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Authored architectural plan for native Vulkan compute runtime. |
| 2026-11-03 | Implemented and verified all 4 phases. Marked COMPLETED. |
