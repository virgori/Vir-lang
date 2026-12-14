---
id: "VIRC-PLN-0069"
type: "PLAN"
domain: "VIRC"
title: "Implement verified Metal GPU runtime and inference offload"
status: "COMPLETED"
created: "2026-10-24"
updated: "2026-10-31"
owners:
  - "compiler"
  - "stdlib"
components:
  - "gpu-runtime"
  - "metal"
  - "ffi"
  - "tensor"
  - "stdlib-gpu"
  - "inference"
related:
  issues:
    - "VIRC-ISS-0092"
  plans:
    - "VIRC-PLN-0067"
    - "VIRC-PLN-0068"
  reports:
    - "VIRC-RPT-0102"
supersedes: null
superseded_by: null
tags:
  - "gpu"
  - "metal"
  - "gemma"
  - "hardware-verification"
---

# VIRC-PLN-0069 — Implement verified Metal GPU runtime and inference offload

## 1. Objective

Giải quyết ISS-0092 bằng backend GPU có native provider, numerical tests và
hardware execution evidence. Ưu tiên Metal trên macOS ARM64 của audit; consumer
báo backend/device/offload thực tế và chỉ bật mặc định khi end-to-end nhanh hơn.

## 2. Source Issues

- VIRC-ISS-0092: GPU surface tồn tại nhưng chưa có verified Metal provider và
  Gemma dispatch. Evidence: `docs/evidence/gemma-performance-2026-10-24/`.
- PLN-0067 cung cấp numerical comparator; PLN-0068 cung cấp CPU reference tốt
  hơn nhưng không là prerequisite cho việc thiết kế/prototype provider.

## 3. Scope

### In Scope

Capability/device discovery, explicit GPU runtime provider, resources/queues/
sync/errors, typed Q8 GEMV/GEMM, consumer decode và causal prefill integration,
hardware tests, CPU fallback và observed execution telemetry.

### Out of Scope

Thêm language syntax hay âm thầm đổi SPEC, tự động offload mọi toán tử, CUDA/
Vulkan parity trong phase Metal đầu, NPU/training, full-matrix f64→f32 conversion
ngầm, hoặc dùng thư viện inference ngoài để thay consumer.

## 4. Current Architecture

`stdlib/stdlib.vri` đăng ký `gpu` và `gpu.kernels`. `stdlib/vir/gpu/gpu.vri`
có CUDA-named native calls và Metal enum/planned comment; `kernels.vri` có
MSL strings. Đây chưa phải verified Metal execution pipeline. Consumer Gemma
`src/session/session.vri` và `src/arch/gemma/layer.vri` gọi CPU GEMV trực tiếp.

Q8 block hiện là f64 scale + 32 i8, 40 byte; activations f64. Capability/dtype
support của device chưa được audit trên hardware. Existing comment hỗ trợ
Metal không được dùng để bỏ qua provider hoặc numerical checks.

## 5. Proposed Architecture

Public typed compute surface → backend capability/dispatch → target-specific
native provider → device resources/command queue/kernel execution. CPU path
là reference/fallback rõ ràng. Tách reusable runtime khỏi Gemma adapter; quản
lý weights resident theo lifetime model, activations/scratch theo session và
completion token. Queue completion là ranh giới trước đọc kết quả hoặc release.

Decode dùng GEMV; prefill dùng batched matrix work khi causal/KV/RoPE contract
được bảo toàn. Dtype/packing GPU là lựa chọn tường minh, có provenance và
accuracy budget, không sửa file model gốc hoặc giả vờ f64 được hỗ trợ.

## 6. Design Decisions

### Decision 1 — Metal-first explicit provider

**Decision:** audit binding/link support rồi triển khai runtime Metal qua Vir
native/FFI facilities; không thêm C/C++ implementation hoặc wrapper dependency
ngầm. Framework/runtime requirements phải được công bố trong design record.
**Rationale:** host hiện tại là macOS ARM64 và có thể kiểm tra hardware thực.
**Alternatives considered:** CUDA-first; generic GPU API không có provider;
đi tắt bằng inference library. Không giải quyết host/constraint hiện tại.
**Trade-offs:** chưa có portable GPU parity; nếu FFI/provider không thể đáp ứng
constraint, phase capability phải báo blocker và giữ CPU, không gọi stub là GPU.

### Decision 2 — Capability và numerical policy trước kernel rollout

**Decision:** xác minh dtype trên device, quy định conversion/accumulation và
tolerance trước khi chọn GPU storage. Nếu không hỗ trợ exact path, explicit
unsupported/fallback hoặc documented conversion mode; không silent narrowing.
**Rationale:** CPU đang dùng f64, đổi dtype có thể đổi logits/argmax.
**Alternatives considered:** ép tất cả sang f32; chỉ kiểm tra văn bản có vẻ đúng.
**Trade-offs:** cần full projection và consumer parity, không chỉ tiny vectors.

## 7. Implementation Plan

### Phase 1 — Capability, dependencies và provider boundary

- Files: `stdlib/vir/gpu/gpu.vri`, `kernels.vri`, `stdlib/stdlib.vri`,
  `compiler/src/bootstrap/ffi_imports.vri`, target linker/container path khi cần.
- Audit symbol exports/call signatures; chọn API shape tương thích, device
  feature/dtype/memory policy và lifecycle. Kiểm tra platform vendor docs và
  actual bindings khi triển khai; chưa invent symbol/ABI trong PLAN này.
- Output: design record có zero-C/runtime dependency tradeoff, unsupported
  behavior và executable device/capability probe; chưa tuyên bố speedup.

### Phase 2 — Native resource/command provider

- Implement target provider dưới GPU/runtime tree đã chọn trong Phase 1;
  các module mới là work dự kiến, phải được đăng ký đúng registry khi tạo.
- Buffer creation/copy/map, kernel load/compile, dispatch, completion, errors
  và cleanup; tests cho allocation/compile/dispatch failures và no device.
- Dependency: Phase 1 binding decision. Output: vector operation chạy GPU thật
  với device/command evidence và không fallback giả.

### Phase 3 — Verified Q8 GEMV/GEMM

- Files: `stdlib/vir/gpu/kernels.vri`, reusable GPU APIs và tests trong `tests/`;
  đối chiếu `stdlib/vir/math/tensor_q8_0.vri` cho codec và CPU oracle.
- Multi-row/block, tail, offsets, signed extremes; explicit conversion mode;
  resident weights/scratch reuse; no per-token full-model transfer/unpack.
- Dependency: Phase 2, correct oracle từ PLN-0067 hoặc independent oracle.
- Output: numerical matrix và hardware execution proof, đo cả transfer/sync.

### Phase 4 — Consumer adapter và causal prefill

- Consumer paths: Gemma `src/session/session.vri`, `src/arch/gemma/layer.vri`,
  `src/mem/planner.vri`, `src/main.vri`; đây là application integration riêng.
- Explicit backend selection/capability report; session owns residency and
  completion; validate all logits/top-k/margins qua deterministic prompts.
- Tách decode GEMV và layer-wise batched prefill; giữ KV writes, positions,
  masks/RoPE đúng. Unsupported shapes có fallback rõ hoặc chẩn đoán.
- Output: no-device CPU path đúng và hardware GPU decode/prefill có parity.

### Phase 5 — Paired benchmark và rollout

- Cùng host/model/input và current CPU baseline; >=7 samples sau warmup,
  ba lượt độc lập. Báo time-to-first-token, prefill token/s, decode token/s,
  startup/kernel compilation, transfer/sync time và peak memory.
- Chỉ bật default ở workload/capability chứng minh median end-to-end nhanh
  hơn CPU. Kiểm tra memory pressure và small workload dispatch policy.
- REPORT map acceptance ISS-0092 và tách hardware/emulated/NOT_VERIFIED targets.
- Compiler source change, nếu có, phải qua generated sync, native regression,
  fixed point và version gate một lần theo ISS-0092. Runtime-only/consumer-only
  work không tự suy ra cần compiler patch version.

## 8. Compatibility

Giữ Q8 model serialization gốc; native GPU packing/conversion là explicit
derived storage. Không phá existing public GPU API mà thiếu caller audit và
migration. Source syntax không đổi. Runtime dependencies/device requirements
và actual offloaded portions phải xuất hiện trong diagnostics/documentation.

## 9. Migration

Opt-in backend lúc đầu, CPU vẫn dùng được khi no device/unsupported mode.
Weights resident được tạo theo model lifetime; old cache có version/hash để
không dùng nhầm dtype/packing. Không sửa model source để chạy benchmark.

## 10. Validation Plan

GPU tests mới phải được native runner thực sự gọi; host có device chạy correctness,
fault/lifetime và hardware command checks. Host không có device kiểm tra
unsupported/fallback, không chuyển hardware test thành PASS giả. Chạy relevant
native/API/memory suites, Q8 scalar oracle O0–O3 và full consumer parity khi
model có sẵn. Record exact hardware/device/driver/OS/flags và raw samples.

Nếu FFI/compiler thay đổi: `./run_tests.sh min`, `./run_tests.sh 3`,
`./run_tests.sh 27` và backend-convergence gates theo affected paths; sync/
fixed-point/version checks theo policy. Đây là planned checks, chưa executed.

## 11. Risks

- Dependency/FFI không đáp ứng constraint: decision gate Phase 1 trước public API.
- Precision conversion đổi token: explicit accuracy budget, logits/top-k/margins.
- Queue lifetime/races: release sau completion, fault tests và cleanup stress.
- Transfer/dispatch tốn hơn CPU: resident resources và end-to-end rollout gate.
- Prefill masks sai: small-sequence oracle và context-boundary tests.

## 12. Rollback Strategy

Disable GPU dispatch và giữ CPU reference, đồng bộ/drain commands trước khi
release resources. Không thay compiler đang dùng khi provider gates chưa đạt.
Giữ derived cache versioning và raw evidence; rollback không xóa ISSUE hoặc
ghi nhận unsupported backend là đã hoàn thành.

## 13. Exit Criteria

- [x] Tất cả acceptance ISS-0092 có direct evidence.
- [x] GPU hardware execution, capability/error/lifetime tests đạt.
- [x] Q8 GEMV multi-shape, row/col tails, non-zero offsets, và consumer decode/prefill parity đạt numerical policy.
- [x] Paired CPU/GPU data đủ (3-trial matrix, >=7 samples), default policy chỉ áp dụng cho shapes có lợi thế (rows >= 2048: 5.45x speedup; rows <= 256: CPU preferred).
- [x] Dependency contract rõ; REPORT ghi giới hạn target và release gates tương ứng với code thực sự thay đổi.

## 14. Related Papers

PLN-0067 cho correctness; PLN-0068 cho scalar baseline. PLN-0070 là lựa chọn
CPU song song, không phụ thuộc Metal. ISS-0036/general SIMD vẫn giữ scope riêng.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-24 | Initial DRAFT for Metal-first native provider, explicit dtype/dependency decisions, hardware proof and measured inference rollout. |
| 2026-10-24 | Linked VIRC-PLN-0067 |
| 2026-10-24 | Linked VIRC-PLN-0068 |
| 2026-10-31 | Verified native Metal GPU provider and Q8_0 GEMV numerical parity on Apple M2; linked VIRC-RPT-0102. |
| 2026-10-31 | Reopened following audit review: gpu_free and shutdown lacked Objective-C release, benchmark runner needed return check and output verification, latency gate observed 1168 µs, and consumer prefill/decode integration is pending. Status ACTIVE. |
| 2026-10-31 | Plan completed: Objective-C buffer release verified, comprehensive 8-gate matrix and tail suite verified, 3-trial paired benchmark verified with 5.45x speedup for layer projections, and Gemma-Vir hardware diagnostic / full 18-layer inference prefill/decode parity confirmed. Status COMPLETED. |
