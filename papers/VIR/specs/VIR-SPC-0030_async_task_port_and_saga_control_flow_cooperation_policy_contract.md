---
id: "VIR-SPC-0030"
type: "SPEC"
domain: "VIR"
title: "Async task port and Saga control flow cooperation policy contract"
status: "ACTIVE"
version: "1.0.0"
language: "vi"
spec_class: "CONTRACT"
aliases: []
created: "2026-12-24"
updated: "2026-12-24"
owners:
  - "VIR"
  - "VIRC"
  - "STLB"
components:
  - "saga-compensation"
  - "async"
  - "task"
  - "port"
  - "memory-model"
  - "borrow-checker"
  - "executor-protocol"
related:
  issues:
    - "VIRC-ISS-0205"
  plans: []
  reports: []
supersedes: null
superseded_by: null
tags:
  - "saga"
  - "async"
  - "task"
  - "port"
  - "timeout"
  - "isolate"
  - "memory-safety"
  - "multithreading"
  - "compile-speed"
---

# VIR-SPC-0030 — Async task port and Saga control flow cooperation policy contract

## 1. Purpose

Đặc tả này thiết lập hợp đồng chính sách chuẩn tắc (normative policy contract) cho sự hợp tác giữa luồng điều khiển bù trừ **Saga** (`try`, `revert`, `retry`, `rethrow`, `ensure`, `try(isolate:)`, `try(timeout:)`, `emit`, `erx` — `VIR-SPC-0017`/`0018` §13.7) với hệ thống đồng thời không ngăn xếp **`async` / `task` / `port` / `select`** (`VIR-SPC-0028`, `VIRC-SPC-0010`), đồng thời tuân thủ tuyệt đối kiến trúc quản lý bộ nhớ vùng **`VIR-SPC-0005`** và hợp đồng chống thoát con trỏ thô sub-arena **`VIR-SPC-0029`**.

Mọi cơ chế thực thi hợp đồng này BẮT BUỘC thỏa mãn đồng thời bốn trụ cột:

1. **Bảo toàn bất biến bộ nhớ (`Memory Invariant Preservation`):** Không làm hỏng thread-local bump arena khi tác vụ tạm dừng hoặc di trú giữa các worker OS thread (work-stealing), không rò rỉ vùng nhớ qua vòng lặp `retry`, không sinh double-ownership hoặc dangling pointer.
2. **Tối ưu đa luồng (`Multithreaded Scalability`):** Không dùng khóa toàn cục (zero global lock), không dùng tín hiệu hệ điều hành (`SIGALRM`) hay luồng canh giờ ngầm; mọi trạng thái hạn chót (deadline), snapshot và bù trừ đều gắn cục bộ vào frame tác vụ và executor đã bind.
3. **Tốc độ biên dịch tuyến tính (`Linear Compile-Time Budget`):** Phân tích tĩnh và hạ tầng hạ cấp AST → Typed HIR → MIR → LIR chạy trong thời gian $O(N)$ một lượt duyệt (single-pass sizing), không sinh bùng nổ tổ hợp CFG và không áp đặt bất kỳ trần cố định tùy tiện nào lên độ sâu lồng nhau.
4. **An toàn đóng khi lỗi (`Fail-Closed Safety`):** Mọi tổ hợp có nguy cơ vi phạm quyền sở hữu, vòng đời arena hoặc đua tranh trạng thái giữa `timeout` / `cancel` / `port` đều phải bị chặn tĩnh ở thời điểm biên dịch hoặc chốt đơn định (single-outcome commit) ở thời điểm chạy.

> **Lưu ý hiệu lực:** Trạng thái `ACTIVE` xác lập chuẩn ngôn ngữ và giao thức bắt buộc cho trình biên dịch cùng thư viện executor. Việc kích hoạt đặc tả này không tuyên bố rằng compiler hiện hành đã hoàn tất mọi mục runtime; tiến độ triển khai và kiểm chứng thực thi được theo dõi trực tiếp tại `VIRC-ISS-0205`.

---

## 2. Specification

### 2.1 Ranh giới bộ nhớ giữa Worker Bump Arena, `CoroFrame` và Saga Scope

1. **Phân tách tuyệt đối Worker Scratch Arena và Task-Owned State:**
   - Trên mô hình đa luồng (`MULTI_THREAD` executor theo `VIR-SPC-0028` §2.7), thanh ghi vùng nhớ nhanh của luồng (`x28` trên ARM64, `r15` trên x86-64) trỏ tới **bump arena cục bộ của OS worker thread** chỉ hợp lệ trong phạm vi **một bước `poll` đồng bộ không gián đoạn** (giữa hai điểm tạm dừng).
   - `CoroFrame` của `async func` và hàng đợi của `port` có vòng đời gắn với tác vụ/kênh truyền thông, độc lập với worker thread đang chạy bước `poll` hiện tại.
2. **Cấm ranh giới `arena:` tường minh cắt ngang điểm tạm dừng (`Suspension-Across-Arena Prohibition`):**
   - Một khối `arena: ... end` hoặc `arena(capacity: N): ... end` **MUST NOT** chứa bất kỳ điểm tạm dừng hợp tác nào (`await`, `await pass`, `recv`, `select`, hoặc `send` có thể tạm dừng trên bounded `port`).
   - Lý do chuẩn tắc: nếu tác vụ lưu watermark của Worker A, tạm dừng rồi có tác vụ khác cấp phát trên Worker A (hoặc tác vụ bị work-stealing chuyển sang Worker B) trước khi chạy `MIR_MEM_RESET`, watermark sẽ phá hỏng bộ nhớ của worker. Trình biên dịch **MUST** từ chối tĩnh tổ hợp này bằng chẩn đoán dòng `E5xxx`.
3. **Thăng cấp đồ thị sở hữu (`Graph Promotion`) trước điểm tạm dừng và `port`:**
   - Mọi giá trị kiểu `Move` (`string`, `array`, `entity`, `dict` không dính con trỏ thô theo `VIR-SPC-0029`) còn sống qua một điểm tạm dừng (được spill vào `CoroFrame`) hoặc được truyền qua `send` / `trySend` / kết quả `out` của `async func` **MUST** được cấp phát hoặc thăng cấp toàn bộ đồ thị (`MIR_MEM_PROMOTE` / vùng nhớ bền vững của task) **trước khi** bước `poll` trả `POLL_PENDING` hoặc kết thúc.
   - Con trỏ thô (`ptr`) trỏ vào sub-arena hoặc địa chỉ biến cục bộ (`&local`) tuân thủ nghiêm ngặt `VIR-SPC-0029` Rule 1: **MUST NOT** được lưu vào slot sống qua điểm tạm dừng hoặc gửi qua `port`.
4. **Thu hồi vùng nhớ cục bộ khi chuyển sang `revert` và `retry`:**
   - Khi bắt đầu mỗi lần thử của khối `try:`, độ sâu vùng nhớ từ vựng hiện tại $d_{\text{try}}$ được ghi nhận.
   - Khi xảy ra lỗi (`throw`, lỗi từ lời gọi con, `port` đóng, hoặc `try(timeout:)` hết hạn), mọi sub-arena con mở bên trong thân `try` ($d > d_{\text{try}}$) chưa thoát **MUST** được tháo dỡ (`MIR_MEM_RESET` về $d_{\text{try}}$, sau khi đã thăng cấp giá trị lỗi hợp lệ nếu có) **trước khi** nhảy vào nhánh `revert` cục bộ.
   - Trong vòng lặp `retry` đồng bộ không có điểm tạm dừng, các cấp phát tạm không thoát bên trong mỗi lượt thử **SHOULD** được thu hồi theo ranh giới lượt thử ($O(1)$ watermark reset) để vòng `retry` dài hạn không làm phình bộ nhớ tuyến tính theo số lần thử lại.

### 2.2 Hợp đồng Ownership cho `try(isolate: [...])` và Rào cản Borrow

1. **Quy tắc kiểu dữ liệu trong `try(isolate: [...])` (`Copy-Only Snapshot Invariant`):**
   - `try(isolate: [x, y])` chỉ chấp nhận các biến cục bộ thuộc nhóm kiểu **`Copy`** thuần túy (`int`, `i8`–`i64`, `u8`–`u64`, `float`, `f32`, `f64`, `bool`, và `enum` không mang trường `Move`/con trỏ thô) và không phải biến `atomic`.
   - Đưa một biến kiểu **`Move`** (`string`, `array`, `entity`, `dict`) hoặc biến mang **`ptr` / aggregate dính `ptr`** (`VIR-SPC-0029`) vào danh sách `isolate` **MUST** bị trình biên dịch từ chối tĩnh (fail-closed):
     - Sao chép nông (shallow-copy) header của một giá trị `Move` để khôi phục khi `retry` sẽ tạo hai chủ sở hữu cùng trỏ tới một vùng nhớ (vi phạm `VIR-SPC-0017` §4.8 Rule 1 & Rule 6, gây use-after-move hoặc double-drop nếu thân `try` đã tiêu thụ/di chuyển biến đó).
     - Sao chép sâu tự động (implicit deep-clone) bị cấm vì che giấu chi phí cấp phát $O(M)$ tại mỗi khối `try`. Với dữ liệu `Move`, người lập trình phải khôi phục tường minh trong khối `revert`.
2. **Bảo toàn Snapshot qua điểm tạm dừng `async`:**
   - Trong `async func`, mỗi biến trong `try(isolate: [x])` **MUST** có **hai vị trí độc lập** trong `CoroFrame`:
     1. Slot chính của biến `x` giữ giá trị làm việc hiện hành (`workingValue`) xuyên suốt các điểm tạm dừng trong thân `try` và khả kiến trong khối `revert`.
     2. Một **slot snapshot chuyên biệt** giữ giá trị gốc trước khi vào `try` (`snapshotValue`), được ghi một lần khi vào `try` và tuyệt đối không bị `coro_spill_all_locals` ghi đè tại `await`, `send`, `recv` hay `select`.
   - Khi thực thi `retry`, trình hạ cấp nạp lại `workingValue` từ `snapshotValue` trước khi bắt đầu lượt thử mới. Khi `try` hoàn tất bình thường hoặc thoát qua `rethrow`, `snapshotValue` hết hiệu lực.
3. **Rào cản mượn (`Borrow Barrier`) qua Suspension và `retry`:**
   - Không một khoản mượn chia sẻ (`&T`) hay mượn độc quyền (`&mut T`) nào được phép sống vắt qua:
     - bất kỳ điểm tạm dừng nào (`await`, `await pass`, `recv`, `select`, bounded `send`), hoặc
     - cạnh nhảy quay lui của `retry` (từ `revert` quay lại đầu `try`), hoặc
     - biên thoát `rethrow` ra phạm vi ngoài.
   - Pass kiểm tra mượn (`Pass 8`) **MUST** kiểm tra đồng nhất các biên này và báo lỗi tĩnh `E5xxx`.

### 2.3 Phân tầng Hạn chót (`Hierarchical Deadline Stacking`) Không Khóa Toàn Cục

1. **Nguyên tắc không khóa, không luồng ngầm:**
   - `try(timeout: duration):` **MUST NOT** khởi tạo luồng canh giờ riêng, không đăng ký tín hiệu OS (`SIGALRM` / timer interrupt bất đồng bộ làm gãy bất biến thanh ghi/arena), và không tranh chấp khóa toàn cục.
   - Nguồn thời gian phải là đồng hồ đơn điệu:
     - Trong `async func`: gọi qua `NOW_NS` trên `ExecutorVTable` đã bind (`VIRC-SPC-0010` §2.4, không phụ thuộc global scheduler). Nếu executor đã bind không khai báo năng lực thời gian (`CAPS` thiếu `TIMERS` hoặc `NOW_NS == 0`) khi gặp `timeout > 0`, tác vụ chuyển ngay sang lỗi cấu hình rõ ràng thay vì treo vô hạn.
     - Trong hàm đồng bộ (`func`): đọc đồng hồ đơn điệu của hệ điều hành thông qua primitive runtime nội bộ không dùng libc.
2. **Ngăn xếp hạn chót $O(1)$ không đụng độ `CoroFrame.DEADLINE_NS` (`+104`):**
   - Trường `DEADLINE_NS` ở offset `+104` của `CoroFrame` được định nghĩa chuẩn tắc là **hạn chót sớm nhất đang hoạt động** (`effectiveDeadlineNs`) mà executor dùng để đánh thức coroutine, với `0` nghĩa là không có hạn chót.
   - Định nghĩa hàm kết hợp hạn chót:
     $$\text{minDeadline}(a, b) = \begin{cases} b & \text{nếu } a = 0 \\ a & \text{nếu } b = 0 \\ \min(a, b) & \text{nếu } a > 0 \land b > 0 \end{cases}$$
   - Khi vào một khối `try(timeout: T)` với $T > 0$ trong `async func`:
     1. Đọc `prevDeadlineNs` hiện tại từ `frame[+104]` và lưu vào **slot frame riêng** của khối `try` đó (`savedOuterDeadlineSlot`), đồng thời lưu `tryDeadlineNs = nowNs + durationToNs(T)` vào `myTryDeadlineSlot`.
     2. Ghi `frame[+104] = minDeadline(prevDeadlineNs, tryDeadlineNs)`.
     3. Khi thoát khối `try` (dù hoàn tất bình thường, vào `revert`, hay `rethrow`), trình hạ cấp **MUST** khôi phục `frame[+104] = prevDeadlineNs`. Nếu khối `revert` thực thi `retry`, hạn chót cho lượt thử lại được tính mới từ thời điểm `retry` theo đúng đặc tả `try(timeout: T)` của từng lượt thử.
   - Mọi thao tác con có hạn chót riêng như `select(timeout: S)` hoặc `recv(port, timeout: S)` **MUST** đọc `outerDl = frame[+104]` vào slot tạm của chính thao tác đó, đặt `frame[+104] = minDeadline(outerDl, opDeadlineNs)` trước khi tạm dừng, và **khôi phục `frame[+104] = outerDl`** ngay khi thức dậy — **MUST NOT** ghi đè cứng `0` vào `frame[+104]`.
3. **Điểm kiểm tra hạn chót trong hàm đồng bộ (`Synchronous Poll Points`):**
   - Với `T <= 0`: nhảy ngay vào `revert` cục bộ với `erx = 2` mà không chạy thân `try` và không tốn syscall đọc đồng hồ.
   - Với `T > 0` trong hàm đồng bộ: trình biên dịch chỉ chèn kiểm tra `nowNs >= tryDeadlineNs` tại:
     1. cạnh quay lui của vòng lặp (`when`, `for`, `loop`) nằm từ vựng bên trong thân `try(timeout:)`, và
     2. ngay sau các lời gọi hàm không được inline nằm trong thân `try(timeout:)` (trước hoặc song hành với kiểm tra kênh lỗi).
   - Các khối lệnh tính toán thẳng không nhánh lặp và mọi vòng lặp nằm ngoài `try(timeout:)` chịu **chi phí bằng 0** (giữ nguyên khả năng vector hóa SIMD).

### 2.4 Giao thức Cam kết Đơn định (`Single-Outcome Commit`) giữa `Port` / `Select` và `Timeout`

Khi một coroutine đang tạm dừng tại `recv`, bounded `send`, `select` hoặc `await` bên trong `try(timeout:)` trên executor đa luồng, sự kiện hoàn tất trên worker khác có thể đua tranh (race) với thời điểm hết hạn `tryDeadlineNs`:

1. **Không làm mất hoặc nhân đôi thông điệp `port` (`Zero Message Loss / Duplication`):**
   - Dưới khóa/chốt nguyên tử của `port` (`VIR-SPC-0028` §2.5–§2.6):
     - Nếu `recv` kiểm tra thấy hàng đợi đã có thông điệp sẵn sàng tại lượt poll khi thức dậy trước khi hủy đăng ký, hoặc thông điệp đã được pop, thao tác `recv` commit thành công (không vứt bỏ thông điệp đã lấy khỏi FIFO).
     - Ngược lại, nếu hàng đợi rỗng (với `recv`) hoặc vẫn đầy (với bounded `send`) và `nowNs >= tryDeadlineNs`: coroutine **MUST** gỡ bỏ đăng ký `RECV_WAITER` / `SEND_WAITER` của chính mình dưới chốt đồng bộ của `port`, nhả chốt, khôi phục `frame[+104]`, gán `erx = 2` và nhảy tới nhánh `revert` cục bộ gần nhất có hạn chót đã hết.
     - Nếu cả hạn chót riêng của `select(timeout: S)` (có nhánh `timeout` trong `select`) và `try(timeout: T)` bên ngoài cùng hết hạn: hạn chót nào nhỏ hơn hoặc gắn với thao tác trong cùng sẽ quyết định nhánh xử lý trước; nếu `nowNs >= tryDeadlineNs` sau khi thoát `select`, điểm kiểm tra kế tiếp của `try` sẽ chuyển ngay vào `revert` với `erx = 2`.
2. **Dọn dẹp `CHILD_FRAME` khi `await` trực tiếp bị `try(timeout:)` cắt ngang:**
   - Nếu `try(timeout:)` hết hạn trong lúc coroutine cha đang tạm dừng `await` trực tiếp một frame con (`frame[+80] = CHILD_FRAME`):
     1. Cha đặt cờ hủy hợp tác `CORO_FLAG_CANCEL` (atomic OR) lên `CHILD_FRAME`.
     2. Cha gỡ liên kết `WAITER_FRAME` trên `CHILD_FRAME` (atomic CAS về `0` nếu đang trỏ tới cha) và xóa `frame[+80] = 0`, đánh thức `CHILD_FRAME` để con tự chạy `ensure` và kết thúc độc lập.
     3. Cha gán `erx = 2` và chuyển vào `revert` cục bộ.
   - Quy tắc này bảo đảm `CHILD_FRAME` đang chạy trên worker khác **không bao giờ** đọc hay đánh thức nhầm một con trỏ `WAITER_FRAME` đã chuyển sang trạng thái khác hoặc đã giải phóng.

### 2.5 Phân tách giữa Bù trừ Lỗi (`revert`) và Hủy Tác vụ Hợp tác (`cancel`)

Để ngăn chặn vòng lặp `retry` bất tận biến tác vụ bị hủy thành tác vụ ma (un-cancellable zombie task) mà vẫn giữ nguyên tính toàn vẹn tài nguyên:

1. **Lỗi nghiệp vụ / lỗi hạ tầng cục bộ (`throw`, lỗi hàm con, `port` đóng `erx = 100`, hết hạn `try(timeout:)` `erx = 2`):**
   - Đi vào `revert` cục bộ của `try:` bao quanh gần nhất.
   - Cho phép bù trừ theo tầng (Saga), thử lại bằng `retry`, hoặc leo thang bằng `rethrow` lên `revert` cấp bao ngoài / cấp hàm, sau đó luôn chạy `ensure` trước khi thoát hàm.
2. **Tín hiệu hủy hợp tác từ bên ngoài lên chính tác vụ đang chạy (`cancel handle` → `CORO_FLAG_CANCEL`, `erx = 99`):**
   - Là tín hiệu **thu hồi một chiều không thử lại** (`terminal non-retryable teardown`).
   - Khi được phát hiện tại điểm tạm dừng (`coro_emit_cancel_check`), coroutine **bỏ qua** các nhánh `revert` cục bộ (nơi có thể chứa `retry` hoặc logic nghiệp vụ bất đồng bộ mới), tháo dỡ các watermark vùng nhớ hoạt động, và nhảy thẳng tới chuỗi dọn dẹp **`ensure`** (chạy đúng một lần, nơi `erx == 99` khả kiến để đóng socket/file/lock hoặc hủy các task con), sau đó kết thúc với `CORO_STATUS_CANCELLED` (`POLL_CANCELLED`).
3. **Chính sách đối với `task` độc lập được spawn bên trong `try`:**
   - Khác với biểu thức `await childAsync()` gắn trực tiếp vào `CHILD_FRAME`, một tác vụ được spawn tường minh thành handle (`let worker = task compute()`) tuân thủ `VIR-SPC-0028` §2.9: trình biên dịch **MUST NOT** âm thầm chèn lệnh hủy ngầm lên `worker` khi thoát khối `try`.
   - Nếu ứng dụng muốn cấu trúc hóa vòng đời của `worker` theo mô hình Saga hoặc khi chính tác vụ cha bị hủy, người lập trình khai báo `worker` trước `try` và gọi `cancel worker` tường minh trong `revert` (cho nhánh lỗi/timeout) và/hoặc `ensure` (cho cả nhánh `cancel`).

```vir
async func replicateChunk(endpoint: string, payload: int) -> int:
    var
        retriesLeft = 3
        stagedStep = 0
        helperTask = 0

    try(timeout: 200, isolate: [stagedStep]):
        stagedStep = 1
        helperTask = task sendReplica(endpoint, payload)
        let ack = await helperTask
        out ack
    revert
        if helperTask != 0 do
            cancel helperTask
            helperTask = 0
        end
        retriesLeft -= 1
        if retriesLeft > 0 do
            retry
        end
        rethrow
    end
ensure
    if helperTask != 0 do
        cancel helperTask
    end
end.
```

### 2.6 Hợp đồng `emit` Không Tranh Chấp (`Zero-Contention Structured Event Dispatch`)

1. **Đường nhanh không khóa (`Lock-Free Fast Path`):**
   - `emit` hạ cấp xuống một lời gọi/intrinsic kiểm tra con trỏ sink sự kiện gắn với ngữ cảnh thực thi hiện hành (trên `ExecutorVTable` hoặc biến cấu hình luồng/tiến trình đọc bằng `atomic load` mức `relaxed`).
   - Khi không gắn sink (`sink == 0`), câu lệnh `emit` chỉ tốn một lệnh đọc và rẽ nhánh bỏ qua (không cấp phát chuỗi định dạng nếu có thể trì hoãn, không gọi syscall, không lấy mutex).
2. **An toàn vòng đời đối số của `emit`:**
   - `emit` mượn chỉ-đọc (`&T`) dữ liệu sự kiện trong thời gian gọi hàm hook đồng bộ của sink.
   - Sink **MUST NOT** lưu giữ con trỏ thô hay tham chiếu mượn tới chuỗi/entity nằm trên bump arena của caller sau khi hàm hook của sink trả về; nếu sink đẩy log sang luồng nền, sink phải tự sao chép dữ liệu vào bộ đệm riêng của sink.

### 2.7 Ngân sách Tốc độ Biên dịch ($O(N)$ Single-Pass & Cấm Trần Cố Định)

1. **Định cỡ `CoroFrame` chính xác trong một lượt duyệt tuyến tính $O(N)$:**
   - Số lượng slot của `CoroFrame` (`SLOT_COUNT` tại `frame[+112]`) **MUST** được tính chính xác từ cây AST/Typed HIR của từng `async func` trong một lượt quét $O(N)$:
     $$\text{slotCount} = N_{\text{params}} + N_{\text{locals}} + N_{\text{isolateSnapshots}} + N_{\text{tryDeadlines}} + N_{\text{opWaiterTemps}}$$
   - Tuân thủ quy tắc cấm giới hạn cứng của trình biên dịch: **MUST NOT** dùng mảng kích thước cố định hay hằng trần như `CORO_TEMP_SLOTS = 16` làm giới hạn số nhánh `select`, số biến `isolate` hoặc độ sâu `try(timeout:)` lồng nhau.
2. **Hạ cấp CFG tuyến tính, không nhân bản khối:**
   - Mỗi khối `try: ... revert ... end` sinh đúng một cụm khối cơ bản (`tryEntry`, `revertHandler`, `tryJoin`, cùng tối đa 2 slot số nguyên cho hạn chót). Không nhân bản thân hàm `revert` tại từng điểm `throw` / `await` / `recv` (mọi điểm lỗi cùng nhảy về `revertHandler`, chỉ `ensure` cấp hàm mới chạy một lần qua khối chung).
3. **Zero-Cost cho mã nguồn không dùng tính năng:**
   - Hàm không đánh dấu `async` không gánh bất kỳ kiểm tra `CORO_FLAG_CANCEL` hay thao tác frame nào.
   - Khối `try:` không khai báo `timeout:` không phát sinh bất kỳ lệnh đọc đồng hồ nào.
   - Tệp nhị phân không dùng `async`/`task`/`port` tiếp tục liên kết 0 biểu tượng scheduler/port theo `VIR-SPC-0007` và `VIR-SPC-0028` §2.2.

### 2.8 Ma trận Kiểm tra Tĩnh Đóng Khi Lỗi (`Fail-Closed Compile-Time Rules`)

Trình biên dịch **MUST** từ chối chương trình tại thời điểm biên dịch trong các trường hợp sau:

| Tình huống mã nguồn | Quy tắc vi phạm | Họ mã lỗi |
|---|---|---|
| Biến kiểu `Move` hoặc dính `ptr` (`VIR-SPC-0029`) nằm trong `try(isolate: [...])` | §2.2.1 Copy-Only Snapshot | `E3071` / `E5xxx` |
| Biến `atomic`, biến không thuộc hàm hiện tại, hoặc biến lặp lại trong `try(isolate: [...])` | §2.2.1 & `VIR-SPC-0017` §13.7 | `E3071` |
| Điểm tạm dừng (`await`, `await pass`, `send` async, `recv`, `select`) nằm trong khối `arena: ... end` | §2.1.2 Worker Bump-Arena Safety | `E5xxx` |
| Khoản mượn `&T` / `&mut T` sống vắt qua điểm tạm dừng hoặc cạnh `retry` | §2.2.3 Borrow Barrier | `E5002` / `E5xxx` |
| Con trỏ thô `ptr` cấp phát từ sub-arena thoát vào biến ngoài, slot `CoroFrame` sống qua suspend, hoặc `port` | §2.1.3 & `VIR-SPC-0029` Rule 1 | `E5014` / `E5xxx` |
| `retry` hoặc `rethrow` đặt ngoài nhánh `revert` cục bộ của `try` | `VIR-SPC-0017` §13.7 | `E3061` |
| `erx` đọc bên ngoài nhánh `revert` hoặc `ensure` | `VIR-SPC-0017` §13.7 | `E3060` |

### 2.9 Cổng Nghiệm thu (`Conformance Gates`)

Một bản triển khai compiler/runtime chỉ được chứng nhận đạt hợp đồng `VIR-SPC-0030` khi vượt qua toàn bộ các bài kiểm chứng tự động đã đăng ký sau đây trên mọi mức tối ưu `-O0`..`-O3`:

1. **Snapshot `isolate` qua Suspension:** `async func` có `try(isolate: [x, y])` thực hiện biến đổi `x`, tạm dừng qua `await`, `recv` và `select`, sau đó `throw` và `retry` nhiều vòng — `x, y` được khôi phục chính xác về giá trị trước `try`, không bị `coro_spill_all_locals` ghi đè.
2. **Ngăn xếp hạn chót lồng nhau:** `try(timeout: T_outer)` bao ngoài `select(timeout: T_inner)` và `recv(port, timeout: T_inner)` cho cả hai trường hợp $T_{\text{inner}} < T_{\text{outer}}$ (nhánh trong hết hạn trước, hạn chót ngoài vẫn sống và kích hoạt đúng lúc sau đó) và $T_{\text{outer}} < T_{\text{inner}}$ (hạn chót ngoài cắt ngang thao tác trong, gỡ waiter sạch và vào `revert` ngoài với `erx = 2`).
3. **Timeout đồng bộ thực tế:** `try(timeout: T)` với $T > 0$ trong hàm thường cắt đúng vòng lặp chạy quá thời gian thực và đi vào `revert` với `erx = 2`.
4. **Đua tranh đa luồng `Port` vs `Timeout` / `Cancel`:** Trên executor đa worker OS thread, hàng nghìn thông điệp gửi/nhận song song dưới áp lực `try(timeout:)` và `cancel` không làm mất thông điệp đã pop, không đọc hai lần một thông điệp, và không dereference `WAITER_FRAME` / `CHILD_FRAME` đã hủy.
5. **Bất biến bộ nhớ dài hạn:** Vòng lặp `try ... revert ... retry` chạy $\ge 10{,}000$ lượt thử lại có cấp phát tạm bên trong giữ mức bộ nhớ ổn định (không rò rỉ sub-arena) và các bài negative test ở §2.8 đều bị chặn đúng mã lỗi tĩnh.
6. **Không trần cố định:** Bài kiểm thử sinh > 32 biến `isolate` / nhánh `select` / tầng `try(timeout:)` vượt trần `16` cũ biên dịch và thực thi chính xác không tràn frame.

---

## 3. Compatibility

- **Tương thích hoàn toàn với `VIR-SPC-0017` / `0018` §13.7:** Giữ nguyên cú pháp chuẩn tắc (`try`, `revert`, `retry`, `rethrow`, `ensure`, `isolate`, `timeout`, `emit`, `erx`) và chính sách tương thích `resume retry` / `resume revert` (`W4010`) theo `VIR-SPC-0026`. Không thêm từ khóa `saga` hay bất kỳ từ khóa mới nào.
- **Tương thích ABI `VIRC-SPC-0010` v1.0.0 & `VIR-SPC-0028` v1.2.0:** Giữ nguyên header `CoroFrame` 128 byte (`DEADLINE_NS` tại `+104`, `SLOT_COUNT` tại `+112`, `ERROR_CODE` tại `+48`) và `ExecutorHeader` 96 byte (`NOW_NS` tại `+64`). Các slot snapshot `isolate` và ngăn xếp hạn chót được cấp phát động trong mảng `SLOT[k]` (`+128 + 8k`), không phá vỡ layout nhị phân hiện hành.
- **Tương thích `VIR-SPC-0005` & `VIR-SPC-0029`:** Mở rộng tự nhiên rào cản lifetime của sub-arena sang biên tạm dừng coroutine đa luồng; làm chặt quy tắc `try(isolate:)` về `Copy`-only ở mức kiểm tra tĩnh để loại bỏ hoàn toàn lỗ hổng shallow-copy trên kiểu `Move` đã từng được cảnh báo ở `VIR-SPC-0017` §13.7.
- **Quy ước đặt tên API (`VIR-SPC-0020`):** Mọi API thư viện chuẩn hoặc hook cấu hình `emit` / executor phát sinh từ đặc tả này BẮT BUỘC dùng `camelCase` cho hàm/phương thức/trường/tham số và `PascalCase` cho kiểu/enum; tuyệt đối không xuất biểu tượng `snake_case` ra bề mặt public.

---

## 4. Revision History

| Date | Version | Change |
|---|---|---|
| 2026-12-24 | 1.0.0 | Thiết lập hợp đồng chính sách chuẩn tắc cho sự hợp tác giữa `async` / `task` / `port` / `select` và luồng điều khiển bù trừ Saga: bảo toàn bump-arena đa luồng, `Copy`-only `isolate` snapshot bền vững qua suspension, ngăn xếp hạn chót $O(1)$ không khóa, cam kết đơn định trên `port`/`child`, phân tách `revert` với `cancel`, `emit` không tranh chấp, và định cỡ frame $O(N)$ không trần cố định. |
