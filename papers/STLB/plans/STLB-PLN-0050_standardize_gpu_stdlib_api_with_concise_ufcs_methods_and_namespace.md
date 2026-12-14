---
id: "STLB-PLN-0050"
type: "PLAN"
domain: "STLB"
title: "Standardize GPU standard library API with concise UFCS methods and namespace architecture"
status: "COMPLETED"
created: "2026-11-11"
updated: "2026-11-11"
owners:
  - "stdlib"
components:
  - "stdlib-gpu"
  - "metal"
  - "public-api"
related:
  issues:
    - "STLB-ISS-0059"
  plans: []
  reports:
    - "STLB-RPT-0052"
supersedes: null
superseded_by: null
tags:
  - "gpu"
  - "ufcs"
  - "naming"
  - "vir-spc-0020"
---

# STLB-PLN-0050 — Standardize GPU standard library API with concise UFCS methods and namespace architecture

## 1. Objective

Resolve `STLB-ISS-0059` by refactoring `stdlib/vir/gpu/gpu.vri` to strictly conform to `VIR-SPC-0020` (Vir API Naming Standard) and `vir-clean-code`.
1. Provide a concise `GpuNamespace` (`var gpu: GpuNamespace`) for subsystem management and buffer instantiation (`gpu.init`, `gpu.shutdown`, `gpu.isAvailable`, `gpu.alloc`, `gpu.wrap`).
2. Provide intuitive Uniform Function Call Syntax (UFCS) entity methods on `GpuBuffer` (`upload`, `download`, `copyTo`, `gemv`, `free`).
3. Replace `UPPER_SNAKE_CASE` constants with canonical `camelCase` identifiers (`hostPageSize = 16384`).
4. Retain full backward compatibility for legacy procedural identifiers.
5. Upgrade `Gemma-Vir` and verify with a dedicated multi-tier test suite.

## 2. Source Issues

- **STLB-ISS-0059**: GPU standard library API naming non-conformance, lack of concise UFCS methods, and namespace standardization.

## 3. Scope

### In Scope
- `stdlib/vir/gpu/gpu.vri`:
  - Definition of `entity GpuNamespace` with methods: `init()`, `shutdown()`, `isAvailable()`, `deviceCount()`, `device(ordinal)`, `alloc(size)`, `wrap(hostPtr, size)`, `sync()`.
  - Export of `var gpu: GpuNamespace`.
  - Definition of `hostPageSize = 16384` constant.
  - Adding methods to `entity GpuBuffer`: `free()`, `upload()`, `download()`, `copyTo()`, `gemv()`.
  - Preservation of existing procedural names as backward-compatible exports.

### Out of Scope
- Low-level Metal runtime C FFI implementation changes.
- GPU kernel algorithmic changes.

## 4. Current Architecture

The GPU library previously exposed only procedural functions in `snake_case`:
- `gpu_init()`, `gpu_shutdown()`, `gpu_alloc()`, `gpu_free()`
- `gpu_buffer_from_host_ptr()`, `gpu_q8_gemv_f64_ext()`
- All buffer operations required address-of pointers `&buf` passed into procedural wrappers.

## 5. Proposed Architecture

1. **Namespace Entity**: Introduce `entity GpuNamespace` and module-level singleton instance `var gpu: GpuNamespace`.
2. **Entity Methods**: Add inherent methods to `entity GpuBuffer` allowing direct UFCS invocations (`buf.upload(...)`, `buf.download(...)`, `matrix.gemv(...)`).
3. **Compatibility Aliases**: Retain legacy procedural names pointing to the same underlying implementations.

## 6. Design Decisions

1. **Zero-Overhead Dispatch**: Methods on `GpuBuffer` and `GpuNamespace` compile directly to existing function bodies without virtual dispatch or wrapper overhead.
2. **CamelCase Consistency**: All new public APIs adhere strictly to `VIR-SPC-0020`.
3. **Graceful Deprecation**: Existing code continues to compile via backward compatibility aliases.

## 7. Implementation Plan

1. Define `entity GpuNamespace` and `var gpu: GpuNamespace` in `stdlib/vir/gpu/gpu.vri`.
2. Implement methods on `entity GpuBuffer` in `stdlib/vir/gpu/gpu.vri`.
3. Export new identifiers alongside legacy aliases.
4. Author parity test suite in `tests/gpu/test_gpu_ufcs_api_parity.vri`.
5. Migrate downstream consumer `Gemma-Vir/src/kernel/linear.vri`.

## 8. Compatibility

Full backward compatibility is guaranteed:
- All legacy functions (`gpu_alloc`, `gpu_free`, `gpu_copy_to`, etc.) remain exported.
- All legacy constants (`GPU_HOST_PAGE_BYTES`) remain defined.

## 9. Migration

Downstream consumers migrate incrementally:
- Replace `gpu_alloc(size)` with `gpu.alloc(size)`.
- Replace `gpu_copy_to(&buf, ptr, size)` with `buf.upload(ptr, size)`.
- Replace `gpu_copy_from(ptr, &buf, size)` with `buf.download(ptr, size)`.
- Replace `gpu_free(&buf)` with `buf.free()`.

## 10. Validation Plan

1. Compile and execute `tests/gpu/test_gpu_ufcs_api_parity.vri` on Apple Silicon hardware across `-O0..-O3`.
2. Execute existing regression suite (`test_gpu_runtime_smoke`, `test_gpu_q8_gemv_f64_parity`).
3. Verify `Gemma-Vir` inference output with UFCS calls.

## 11. Risks

- *Risk*: Namespace singleton conflicts in multi-threaded contexts.
  *Mitigation*: `GpuNamespace` contains stateless method dispatchers only; underlying state is managed by the Metal device context.

## 12. Rollback Strategy

If regressions occur, consumers can revert to the retained procedural aliases immediately without compiler or standard library modifications.

## 13. Exit Criteria

- [x] All UFCS methods implemented and functional.
- [x] All legacy tests pass with 0 regressions.
- [x] Parity test suite passes across `-O0..-O3`.
- [x] Accepted verification report `STLB-RPT-0052`.

## 14. Related Papers

### Issues
- `STLB-ISS-0059` — GPU stdlib naming non-conformance.

### Reports
- `STLB-RPT-0052` — Verification report.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-11 | Initial plan for GPU stdlib API standardization under VIR-SPC-0020. |
| 2026-11-11 | Plan executed and verified via STLB-RPT-0052. Status OPEN -> COMPLETED. |
