# After-VPS Story Registry (`docs/after-vps/`)

> **Phạm vi (Non-Normative):** Hệ thống Story Hậu-VPS lưu lại các câu chuyện thực chiến, cú bắt bài kiến trúc, bài học làm việc với AI và các mốc đáng nhớ kể từ sau khi **VIR Paper Standard (VPS)** đi vào hoạt động.
>
> Story **không thay thế** cho hồ sơ kỹ thuật chuẩn tắc trong `papers/` ([VPS Standard](../../papers/STANDARD.md)). Mọi hợp đồng kỹ thuật, bằng chứng nghiệm thu và quyết định chính thức vẫn nằm tại các ID `SPEC` / `ISSUE` / `PLAN` / `REPORT` được dẫn chiếu qua `vps_refs`.

## 1. Quy ước mã định danh (`ID`)

```text
STY-<DOMAIN>-<NNNN>
```

- **Prefix:** `STY` (Story)
- **Domain:**
  - `VIRC` — Compiler, IR, codegen, runtime, bootstrap (`virc`)
  - `VIR` — Thiết kế ngôn ngữ, syntax, semantics
  - `STLB` — Standard library (`stdlib`)
  - `VLSP` — Language Server & tooling (`vir-lsp`)
  - `INV` — InterVir web runtime & framework
  - `APP` — Ứng dụng viết bằng Vir (`iching-vir`, `fanqie-vir`, `virAI`, ...)
  - `GOV` — Quy trình quản trị, VPS, kỷ luật làm việc với AI
- **Số thứ tự:** 4 chữ số tăng dần theo từng `DOMAIN` (`0001`, `0002`, ...), không tái sử dụng.
- **Tên file:** `docs/after-vps/stories/<ID>_<lower_snake_case_slug>.md`

## 2. Phân cấp câu chuyện

Mỗi story được phân cấp theo 2 chiều:

### A. Cấp độ tác động (`tier`)
| Tier | Ý nghĩa | Ví dụ điển hình |
| :--- | :--- | :--- |
| **`T0`** | **Milestone / Bước ngoặt cốt lõi** — thay đổi bản chất kiến trúc hoặc tạo đột phá hiệu năng/ổn định cấp hệ thống | `STY-VIRC-0001` (cắt gần nửa RAM & 40.5× codegen ở `VIRC-ISS-0123`) |
| **`T1`** | **Major Catch / Bắt bài lớn** — phát hiện trần kiến trúc hoặc chặn sai lệch thiết kế nghiêm trọng ở một phân hệ | `STY-INV-0001` (soi 4 trần I/O của `HttpApp` và mở `INV-ISS-0011`) |
| **`T2`** | **Tactical Catch / Bài học thực chiến** — soi diff bắt lỗi kỷ luật API/quy chuẩn mang tính hệ thống | `STY-STLB-0001` (bắt `import mem_zero` lộ nợ `snake_case` của `stdlib/vir/mem/copy.vri`) |
| **`T3`** | **Note / Giai thoại ngắn** — mẩu chuyện ngắn đáng nhớ | Ghi chú nhỏ chưa đủ tầm `T2` |

### B. Quan hệ cây cha–con (`parent` / `children`)
- Một chiến dịch dài hơi giữ `parent: null` và liệt kê các đợt nối tiếp trong `children`.
- Story đợt sau trỏ ngược `parent: "<PARENT-ID>"` để giữ mạch câu chuyện mà không nhồi mọi diễn biến vào một file quá dài.

## 3. Trạng thái (`status`)
- `ONGOING` — Câu chuyện vẫn đang có vòng tiếp diễn (chờ kết quả đợt sau / issue đang mở).
- `CONCLUDED` — Đã chốt trọn vẹn kết quả và bài học.
- `ARCHIVED` — Lưu trữ tham khảo lịch sử.

## 4. Chỉ mục trung tâm
- Registry: [AFTER_VPS_REGISTRY.yaml](../AFTER_VPS_REGISTRY.yaml)
- Tiền-VPS & Tư duy thiết kế cốt lõi: [PRE_VPS_HISTORY.md](../PRE_VPS_HISTORY.md)
