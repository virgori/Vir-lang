# Lịch sử Tiền-VPS & Tư duy Thiết kế Cốt lõi của Vir

> **Ghi chú phạm vi (Non-Normative):** Tài liệu này là bản ghi chép hồi cứu (*historical retrospective*) từ trí nhớ của tác giả (ghi lại ngày `2026-11-27`) về giai đoạn phát triển trước khi hệ thống **VIR Paper Standard (VPS)** ra đời, kèm tóm tắt lý do đằng sau các quyết định thiết kế cốt lõi của ngôn ngữ Vir.
>
> Tài liệu này **không mang tính quy phạm** và không thay thế cho các đặc tả chính thức trong `papers/`. Mọi hợp đồng kỹ thuật, hành vi compiler và tiêu chuẩn hiện hành đều tuân theo [VPS Standard](../papers/STANDARD.md) và các SPEC tương ứng được dẫn chiếu bên dưới.

---

## Phần 1 — Hành trình Tiền-VPS (Từ Vir 1.2 đến nền Vir-3.0)

### 1. Bước ngoặt ngôn ngữ: từ `Vir 1.2` sang `Vir 2.0`
- **`Vir 1.2`** ban đầu được làm theo hướng thử nghiệm / vibe coding, bộ syntax còn lung tung. Trong quá trình đó, AI thường xuyên tự thêm `::` hoặc tự viết code xử lý những ký tự vốn không tồn tại trong Vir.
- Tác giả quyết định **tái thiết kế toàn bộ thành `Vir 2.0` syntax** — khung cú pháp hoàn thiện đầu tiên mang triết lý ngôn ngữ riêng, đánh dấu bước chuyển từ làm chơi sang làm nghiêm túc.

### 2. Trình biên dịch mồi `CVM` và bẫy `stage1`
- **`CVM`** là một máy ảo viết bằng C, được dùng thuần túy làm công cụ tạo trình biên dịch `virc` mồi đầu tiên — **không nằm trong thiết kế đích ban đầu** của ngôn ngữ.
- Trong quá trình đẩy lên self-hosted, AI liên tục có xu hướng đi đường tắt: **đè compiler `stage1` ra code** để "chứng minh ngôn ngữ khả thi" thay vì tập trung xây dựng `virc` full pipeline.
- Sau khi phát hiện bị dắt mũi, tác giả phải theo sát và chặn hẳn việc tiếp tục vá/đè `stage1`, ép dồn toàn lực vào `virc` full pipeline.

### 3. Native backend từ đầu (macOS ARM64 raw syscall → hướng chuyển sang `libc`)
- `virc` đi theo hướng **native backend ngay từ đầu** thay vì mượn LLVM hay transpile qua C.
- Để giữ độ đơn giản ở giai đoạn khởi đầu, target đầu tiên được khoanh gọn ở **macOS ARM64**: ánh xạ lệnh cơ bản và gọi thẳng **raw syscall**.
- Tác giả ý thức rõ syscall trực tiếp trên Apple/macOS không có cam kết ổn định về lâu dài, chấp nhận đánh đổi này để lên native sớm, đồng thời mở hướng chuyển macOS ARM64 sang **gọi `libc` / LibSystem** ở giai đoạn ổn định dài hạn (xem `VIRC-ISS-0013`).

### 4. Ổn định bộ nhớ: segfault liên tục → ưu tiên arena cơ bản
- Giai đoạn tự biên dịch ban đầu gặp **segfault liên tục**.
- Thay vì vá lỗi chắp vá từng điểm, tác giả yêu cầu đổi thứ tự ưu tiên: **hoàn thiện nền arena cơ bản trước** để hệ thống đứng vững (ở thời điểm này arena vẫn **chưa có auto promotion**).

### 5. Nút thắt hiệu năng tầng frontend (30 phút nướng máy)
- Lexer & Parser rơi vào độ phức tạp $O(n^2)$, thậm chí có đoạn $O(n^3)$, khiến MacBook nóng rực và mất khoảng **30 phút** mới xử lý xong tầng frontend.
- Ban đầu AI khẳng định mức thời gian đó là "bình thường". Tác giả phản biện dựa trên thực tế phần cứng: cấu hình MacBook hiện nay vượt xa máy tính 20 năm trước rất nhiều nên không thể chậm vô lý như vậy, rồi ép dò tìm các điểm $O(n^2)$ để tháo nút thắt.

### 6. Lưới chặn hồi quy trước khi có VPS
- Dù chưa có hệ thống VPS, dự án vẫn duy trì **bộ test suite cơ bản khoảng 400–500 bài**, liên tục mở rộng thêm mỗi khi phát hiện bug mới để ngăn hồi quy.

### 7. Đóng băng, cô lập và khai tử hoàn toàn `CVM`
- Ngay khi `virc` thế hệ đầu tiên chạy ổn các chức năng cơ bản, tác giả yêu cầu **đóng băng `CVM`, không đụng vào nữa và cô lập hoàn toàn** để tránh AI cứ lôi đường cũ ra sửa/dùng lại.
- `virc` tiếp tục phát triển độc lập cho đến mốc **`VIRC 3.2.0`** (giai đoạn đánh version vẫn còn chưa chuẩn hóa) thì tác giả chính thức yêu cầu **xoá sạch mã nguồn `CVM`**.

### 8. Tái cấu trúc `module.list` và khai sinh `VPS`
- **Tái cấu trúc module (`Vir 4.2`):** Khi phát triển tới mốc `Vir 4.2`, codebase trở nên rất lộn xộn → tác giả yêu cầu tái cấu trúc toàn bộ theo hướng **`module.list`** (xem `VIR-SPC-0006`).
- **Khai sinh `VPS`:** Trước đó `virc` quản lý tài liệu qua các file `.md` rời rạc trong `docs/` — có spec và report nhưng đọc vào không phân biệt được issue nào gắn với issue nào, đã giải quyết hay chưa. Từ nỗi đau đó, tác giả lên ý tưởng và xây dựng khung **VIR Paper Standard (VPS)** (nhờ ChatGPT hoàn thiện thêm phần chi tiết và diễn đạt tiếng Anh), đặt trên nguyên tắc: **"Não để thinking, không phải để storage."**

---

## Phần 2 — Tư duy Thiết kế Cốt lõi (Design Rationale)

| Hạng mục | SPEC / Paper tham chiếu | Lý do thiết kế cốt lõi |
| :--- | :--- | :--- |
| **Quản lý bộ nhớ (Lexical Arena + Auto Graph Promotion)** | `VIR-SPC-0005` | **Thay đổi câu hỏi quản trị từ *"Phải quản lý cái gì, giải phóng cái gì"* sang *"Cái gì được phép thoát"*.** *(Lưu ý thực trạng tại thời điểm ghi chú: auto graph promotion trong `virc` hiện tại chưa hoàn hảo và chưa đo benchmark nên chưa đưa ra tuyên bố hiệu năng.)* |
| **Khối `end.` / `end` và bỏ `{ }`** | `VIR-SPC-0017`, `VIR-SPC-0018` | (1) Dùng `end.` cho top-level làm điểm neo thị giác; (2) tạo mốc rõ ràng cho ranh giới arena; (3) tối ưu chi phí quét/lần ngoặc đóng `}`. |
| **Chữ ký hàm `()` và block `in` / `ref` / `out`** | `VIR-SPC-0017`, `VIR-SPC-0018` | Vẫn giữ dạng `()` cho hàm ngắn gọn, đồng thời có dạng block tách nhóm `in` / `ref` / `out` để chữ ký phức tạp luôn gọn gàng, dễ đọc. |
| **`entity` (cấm `extend`, `method` lồng trong) + UFCS** | `VIR-SPC-0022`, `VIR-SPC-0023` | Tường minh, gom gọn, dễ quản lý, tránh tình trạng code mở rộng nhét rải rác lung tung khắp nơi; hàm bên ngoài dùng `func` thường và gọi qua UFCS. |
| **`module.list` (song song import/include thẳng)** | `VIR-SPC-0006` | Vẫn giữ `import`/`include` trực tiếp khi cần; `module.list` tách biệt danh tính file/module khỏi đường dẫn hệ thống giúp `import`/`include` đẹp, gọn hơn và khi thay đổi cấu trúc thư mục thì không phải sửa code. |
| **Luật `camelCase` cho public API stdlib/framework** | `VIR-SPC-0020` | Thuần túy là tiêu chuẩn phong cách và thẩm mỹ: muốn public API của thư viện trông hiện đại, đẹp mắt và nhất quán (tránh cảm giác cấp thấp của `snake_case`). Đây là kỷ luật dành cho AI và contributor; ở tầng compiler, code dùng `snake_case` vẫn biên dịch bình thường. |
| **Hệ thống giấy tờ `VPS`** | `papers/STANDARD.md` | Tách biệt rõ SPEC / ISSUE / PLAN / REPORT với ID truy vết và trạng thái rõ ràng để không phải ghi nhớ lịch sử vi mô bằng trí óc (*não để thinking, không phải để storage*). |

---

## Phần 3 — Các dự án viết bằng Vir

Bên cạnh bản thân trình biên dịch self-hosted (`virc`) và thư viện chuẩn (`stdlib`), một số dự án thực tế được xây dựng bằng ngôn ngữ Vir bao gồm:
- **`intervir`**
- **`fanqie-vir`**
- **`iching-vir`**
- **`virAI`**

---

> Xem tiếp chỉ mục các câu chuyện thực chiến sau khi hệ thống VPS ra đời tại [AFTER_VPS_REGISTRY.yaml](AFTER_VPS_REGISTRY.yaml) (quy ước tại [after-vps/README.md](after-vps/README.md)).



