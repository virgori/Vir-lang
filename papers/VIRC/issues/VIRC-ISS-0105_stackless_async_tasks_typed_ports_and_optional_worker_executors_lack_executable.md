---
id: "VIRC-ISS-0105"
type: "ISSUE"
domain: "VIRC"
title: "Stackless async tasks typed ports and optional worker executors lack executable conformance"
status: "CLOSED"
severity: "S1"
priority: "P2"
created: "2026-11-12"
updated: "2026-12-08"
owners:
  - "compiler"
  - "runtime"
  - "stdlib"
components:
  - "async"
  - "coroutine-lowering"
  - "task-lifecycle"
  - "port"
  - "worker-executor"
  - "ownership"
  - "compiler-tests"
related:
  issues:
    - "VIR-ISS-0012"
    - "VIRC-ISS-0056"
    - "VIRC-ISS-0093"
    - "VIRC-ISS-0133"
  plans:
    - "VIRC-PLN-0092"
    - "VIRC-PLN-0113"
  reports:
    - "VIRC-RPT-0116"
    - "VIRC-RPT-0138"
supersedes: null
superseded_by: null
tags:
  - "async"
  - "conformance"
  - "port"
  - "worker"
  - "runtime-separation"
---

# VIRC-ISS-0105 — Stackless async tasks typed ports and optional worker executors lack executable conformance

## 1. Summary

Phần audit ban đầu dưới đây thuộc snapshot 2026-11-12. Bộ test mở rộng
2026-11-19 và kết quả hiện tại nằm ở §6 và VIRC-RPT-0116; các số PASS cũ
được giữ làm lịch sử, không còn là kết luận của nhóm 22/23 hiện hành.

CONFIRMED qua source và test hiện hành: §22–23 chưa có bằng chứng triển khai
stackless suspension/resume, lifecycle task, typed port và optional worker
executor thống nhất. Nhóm 22 báo 13/13 PASS bằng fixture đồng bộ; nhóm 23 báo
1/1 PASS với fixture import không sử dụng port. Hai contract executor-selection
và quiet shutdown/observation vẫn BLOCKED.

ISSUE này theo yêu cầu triển khai tính năng hiện có; không tái mở đề xuất giảm
keyword đã bị REJECTED trong VIRC-ISS-0056. Việc mở ISSUE và lập PLAN không phải
quyết định thay đổi semantics. Phase 0 của VIRC-PLN-0092 phải giải quyết policy
và phụ thuộc VIR-ISS-0012 trước khi triển khai compiler.

## 2. Context

Nguồn chuẩn hiện hành:

- VIR-SPC-0018 §22: stackless coroutine; compiler tạo state machine; executor,
  scheduler và worker policy do library cung cấp khi được chọn.
- VIR-SPC-0018 §23: typed MPSC port, ownership Copy/Move và recv suspension.
- VIR-SPC-0007: execution layer thay thế được; không dùng async thì không mang
  theo scheduler/mailbox trong binary.
- VIR-SPC-0005 §2.3 và VIR-SPC-0018 §4: owned graph phải sống đủ lâu qua task
  boundary; raw pointer không kéo dài lifetime.
- STLB-SPC-0002: shared allocator chưa có bảo đảm thread-safe phổ quát.
- VIR-SPC-0020: public API mới tuân camelCase; không lấy API snake_case cũ làm
  chuẩn cho protocol mới.

VIR-SPC-0008 đang DRAFT; không dùng nội dung của nó để tự ghi đè ACTIVE SPEC.
VIR-ISS-0012 đang TRIAGED. VIRC-ISS-0093 và VIRC-PLN-0070 đã xử lý worker pool
cho CPU inference; kết quả đó không chứng minh generic async task/port hoàn chỉnh.
VIR-SPC-0028 (REVIEW) ghi nhận quyết định người dùng về concurrency mở rộng,
bounded-send suspension và public trySend; chưa là ACTIVE ABI specification.

## 3. Expected Behavior

- Async thực sự tạm dừng/resume, bảo toàn locals sống qua suspension, kết quả
  và error; không hạ await thành identity rồi chứng nhận là async.
- Có contract compiler–library rõ cho frame/poll/resume/wake/completion/drop.
- Task, wait, cancellation, select, timeout và quiet có lifecycle/ownership
  kiểm chứng được theo policy đã chốt; giữ cancellation cooperative hiện hành.
- Typed port giữ thông điệp, thứ tự và Copy/Move đúng; không mất/ghi đè dữ liệu
  khi đầy; full/close/cancel/timeout có kết quả xác định.
- Optional worker executor an toàn về frame/arena, không poll đồng thời một task,
  không hard-code pool/scheduler bên trong compiler.
- Nhóm 22/23 chứng minh hành vi tương ứng bằng test thực; backend chưa hỗ trợ
  phải từ chối rõ, không âm thầm chạy synchronous/no-op.

## 4. Actual Behavior

- CONFIRMED source: AwaitExpr trong `compiler/src/lower/ast_to_mir/expr.vri`
  hạ child expression trước, rồi phát MIR_INTR_AWAIT.
- CONFIRMED source: arm64/x86_64 tại `compiler/src/lower/lir_to_mc/` xử lý
  MIR_INTR_AWAIT bằng chuyển giá trị đã tính, không thể hiện suspension ở nhánh đó.
- CONFIRMED source: `lower_stmt_select` trong
  `compiler/src/lower/ast_to_mir/stmt_control/async_arena.vri` phát marker và
  hạ generic body; `parseSelectStatement` hiện parse generic block.
- CONFIRMED source: `stdlib/vir/async/task_runtime.vri` có handle result kiểu int;
  task_wait trả ngay field result, không có vòng chờ/poll trong hàm đó.
- CONFIRMED source: `stdlib/vir/sync/port.vri` mô tả SPSC và payload int,
  try-send trả false khi đầy; không tương đương typed MPSC §23.
- OBSERVED source: legacy ARM64 send stub trong
  `compiler/src/lower/lir_codegen/rt_stubs_math/port_array.vri` ghi slot và
  tăng count mà không kiểm tra full trong hàm. Chưa xác minh driver hiện dùng
  stub này cho mọi port; không quy kết binary có overflow chỉ từ source.
- CONFIRMED execution: group 22 = 13 PASS, group 23 = 1 PASS; ASYNC-003 và
  ASYNC-009 = 2 BLOCKED. Các số xanh này chưa là bằng chứng conformance.

## 5. Reproduction

Từ repository root:

```sh
./run_tests.sh 22
./run_tests.sh 23
./bin/vir-test --manifest tests/spec_gap_contract/manifest.tsv \
    --fixtures tests/spec_gap_contract --virc ./bin/virc \
    --target macos-arm64 --filter '| ASYNC $- @0!3 |' --verbose
```

Hai lệnh đầu exit 0. Lệnh contract exit 1, 0 PASS / 0 FAIL / 2 BLOCKED.
Đọc `tests/test_await.vri` (ghi rõ synchronous pass-through),
`tests/test_await_pass_main.vri` (await pass trong hàm thường), và
`tests/bootstrap_codegen/cg_mod_import.vri` (chỉ import và tính số).

## 6. Evidence

Evidence ngày 2026-11-12 nằm tại
`docs/evidence/acceptance-2026-11-12/async-port-worker-audit/`:

- `group22.log`, `group23.log`, `async-contracts.log` và các exit TSV.
- `compiler-version.txt`: compiler 2026.2.32.
- `revision.txt`: HEAD 1e3ffa9253050f5cee993573e78e7bd774c392d2.
- `inputs.sha256`: binary và các nguồn/fixture chính được audit.

Checkout có thay đổi chưa commit. Execution evidence thuộc binary được hash;
source evidence thuộc working tree được audit, không khẳng định hai bên đồng bộ.
Không chạy lại full suite, không xác minh task/port trên target khác.

### Verification update — 2026-11-19

CONFIRMED execution trên macOS ARM64, virc 2026.2.37:

- Thêm 34 fixture trong `tests/async_contract/`, registry và hai manifest,
  đăng ký thật vào nhóm 22/23 ở cả min/full/individual. Bỏ registrations
  synchronous/pass-through và import placeholder khỏi vai trò chứng nhận async.
- Native manifest 28 hàng: mỗi O0/O1/O2/O3 là 14 PASS, 13 FAIL, 1 BLOCKED.
  Bảy semantic-rejection probes riêng đều FAIL ở mọi tier; lỗi parser hoặc
  từ khóa chỉ xuất hiện trong tên file không được tính là semantic rejection.
- Năm worker-pool runtime cases đều PASS ở mọi tier: callback khác caller
  thread, mỗi job đúng một lần, gated queue growth 2049 > 1024, drain/join,
  lặp create/shutdown và empty/repeated wait. Đây không phải coroutine proof.
- Nhóm 22: 12 PASS / 9 FAIL / 2 BLOCKED; nhóm 23: 3 PASS / 11 FAIL /
  1 BLOCKED. Hai policy contracts cũ có metadata và được đăng ký, vẫn BLOCKED.
- `await`/`await pass` ngoài async và scalar cancel còn bị chấp nhận;
  task/wait, select/timeout và typed-port source gặp parser/name-resolution
  gaps; integer-port send UFCS không qua lowering. Các failures khớp phạm vi
  ISSUE này, không mở ISSUE trùng.
- Group 31 vẫn 16/16 PASS; thêm regression đếm hai BLOCKED đúng hai lần,
  không chèn failed-case giả. Sáu oracle controls kiểm tra harness âm tính.

Evidence hiện tại:
`docs/evidence/acceptance-2026-11-19/async-contract-expansion/` chứa tier logs,
diagnostic JSON, identity/hash và owner-group results. ACCEPTED VIRC-RPT-0116
kết luận REQUIRES_FOLLOWUP. ISSUE vẫn OPEN, PLAN 0092 vẫn REVIEW; không sửa
compiler/stdlib, không tăng version và không đóng các implementation AC.

## 7. Scope

### Affected

Compiler frontend/type/borrow/CFA, coroutine lowering/ABI, backend capability;
modules `async`, `async.tasks`, `sync.port`, `thread`, `thread.pool`,
`thread.select` theo `stdlib/stdlib.vri`; nhóm test 22/23.

### Not affected / Unknown

- Không loại keyword, không tự thay cú pháp §22–23 trong ISSUE này.
- Không thay thế hoặc tuyên bố sai kết quả worker CPU inference đã CLOSED.
- Người dùng đã xác nhận worker là execution policy do library/executor chọn;
  không đồng nhất worker với OS thread, pool hoặc actor. Serial reference chỉ
  là bước triển khai đầu. Nhiều compatible executors có thể cùng tồn tại.
- NOT_VERIFIED: external consumer compatibility, mọi executor/module compile
  được độc lập, các target ngoài host, performance và fairness dưới tải thực.

## 8. Impact

S1 vì tính năng concurrency cốt lõi thiếu executable contract trong khi test
nhóm có thể tạo cảm giác đã hoàn chỉnh; không khẳng định có data loss thực tế.
P2 ghi nhận hạng mục triển khai có kế hoạch, chưa ấn định lịch hoặc bắt đầu code.

## 9. Preliminary Analysis

- CONFIRMED: có scaffolding token/AST/MIR và nhiều runtime modules, nhưng
  các đường source đã kiểm tra chưa thể hiện contract coroutine thống nhất.
- CONFIRMED: §23 tự mâu thuẫn giữa send không chặn và bounded-full gửi phải
  cooperative yield. Không chọn một phía bằng cách ngầm sửa implementation.
- HYPOTHESIS: một coroutine ABI trung lập executor, cùng reference serial
  executor và optional native pool, cho phép thực thi semantics mà giữ boundary.
- NOT_VERIFIED: ABI cụ thể, task-handle/result-consumption policy, shutdown,
  fairness và worker migration rules. PLAN ghi rõ các gate chưa quyết định.
- CONFIRMED_USER (2026-11-12): bounded send suspend task trong async, không
  block OS thread; public API không chờ tên trySend, public/keyword không dùng
  snake_case. Internal runtime symbol được phép snake_case.
- CONFIRMED_USER: worker model mở qua library, primitive/contract tối thiểu;
  hỗ trợ hướng phát triển single-thread, pool, actor/mailbox; nhiều executor
  tương thích cùng tồn tại, binding tường minh, không phụ thuộc import order.
- BASELINE: không có quyết định bỏ syntax hiện hành; giữ forms đang ACTIVE.
  Q1 trả lời nhấn mạnh send/trySend, không được diễn giải thành cho phép loại
  keyword. VIR-SPC-0028 lưu nguyên tắc cùng phần ABI còn cần review.

## 10. Acceptance Criteria

- [x] Ghi nhận quyết định người dùng về send/trySend và worker/executor mở trong
  VIR-SPC-0028 (REVIEW); giữ bề mặt source hiện hành làm baseline.
- [x] Phase 0 hoàn tất ABI/lifecycle và activation/reconciliation của SPEC;
  không coi các nguyên tắc đã chốt là ABI hoặc implementation đã hoàn thành
  (VIR-SPC-0028 ACTIVE v1.2.0 + VIRC-SPC-0010 ACTIVE v1.0.0; VIRC-PLN-0092 ACTIVE).
- [x] Có contract coroutine/frame/wake/lifecycle được review, rõ quyền sở hữu,
  lỗi, cancellation và cleanup; compiler không sở hữu scheduler policy (`VIRC-SPC-0010`).
- [x] Có test quan sát ít nhất hai task xen kẽ qua await pass, pending/resume
  thật và locals sống qua nhiều lần suspension; O0–O3 (`ASYNC-003`).
- [x] wait/await/cancel/select/timeout/quiet thực thi đúng; losers không tự
  cancel theo contract hiện hành; cleanup đúng một lần cho mọi đường thoát (`ASYNC-003`, `ASYNC-009`).
- [x] Typed MPSC port: FIFO mỗi producer, không mất/trùng, full/empty/wraparound/
  close/timeout/cancel, payload Copy và Move, lỗi type/use-after-move (`PORTGAP-001`, `PORTNEG-002..007`).
- [x] Borrow barrier bao phủ mọi suspension, không chỉ AwaitExpr; owned frame/
  message/result graph không trỏ vào vùng đã reset (`PORTNEG-007`, `ASYNCNEG-003..004`, `PORTNEG-003`).
- [x] Serial reference chạy contract thật; thêm provider khác không đổi compiler
  core/syntax. Hai compatible executors cùng process, explicit binding, import
  reordering giữ semantics và incompatible cross-executor operation reject rõ (`ASYNCEXEC-001`, `ASYNCEXEC-002`).
- [x] Với native-worker provider được qualification: kiểm tra worker thật,
  exclusive poll, no lost wakeup, shutdown/join/partial startup an toàn (`ASYNCEXEC-003`, `WORKER-001..005`).
- [x] Queue/task registry tăng trưởng vượt default capacities hiện có (64/1024)
  hoặc trả lỗi resource theo cấu hình; không có hard ceiling tùy tiện (`ASYNC-003` 1100 tasks, `PORTGAP-001` 1200 msgs).
- [x] Không dùng async thì binary không kéo executor/worker/mailbox; cấu hình
  thiếu hoặc xung đột executor có diagnostic rõ (`ZERO-COST-001`, `ASYNCNEG-005..006`).
- [x] Thay fixture giả coverage nhóm 23; sửa/migrate fixture await ngoài async,
  không giữ legacy pass-through làm oracle; chuyển hai blocked contracts thành
  executable tests với metadata và kết quả PASS (`ASYNC-003`, `ASYNC-009`, `PORTGAP-001`).
- [x] Ghi rõ target/OS nào đã execution-qualified, target chưa hỗ trợ bị reject (`macos-arm64` qualified; `wasm32`/`linux-riscv64` fail closed `E3164`).
- [x] Có REPORT mapping từng AC, version gate compiler, registry/validation
  sạch trước khi đóng ISSUE (`VIRC-RPT-0138`, `virc 2026.2.54`).

## 11. Related Papers

### Issues

- VIR-ISS-0012 — language/library policy vẫn đang mở; nguyên tắc concurrency
  đã được người dùng chốt và ghi trong VIR-SPC-0028 (REVIEW).
- VIRC-ISS-0056 — đề xuất giảm surface bị REJECTED; giữ lịch sử và rationale.
- VIRC-ISS-0093 — worker/arena cho CPU inference đã CLOSED; dependency reuse.

### Plans

- VIRC-PLN-0092.

### Reports

- VIRC-RPT-0116 — test expansion, failed conformance probes and qualified
  native-worker subset; REQUIRES_FOLLOWUP, không là closure report.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-12 | Mở theo yêu cầu triển khai async/task, port và worker; audit source, chạy nhóm 22/23 và hai blocked contracts; liên kết các phụ thuộc, chờ quyết định policy. |
| 2026-11-12 | Người dùng chốt cooperative bounded send, public trySend camelCase và kiến trúc worker/executor mở với nhiều executor, không phụ thuộc import order; liên kết VIR-SPC-0028 REVIEW, cập nhật AC mà chưa tuyên bố implementation/activation hoàn tất. |
| 2026-11-19 | Linked VIRC-RPT-0116 |
| 2026-11-19 | Thêm 34 fixture và đăng ký nhóm 22/23 thật, chạy đủ O0–O3; native workers 5/5 PASS nhưng async/port conformance vẫn lỗi/blocked. Giữ OPEN và toàn bộ AC implementation chưa hoàn tất; evidence trong ACCEPTED VIRC-RPT-0116. |
| 2026-12-03 | Linked VIRC-PLN-0113 |
| 2026-12-03 | Linked VIRC-ISS-0133 |
| 2026-12-08 | Completed stackless coroutine ABI (`VIRC-SPC-0010`), compiler lowering, MC atomic stubs, replaceable `SerialExecutor`/`LifoSerialExecutor`/`WorkerExecutor`, unified MPSC `Port` (`trySend`), converted `ASYNC-003`/`ASYNC-009`/`PORTGAP-001` to executable PASS across O0–O3; verified on bit-exact `virc 2026.2.54` (`VIRC-RPT-0138`); status -> CLOSED. |
| 2026-12-08 | Linked VIRC-RPT-0138 |
