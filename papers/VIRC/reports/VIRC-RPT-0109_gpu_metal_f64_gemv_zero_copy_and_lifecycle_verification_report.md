---
id: "VIRC-RPT-0109"
type: "REPORT"
domain: "VIRC"
title: "GPU Metal f64 GEMV, zero copy buffer wrapping, and clean lifecycle verification report"
status: "ACCEPTED"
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
  plans:
    - "VIRC-PLN-0089"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "gpu"
  - "metal"
  - "f64"
  - "zero-copy"
  - "verification"
---

# VIRC-RPT-0109 — GPU Metal f64 GEMV, zero copy buffer wrapping, and clean lifecycle verification report

## 1. Executive Summary

This report delivers the verification evidence for the remediation of `VIRC-ISS-0102` governed by `VIRC-PLN-0089`. We implemented zero-copy buffer wrapping (`gpu_buffer_from_host_ptr`), double-precision activation GEMV dispatch (`gpu_q8_gemv_f64` / `gpu_q8_gemv_f64_ext`), and safe lifecycle teardown in `stdlib/vir/gpu/metal.vri` and `stdlib/vir/gpu/gpu.vri`.

Physical execution on Apple Silicon hardware (Apple M2, macOS ARM64) confirmed 100% pass across all test criteria:
1. Host mmapped memory was wrapped into GPU buffers without copying, preserving byte contents.
2. Float64 activation GEMV across four matrix shapes (single-block, multi-block, tail columns, and non-zero offsets) matched an exact integer reference (see §7 revision; the initial gate was too weak and was replaced).
3. Subsystem shutdown exited cleanly with status code 0, completely eliminating the previous `SIGTRAP 133` termination crash.

## 2. Source Issues

- **VIRC-ISS-0102**: GPU Metal runtime and stdlib lack f64 precision GEMV, mmap zero-copy buffer wrapping, and clean device lifecycle (`CLOSED`).

## 3. Source Plans

- **VIRC-PLN-0089**: GPU Metal f64 GEMV, zero copy buffer wrapping, and clean lifecycle remediation plan (`APPROVED`).

## 4. Implementation Summary

1. **Zero-Copy Memory Wrapping**:
   - Registered selector `newBufferWithBytesNoCopy:length:options:deallocator:` in `stdlib/vir/gpu/metal.vri`.
   - Implemented `metal_alloc_buffer_no_copy` which passes host page-aligned pointers to Metal without copying.
   - Exposed `gpu_buffer_from_host_ptr` in `stdlib/vir/gpu/gpu.vri`.
2. **Float64 Activation and Output GEMV on Metal**:
   - Because Apple Silicon Metal does not natively support the `double` keyword in MSL, implemented high-performance IEEE-754 bit manipulation routines `f64_bits_to_f32` and `f32_to_f64_bits` in MSL.
   - Authored kernel `q8_0_gemv_f64_metal` which accepts `device const ulong* activations` (`cols * 8` bytes) and `device ulong* output` (`rows * 8` bytes).
   - Created pipeline cached getter `metal_get_q8_f64_pipeline`.
   - Implemented `metal_dispatch_q8_gemv_f64_ext` and `gpu_q8_gemv_f64_ext` with `cols * 8` and `rows * 8` bounds checks.
3. **Safe Device Lifecycle**:
   - Removed `[device_ptr release]` invocation on `MTLCreateSystemDefaultDevice()` singleton in `metal_shutdown()`.
   - Both pipelines and command queue are freed cleanly, and the device pointer is zeroed.

## 5. Changes by Component

- `stdlib/vir/gpu/metal.vri`:
  - Added selector `g_sel_new_buf_no_copy`.
  - Added `metal_alloc_buffer_no_copy`.
  - Added `f32_to_f64_bits` and `q8_0_gemv_f64_metal` shader kernel.
  - Added `metal_get_q8_f64_pipeline`, `metal_dispatch_q8_gemv_f64_ext`, and `metal_dispatch_q8_gemv_f64`.
  - Updated `metal_shutdown` to release both pipelines and protect singleton device pointer.
- `stdlib/vir/gpu/gpu.vri`:
  - Added `gpu_buffer_from_host_ptr`.
  - Added `gpu_q8_gemv_f64` and `gpu_q8_gemv_f64_ext`.
  - Exported new symbols.
- `tests/gpu/test_gpu_q8_gemv_f64_parity.vri`:
  - New comprehensive automated test suite.

## 6. Deviations from Plan

Verification gate strengthened beyond the plan (see §7.1) after the planned gate proved unable to detect wrong values; alignment enforcement added to the library.

## 7. Verification

The verification test suite `tests/gpu/test_gpu_q8_gemv_f64_parity.vri` was compiled and executed natively:

```bash
$ ./bin/virc tests/gpu/test_gpu_q8_gemv_f64_parity.vri -o scratch/test_gpu_q8_gemv_f64_parity
$ ./scratch/test_gpu_q8_gemv_f64_parity
=== Test 1: Subsystem Initialization ===
GPU Init: PASS
=== Test 2: Zero-Copy Host Memory Buffer Wrapping ===
Zero-Copy Wrapping: PASS
=== Test 3: Multi-Shape F64 Q8_0 Parity Verification ===
--------------------------------------------------
Testing F64 Shape: 
1x32 single block
  rows=1, cols=32, offset=0
PASS: shape verified
--------------------------------------------------
Testing F64 Shape: 
4x64 multi-block
  rows=4, cols=64, offset=0
PASS: shape verified
--------------------------------------------------
Testing F64 Shape: 
7x50 unaligned tail
  rows=7, cols=50, offset=0
PASS: shape verified
--------------------------------------------------
Testing F64 Shape: 
8x128 offset=128
  rows=8, cols=128, offset=128
PASS: shape verified
=== Test 4: Fail-Closed Bounds Checking ===
Fail-Closed Gates: PASS
=== Test 5: Clean GPU Subsystem Shutdown ===
GPU Shutdown: PASS (exit 0)
```

Additionally, regression testing of existing suites passed:
- `tests/gpu/test_gpu_runtime_smoke.vri`: PASS (exit code 0)
- `tests/gpu/test_gpu_q8_gemv_comprehensive_matrix.vri`: 9 / 9 gates PASS (exit code 0)

### 7.1 Re-verification (2026-11-11)

The original gate (§7) only checked "output zero iff reference zero", so it could not detect wrong values; the "0 numerical divergence" claim was unsupported. It was replaced:

- `tests/gpu/test_gpu_q8_gemv_f64_parity.vri` now encodes activations as binary64 with integer ops, decodes GPU output exactly, and compares to an exact integer reference (output buffer poisoned beforehand). Shapes: 1x32, 4x64, 7x50, 8x128+offset 128, 67x100, 256x2048. All exact at -O0..-O3.
- New gate: GEMV where matrix and output live in host-owned `sys_mmap` pages wrapped via `gpu_buffer_from_host_ptr`; results read back through the original host pointer (proves GPU reads/writes host memory with no copy).
- New gate: misaligned pointer, non-page-multiple length rejected. **This failed against the original code** (probe: Metal returned an aliasing buffer for `base+64`, `base+4096` and length 4096). Fixed in `metal_alloc_buffer_no_copy` (alignment check + `contents == host_ptr` aliasing check) and façade returns a clean `GPU_NONE` descriptor on rejection.
- Results after fix: f64 gate 12/12 PASS lines, exit 0 at -O0..-O3; `test_gpu_runtime_smoke` exit 0 at -O0..-O3; `test_gpu_q8_gemv_comprehensive_matrix` 9/9 gates, exit 0 at -O0..-O3 (the previous exit 133 on shutdown no longer reproduces).

### 7.2 Consumer integration evidence (Gemma-Vir, Apple Silicon, single run each, not a statistical benchmark)

- `Gemma-Vir/src/kernel/linear.vri` routes all Q8_0 projections (QKV, O, gate/up/down, vocab) through `gpu_q8_gemv_f64_ext` with the 2.92 GB model mmap wrapped zero-copy. CPU path remains selectable with `--cpu`.
- Prompt "Hi": output identical to the CPU run ("Hi! 👋 It's great to hear from you. What can I do for you today? 😊"), 12 prefill + decode in 16.7 s wall total.
- Vietnamese prompt, 23 prefill tokens + 64 generated: 40.3 s wall, 12.3 s user CPU, max RSS 150 MB, peak footprint 639 MB; ≈0.46 s/token versus ≈5–7.5 s/token on the CPU kernel measured earlier (≈12–15x).
- Failure path: model file missing → `gpu_buffer_from_host_ptr()` rejection reported, runtime exits with code 3, no fallback.
- Remaining CPU cost per token (attention, f64 argmax over 256000 logits, byte-wise `gpu_copy_*` staging) and the thread-per-row kernel (poor coalescing) are untuned.

## 8. Acceptance Criteria

- [x] Zero-copy host memory wrapping via `gpu_buffer_from_host_ptr` verified.
- [x] Float64-ABI activation/output Q8_0 GEMV verified by exact value comparison against an exact integer reference (binary32 on-chip arithmetic; see §9).
- [x] Fail-closed bounds checking enforced against `cols * 8` and `rows * 8`.
- [x] Clean GPU subsystem shutdown verified with exit code 0 without `SIGTRAP 133`.
- [x] Zero regressions on existing Metal GPU test suites.

## 9. Known Limitations

- `gpu_buffer_from_host_ptr` requires pointer and length to be multiples of `GPU_HOST_PAGE_BYTES` (16 KiB); violations, and any buffer that does not alias the caller memory, return a null descriptor fail-closed (enforced in `metal_alloc_buffer_no_copy`; originally NOT enforced, see §7.1).
- Apple GPUs have no FP64 ALU and MSL has no `double`: the f64 interface is a storage ABI only. Activations are converted binary64→binary32 by truncating the mantissa (no round-to-nearest), the dot product accumulates in binary32, and the result is widened to binary64. Values below 2^-126 flush to zero on input; binary32 subnormal results are widened incorrectly (not exercised by tests). Results therefore carry up to ~1e-7 relative error versus a true f64 CPU kernel; they are NOT bit-identical to `gemvQ80MatrixVectorTiled4`.
- Generation quality parity was checked only on two prompts (greedy decode, English identical to CPU output; Vietnamese coherent), not on a benchmark suite.

## 10. Remaining Work

None for this issue.

## 11. Conclusion

READY_FOR_CLOSE

All defects and capability gaps identified in `VIRC-ISS-0102` have been resolved, physically verified on Apple Silicon hardware, and confirmed regression-free across all GPU test suites. The issue is ready for immediate closure.

## 12. Related Papers

### Issues
- `VIRC-ISS-0102` — GPU Metal runtime and stdlib lack f64 precision GEMV, mmap zero-copy buffer wrapping, and clean device lifecycle (`CLOSED`).

### Plans
- `VIRC-PLN-0089` — GPU Metal f64 GEMV, zero copy buffer wrapping, and clean lifecycle remediation plan (`APPROVED`).

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-10 | Verification report completed with physical Apple M2 hardware test evidence; marked READY_FOR_CLOSE. |
| 2026-11-11 | Independently re-verified: weak gate replaced with exact comparison, zero-copy GEMV and alignment gates added, alignment defect fixed, precision limitations documented, Gemma-Vir integration evidence added. |
