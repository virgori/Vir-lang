---
id: "VIR-SPC-0028"
type: "SPEC"
domain: "VIR"
title: "Extensible concurrency executor and port policy contract"
status: "ACTIVE"
version: "1.2.0"
language: "vi"
spec_class: "CONTRACT"
created: "2026-11-12"
updated: "2026-12-03"
owners:
  - "VIR"
  - "VIRC"
  - "STLB"
components:
  - "async"
  - "executor-protocol"
  - "port"
  - "worker-policy"
  - "ownership"
aliases: []
related:
  issues:
    - "VIR-ISS-0012"
    - "VIRC-ISS-0105"
    - "VIR-ISS-0024"
    - "VIR-ISS-0025"
  plans:
    - "VIR-PLN-0016"
    - "VIRC-PLN-0092"
    - "VIR-PLN-0017"
  reports:
    - "VIR-RPT-0018"
supersedes: null
superseded_by: null
tags:
  - "concurrency"
  - "library-extensibility"
  - "cooperative-suspension"
  - "multiple-executors"
---

# VIR-SPC-0028 — Extensible concurrency executor and port policy contract

## 1. Purpose

Ghi nhận nguyên tắc người dùng chốt ngày 2026-11-12 cho async/task, port và
worker; thiết kế contract cho các thư viện concurrency có thể phát triển độc lập.
Compiler/runtime tối thiểu cung cấp primitive, type/lifetime safety và contract;
thư viện được chương trình lựa chọn tường minh quyết định execution policy.

Trạng thái ACTIVE: người dùng duyệt ranh giới compiler/library/framework ngày
2026-11-20. Hợp đồng semantics/capability này được đồng bộ với
VIR-SPC-0017/0018 v3.9.0 §1.2 và §23.6. Activation không phải bằng chứng
runtime đã triển khai; ABI/API cụ thể ở §2.9 vẫn phải có thiết kế và verification
trước khi công bố khả dụng.

Phạm vi là semantics và capability; không quy định symbol ABI, byte offsets,
type signatures của protocol, module API mới hoặc một thuật toán scheduler.
Những chi tiết đó phải được hoàn tất trước executable implementation theo
VIRC-PLN-0092. VIRC-ISS-0105 theo dõi triển khai và evidence.

## 2. Specification

### 2.1 Nguyên tắc được người dùng xác nhận

1. Compiler và minimal runtime MUST chỉ cung cấp primitive/contract cần thiết
   cho suspension, wake và an toàn; MUST NOT gắn worker với OS thread, pool,
   actor hoặc một scheduler bắt buộc.
2. Worker model MUST do library/executor mà chương trình chọn tường minh
   quyết định. Library có thể triển khai single-thread async, multi-thread pool
   hoặc actor/mailbox mà không đổi cú pháp/ngữ nghĩa cốt lõi.
3. Nhiều executor MAY cùng tồn tại nếu tương thích. Thêm/import provider
   MUST NOT tự thay executor hoặc semantics của code đã được bind.
4. Giai đoạn đầu MAY cung cấp serial executor làm reference. Sự tồn tại của
   reference executor MUST NOT biến serial execution thành worker model duy nhất.
5. Khi bounded port đầy, send trong async MUST cooperative-suspend tác vụ;
   MUST NOT block OS thread để chờ queue capacity.
6. Public API gửi không chờ MUST tên `trySend`, theo camelCase. Public API,
   public fields/parameters và keyword mới MUST NOT dùng snake_case.
7. Runtime/internal ABI MAY giữ snake_case, ví dụ `port_try_send`, nếu thực sự
   là internal symbol; MUST NOT re-export nó như public Vir API.
   Ví dụ này là tên minh họa được người dùng cho phép, không phải symbol đã có.

### 2.2 Language/compiler/library boundary

Language sở hữu semantics của async, ownership và suspension. Compiler biến
async body thành state machine và giữ locals sống qua suspension, completion,
error và cleanup. Minimal runtime protocol hỗ trợ thực thi primitives đó;
library sở hữu ready queues, scheduler, event reactor, worker creation và policy.

Giữ bề mặt async/task/port hiện hành làm baseline tương thích. Không có quyết
định nào trong trao đổi này cho phép bỏ `task`, `wait`, `cancel`, `quiet`,
`port`, `send`, `recv` hoặc `select`. `trySend` là API, không là keyword mới.
Library Policy classification trong VIR-SPC-0025 không đồng nghĩa form đã retired.

Không dùng concurrency thì binary MUST không mang theo scheduler, worker pool
hoặc mailbox bắt buộc, theo VIR-SPC-0007. Thêm provider không được thay compiler
thành một implementation riêng của scheduler đó.

### 2.3 Explicit binding và nhiều executor

- Một task MUST có executor affiliation xác định khi được lên lịch.
- Root task MUST được bind bằng cấu hình hoặc entry/library operation tường
  minh. Child task có thể kế thừa affiliation từ task cha đã bind; việc kế thừa
  này phải được protocol quy định và không phụ thuộc import order.
- Không tự chọn provider theo module được import cuối/đầu, static initializer
  thay global default, tên keyword hay thứ tự linker.
- Hai compatible executors MUST có thể cùng chạy task trong một process. Không
  từ chối chỉ vì có hai provider; chỉ từ chối binding mơ hồ/không tương thích.
- Thiếu binding hoặc capability MUST có lỗi rõ trước khi thao tác không an
  toàn xảy ra; không ngầm fallback thành synchronous execution.
- Executor tương thích nghĩa là tuân ABI/version/capability, ownership,
  wake/completion và lifetime của operation chung. Không chỉ trùng tên type.
- Wait, wake và port operation xuyên executor MUST dùng capability hoặc adapter
  được chọn tường minh. Nếu chưa hỗ trợ, phải reject rõ; không treo vô hạn,
  không tự chuyển task sang executor khác.
- Port sender đánh thức đúng receiver/waiter affiliation. Không dùng một
  global-current-executor để suy đoán nơi task khác thuộc về.
- Thay executor có thể thay performance, interleaving và scheduling policy
  đã công bố; MUST NOT đổi typing, ownership, số lần completion hoặc semantics
  của send/recv/cancel.

Cú pháp/API để bind executor chưa được bài này đặt tên. Đây là yêu cầu protocol,
không phải khai báo rằng một API chưa có đã khả dụng.

### 2.4 Suspension và wake protocol

Generated coroutine phải có frame/state sống đủ lâu và poll/resume boundary
trung lập executor. Một lần poll MAY tạo pending hoặc terminal completion;
pending MUST trả quyền điều khiển, không chạy tiếp thân đồng bộ tới cuối.

Một frame MUST NOT bị poll đồng thời. Wake từ bất kỳ executor/thread nào được
capability cho phép phải tránh lost wakeup khi đăng ký/chuyển pending; duplicate
wake không được nhân đôi body execution. Late wake sau completion/cancel MUST
không dereference frame đã giải phóng.

Task, waiter và waker có ownership/deregistration rõ. Hoàn tất, cancel và
timeout tranh chấp phải có một outcome commit; cleanup diễn ra đúng một lần.
Không biến mọi wake thành poll sau khi frame đã terminal.

Reference executor cần deterministic hooks cho test. Protocol không bắt mọi
executor dùng chung ready-queue algorithm, fairness tie-break hoặc OS primitive.

### 2.5 Bounded send và API trySend

Send có thể suspend MUST chạy trong ngữ cảnh async. Khi queue đầy:

1. Giữ payload trong operation state có lifetime hợp lệ.
2. Đăng ký chờ chỗ trống mà không mất wake giữa lần kiểm tra và đăng ký.
3. Trả quyền cho executor; không spin hoặc block OS thread để đợi consumer.
4. Resume khi có capacity, khi cancel/timeout hoặc port close.
5. Chỉ commit enqueue một lần; chỉ sau commit mới chuyển message ownership
   cho queue. Pending payload thuộc operation frame và không thể dùng alias
   trái phép từ caller.

Code đồng bộ cần thao tác không chờ dùng public `trySend()`. API này MUST:

- Trả ngay kết quả thử enqueue, không đợi queue capacity và không cooperative-
  suspend caller.
- Phân biệt gửi thành công, queue đầy và port đóng; lỗi cấp phát/resource
  không được giả thành thành công. Exact result type/signature thuộc ABI/API
  review, chưa được đặt tên trong bài này.
- Khi enqueue thất bại, caller vẫn sở hữu hoặc nhận lại đầy đủ payload Move;
  không âm thầm drop message, shallow-copy graph hoặc invalidate giá trị mà
  không có đường thu hồi.
- Không yêu cầu async context và không biến thành blocking send khi bị gọi
  từ hàm thường.
- Công bố synchronization/contention behavior; không hứa lock-free/wait-free
  khi chưa có thuật toán và evidence. Không che thao tác chờ capacity bên trong
  mutex, sleep hoặc retry loop.

Hủy operation trước enqueue phải thu hồi pending payload/registrations an toàn;
điều đó không tự khôi phục tên binding caller đã move. Đường lỗi/cancel mang
payload trở lại hay cleanup nó phải được result/cleanup contract quy định rõ.

Unbounded port vẫn tăng trưởng theo resource/configuration, không là vô hạn
RAM được bảo đảm. Resource failure phải có outcome rõ. Không sử dụng capacity
64 hoặc default buffer khác như một trần ngôn ngữ.

### 2.6 Port capability, ownership và ordering

Typed MPSC với một consumer owner là baseline §23. Copy payload được copy;
Move payload chuyển complete owned graph. FIFO được bảo đảm trong thứ tự gửi
của từng producer; không suy diễn một total order tất định giữa producers
đang race trên nhiều worker.

Provider port phải công bố capability dùng trong cùng executor, xuyên executor,
hoặc xuyên OS thread. Safety trong cooperative async không tự suy ra thread-
safety. Cross-thread operation cần synchronization/memory-order và lifetime
hợp lệ; không bắt mọi local-only provider trả chi phí cross-thread.

Close phải chặn commit mới theo policy rõ, drain message đã commit, đánh thức
waiters và trả outcome đóng khi hết dữ liệu. Không mất tin đã commit do một
select loser hoặc receiver cancellation. Retry wake không được lấy hai lần
cùng một message. Module visibility/export vẫn theo module SPEC hiện hành.

### 2.7 Worker extensibility

Core MUST NOT đồng nhất task với thread hoặc worker với actor. Các library
single-thread, pool và actor đều triển khai cùng suspension/ownership contract.

Multi-thread provider phải bảo đảm exclusive poll và thread-safe wake.
Nếu frame/payload không thể chuyển thread an toàn, provider phải pin task hoặc
reject operation vượt capability; không tự hứa mọi task migratable.

Actor mailbox, supervision, work-stealing, worker count và affinity thuộc
library policy. Không cần thay syntax để thêm các mô hình đó. Không bắt actor
là ABI frame hoặc bắt mỗi task có mailbox riêng.

Một serial executor là reference implementation đủ cho milestone đầu; milestones
đa executor và các provider khác cần evidence riêng. Không coi serial pass là
chứng minh đa luồng hoặc actor đã được hỗ trợ.

### 2.8 Frame, arena và external resources

Frame, pending payload và result sống theo task/operation, không theo worker
scratch hiện tại. Suspend không reset vùng memory còn sống của task.
Owned graph chuyển task/port/receiver phải được promote/transfer đầy đủ.

Borrow barrier áp dụng cho mọi điểm suspend được language cho phép: await,
await pass, recv, select và bounded send. Không chỉ quét node AwaitExpr rồi
bỏ sót những form khác.

Trên OS workers, không dùng unsynchronized shared allocator như một allocator
thread-safe ngầm. Có thể dùng per-task region, per-worker scratch hoặc provider
khác theo contract, nhưng arena model không bị gắn cứng với một pool.

Memory reset không đóng OS resources; ensure/revert/cleanup của tác vụ phải
chạy đúng policy ở completion/error/cancel/shutdown. Late wake/foreign callback
không được tồn tại như raw pointer tới region đã reset.

JIT relocation/OSR nếu được chọn còn phải tuân VIR-SPC-0005 §2.4 và
VIR-SPC-0001/0002/0003 §8. Suspended frames, pending payload/results, wake
registrations và foreign callbacks thuộc affected-root/dependency accounting.
Chỉ dừng runnable threads không đủ chứng minh dữ liệu tác vụ an toàn.

Task pinning vào worker/thread (§2.7) khác object pinning chống relocation.
Cả hai không tự kéo dài borrow/owner lifetime. OSR phải preserve task affiliation,
suspend/resume/error/cancel continuation và ensure/revert/cleanup đúng một lần;
không tự poll lại task hoặc phát lại committed send/select effects. Frame/
foreign state không có maps đầy đủ phải hoãn/từ chối transition.

Compiler-host compile/JIT workers là service riêng theo VIR-SPC-0007 §2.1;
không tự bind application executor hoặc nhập execution threads vào compile pool.

### 2.9 Lifecycle tương thích và thiết kế còn phải hoàn tất

Giữ contract hiện có: cancel là cooperative, task đã terminal không bị cancel
lại; select commit một arm, losers không tự cancel; quiet không có handle và
lỗi không lan truyền, nhưng cleanup vẫn chạy.

Trước khi triển khai ABI phải chốt bằng design review:

- Ai sở hữu frame/handle, số observer, quyền lấy Move result; drop handle.
- Kết quả direct async-call, cách sync wait drive đúng executor, tránh nested
  wait deadlock; shutdown/deadline và nơi quan sát lỗi quiet.
- Concrete ABI/version negotiation, wake token reuse và resource sizing.
- Exact port result types, cancel-before-enqueue outcome và error diagnostics.
- Capability/adapters để cross-executor wake/port/join hoạt động hoặc reject.
- Fairness/tie-breaking công bố bởi provider, không nhập nhằng với semantics.
- Exact treatment/migration của source send đồng bộ hiện hữu nếu operation
  có thể suspend; không tự sửa mọi form chỉ vì implementation thuận tiện.

Đây là chi tiết thiết kế cần review, không phủ nhận các nguyên tắc người dùng
đã chốt và không yêu cầu hỏi lại cùng một lựa chọn worker model.

### 2.10 Conformance gates

- Serial pending/resume thật; locals/control flow/cleanup qua nhiều suspension.
- Same core-contract suite trên ít nhất hai provider implementations khi
  tuyên bố extensibility; không cần mọi provider có cùng worker policy.
- Hai executor cùng tồn tại, task affiliation đúng, missing/ambiguous binding
  reject, cross-executor operation theo capability.
- Hoán đổi thứ tự import của các provider độc lập giữ binding và semantics;
  không tự chọn executor, không đổi result/error/ownership.
- Full port làm task pending nhưng task khác trên cùng OS thread vẫn tiến lên;
  trySend trả Full ngay với payload còn hợp lệ.
- FIFO mỗi producer, no loss/duplicate, close/drain, wake-before/after-register,
  cancellation/select/timeout races và cleanup đúng một lần.
- Growth vượt default capacity; O0–O3; positive và negative ownership cases.
- Binary không dùng concurrency không mang runtime bắt buộc.
- Target/provider nào chỉ compile-check phải ghi rõ; không nâng thành execution
  qualification hoặc multi-thread support.

## 3. Compatibility

VIR-SPC-0017/0018 v3.9.0 §23.6 đã phân biệt cooperative task suspension với
OS-thread blocking: bounded-full send suspend tác vụ async, không block OS
thread để đợi capacity. Contract này ưu tiên hơn wording cũ “sender tiếp tục
ngay” và không cho phép biến implementation đồng bộ cũ thành bằng chứng
conformance. Consumer/compiler chưa đạt phải ghi rõ limitation và reject
capability chưa hỗ trợ; conformance gates ở §2.10 vẫn bắt buộc.

Không tự retire keyword theo ví dụ migration trong VIR-SPC-0026. Public
trySend là API contract mục tiêu, chưa tuyên bố export/module implementation.
Internal snake_case không tạo ngoại lệ cho public API.

VIR-ISS-0012 còn cả UI/graphics ngoài phạm vi; ghi nhận quyết định concurrency
không tự đóng toàn bộ ISSUE đó. VIRC-ISS-0056 giữ REJECTED để bảo toàn lịch sử.
VIRC-ISS-0093 về CPU inference workers giữ kết quả cũ, không được coi là
generic concurrency contract hoàn tất.

## 4. Revision History

| Date | Version | Change |
|---|---|---|
| 2026-11-20 | 1.1.0 | Kích hoạt semantics/capability theo phê duyệt người dùng; đồng bộ language SPEC v3.9.0, phân biệt activation với concrete ABI/API và runtime qualification còn mở. |
| 2026-11-12 | 1.0.0 | Tạo REVIEW contract từ quyết định người dùng: bounded send cooperative suspension, public trySend camelCase, worker policy mở qua library, multiple compatible executors và import-order independence; ghi gate ABI/activation còn lại. |
| 2026-12-03 | 1.2.0 | VIR-ISS-0024/0025: qualified opt-in JIT relocation/OSR for suspended frames/payloads/callbacks, distinguished task affinity from object pinning, preserved exactly-once continuation/cleanup and compiler-host/application-executor separation. |
