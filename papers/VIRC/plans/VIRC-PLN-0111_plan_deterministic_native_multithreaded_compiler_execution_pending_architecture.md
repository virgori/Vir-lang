---
id: "VIRC-PLN-0111"
type: "PLAN"
domain: "VIRC"
title: "Plan native multithreaded compilation with a hybrid task DAG and isolated arenas"
status: "COMPLETED"
created: "2026-12-03"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "parallel-compilation"
  - "memory-ownership"
related:
  issues:
    - "VIR-ISS-0023"
    - "VIR-ISS-0025"
    - "VIRC-ISS-0131"
  plans:
    - "VIR-PLN-0017"
    - "VIRC-PLN-0112"
    - "VIRC-PLN-0113"
  reports:
    - "VIR-RPT-0018"
    - "VIRC-RPT-0200"
supersedes: null
superseded_by: null
tags:
  - "planning-only"
  - "architecture-review"
---

# VIRC-PLN-0111 — Plan native multithreaded compilation with a hybrid task DAG and isolated arenas

## 1. Objective

Thiết kế compile đa luồng giảm wall-clock của project lớn/self-build, giữ
correctness, tính xác định và bộ nhớ có kiểm soát. Chỉ lập PLAN; không sửa code.

## 2. Source Issues

`VIRC-ISS-0131`. Liên quan typed boundary `VIRC-ISS-0121` và JIT
`VIRC-ISS-0132`; không thay thế acceptance của các ISSUE đó.

## 3. Scope

### In Scope

Task graph, context isolation, stable identities, immutable shared facts,
ownership/arena handoff, CPU/RAM scheduling, deterministic merge, target gates.

### Out of Scope

Implementation hiện tại, thay language semantics, inference worker scheduling
và tự đổi lựa chọn kiến trúc khi chưa có ý kiến người dùng.

## 4. Current Architecture

CONFIRMED: `compiler/src/main/driver/pipeline.vri` chạy chuỗi phase.
`pipeline/step_stream.vri` lower/optimize/emit từng hàm trong vòng duyệt;
`ast_to_mir/context.vri` còn mutable globals. `thread/pool.vri` có queue và
workers nhưng không tự cô lập compiler state hoặc heap.

## 5. Proposed Architecture

CONFIRMED_USER (2026-12-03): DAG lai, frontend/semantic theo module hoặc
nhóm dependency hợp lệ, backend theo hàm sau khi dependencies/type facts đủ
điều kiện. Không giả định toàn semantic hoặc whole-program optimization có thể
chia độc lập; phải xác định SCC/barrier và work unit thực tế qua audit.

Worker/job context và scratch arena riêng; metadata chia sẻ bất biến với owner
compile-session. Workers tính trên immutable snapshots và cache cục bộ;
session coordinator merge/publish theo thứ tự xác định, không khóa toàn pipeline.
Chuỗi chính thức luôn là AST → HIR → MIR → LIR. Semantic tạo side-table theo
NodeId/BindingId với structural TypeId; chuẩn hóa Typed HIR thực sự theo từng hàm
trước MIR. HIR mang facts/provenance đã xác thực, không suy kiểu lại từ tên/chuỗi
và không chỉ đổi tên raw AST. Xử lý cuốn chiếu để giảm live IR/RAM; trước khi
thu hồi HIR phải chuyển metadata còn cần cho optimization/debug/JIT sang owner
hợp lệ. DAG scheduling giữ dependency barriers và mọi invariant của từng tầng.
Job output tự sở hữu storage cần sống tiếp hoặc chuyển
ownership rõ ràng; không giữ pointer vào scratch đã reset. Shared mutable
caches/allocator cần protocol riêng, không dùng một global lock cho cả pipeline.

CONFIRMED_USER: mỗi artifact có vùng nhớ riêng; chuyển ownership vùng đó sang
session/JIT và chỉ giải phóng khi hết người dùng. Không chọn deep-copy toàn bộ
output vào session arena làm cơ chế handoff mặc định. Scratch và artifact storage
có lifetime riêng; chuyển worker không tự làm pointer vào scratch sống lâu hơn.

CONFIRMED_USER: scheduler dùng work-stealing giữa workers, có admission theo
CPU/RAM budget. Cấu trúc deque, memory ordering, fairness và cơ chế phân phối
budget chi tiết vẫn phải được trình trước khi chốt, không coi lựa chọn
work-stealing là phê duyệt ngầm tất cả các thuật toán cụ thể.

Người dùng đã trả lời "ok" sau câu hỏi duyệt DAG lai và mô hình bộ nhớ:
context/scratch arena riêng; metadata bất biến sống theo compile session;
output chuyển ownership trước reset; code JIT sống theo lease; scheduling
theo CPU/RAM budget và merge kết quả xác định. Đây là approval cho hướng
kiến trúc và ownership tổng quát, không phải authorization triển khai code
hoặc chọn thay các cơ chế chi tiết còn mở.

## 6. Design Decisions

- CONFIRMED_USER: native threads trong cùng process, DAG lai theo dependency
  hợp lệ ở frontend/semantic và theo hàm ở backend; merge kết quả xác định.
- CONFIRMED_USER: macOS ARM64 và Linux x86-64 trước, mở rộng theo phase.
- CONFIRMED_USER: context và scratch riêng cho worker/job; metadata dùng chung
  bất biến với lifetime compile session; không truyền pointer vào scratch reset.
- CONFIRMED_USER: mỗi artifact có region riêng, chuyển ownership sang session/
  JIT và reclaim khi hết người dùng; không deep-copy toàn output mặc định.
- CONFIRMED_USER: work-stealing với admission theo CPU/RAM budget.
- CONFIRMED_USER: compilation/JIT compilation trong cùng process dùng chung
  worker service và budget, queue ưu tiên và context riêng cho mỗi loại job.
- CONFIRMED_USER: code/dependencies JIT sống độc lập với scratch theo lease.
- CONFIRMED_USER: immutable snapshots và cache cục bộ ở workers; session
  coordinator merge/publish theo thứ tự xác định, không khóa toàn pipeline.
- CONFIRMED_USER: phương án lai, semantic side-table theo NodeId/BindingId và
  structural TypeId → normalized Typed HIR từng hàm → MIR → LIR. HIR bắt buộc;
  streaming không cho bypass AST→MIR hoặc textual type re-inference.
- Chưa chốt concrete deque/allocator/cache algorithms, defaults, CLI configuration
  và performance thresholds. Phải phù hợp các quyết định đã chốt; lựa chọn nào
  thay đổi architecture phải trình người dùng, không tự suy từ approval này.
- Alternatives đã xét: backend-only, frontend-only hoặc toàn pipeline đồng thời
  ngay; queue chung hoặc pools compile/JIT riêng; deep-copy output. Người dùng
  chọn DAG lai, work-stealing, common service và artifact ownership.

## 7. Implementation Plan

Các phase sau chỉ là công việc dự kiến, chưa bắt đầu:
1. Profile serial baseline, dependency/global-state/allocator inventory; cụ thể
   hóa DAG/context/ownership/budget đã được duyệt và trình các quyết định kiến
   trúc chi tiết mới để người dùng duyệt trước implementation.
2. Tạo session/worker/job ownership boundaries và serial reference executor.
   Dependencies: typed semantic side-table, normalized per-function Typed HIR,
   deterministic IDs và allocator isolation. Worker snapshots không mutate canonical shared state; coordinator
   publish không được biến thành global lock bao quanh toàn compilation.
3. Thêm task graph/work-stealing scheduler theo kiến trúc được duyệt; admission
   theo CPU/RAM budget; artifact-region ownership handoff, failure/cancellation
   propagation và deterministic merge. Chi tiết protocol chờ duyệt riêng.
4. Mở rộng work units theo bottleneck đo được, không theo giả định nhiều
   threads luôn tốt; giữ whole-program phases/barriers hợp lệ.
5. Qualification hai target, stress, Stage 2/3, regression và performance report;
   mở rộng target theo decision gate riêng.

Owner paths dự kiến: `compiler/src/main/driver/pipeline*.vri`,
`pipeline/step_stream.vri`, `semantic/**`, `lower/**`,
`ir/**`, `rt/alloc/**` và worker service được chọn sau khi duyệt.
Tên module/API/CLI mới chưa được ấn định.

Compilation/JIT integration đã được người dùng chọn: khi compiler được nhúng
trong cùng tiến trình, compilation jobs dùng chung worker service/work-stealing
và CPU/RAM budget; có queue ưu tiên và context riêng cho từng loại job.
Execution threads của chương trình không tự trở thành compilation workers.
Standalone compiler process vẫn sở hữu service/session riêng của process đó;
quyết định này không yêu cầu chia sẻ pool xuyên process.

## 8. Compatibility

SPEC prerequisite: VIR-ISS-0023 xử lý mô tả direct AST→MIR mâu thuẫn canonical
chain; VIR-ISS-0025 làm rõ memory/pinning và allocator thread-safety guarantees.
Các phần phụ thuộc phải có approved ACTIVE SPEC revision trước implementation
conformance. Approval thiết kế không override SPEC, không authorise code;
PLAN giữ REVIEW. Không suy heap thread-safe chỉ từ worker-private scratch.

Không thay source syntax, semantics, public ABI hoặc error classification.
Deterministic diagnostics/artifacts và serial mode là compatibility criteria;
không thay đổi output theo lịch thread.

Normative update 2026-12-03: VIR-SPC-0001/0002/0003 v2.3.0,
VIR-SPC-0017/0018 v3.10.0 và VIR-SPC-0005/0007/0028 v1.2.0 đã ACTIVE
sau yêu cầu cập nhật SPC của người dùng; VIR-PLN-0017 / VIR-RPT-0018 ghi
actual paper changes. SPEC prerequisites trên đã có văn bản hiện hành;
implementation vẫn phải chứng minh tuân thủ từng capability/invariant. Không
coi trạng thái VIR-ISS hoặc paper validation là compiler/runtime PASS; không
authorise code hoặc chọn cơ chế kiến trúc chi tiết mới.

## 9. Migration

Chỉ lập inventory; chưa rewrite globals hay đổi registry/code.
Triển khai sau này chuyển từng nhóm state sang owner rõ, giữ serial reference
path và evidence từ trước khi chuyển.

## 10. Validation Plan

Kiểm chứng từng hàm đi qua normalized Typed HIR trước MIR, facts/provenance
được giữ và missing/stale/poison facts bị reject. Đo peak live IR khi streaming;
metadata còn cần phải sống độc lập HIR/scratch đã thu hồi. Serial và parallel
executors đều giữ canonical chain, không dựa vào path bỏ HIR làm oracle.

Benchmark 1/2/4/8... workers; corpus nhỏ/lớn, nhiều module và một hàm lớn;
đo wall time, CPU utilization, peak RSS/live bytes, queue/lock/merge wait.
Kiểm deterministic binary/diagnostics trên nhiều schedules và worker counts.
Đo coordinator/publication/merge time riêng, kiểm snapshot lifetime và stale
identity rejection; metadata publication tuần tự không được che thời gian chờ
hoặc làm mất lợi ích parallel worker trong performance report.
Memory tests bao phủ handoff, reset, allocation failure, cancel và shutdown.
Native macOS ARM64/Linux x86-64, O0–O3, generated sync và Stage 2/3.
Ngưỡng speedup/RAM phải được duyệt sau baseline; chưa có số liệu tăng tốc mới.

## 11. Risks

Frontend tuần tự, một hàm lớn, global locks, merge/link và memory bandwidth có
thể thành bottleneck. Parallel jobs làm live IR/scratch tăng. Mitigation dự kiến:
measurement, task sizing, per-owner state, backpressure và memory-aware admission;
thiết kế chi tiết còn chờ duyệt.

## 12. Rollback Strategy

Planning-only: chưa có code cần rollback. Implementation tương lai phải giữ
serial executor và có thể tắt parallel path mà không thay source chương trình.

## 13. Exit Criteria

Architecture/ownership/target/budget decisions được người dùng duyệt;
implementation acceptance của VIRC-ISS-0131 có evidence và accepted REPORT.
Hướng DAG, memory ownership, scheduler, shared service, metadata publication và
typed-boundary representation đã được duyệt. PLAN chuyển REVIEW để rà soát
chi tiết/coverage; việc này không authorise code hoặc chứng nhận implementation.
Lựa chọn mới làm đổi architecture phải hỏi người dùng trước.

## 14. Related Papers

VIRC-ISS-0131, VIRC-ISS-0121, VIRC-ISS-0132; VIR-PLN-0016 là context hợp đồng
ngôn ngữ và phân tách ownership, không phải nơi đóng implementation compiler.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | DRAFT planning-only; ghi source audit, DAG alternatives, target đã duyệt và câu hỏi speedup/arena; chưa chọn architecture thay người dùng. |
| 2026-12-03 | Linked VIRC-PLN-0112 |
| 2026-12-03 | User approved hybrid DAG, isolated worker/job context and scratch arenas, immutable session metadata, ownership handoff before reset, lease-owned JIT lifetime, CPU/RAM budgets and deterministic merge; detailed mechanisms remain pending and scope stays planning-only. |
| 2026-12-03 | User selected per-artifact memory regions with ownership transfer and reclamation after the last user, plus work-stealing with CPU/RAM admission; retain detailed deque/allocator/handoff/budget mechanisms for architecture review, no code authorised. |
| 2026-12-03 | User selected a common budgeted work-stealing compilation/JIT service with priority queues and isolated contexts; execution threads remain separate, shared-metadata publication mechanism is still under user review, no code authorised. |
| 2026-12-03 | User selected immutable worker snapshots/local caches with deterministic coordinator publication and mandatory semantic Typed AST/NodeId/BindingId structural TypeId side-tables; moved planning artifact DRAFT → REVIEW, no implementation authorised. |
| 2026-12-03 | Linked VIRC-PLN-0113 |
| 2026-12-03 | User clarified mandatory AST → HIR → MIR → LIR and selected semantic side-tables plus normalized per-function Typed HIR streamed before MIR; superseded any HIR-optional reading, added VIR-ISS-0023/0025 normative prerequisites, preserved REVIEW and no-code scope. |
| 2026-12-03 | Linked VIR-ISS-0023 |
| 2026-12-03 | Linked VIR-ISS-0025 |
| 2026-12-03 | Linked VIR-PLN-0017 |
| 2026-12-03 | Linked VIR-RPT-0018 |
| 2026-12-03 | Recorded ACTIVE IR/JIT/memory SPC revisions from VIR-PLN-0017 and VIR-RPT-0018; normative text is now available while implementation approval/qualification gates and PLAN status remain unchanged. |
