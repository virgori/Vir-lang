---
id: "VIRC-ISS-0106"
type: "ISSUE"
domain: "VIRC"
title: "GPU workgroup memory barriers atomics and subgroup operations lack portable contracts and conformance"
status: "OPEN"
severity: "S2"
priority: "P2"
created: "2026-11-12"
updated: "2026-12-03"
owners:
  - "compiler"
  - "runtime"
  - "stdlib"
components:
  - "gpu"
  - "kernel-primitives"
  - "workgroup-memory"
  - "barrier"
  - "gpu-atomic"
  - "subgroup"
  - "metal"
  - "vulkan"
related:
  issues:
    - "VIR-ISS-0012"
    - "VIR-ISS-0026"
    - "VIRC-ISS-0092"
    - "VIRC-ISS-0098"
    - "VIRC-ISS-0102"
    - "VIRC-ISS-0133"
    - "VIRC-ISS-0134"
  plans: []
  reports: []
supersedes: null
superseded_by: null
tags:
  - "gpu"
  - "shared-memory"
  - "barrier"
  - "atomic"
  - "subgroup"
  - "capability"
---

# VIRC-ISS-0106 — GPU workgroup memory barriers atomics and subgroup operations lack portable contracts and conformance

## 1. Summary

OBSERVED từ audit source/API/tests: GPU runtime có buffer, pipeline, dispatch
và specialized GEMV, nhưng chưa có contract cùng conformance evidence cho
bốn nhóm primitive: shared memory cục bộ workgroup, scoped barrier, GPU atomic
và warp/subgroup operations.

ISSUE ghi nhận capability/design gap, không khẳng định hardware Metal/Vulkan
không hỗ trợ các primitive này, hoặc mọi API GPU hiện có đều hỏng. Không tự
coi chúng đã có canonical Vir syntax hay quy tắc memory model đầy đủ.

## 2. Context

- VIR-SPC-0018 §24.3 mô tả deck/shared CPU–GPU buffer; đây không đồng nghĩa
  workgroup-local scratch memory.
- §24.4 mô tả lock/!! với ví dụ CPU ARM64/x86; không đủ để suy ra GPU execution
  scope, memory scope/order hoặc lowering bên trong device kernel.
- VIR-SPC-0007 đặt compiler primitive/semantics khác library execution policy.
- VIR-SPC-0005 quy định ownership/lifetime; GPU address spaces, device execution
  và barrier convergence cần contract riêng trước khi thêm implementation.
- Các ISSUE GPU VIRC-ISS-0092, VIRC-ISS-0098 và VIRC-ISS-0102 đã CLOSED cho
  phạm vi Metal/Vulkan runtime/GEMV/zero-copy tương ứng. Không sửa lịch sử hoặc
  tái mở chúng chỉ vì capability mới này chưa có.

Source được audit thuộc `stdlib/vir/gpu/`, module gốc `gpu` và
`gpu.kernels` trong `stdlib/stdlib.vri`; compiler canonical modules có
`compiler/module.list`. Không chỉnh generated SPIR-V trực tiếp.

## 3. Expected Behavior

Sau khi SPEC/design được duyệt:

- Có cách biểu đạt typed workgroup-local memory trong supported kernel surface;
  phân biệt rõ với host-visible unified memory và device/global buffers.
- Barrier có execution scope và memory visibility xác định, quy tắc uniform/
  convergent participation; không thay bằng chờ queue phía host.
- GPU atomic có supported types/operations, address space, memory scope/order
  và capability negotiation; không suy từ CPU atomic hoặc runtime mutex.
- Subgroup operations có lane/group width/active-mask semantics, shuffle,
  vote/ballot và reduction theo phạm vi được SPEC hóa; không giả định warp luôn 32.
- Capability được query/validate theo backend/device; unsupported operation
  bị từ chối rõ, không no-op hoặc fallback làm thay semantics.
- Có source/IR/shader evidence và executable conformance tests trên mỗi
  backend/provider được công bố hỗ trợ.

ISSUE không chọn trước keyword, public signature hoặc một GPU execution policy.
Library có thể cung cấp orchestration; phần cần compiler/native participation
phải được xác định bằng contract và lowering thực, không bằng tên API.

## 4. Actual Behavior

### Shared memory

CONFIRMED: `metal_alloc_buffer` và `metal_alloc_buffer_no_copy` trong
`stdlib/vir/gpu/metal.vri` cung cấp shared unified buffer/host mmap wrapping.
Đây là bộ nhớ chia sẻ CPU–GPU, không phải workgroup-local memory.

CONFIRMED source: `gpu/kernels.vri` có `KernelConfig.shared_mem`,
`MAX_SHARED_MEM = 49152` và cấu hình tile. Tìm references trong
`stdlib/`, `compiler/`, `tests/` chỉ thấy các khai báo/tính cấu hình tại
file này; chưa thấy field được dùng để thiết lập shared-memory dispatch.
Kernel tên `gemm_tiled_kernel` hiện tính scalar dot product cho mỗi output;
không có threadgroup tile allocation/barrier trong MSL string đó.

### Barrier

OBSERVED: không thấy kernel barrier API hoặc barrier operation trong MSL
kernels hiện có và shader Vulkan Q8 được disassemble.

CONFIRMED: Metal dispatch gọi waitUntilCompleted; Vulkan dispatch gọi
vkQueueWaitIdle sau submit. Đây là host completion synchronization.
`gpu_sync` trong `gpu/gpu.vri` trả 0 ngay; không phải workgroup barrier.
Vì dispatch hiện đồng bộ, source no-op này tự nó chưa chứng minh runtime bug
của mọi consumer; asynchronous host queue/fence contract nằm ngoài claim này.

### Atomic

OBSERVED: không thấy exposed GPU-kernel atomic surface hoặc scoped GPU atomic
tests trong `stdlib/vir/gpu/` và `tests/gpu/`. CPU atomic builtins và
lock/!! không chứng minh GPU atomic support.

CONFIRMED: shader SPIR-V Q8 hiện tại không có OpAtomic instruction. Điều này
chỉ kết luận về shader đó, không về toàn bộ khả năng thiết bị Vulkan.

### Warp/subgroup

CONFIRMED source: `WARP_SIZE = 32` chỉ là exported constant trong kernels.vri;
chưa tìm thấy shuffle/vote/ballot/reduce subgroup API/tests trong phạm vi audit.
Không dùng constant làm bằng chứng lane operation đã được triển khai.

CONFIRMED disassembly: Vulkan Q8 có LocalSize 64 1 1, chỉ Shader capability;
không có Workgroup storage allocation, OpControlBarrier, OpMemoryBarrier,
OpAtomic hoặc OpGroupNonUniform trong shader được kiểm tra.
Metal GEMV hiện một thread xử lý một row, đọc activation và tính tổng qua vòng
lặp trong thread; không có trao đổi lane hoặc group reduction.

## 5. Reproduction

Từ repository root:

```sh
rg -n -i 'threadgroup|workgroup|warp|subgroup|simdgroup|shuffle|ballot|barrier|atomic' \
    stdlib/vir/gpu tests/gpu
rg -n 'shared_mem|WARP_SIZE|MAX_SHARED_MEM|kernel_config_tiled' \
    stdlib compiler tests --glob '*.vri'
```

Trích shader Q8 đã check-in và disassemble (chỉ tạo file tạm):

```sh
perl -ne 'if (/off = _vk_write_hex_chunk\(buf, off, "([0-9a-fA-F]+)"\)/) { print pack("H*", $1); }' \
    stdlib/vir/gpu/vulkan_q8_spv.vri > /tmp/virGpuStatusQ8.spv
spirv-dis /tmp/virGpuStatusQ8.spv -o /tmp/virGpuStatusQ8.spvasm
rg -n 'OpCapability|OpExecutionMode|Workgroup|Subgroup|OpControlBarrier|OpMemoryBarrier|OpAtomic|OpGroupNonUniform' \
    /tmp/virGpuStatusQ8.spvasm
```

Kết quả: spirv-dis exit 0, 5748 bytes; LocalSize 64 1 1, không có các
primitive nêu trên trong shader. BuiltIn WorkgroupSize không phải Workgroup
storage variable.

Hai runtime probes đã chạy ở lượt audit trước, cùng ngày:

```sh
./bin/virc tests/gpu/test_gpu_runtime_smoke.vri -O0 -o /tmp/virGpuStatusSmoke
./bin/virc tests/gpu/test_gpu_q8_gemv_comprehensive_matrix.vri -O0 -o /tmp/virGpuStatusMatrix
codesign -s - -f /tmp/virGpuStatusSmoke
codesign -s - -f /tmp/virGpuStatusMatrix
perl -e 'alarm 20; exec @ARGV' -- /tmp/virGpuStatusSmoke
perl -e 'alarm 20; exec @ARGV' -- /tmp/virGpuStatusMatrix
```

Cả hai compile exit 0. Smoke run exit 1, GPU Available false; matrix run exit 1,
gpu_init failed. GPU không khả dụng qua probes trong môi trường thực thi này;
nguyên nhân không được xác minh. Không coi đây là proof driver/compiler lỗi,
không tính hardware conformance PASS.

## 6. Evidence

Lưu tại `docs/evidence/acceptance-2026-11-12/gpu-kernel-primitives-audit/`:

- `virGpuStatusQ8.spv`, `virGpuStatusQ8.spvasm`: shader extracted/disassembled.
- `virGpuStatusSmoke.compile.log`, `virGpuStatusSmoke.run.log`.
- `virGpuStatusMatrix.compile.log`, `virGpuStatusMatrix.run.log`.
- `results.tsv`, `inputs.sha256`, `artifact-checksums.sha256`,
  `compiler-version.txt`, `spirv-dis-version.txt`, `revision.txt`.
- Compiler 2026.2.32; HEAD 1e3ffa9253050f5cee993573e78e7bd774c392d2.
  Checkout có thay đổi chưa commit. Checksum inputs là snapshot lúc lưu paper,
  không tự chứng minh binary được build từ source working tree.
- Historical hardware evidence: VIRC-RPT-0105 về Vulkan trên Windows/Intel GPU;
  VIRC-RPT-0109 về Metal zero-copy/GEMV. Những REPORT đó không verify bốn nhóm
  primitive mới, không thay thế current hardware run chưa thực hiện được.

Không có hardware PASS cho bốn capability trong lần mở ISSUE. Không có test
fail cho primitive chưa được định nghĩa; gap được xác định bằng source/API/
shader inventory và thiếu executable conformance contract.

## 7. Scope

### Affected

Portable GPU kernel surface và compiler/library boundary; address spaces,
shared allocation/layout/lifetime, scoped barriers/memory ordering, GPU atomic,
subgroup capabilities/lowering; Metal/Vulkan providers và tests GPU.

### Not affected / Unknown

- Không phủ nhận buffer/dispatch/GEMV và no-copy evidence hiện hữu.
- Không triển khai thêm CUDA/PTX, global grid-wide barrier hoặc distributed GPU.
- Không dùng CPU barrier, flux SIMD swizzle hay host wait để thay GPU primitive.
- NOT_VERIFIED: device feature sets/limits trong môi trường hiện tại, barrier
  divergence behavior, races, subgroup widths và runtime support trên GPU khác.
- MSL compile-string entry hiện có có thể cho caller tự viết backend shader;
  việc đó không tương đương typed portable Vir primitive surface đã qualified.

## 8. Impact

S2: thiếu khả năng biểu đạt/kiểm chứng các kernel hợp tác giữa threads, hạn chế
tiled kernels, reductions, histogram và shared-memory algorithms. Có đường
backend-specific shader nhưng chưa có portable contract được audit.
Không có claim đã quan sát data corruption trong executable GPU run.

P2: hạng mục phát triển có kế hoạch theo yêu cầu người dùng, chưa ấn định lịch
hoặc bắt đầu implementation.

## 9. Preliminary Analysis

- CONFIRMED: host-shared memory khác workgroup memory; host completion wait
  khác execution/memory barrier trong kernel.
- OBSERVED: current public GPU surface tập trung buffers, dispatch và GEMV,
  không có đủ primitive surface/conformance cho bốn nhóm được yêu cầu.
- HYPOTHESIS: cần focused SPEC về execution/address/memory scope, capability
  discovery và subgroup semantics, rồi PLAN chọn compiler intrinsic/kernel IR/
  library mapping phù hợp cho Metal/Vulkan.
- NOT_VERIFIED: exact source surface, ABI, SPIR-V/MSL feature mapping,
  memory ordering, convergence diagnostics và performance.
- Không tự sửa ACTIVE SPEC, thêm keyword, cố định warp width hoặc coi CPU
  sequential consistency áp dụng nguyên trạng cho GPU.
- Các constant 32/49152 là dữ liệu implementation hiện hữu, không bằng chứng
  universal hardware limit. Implementation sau phải dùng capability/device
  limits hoặc cấu hình được chỉ rõ nguồn, không hard ceiling tùy tiện.

## 10. Acceptance Criteria

- [ ] Có focused SPEC/PLAN được review xác định compiler primitives và library
  policy; phân biệt host-shared, device/global, workgroup-local và lane-private.
  Chưa đặt tên keyword/API không có authority.
- [ ] Workgroup memory: typed layout/alignment/lifetime, capacity static/dynamic
  theo capability; đúng trên nhiều workgroups, partial groups và tail sizes;
  vượt device/configuration limits bị reject rõ.
- [ ] Barrier: execution scope tách memory scope, fence semantics rõ, uniform/
  convergent participation và divergent/early-exit cases được xử lý theo SPEC;
  test communication qua shared tile không thể PASS bằng host wait/no-op.
- [ ] GPU atomic: operation/type/address-space/scope/order capability matrix,
  tối thiểu những operation được SPEC chấp nhận; contention counter/CAS tests,
  visibility litmus tests và unsupported type/order/scope diagnostics.
- [ ] Subgroup: lane identity/size/active-mask contract, shuffle/vote/ballot/
  reduction trong phạm vi được hỗ trợ; test partial subgroups, inactive lanes,
  divergence và width khác 32 khi hardware có; không suy từ WARP_SIZE constant.
- [ ] Có query/validation capability từ provider/device, không tùy tiện hard-
  code warp width hoặc 48 KiB shared memory cho mọi target.
- [ ] Mỗi backend được tuyên bố hỗ trợ có shader/IR inspection và hardware
  execution evidence riêng. SPIR-V Workgroup/barrier/atomic/group instruction
  hoặc Metal equivalents phải phản ánh semantics, không chỉ marker/token.
- [ ] Tests bao phủ correctness/races/negative diagnostics ở O0–O3 với native
  manifests; GPU không khả dụng được báo chưa verify/blocked, không thành PASS.
- [ ] Public APIs mới theo camelCase/VIR-SPC-0020, exports/module identity và
  consumer compatibility rõ; internal ABI có thể snake_case khi đúng phạm vi.
- [ ] Buffer/no-copy/GEMV lifecycle và numerical regression hiện hữu tiếp tục
  qua gate. Không dùng limited Q8 shader để chứng nhận toàn bộ general kernels.
- [ ] Có REPORT đánh giá từng AC, limitation và provider/target thực tế.
  Compiler-changing completion phải qua VERSIONING và generated sync gate;
  không bump compiler cho lần mở paper này.

## 11. Related Papers

### Issues

- VIRC-ISS-0092 — Metal runtime/GEMV, CLOSED.
- VIRC-ISS-0098 — Vulkan runtime/GEMV, CLOSED.
- VIRC-ISS-0102 — Metal no-copy/f64-storage GEMV/lifecycle, CLOSED.
- VIR-ISS-0012 — language/library boundary, có phần graphics còn mở.

### Plans

- Chưa có PLAN triển khai riêng cho bốn nhóm primitive này.

### Reports

- VIRC-RPT-0105 và VIRC-RPT-0109 chỉ là historical context, không phải REPORT
  giải quyết ISSUE mới này.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-12 | Mở ISSUE cho workgroup shared memory, scoped barrier, GPU atomic và subgroup; lưu source/SPIR-V audit, runtime probes không có GPU khả dụng và measurable acceptance criteria; chưa thay compiler/SPEC. |
| 2026-11-12 | Linked VIRC-ISS-0092 |
| 2026-11-12 | Linked VIRC-ISS-0098 |
| 2026-11-12 | Linked VIRC-ISS-0102 |
| 2026-11-12 | Linked VIR-ISS-0012 |
| 2026-12-03 | Linked VIRC-ISS-0133 |
| 2026-12-03 | Linked VIRC-ISS-0134 |
| 2026-12-03 | Linked VIR-ISS-0026 |
