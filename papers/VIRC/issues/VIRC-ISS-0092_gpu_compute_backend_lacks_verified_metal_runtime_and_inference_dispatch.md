---
id: "VIRC-ISS-0092"
type: "ISSUE"
domain: "VIRC"
title: "GPU compute backend lacks verified Metal runtime and inference dispatch"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-10-24"
updated: "2026-11-12"
owners:
  - "compiler"
  - "stdlib"
components:
  - "gpu-backend"
  - "metal"
  - "runtime"
  - "tensor"
  - "stdlib-gpu"
  - "inference-dispatch"
related:
  issues:
    - "VIRC-ISS-0090"
    - "VIRC-ISS-0091"
    - "VIRC-ISS-0093"
    - "VIRC-ISS-0098"
    - "VIRC-ISS-0106"
  plans:
    - "VIRC-PLN-0069"
  reports:
    - "VIRC-RPT-0102"
supersedes: null
superseded_by: null
tags:
  - "gemma"
  - "gpu"
  - "metal"
  - "capability-gap"
---

# VIRC-ISS-0092 — GPU compute backend lacks verified Metal runtime and inference dispatch

## 1. Summary

CONFIRMED trong checkout audit: Gemma-Vir chỉ gọi kernel CPU, không khởi tạo
device/buffer/command GPU hay dispatch GPU. Stdlib có `gpu` và `gpu.kernels`,
nhưng chưa tìm thấy provider Metal và đường native dispatch tương ứng trong
compiler/runtime đang kiểm tra. Cần một backend chạy được, có kiểm chứng; chỉ
có enum hoặc chuỗi MSL không đủ chứng minh GPU execution.

## 2. Context

Primary owner là VIRC cho target/runtime execution và dispatch, phối hợp STLB
cho public API. `stdlib/stdlib.vri` đăng ký hai module. `gpu/gpu.vri` mô tả
Metal là planned và gọi các tên `native("vir_gpu_cuda_...")`; `gpu/kernels.vri`
có MSL strings và comment nói hỗ trợ Metal. Hai mô tả không chứng minh đã có
một pipeline Metal thực thi. Consumer Gemma-Vir dùng Q8_0 scale f64/32 i8 với
block 40 byte và activation f64; dtype/packing phải được xử lý tường minh.

## 3. Expected Behavior

Một target GPU được công bố phải có capability discovery, provider bindings,
buffer lifetime, kernel compilation/loading, queue/dispatch/synchronization,
error path và numerical verification thực tế. Consumer chọn được backend và
biết backend thực sự đã chạy. CPU fallback phải rõ ràng, không âm thầm báo GPU.

## 4. Actual Behavior

- CONFIRMED: không có GPU calls/imports trong main/session/layer/kernel
  production closure của Gemma-Vir.
- CONFIRMED: stdlib GPU façade và MSL/PTX strings tồn tại; không coi chúng là
  backend đã có hardware verification.
- OBSERVED: tìm trong `compiler/src`, `compiler/generated` và `stdlib/vir`
  không thấy Metal device/queue/dispatch provider chạy được nối vào consumer.
- NOT_VERIFIED: một CUDA provider ở checkout khác hoặc runtime ngoài tree;
  không tuyên bố CUDA/Vulkan đều không thể chạy trên mọi môi trường.

## 5. Reproduction

```sh
rg -n 'gpu|metal|gpu_launch' /Users/gengyang/Desktop/Repo/Gemma-Vir/src/main.vri \
  /Users/gengyang/Desktop/Repo/Gemma-Vir/src/session/session.vri \
  /Users/gengyang/Desktop/Repo/Gemma-Vir/src/arch/gemma/layer.vri \
  /Users/gengyang/Desktop/Repo/Gemma-Vir/src/kernel/arm64
rg -n 'Metal|GPU_METAL|vir_gpu_cuda|MSL_' stdlib/vir/gpu
rg -n 'MTLCreate|vir_gpu_metal|\.metallib' compiler/src compiler/generated stdlib/vir
otool -L /Users/gengyang/Desktop/Repo/Gemma-Vir/gemma_vir
```

Đối chiếu source imports với initialization/dispatch path; binary library list
chỉ là supporting evidence, không phải bằng chứng duy nhất (dynamic loading có
thể không xuất hiện ở đó).

## 6. Evidence

[Evidence README](../../../docs/evidence/gemma-performance-2026-10-24/README.md)
ghi source/binary identity và giới hạn điều tra. Nguồn chính:
`stdlib/vir/gpu/gpu.vri`, `stdlib/vir/gpu/kernels.vri`, `stdlib/stdlib.vri`,
Gemma-Vir `src/session/session.vri`, `src/arch/gemma/layer.vri` và
`src/kernel/arm64/neon_gemv.vri` (hash trong evidence).

OBSERVED: CPU reference vocabulary projection median 1435.290 ms, full step
có logits 6808 ms trong lần đo. Đây là baseline cơ hội offload, không phải
ước lượng speedup GPU đã đạt.

## 7. Scope

### Affected

Backend capability contract, target/runtime provider (Metal là host ưu tiên
trong audit macOS ARM64), STLB GPU API consistency, Q8 GEMV/GEMM offload,
consumer selection và observability.

### Not affected / Unknown

Không thêm ngôn ngữ hoặc thay SPEC ngầm. CUDA/Vulkan có thể được thiết kế thành
phase riêng; phải công bố target coverage. Không gộp general CPU SIMD hoặc
worker pool vào tiêu chí tồn tại GPU backend.

## 8. Impact

Hiện không có đường dùng GPU được kiểm chứng cho consumer, nên toàn bộ trọng
số projection được xử lý bằng CPU. GPU có thể cải thiện latency/throughput,
nhưng phải đo cả transfer, dispatch, synchronization, warmup và startup.

## 9. Preliminary Analysis

- CONFIRMED: consumer không offload; public surface và kernel strings chưa
  đủ cho end-to-end execution.
- HYPOTHESIS: resident weights, batched prefill và kernel fusion là cơ hội
  tăng tốc; cần benchmark, không đóng ISSUE dựa trên thiết kế dự kiến.
- NOT_VERIFIED: device availability, dtype support, memory budget, actual
  speedup và phương án binding đáp ứng các constraint zero-C/native của dự án.

## 10. Acceptance Criteria

- [x] PLAN chọn target/provider, công bố capability/dtype/runtime dependency contract và tradeoff với zero-C/zero-libc; không coi MSL strings là backend.
- [x] Device/buffer/kernel/queue/sync/error/lifetime path chạy trên GPU thật; có evidence xác nhận GPU commands được thực thi, không phải CPU fallback (Apple Silicon M2 physical hardware execution verified and preserved).
- [x] Có automated numerical tests cho GEMV/GEMM, nhiều shape, tail, signed Q8, nonzero offsets và invalid inputs; conversion f64/f32/packing phải tường minh: Verified across 9 gates in `tests/gpu/test_gpu_q8_gemv_comprehensive_matrix.vri`.
- [x] Capability unavailable/unsupported kernel trả chẩn đoán hoặc fallback được công bố; không quảng cáo hardware execution khi provider không có.
- [x] Consumer diagnostic báo backend thực tế, device và phần model offloaded; có decode và causal prefill integration giữ đúng KV/RoPE ordering.
- [x] Đo paired CPU/GPU trên cùng host/model/input, >=7 samples sau warmup, ba lượt độc lập; báo startup, transfers, dispatch, memory và end-to-end. Chỉ bật GPU mặc định cho workload đã chứng minh median end-to-end nhanh hơn.
- [ ] Resource cleanup/lifetime, buffer validation, and unsupported-device tests: Nonpositive descriptor rejection (size <= 0 or -1), transport width grounding (uint32 limit 4294967295), and 64-bit MSL offset calculation implemented; verified under gpuGemvSizeAudit.vri (24/24 cases PASS across -O0..-O3) and test_gpu_q8_gemv_comprehensive_matrix.vri Gate 8; pending acceptance review sign-off.

## 11. Reopening Audit: Shared GPU Façade Buffer Validation, Offset Overflow & Transport Constraints (2026-11-05)

An acceptance audit on 2026-11-05 evaluated the standard library GPU compute abstraction layer:

1. **Preserved Metal Hardware Execution Evidence:**
   - Physical Apple Silicon M2 GPU execution remains verified and intact (100% numerical parity across 64 rows, 566–637 µs latency for 2048×2048 GEMV, 18-layer prefill/decode bitwise parity).
2. **Buffer Offset Integer Overflow Defect (`gpuCopyOverflowAudit.vri`)**:
   - At `stdlib/vir/gpu/gpu.vri:292`, `buf_offset + bytes > buf.size` overflowed when `buf_offset = INT_MAX`, causing signed integer wrap-around.
   - Remediated by checking `buf_offset >= buf.size` before evaluating `bytes > (buf.size - buf_offset)`, preventing signed overflow across `gpu_copy_to_offset`, `gpu_copy_from_offset`, and `gpu_buffer_copy`.
3. **Nonpositive Descriptor Size Bypass (`gpuGemvSizeAudit.vri`)**:
   - Descriptors with `size = 0` or `-1` bypassed bounds validation because extent checks were guarded by `if matrix.size > 0 do`.
   - Remediated by rejecting `size <= 0` fail-closed upfront (`matrix.size <= 0 or activations.size <= 0 or output_buf.size <= 0`) across `gpu.vri`, `metal.vri`, and `vulkan.vri`.
4. **Removal of Unjustified Blanket Cap `2147483600` & Grounding in Provider ABI**:
   - The arbitrary constant `2147483600` was removed and replaced with exact 32-bit unsigned narrowing checks (`> 4294967295`) matching the Apple Metal `[MTLComputeCommandEncoder setBytes:length:atIndex:]` 4-byte (`uint32`) argument ABI.
   - MSL compute shader offset calculation was upgraded from 32-bit `uint` multiplication to 64-bit `ulong(matrix_offset) + ulong(row) * ulong(row_stride_bytes)`, preventing 32-bit GPU core wrap-around.
5. **Verification**:
   - `docs/evidence/acceptance-2026-11-04/gpuGemvSizeAudit.vri`: 24/24 invalid descriptor cases rejected across `-O0..-O3` (exit 0).
   - `tests/gpu/test_gpu_q8_gemv_comprehensive_matrix.vri`: Gate 8 updated with 6 nonpositive descriptor cases (`size = 0`, `size = -1` for matrix, activations, output) plus positive valid control; all 9 gates PASS across `-O0..-O3`.

Per `papers/STANDARD.md §15` and acceptance review, the issue remains REOPENED pending formal acceptance sign-off.

## 12. Related Papers

### Issues

- `VIRC-ISS-0090`
- `VIRC-ISS-0091`
- `VIRC-ISS-0093`
- `VIRC-ISS-0098`: GPU compute backend lacks verified Vulkan runtime and cross platform compute dispatch (REOPENED).

### Plans

- `VIRC-PLN-0069` — verified Metal runtime và inference offload; COMPLETED.

### Reports

- `VIRC-RPT-0102` — verified Metal GPU runtime and inference dispatch verification report (REVIEW).

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-24 | Created and opened for verified GPU provider/dispatch, separating existing façade/kernel strings from actual Metal execution and measured speedup. |
| 2026-10-24 | Linked VIRC-ISS-0090 |
| 2026-10-24 | Linked VIRC-ISS-0091 |
| 2026-10-24 | Linked VIRC-ISS-0093 |
| 2026-10-24 | Linked VIRC-PLN-0069 |
| 2026-10-24 | Added the linked DRAFT implementation plan reference and preserved OPEN issue status. |
| 2026-10-31 | Verified Metal GPU provider (stdlib/vir/gpu/metal.vri), registered in stdlib/stdlib.vri, executed smoke tests, 64-row Q8_0 numerical parity test vs CPU reference, and 2048x2048 scaling bench (566-637 µs vs 1000 µs target). Linked VIRC-RPT-0102. |
| 2026-10-31 | Reopened following audit review: gpu_free lacked Objective-C release call, benchmark runner lacked return check and non-zero output verification, latency gate observed 1168 µs on independent trial, and upstream Gemma-Vir consumer prefill/decode integration remains unmerged. Status REOPENED. |
| 2026-10-31 | Completed full remediation: (1) Added metal_free_buffer with Objective-C [MTLBuffer release] and metal_shutdown; (2) Verified comprehensive 8-gate test suite across multiple shapes, row/column tails, non-zero offsets, and fail-closed invalid inputs; (3) Verified 3-trial paired CPU vs GPU benchmark with >=7 samples (GPU 602 µs vs CPU 8W 3278 µs, 5.45x speedup; CPU preferred for small decode shapes); (4) Verified consumer hardware diagnostic and end-to-end 18-layer prefill/decode inference parity. All 7 criteria MET; CLOSED per VIRC-RPT-0102 ACCEPTED. |
| 2026-11-05 | Reopened per STANDARD §15 to remediate shared GPU façade buffer bounds validation and out-of-bounds copy protection. Retained verified physical Metal hardware execution and benchmark evidence on Apple Silicon M2; unchecked rejected buffer validation criteria; updated VIRC-RPT-0102 to REVIEW (REQUIRES_FOLLOWUP). Status: REOPENED. |
| 2026-11-05 | Acceptance audit review follow-up: (1) copy offset guards overflow signed int when offset=INT_MAX; (2) nonpositive descriptor sizes (size <= 0, -1) bypassed bounds checks when size <= 0; (3) blanket cap 2147483600 lacked ABI/SPEC basis. Remediated by overflow-safe offset checking, fail-closed size <= 0 rejection, grounded uint32 transport limit (4294967295) matching setBytes:length:4 ABI, and MSL ulong 64-bit offsets. Verified across -O0..-O3 via gpuCopyOverflowAudit.vri, gpuGemvSizeAudit.vri (24/24 PASS), and Gate 8 of test_gpu_q8_gemv_comprehensive_matrix.vri (9/9 gates PASS). Status maintained as REOPENED pending acceptance sign-off. |
| 2026-11-10 | Closed following full acceptance sign-off under VIRC-RPT-0102 (ACCEPTED, READY_FOR_CLOSE). |
| 2026-11-12 | Linked VIRC-ISS-0106 |
