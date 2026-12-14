---
id: "VIRC-PLN-0092"
type: "PLAN"
domain: "VIRC"
title: "Implement stackless async tasks typed ports and replaceable worker executors"
status: "COMPLETED"
created: "2026-11-12"
updated: "2026-12-08"
owners:
  - "compiler"
  - "runtime"
  - "stdlib"
components:
  - "async"
  - "coroutine-abi"
  - "port"
  - "worker-executor"
  - "ownership"
  - "verification"
related:
  issues:
    - "VIRC-ISS-0105"
    - "VIR-ISS-0012"
  plans: []
  reports:
    - "VIRC-RPT-0116"
    - "VIRC-RPT-0138"
supersedes: null
superseded_by: null
tags:
  - "async"
  - "port"
  - "worker"
  - "runtime-separation"
---

# VIRC-PLN-0092 — Implement stackless async tasks typed ports and replaceable worker executors

## 1. Objective

Triển khai semantics async/task và typed port thực sự, với executor/worker
thay thế được theo VIR-SPC-0007 và VIR-SPC-0018 §22–23. Compiler bảo toàn
suspension/ownership; library quyết định hàng đợi, event loop và OS workers.

REVIEW: đã ghi nhận nguyên tắc người dùng ngày 2026-11-12 trong VIR-SPC-0028.
Bounded send cooperative-suspend, public trySend camelCase; worker model mở do
library/executor quyết định, nhiều compatible executors cùng tồn tại và không
đổi semantics theo import order. Serial executor làm reference giai đoạn đầu.
Chưa bắt đầu implementation; chi tiết ABI/lifecycle và SPEC activation trong
Phase 0 vẫn là gate cho các phase phụ thuộc, không phải chờ hỏi lại worker model.

## 2. Source Issues

- VIRC-ISS-0105: executable conformance và test coverage §22–23 chưa đầy đủ.
- VIR-ISS-0012: phần quyết định language/library của async, port và worker.
  Các phần UI/graphics của ISSUE này nằm ngoài PLAN.

VIRC-ISS-0056 bị REJECTED vì mở trước quyết định ngôn ngữ; PLAN này không
khôi phục đề xuất loại keyword. VIRC-ISS-0093 và VIRC-PLN-0070 là nguồn tham
khảo cho worker/arena hiện hữu, không phải bằng chứng generic async đã xong.

## 3. Scope

### In Scope

Compiler–library coroutine ABI, lifecycle task, typed port, optional workers,
timer/select/cancel/quiet, ownership/arena và conformance matrix; migration
test/stdlib/LSP theo bề mặt được chốt; zero-cost absence.

### Out of Scope

Keyword mới, chuyển sang stackful fibers, preemptive task cancellation, bắt
buộc một scheduler toàn cục, distributed workers, GPU scheduling, UI/reactive,
đổi allocator toàn repository hoặc tuyên bố mọi backend được hỗ trợ cùng lúc.

## 4. Current Architecture

Các đường đã trực tiếp audit:

- Frontend: `compiler/src/frontend/parser/stmt_dispatch/concurrency.vri`,
  `modifiers.vri`, `expr/primary.vri` và `expr/unary.vri`.
  Select đang generic block; port declaration ghi type name cơ bản và capacity.
- Lowering: `compiler/src/lower/ast_to_mir/expr.vri` hạ child trước await
  marker; `stmt_control/async_arena.vri` có cancel/quiet/select markers.
- Backend: `compiler/src/lower/lir_to_mc/arm64.vri` và `x86_64.vri`
  có đường await chuyển giá trị theo legacy sync ABI. `lir_lower.vri` và
  codegen type dispatch phân loại await-pass/quiet trong nhóm marker.
- Library: registry ánh xạ `async`, `async.tasks`, `async.kqueue`,
  `sync.port`, `thread`, `thread.pool`, `thread.select`, `thread.worksteal`.
  TaskHandle hiện result int; task_wait đọc field result. Port hiện SPSC int.
  Pool hiện có callback/context queue, worker loop mutex/condvar và queue growth.
- Verification: group22 13/13, group23 1/1 với import fixture; native contract
  ASYNC-003/009 vẫn BLOCKED. Evidence trong thư mục audit được ISSUE dẫn tới.

Không suy từ source existence rằng module build được hoặc target chạy được.
Canonical compiler modules được đăng ký ở `compiler/module.list`;
stdlib dùng `stdlib/stdlib.vri`. Không chỉnh generated artifacts trực tiếp.

## 5. Proposed Architecture

### 5.1 Compiler và ABI trung lập executor

Đề xuất contract có thao tác khởi tạo frame, poll/resume, đăng ký wake,
lấy completion/result/error và hủy frame. Chưa chọn symbol, signature, byte
layout hoặc tên module mới; các mục đó phải vào focused ABI SPEC sau Phase 0.

Frame chứa state discriminant và các giá trị sống qua suspension. Poll trả
trạng thái pending hoặc terminal có kiểu. Pending phải trả quyền điều khiển
cho executor; không busy-loop và không tiếp tục body tới completion ngay tại
lần gọi đầu. Một task chỉ có một poll đang chạy tại mọi thời điểm.

Wake phải xử lý được thông báo trước/trong/sau đăng ký waiter; hoàn tất/cancel/
timeout chỉ có một terminal winner. Duplicate wake không được tạo concurrent
poll. Token wake stale không được dereference frame đã giải phóng; ownership,
generation/reuse và deregistration phải được định nghĩa trước khi code.

Task/port state và queue thuộc library; compiler chỉ gọi protocol đã bind.
Không nhúng pthread, work-steal, global pool hoặc ArenaPool vào async lowering.

### 5.2 Frame, ownership và bộ nhớ

Frame và allocations sống qua suspension có vùng lifetime đủ dài, độc lập với
stack hoặc scratch đang dùng để poll. Không reset frame arena tại await pass;
chỉ giải phóng sau terminal cleanup và sau khi waiter/waker đã được thu hồi an toàn.

Move payload/result phải chuyển toàn bộ owned graph, không copy header rồi
để backing storage trong arena đã reset. Borrow không vượt suspension/owner
boundary theo contract hiện hành. Bổ sung phân tích cho recv, select và bounded
send nếu policy cho phép chúng suspend, thay vì chỉ nhận diện AwaitExpr.

Trên executor đa luồng, không dùng chung unsynchronized bump/TLSF. Worker
scratch chỉ sống trong poll; frame lifetime theo task. Task migration phải được
chứng minh an toàn hoặc frame phải được pin; chưa mặc định migration.
Không phát minh một trait chuyển thread khi language chưa có SPEC cho trait đó.

### 5.3 Library executors và worker

Reference serial executor dùng cho deterministic tests giai đoạn đầu; protocol
phải mở cho các library single-thread, multi-thread pool và actor/mailbox.
Worker là execution policy của library, không là dialect compiler riêng.
Nhiều compatible executors được phép cùng tồn tại trong một chương trình;
root task/operation bind tường minh, child có thể kế thừa binding đã xác định.
Không lựa chọn provider theo thứ tự import, initializer thay global default
hoặc thứ tự link. Incompatible cross-executor wake/join/port phải reject rõ
hoặc dùng adapter được chọn tường minh; không tự migrate task.

Native-pool library ở milestone riêng xây adapter coroutine polling trên thread
provider/pool hiện hữu sau audit; không coi callback pool là async executor
sẵn có hoặc là worker model mặc định của core.
Worker count, queue budgets và thread affinity là cấu hình library, không là
language limit. Việc shutdown phải dừng nhận task mới, đánh thức pending waiters,
thực hiện policy task chưa xong, drain/join rồi mới giải phóng memory/OS handles.

I/O readiness/timer qua provider library như `async.kqueue` trên target phù
hợp, hoặc provider khác được xác minh; không giả định symbol epoll/kqueue có
trên mọi OS. Blocking FFI không được lén làm treo toàn executor; policy chạy
blocking work phải tường minh và không hứa cancel ngay khi đang ở C.

### 5.4 Typed ports và multiplexing

MPSC là baseline §23, một consumer owner; thread-safety là capability của
provider, không tự suy ra từ async-safety. Nếu hỗ trợ worker xuyên OS thread,
phải có synchronization và memory ordering được kiểm chứng.

Port lưu typed values, Copy hoặc move owned graph vào queue; có FIFO theo
producer, không hứa global order tùy ý giữa producers chạy đồng thời.
Zero/negative capacity, overflow sizing, OOM, full/closed và shutdown đều có
hợp đồng. Unbounded mặc định trong SPEC nghĩa là queue tăng trưởng theo tài
nguyên, không âm thầm trở thành ring cố định 64 phần tử.

Người dùng đã chốt: bounded-full send cooperative-suspend task trong async,
không block OS thread. Public trySend là API không chờ cho cả hàm thường;
Full/Closed trả outcome rõ và giữ/trả lại payload chưa commit cho caller.
Internal runtime symbol có thể snake_case; không re-export thành public API.
Send thất bại/cancel trước enqueue phải xác định chủ sở hữu pending message;
không mất giá trị Move hoặc enqueue hai lần.
Close phải xác định quyền đóng, drain messages, wake receivers/senders và
kết quả hết dữ liệu. Select đăng ký nhiều waiter, commit đúng một nhánh,
deregister losers; không tiêu thụ tin ở nhánh thua. Timer dùng monotonic clock.

## 6. Design Decisions

### D1 — Runtime separation: ràng buộc hiện hành

Compiler sở hữu state machine, typing, lifetime và lowering. Scheduler/executor/
worker/mailbox policy thuộc library, optional, thay thế được. Không đổi ràng
buộc này để làm implementation tiện hơn. Native async khác với một runtime
luôn được link vào mọi binary.

### D2 — Source surface: giữ baseline hiện hành

Giữ form §22–23 và runtime separation của ACTIVE SPEC. Câu trả lời người dùng
cho Q1 nhấn mạnh send/trySend, không cho phép suy ra removal của task/wait/
cancel/quiet/port/send/recv/select. Việc thêm library/executor không đòi đổi
cú pháp hoặc semantics cốt lõi. trySend là API, không là keyword mới.
Mọi thay đổi removal tương lai vẫn phải qua VIR-SPC-0026.

### D3 — Bounded port-full: CONFIRMED_USER

Bounded-full send phải suspend hợp tác trong async và không block OS thread.
Public API không chờ tên trySend(), camelCase; public API/keyword không dùng
snake_case. Internal runtime có thể dùng snake_case như port_try_send nếu
không được expose như public API. Không tuyên bố symbol minh họa đã tồn tại.
VIR-SPC-0028 ghi quyết định và tiêu chí; wording §23.6 cần reconciliation khi
SPEC được activate. API signatures/results/ownership cần hoàn tất trong Phase 0.

### D4 — Worker/executor model: CONFIRMED_USER

Không cố định một trong ba mô hình. Compiler/minimal runtime chỉ có primitive
và contract; library/executor được chọn tường minh quyết định worker model.
Single-thread async, multi-thread pool, actor/mailbox đều có đường mở rộng mà
không đổi core syntax/semantics. Cho phép nhiều compatible executors cùng tồn
tại và không tự thay behavior theo import order. Suspend/wake/port protocol
phải đủ tổng quát. Serial executor là reference đầu tiên, không là model duy nhất.
Actor, thread pool và work-stealing đều là library policies.

### D5 — Các ngữ nghĩa đã có và thiết kế chi tiết cần review

Giữ cooperative cancellation tại suspension, cancel task completed là no-op;
select chạy một arm và không tự cancel losers; quiet không có handle, lỗi
không lan truyền và cleanup vẫn chạy. Chưa tự thay thành structured child-task
cancellation khi parent ra khỏi scope.

Phase 0 cần chốt thêm trong thiết kế review: handle có bao nhiêu observer,
ai được lấy Move result, drop handle có hủy task không, direct async-call trả
future/handle gì, wait dùng trong async có bị cấm, executor selection khi thiếu/
trùng provider, tie-breaking/fairness của select, mã lỗi cancel/timeout/closed,
quiet shutdown deadline và nơi quan sát lỗi. Đây chưa phải API được phê duyệt.

Đề xuất an toàn để review: một owner lấy Move result; không giữ OS lock qua
suspension; task không được giải phóng khi còn wake registration; timer và
select losers không tự hủy task nền. Mọi API public mới tuân VIR-SPC-0020,
kiểm tra export/module thực tế, không sao chép snake_case legacy làm precedent.

## 7. Implementation Plan

### Phase 0 — Hoàn tất ABI và review contract đã chốt nguyên tắc

- Files/papers: VIR-ISS-0012, VIRC-ISS-0105, VIR-SPC-0028 và PLAN này;
  cùng các ACTIVE SPEC §22–23 và runtime separation đã dẫn.
- Đã ghi quyết định người dùng tại D2–D4 và VIR-SPC-0028; không hỏi lại các
  nguyên tắc đã chốt. Hoàn tất explicit multi-executor binding/capability,
  import-order independence và design details còn mở.
- Hoàn tất state/lifetime/error/close/shutdown decision ledger D5 và coroutine
  ABI. Language semantics thuộc VIR paper; ABI kỹ thuật compiler thuộc VIRC;
  stdlib execution policy thuộc STLB nếu cần tách.
- VIR-SPC-0028 đang REVIEW. Chuẩn bị revision đồng bộ §23.6 hai bản language
  SPEC khi activate, với version/history; không coi REVIEW tự ghi đè ACTIVE.
- Exit: policy nhất quán, SPEC cần thiết được review/activate đúng lifecycle,
  PLAN được duyệt. Chưa đạt thì không triển khai phase phụ thuộc.

### Phase 1 — Conformance harness và semantic analysis

- Files: `run_tests.sh`, `tests/spec_gap_contract/manifest.tsv`,
  `tests/memory_contract/`; parser concurrency/modifiers, semantic CFA/type/
  borrow modules dưới `compiler/src/`.
- Thêm fixtures có quan sát pending/resume, lỗi dùng suspension ngoài async,
  sai kiểu task/port và Move/borrow. Đăng ký bằng native manifests có metadata.
- Thay bài import ở nhóm 23 bằng port/worker contracts; chuyển legacy await
  ngoài main async thành negative, giữ provenance thay vì chứng nhận sai.
- Diagnostic được SPEC/catalog xác nhận, source location và không artifact;
  unsupported capability fail closed.
- Exit: tests phân biệt sync pass-through/no-op với implementation đúng;
  failure baseline phản ánh từng capability chưa có.

### Phase 2 — Coroutine transform và ABI

- Files: parser AST, semantic liveness/borrow; `lower/ast_to_mir/`,
  `ir/mir/`, `lower/lir_lower.vri`, `lower/lir_to_mc/` và canonical modules
  thực tế được xác định khi implementation.
- Sinh frame từ live-across-suspension values, state transitions/resume entry,
  typed completion/error, cleanup entry và wake binding theo SPEC.
- Bảo toàn nested control flow, early out, throw/revert/ensure và promotion.
- Không gán số pass, symbol ABI hoặc path file mới khi chưa kiểm tra registry.
- Exit: structural IR tests và executable serial resume tests O0–O3, không
  marker/no-op được tính là support.

### Phase 3 — Serial executor và task lifecycle

- Files: `stdlib/vir/async/async.vri`, `task_runtime.vri`, provider modules
  thực tế trong `stdlib/stdlib.vri`; migrate APIs theo decision Phase 0.
- Ready/pending/wake queue, wait/join result, cooperative cancel, root entry/
  executor selection, timer, quiet observation và shutdown.
- Lost/duplicate wake tests dùng barrier/controlled events, không chỉ sleep.
- Exit: ASYNC-003 và ASYNC-009 thành executable contracts; source không dùng
  async chứng minh không chứa executor/queue symbols.

### Phase 4 — Typed ports và select

- Files: `stdlib/vir/sync/port.vri`, `thread/select.vri`; parser/type/borrow
  và lowering các form §22–23 được giữ làm baseline; audit legacy port stubs.
- MPSC type/ownership, growth, bounded-send suspension, trySend không chờ,
  close/drain/cancel/timeout,
  select registration/commit/unregister và fairness theo policy được duyệt.
- Không dựa vào SPSC buffer để tuyên bố MPSC hoặc thread-safety.
- Exit: payload scalar/string/entity/nested graph; full/empty/wraparound/
  close/races; không drop/move nhầm khi operation chưa commit.

### Phase 5 — Nhiều executor và các worker libraries

- Files: `stdlib/vir/thread/thread.vri`, `pool.vri`, `worksteal.vri`,
  `actor.vri` cho actor-library milestone; các runtime context/arena provider thực tế.
- Tái dùng kết quả VIRC-ISS-0093/VIRC-PLN-0070 sau audit; adapter poll, exclusive
  task state, thread-safe wake, thread-local scratch, cancellation và join.
- Chọn migration/pinning theo lifetime contract; partial startup/unwind/stop.
- Serial reference ở phase trước; bổ sung pool/actor bằng library milestones
  riêng, giữ cùng compiler protocol. Kiểm tra hai compatible executors cùng
  process; binding tường minh, cross-executor capability/adapter, hoán đổi import
  không đổi semantics. Không coi pool/actor đã hoàn chỉnh chỉ vì serial pass.
- Exit: hai compatible executor instances cùng hoạt động với affiliation rõ;
  provider thứ hai chạy cùng core-contract suite. Milestone native workers phải
  chứng minh threads thật bằng thread IDs và overlap có barrier, không lấy
  speedup đơn lẻ làm bằng chứng parallelism/correctness. Actor/pool capability
  được qualified riêng, không ép mọi provider hỗ trợ OS-thread parallelism.

### Phase 6 — Target qualification, migration và closure

- Reference host: macos-arm64 để kiểm thử đầu tiên. Linux/Windows, ARM64/x86-64
  và target khác cần gate thực thi độc lập; đây là roadmap, chưa là support claim.
- Target không có threads có thể cung cấp serial capability theo policy; không
  tự dùng fake worker fallback. Chưa có provider phải reject ổn định.
- Sync bootstrap/generated outputs qua workflow canonical; cập nhật LSP/docs/
  registry và consumer migration.
- Compiler version bump và rebuilt --version theo VERSIONING.md khi hoàn tất
  ISSUE sửa compiler; không bump cho lần lập paper này.
- Exit: REPORT mapping AC, limitation và target evidence; validation trước close.

## 8. Compatibility

- Giữ source surface hiện tại; không có quyết định removal trong lần thiết kế này.
- Legacy synchronous async-call/await fixtures không là chuẩn semantics; lập
  consumer inventory và migration, không silently preserve fake async.
- Không cam kết ổn định ABI coroutine nội bộ trước khi SPEC được duyệt.
- New public API camelCase, exported, canonical Module IDs; thay alias cũ theo
  migration rõ ràng, không tạo wrapper chỉ để che implementation cũ.
- Worker inference hiện có phải giữ behavior/performance regression gates.

## 9. Migration

Inventory callers của module/symbol async/port/thread trước rename. Migration
trình bày theo từng form, chỉ đổi consumer sau khi replacement executable.
Cập nhật examples, LSP diagnostics/navigation và test category. Nếu có removal,
phải qua VIR-SPC-0026 và quyết định ngôn ngữ; PLAN không tự cho phép removal.

## 10. Validation Plan

Native runner/manifests với owner/target/opt metadata, O0–O3. Không dùng Python
verification harness khi native workflow đã có.

- Async: no-suspension, one/many await, await trong if/eif/else/when/for, early
  out, error, resume locals/aggregates, yield fairness, reentrancy/exclusive poll.
- Task: complete-before-wait, pending/wake race, repeat wake/cancel, cancellation
  trước enqueue/trong pending/sau completion, cancel-vs-complete race.
- Select/timer: ready arms đồng thời, nested selects, no-ready timeout,
  cancel-vs-timeout-vs-result, loser waiter deregistration, timer unregister.
- Multi-executor: hai executor cùng process, explicit root/child affinity,
  cross-executor wake/port/join theo capability, unsupported reject; import-order
  permutation không đổi binding/result/error/ownership.
- Quiet/cleanup: detached error observable, ensure đúng một lần, shutdown còn
  pending tasks, không join/cancel qua handle nonexistent.
- Port: zero/negative/overflow capacities, empty/full/wraparound, growth vượt
  64/1024, many producers, single consumer, per-producer FIFO, no loss/duplicates,
  closed/draining, failed send ownership, receive cancel không mất message.
- Memory: borrowed references qua mọi suspension bị kiểm tra; frame/graph
  escape, caller scope đã hết, worker scratch reuse, result/queued graph tồn tại,
  cleanup/RSS bounded dưới task churn và shutdown lặp lại.
- Worker: 1 và nhiều threads theo host/config, startup fail ở từng bước,
  pending wake khi shutdown, không poll đồng thời, pin/migrate đúng capability.
- Structural: state machine/frame layout theo ABI, không identity await hoặc
  no-op marker được tính pass; binary unused feature absence.
- Regression commands: `./run_tests.sh 22`, `23`, `27`, module/pass checks
  `./run_tests.sh 3`, rồi `min`/relevant full suites theo tác động.
- Mỗi backend execution gate ghi OS/arch/provider/flags thật; compile/assembly
  inspection không thay thế execution evidence.

## 11. Risks

- Lost wakeup/double poll: atomic state protocol, controlled race tests.
- Task/message dangling qua arena reset: graph ownership và frame region
  independent với poll scratch; kiểm tra nested graphs.
- Bounded send/close/cancel ambiguity: Phase 0 phải chốt trước khi code.
- Scope creep của policy/native boundary: ABI nhỏ, explicit provider capability,
  không đưa worker tree vào compiler.
- Busy polling/oversubscription: event wake/timer và worker budgets do library;
  không hard-code arbitrary language ceilings.
- Apparent portability: tách source/compile/execution qualification và reject
  unsupported; không suy từ host sang Windows/Linux/Wasm.
- Breaking consumers: inventory/migration/deprecation; giữ worker inference
  regressions đã có, không rewrite paper kết quả cũ để che thay đổi.

## 12. Rollback Strategy

Triển khai từng phase trên branch riêng theo workflow repo. Drain/cancel/join
theo policy rồi mới tháo runtime resources. Có thể chọn serial provider đã
qualified để rollback worker provider; không quay về silent identity await.
Backend capability mới có thể tắt bằng diagnostic rõ, giữ tests và evidence.
Không rollback bằng việc nới oracle hoặc đánh dấu toàn bộ concurrency PASS.

## 13. Exit Criteria

- [x] Ghi quyết định người dùng về send/trySend và extensible worker/executor;
  không tự suy ra removal source forms.
- [ ] Phase 0 ABI/lifecycle và SPEC activation/reconciliation hoàn tất.
- [ ] ABI/policy SPEC cần thiết được review; PLAN chuyển lifecycle theo thực tế.
- [ ] AC của VIRC-ISS-0105 được đánh giá từng mục bằng evidence.
- [ ] Group 22/23 chứa conformance tests thật; ASYNC-003/009 không còn BLOCKED.
- [ ] Native memory/module/pass và regressions liên quan đạt gate.
- [ ] Target support/capability rõ; no arbitrary hard ceilings; unused runtime absent.
- [ ] Compiler version gate và canonical/generated sync khi implementation xong.
- [ ] REPORT tồn tại; implementation issue chỉ chuyển VERIFYING/RESOLVED theo
  evidence, không đóng chỉ vì paper được viết.

## 14. Related Papers

VIRC-ISS-0105 và VIR-ISS-0012 được liên kết reciprocal trong metadata.
Các nguồn contract: VIR-SPC-0005, VIR-SPC-0007, VIR-SPC-0017/0018, VIR-SPC-0020,
VIR-SPC-0025/0026, VIR-SPC-0028 (REVIEW), STLB-SPC-0002. VIRC-ISS-0056 giữ rationale lịch sử;
VIRC-ISS-0093, VIRC-PLN-0070, VIRC-RPT-0096 là evidence worker hiện hữu,
không bị thay trạng thái bởi PLAN này.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-12 | Tạo DRAFT từ VIRC-ISS-0105 và liên kết VIR-ISS-0012; ghi audit source/test, architecture đề xuất, policy questions và phase gates; chưa phê duyệt implementation. |
| 2026-11-12 | Ghi quyết định người dùng: bounded send cooperative suspension, public trySend camelCase, worker model mở qua library, multiple compatible executors và import-order independence; chuyển REVIEW, liên kết VIR-SPC-0028 và giữ gate chi tiết ABI/activation. |
| 2026-11-19 | Linked VIRC-RPT-0116 |
| 2026-11-19 | Người dùng yêu cầu mở rộng bộ test: VIRC-RPT-0116 ghi 34 fixture, owner registrations, strict oracles và kết quả O0–O3. PLAN vẫn REVIEW; test progress không thay thế phase-0 ABI/activation, không phê duyệt hoặc giả định implementation/executor policy. |
| 2026-12-08 | Linked VIRC-RPT-0138 |
