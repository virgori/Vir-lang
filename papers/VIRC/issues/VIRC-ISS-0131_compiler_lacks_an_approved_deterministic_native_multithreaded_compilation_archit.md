---
id: "VIRC-ISS-0131"
type: "ISSUE"
domain: "VIRC"
title: "Compiler needs qualified deterministic native multithreaded compilation"
status: "CLOSED"
severity: "S2"
priority: "P2"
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
    - "VIRC-ISS-0121"
    - "VIRC-ISS-0132"
    - "VIRC-ISS-0138"
  plans:
    - "VIRC-PLN-0111"
  reports:
    - "VIRC-RPT-0200"
supersedes: null
superseded_by: null
tags:
  - "planning-only"
  - "architecture-review"
---

# VIRC-ISS-0131 — Compiler needs qualified deterministic native multithreaded compilation

## 1. Summary

Cần thiết kế compile đa luồng native trong cùng tiến trình compiler để giảm
wall-clock của project lớn và self-build. Người dùng yêu cầu ngày 2026-12-03:
chỉ mở ISSUE/lập PLAN; mọi quyết định kiến trúc phải hỏi ý kiến trước.
Chưa triển khai compiler song song trong công việc này.

## 2. Context

Source chuẩn nằm dưới `compiler/src/**`, đăng ký bởi `compiler/module.list`.
Driver hiện chạy frontend, semantic, lowering và emission qua các bước trong
`compiler/src/main/driver/pipeline.vri`. Streaming path xử lý lần lượt các
function/method trong `pipeline/step_stream.vri`.

Thread pool có sẵn ở `stdlib/vir/thread/pool.vri` không tự làm compiler
reentrant. Type/binding state, lowering globals và allocator ownership phải
được audit trước khi nhiều worker cùng chạy.

## 3. Expected Behavior

- Có kiến trúc được người dùng duyệt cho dependency graph, task granularity,
  context isolation, allocator ownership và deterministic result merge.
- Compiler dùng nhiều core trên các phần độc lập, giữ kết quả và diagnostics
  tương đương chế độ tuần tự, không đổi semantics ngôn ngữ.
- Scheduler giới hạn công việc đồng thời theo CPU/RAM budget, không chuyển
  giới hạn queue hoặc scratch capacity thành giới hạn chương trình hợp lệ.
- Tốc độ và RAM được đo; không mặc định nhiều workers luôn nhanh hơn.

## 4. Actual Behavior

- CONFIRMED: driver là chuỗi phase và streaming function traversal tuần tự.
- CONFIRMED: `ast_to_mir/context.vri` có module globals cho AST, type/name
  tables, current entity/function và expression results.
- OBSERVED: chưa tìm thấy ISSUE/PLAN chuyên trách compile đa luồng trong
  `papers/REGISTRY.yaml`; inference workers là phạm vi khác.
- NOT_VERIFIED: mức tăng tốc, thread safety của toàn bộ compiler và điểm nghẽn
  của baseline hiện tại. Không chạy benchmark hay sửa source trong lượt lập PLAN.

## 5. Reproduction

Kiểm tra tĩnh từ repository root:

```sh
sed -n '35,135p' compiler/src/main/driver/pipeline.vri
sed -n '367,520p' compiler/src/main/driver/pipeline/step_stream.vri
rg -n '^var g_' compiler/src/lower/ast_to_mir/context.vri
sed -n '1,105p' stdlib/vir/thread/pool.vri
```

## 6. Evidence

- CONFIRMED: `virc_compile` gọi semantic trước lowering/emission.
- CONFIRMED: streaming path gọi `virc_stream_one_func_to_mc` từ vòng duyệt.
- CONFIRMED: worker loop dequeue callback/context; không thiết lập một
  compiler session/context độc lập cho callback.
- CONFIRMED: STLB-SPC-0002 phân biệt thread-owned arenas với shared heap;
  arena reset không phải synchronization cho dữ liệu chia sẻ.
- NOT_VERIFIED: race hoặc crash runtime do compiler parallelism; chưa có
  implementation parallel được chạy để tái hiện.

## 7. Scope

### Affected

Dependency scheduling; frontend/semantic isolation; typed boundary; per-function
MIR/LIR/codegen jobs; deterministic IDs/symbol/string/relocation merge;
worker/job arenas; cancellation, errors, teardown; performance và target gates.

### Not affected / Unknown

Không sửa code, runtime, CLI hay language SPEC trong lượt này. Không đồng nhất
compile đa luồng với chạy nhiều process compiler hoặc inference đa luồng.

## 8. Impact

Compile tuần tự có thể không tận dụng nhiều core; chia sẻ global state không
kiểm soát có thể làm sai kết quả nếu thêm workers trực tiếp. S2 là rủi ro kiến
trúc và trải nghiệm compile; chưa khẳng định số liệu bottleneck hoặc speedup.

## 9. Preliminary Analysis

- CONFIRMED_USER: DAG lai, worker/job contexts và scratch riêng; metadata session
  bất biến; artifact-owned regions chuyển ownership và reclaim sau người dùng cuối.
- CONFIRMED_USER: work-stealing, CPU/RAM admission và deterministic merge.
- CONFIRMED_USER: common compilation/JIT worker service khi compiler được nhúng
  cùng process, có queue ưu tiên và context riêng; không trộn execution threads.
- CONFIRMED_USER: macOS ARM64 + Linux x86-64 trước, mở rộng theo phase.
- HYPOTHESIS: thiết kế trên cải thiện scaling; speedup/contention/memory cost
  phải được đo, không coi lựa chọn architecture là bằng chứng performance.
- CONFIRMED_USER: immutable worker snapshots/local caches và deterministic
  session coordinator publication, không khóa toàn pipeline.
- CONFIRMED_USER: AST → HIR → MIR → LIR luôn bắt buộc. Semantic NodeId/BindingId
  side-table tạo structural TypeId; chuẩn hóa Typed HIR thực sự từng hàm trước
  MIR và xử lý cuốn chiếu, không textual/name re-inference hoặc raw-AST relabel.
- Concrete mechanisms phải đáp ứng ownership/concurrency invariants đã duyệt;
  các lựa chọn architecture mới cần ý kiến trước, không authorise code.

## 10. Acceptance Criteria

- [ ] Giữ mandatory AST → normalized Typed HIR → MIR → LIR; per-function
  streaming bảo toàn facts/metadata lifetime. VIR-ISS-0023/0025 normative
  prerequisites được giải quyết bằng approved ACTIVE SPEC revisions cho phần
  phụ thuộc; scratch riêng không làm shared heap tự thread-safe.
- [ ] Kiến trúc được duyệt trước implementation; decision log ghi lựa chọn,
  alternatives, trade-offs và bằng chứng người dùng chốt.
- [ ] Hợp đồng session/worker/job ownership, arena lifetime, handoff và shared
  allocator đồng bộ rõ ràng; không dùng pointer vào scratch đã reset.
- [ ] Task graph xử lý dependency/cycle hợp lệ theo compiler hiện hành; không
  giả định mọi module hoặc mọi hàm đều độc lập.
- [ ] Kết quả binary/diagnostic xác định giữa serial và worker counts/schedules;
  IDs, symbols, strings, relocations và layout không lệ thuộc completion order.
- [ ] Không race, deadlock, lost job, dangling pointer hoặc lỗi cleanup trên
  fail/cancel/shutdown; có stress và mutation controls.
- [ ] Benchmark 1/2/4/8... workers trên corpus nhiều kích thước ghi wall time,
  CPU, peak RSS/live bytes, queue/lock/merge wait và throughput.
- [ ] Có budget/backpressure và serial fallback; không hứa speedup không đo.
- [ ] macOS ARM64/Linux x86-64 có native evidence; self-host Stage 2/3,
  O0–O3 và các gate version/sync/regression hoàn tất trước implementation closure.
- [ ] REPORT nghiệm thu và VPS validation sạch trước khi đóng ISSUE.

## 11. Related Papers

### Issues

`VIRC-ISS-0121`: canonical semantic-to-lowering typed boundary;
`VIRC-ISS-0132`: background compilation và JIT publication integration.

### Plans

`VIRC-PLN-0111`: plan cho ISSUE này.

### Reports

Chưa có implementation REPORT; việc lập PLAN không chứng minh compiler đa luồng.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | OPEN từ yêu cầu người dùng; kiểm tra source, ghi phạm vi planning-only, target đã chốt và các quyết định kiến trúc còn chờ. |
| 2026-12-03 | Linked VIRC-ISS-0121 |
| 2026-12-03 | Linked VIRC-ISS-0132 |
| 2026-12-03 | Recorded user approval of hybrid DAG and high-level memory ownership/budget model in VIRC-PLN-0111; qualification and detailed architecture decisions remain open, planning-only scope retained. |
| 2026-12-03 | Recorded explicit selection of per-artifact region ownership transfer and CPU/RAM-budgeted work-stealing in VIRC-PLN-0111; detailed mechanisms and implementation remain pending. |
| 2026-12-03 | Consolidated user-approved common compilation/JIT worker service, safepoint/generation/migration/OSR and rollback decisions as applicable; identity/metadata representation choices remain under review, planning-only scope preserved. |
| 2026-12-03 | User selected immutable snapshots/coordinator canonical-metadata publication and mandatory semantic Typed AST/structural TypeId side-tables; all recorded high-level choices are reflected in VIRC-PLN-0111 REVIEW, no code authorised. |
| 2026-12-03 | User retained mandatory AST → HIR → MIR → LIR and selected semantic side-table plus normalized per-function Typed HIR streaming; synchronized current decision and VIR-ISS-0023/0024/0025 prerequisites as applicable, preserving OPEN and planning-only scope. |
| 2026-12-03 | Linked VIR-ISS-0023 |
| 2026-12-03 | Linked VIR-ISS-0025 |
| 2026-12-11 | Linked VIRC-ISS-0138 |
| 2026-12-21 | Closed in `virc 2026.2.113` (`VIRC-RPT-0200`): deterministic parallel streaming on ARM64 (Mach-O/ELF) and x86-64 (ELF/PE32+), RAM-budget admission (`VIRC_MAX_MEM_MB`), and 3-stage bit-exact qualification on macOS ARM64 (`3.99x`) and Linux x86-64 (`2.98x`). |
