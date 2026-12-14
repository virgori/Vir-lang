---
id: "VIRC-PLN-0074"
type: "PLAN"
domain: "VIRC"
title: "Account for multi-field struct layout and indexed lvalue mutation in fixed arrays"
status: "COMPLETED"
created: "2026-10-25"
updated: "2026-10-28"
owners:
  - "compiler"
components:
  - "parser"
  - "ast-to-mir"
  - "aggregate-layout"
  - "fixed-array"
related:
  issues:
    - "VIRC-ISS-0087"
  plans:
    - "VIRC-PLN-0080"
  reports:
    - "VIRC-RPT-0089"
    - "VIRC-RPT-0097"
supersedes: null
superseded_by: null
tags:
  - "stride"
  - "multi-field-struct"
  - "packed-entity"
  - "indexed-lvalue"
  - "fixed-array"
---

# VIRC-PLN-0074 — Account for multi-field struct layout and indexed lvalue mutation in fixed arrays

## 1. Objective

Khắc phục hoàn toàn lỗi phân tích và hạ cấp địa chỉ/stride cho struct nhiều trường trong mảng cố định (fixed arrays) ghi nhận tại `VIRC-ISS-0087`:
1. Parser nuốt và bỏ qua phép gán trường của phần tử mảng dạng `arr[i].field = val` và `arr[i].field op= val`.
2. Hàm suy luận thực thể `get_expr_entity_type` trong `compiler/src/lower/ast_to_mir/layout/field_layout.vri` trả về chuỗi rỗng đối với nút `IndexAccess`/`ExprIndex`, khiến các phép đọc và ghi trường của struct (đặc biệt là packed entity) trong mảng bị mất layout chính xác, rơi vào fallback `fid * 8` với độ rộng 8 byte làm đọc sai dữ liệu và ghi đè trường lân cận.
3. Hàm suy luận kiểu `infer_expr_type_name` trong `type_infer.vri` đối với kiểu mảng có kích thước cố định như `[Point; 3]` cắt chuỗi sai thành `Point; 3` thay vì `Point`.
4. Tham chiếu `ref arr[i].field` trong lệnh gọi hàm tại `calls.vri` dùng sai offset trường `fid * 8` thay vì layout của packed entity.

## 2. Source Issues

- **VIRC-ISS-0087**: SSA/LIR lowering does not account for multi-field struct stride in fixed arrays.

## 3. Scope

### In Scope

- **Hỗ trợ cú pháp gán trường của phần tử mảng trong Parser**:
  - Cập nhật `compiler/src/frontend/parser/stmt_dispatch/name_stmt.vri` để sau khi đọc đóng ngoặc vuông `]` của `IDENT[expr, ...]`, nếu gặp dấu chấm `.` và tên trường, sẽ tiếp tục phân tích thành `AstType.FieldAssign` với base object là `IndexAccess`. Hỗ trợ cả phép gán đơn `= val` và phép gán kết hợp `op= val`.
- **Bổ sung suy luận kiểu thực thể cho truy cập chỉ số**:
  - Cập nhật `get_expr_entity_type` trong `compiler/src/lower/ast_to_mir/layout/field_layout.vri` để xử lý `AstType.IndexAccess` và `AstType.ExprIndex`, lấy kiểu phần tử thực thể thông qua `infer_expr_type_name` và unwrap reference.
- **Chuẩn hoá trích xuất kiểu phần tử mảng cố định**:
  - Cập nhật `infer_expr_type_name` trong `compiler/src/lower/ast_to_mir/layout/type_infer.vri` để xử lý cú pháp `[T; N]`, loại bỏ dấu `;` và kích thước để trích xuất đúng tên kiểu `T`.
- **Hỗ trợ layout trường của packed entity trong lệnh gọi tham chiếu `ref`**:
  - Cập nhật `lower_call_with_borrow` trong `compiler/src/lower/ast_to_mir/calls.vri` để khi truyền `ref arr[i].field`, nếu kiểu thực thể là packed entity, sử dụng `get_scoped_field_offset` thay vì `fid * 8`.
- **Kiểm thử E2E & Bootstrap**:
  - Tạo regression fixture `tests/strict_v2/fixed_array_struct_stride_e2e.vri` bao phủ struct thường, packed entity nhiều trường với kích thước và padding khác nhau (`u8`, `u16`, `u32`, `int`), đọc và ghi ở phần tử đầu, giữa, cuối với chỉ số hằng và chỉ số runtime ở `-O0`, `-O1`, `-O2`, `-O3`.
  - Thực hiện 3-stage bootstrap hội tụ bit-for-bit SHA-256 identical.

### Out of Scope

- Không thay đổi biểu diễn ABI nội bộ của các container mảng động.

## 4. Current Architecture

- Trong `compiler/src/frontend/parser/stmt_dispatch/name_stmt.vri`:
  - `stmt_is_field_assign` chỉ kiểm tra nếu sau định danh là dấu `.`. Nếu sau định danh là `[` (ví dụ `arr[i].x = 10`), lệnh bị chuyển vào nhánh mảng. Sau khi gặp `]`, parser chỉ kiểm tra `=` hoặc compound assign trên chính mảng đó (`arr[i] = val`). Khi gặp `.x = 10`, parser thoát ra ngoài nhánh mảng và coi `arr[i].x` là expression statement đơn lẻ, bỏ qua phần `= 10`.
- Trong `compiler/src/lower/ast_to_mir/layout/field_layout.vri`:
  - `get_expr_entity_type` chỉ xử lý `Identifier`, `FieldAccess`, `EntityLiteral`, `Call`, `MethodCall`. Đối với `IndexAccess` (ví dụ `arr[i]`), hàm trả về chuỗi rỗng `""`.
  - Khi đọc hoặc ghi trường của phần tử mảng, vì `base_type` rỗng, compiler không nhận diện được `Point` là packed entity, bỏ qua nhánh `is_packed_entity(base_type)` và rơi vào fallback `fid * 8` với load/store 8 byte, dẫn đến đọc sai offset và ghi đè các trường lân cận.
- Trong `compiler/src/lower/ast_to_mir/layout/type_infer.vri`:
  - `infer_expr_type_name` cắt chuỗi mảng bằng `fat_str_slice(base_t, 1, len - 2)`. Nếu `base_t` là `"[Point; 3]"`, kết quả là `"Point; 3"` chứ không phải `"Point"`.

## 5. Proposed Architecture

- **Phân tích cú pháp `IDENT[index].field = expr`**:
  - Trong `name_stmt.vri`, sau khi đọc `]` của `IDENT[...]`, kiểm tra nếu token kế tiếp là `.` và theo sau là tên trường:
    - Tạo `base_obj = IndexAccess` chứa định danh và các chỉ số.
    - Duyệt qua chuỗi các trường truy cập `.field` nếu có.
    - Gặp `=` tạo `FieldAssign(val, base_obj)`.
    - Gặp compound operator tạo `FieldAssign(BinOp(FieldAccess(base_obj, field), val), base_obj)`.
- **Suy luận kiểu thực thể từ phần tử mảng**:
  - Trong `field_layout.vri:get_expr_entity_type`, thêm nhánh:
    ```vir
    if nt == AstType.IndexAccess or nt == AstType.ExprIndex do
        let it = infer_expr_type_name(node)
        if fat_str_len(it) > 0 do out unwrap_ref_type_name(it) end
    end
    ```
- **Chuẩn hoá trích xuất kiểu phần tử mảng `[T; N]`**:
  - Trong `type_infer.vri:infer_expr_type_name`, sau khi cắt lớp ngoặc vuông `[...]`, nếu chuỗi chứa dấu `;`, cắt chuỗi tại vị trí `;` và loại bỏ khoảng trắng để lấy chính xác tên kiểu `T`.
- **Layout trường chính xác cho tham chiếu `ref`**:
  - Trong `calls.vri`, khi hạ cấp đối số `FieldAccess`, kiểm tra `is_packed_entity(base_type)`. Nếu là packed entity, cộng `get_scoped_field_offset(base_type, fname)` thay vì `fid * 8`.

## 6. Design Decisions

### Decision 1: Thống nhất biểu diễn AST `FieldAssign` cho truy cập mảng lồng trường
**Decision:** Giữ nguyên nút `AstType.FieldAssign` với `child(1)` là biểu thức lvalue bất kỳ (bao gồm `IndexAccess` và `FieldAccess`), không tạo thêm nút AST mới.
**Rationale:** Pipeline hạ cấp MIR trong `stmt.vri` đã hỗ trợ sẵn việc tính toán địa chỉ cơ sở từ `child(1)` qua `lower_expr` và cộng offset trường.

### Decision 2: Tận dụng cơ chế Packed Entity Layout sẵn có
**Decision:** Khi `get_expr_entity_type` trả về đúng tên kiểu của phần tử mảng, các hàm hiện hữu `get_scoped_field_offset` và `get_scoped_field_size` trong `field_layout.vri` sẽ tự động xác định offset và kích thước từng trường chính xác theo byte.
**Rationale:** Không cần can thiệp sâu vào backend mã máy; MIR sinh ra sẽ chứa địa chỉ và kích thước nạp/lưu (`f_sz`, `f_off`) hoàn toàn chuẩn xác.

## 7. Implementation Plan

### Phase 1 — Sửa Parser trong `compiler/src/frontend/parser/stmt_dispatch/name_stmt.vri`
- Hỗ trợ cú pháp `IDENT[index].field = expr` và `IDENT[index].field op= expr`.

### Phase 2 — Sửa Layout & Suy luận kiểu trong `field_layout.vri` và `type_infer.vri`
- Thêm hỗ trợ `IndexAccess`/`ExprIndex` vào `get_expr_entity_type`.
- Cắt bỏ `; N` trong `infer_expr_type_name` cho kiểu `[T; N]`.
- Cập nhật tính toán offset cho `calls.vri` khi truyền `ref arr[i].field`.

### Phase 3 — Tạo Fixture Tái hiện & Kiểm thử Hồi quy
- Tạo fixture `tests/strict_v2/fixed_array_struct_stride_e2e.vri`.
- Xác nhận các ca kiểm thử đạt kết quả đúng 100% trên cả 4 mức `-O0`, `-O1`, `-O2`, `-O3`.

### Phase 4 — Đồng bộ & 3-Stage Bootstrap
- Chạy `python3 tools/sync_virc.py`.
- Thực hiện 3-stage bootstrap hội tụ mã băm SHA-256 bit-for-bit.
- Promote binary lên `bin/virc`.

## 8. Compatibility

- **Source compatibility**: 100% tương thích ngược; mở rộng cú pháp cho phép gán trường của phần tử mảng mà trước đây bị parser bỏ qua.
- **Binary / ABI**: Không thay đổi quy ước ABI.

## 9. Migration

Không yêu cầu migration.

## 10. Validation Plan

- Kiểm thử `fixed_array_struct_stride_e2e.vri` ở `-O0`, `-O1`, `-O2`, `-O3`.
- Kiểm thử các trường hợp:
  1. Regular entity nhiều trường (`Point: x, y, z`).
  2. Packed entity có trường khác kích thước (`u8`, `u16`, `u32`, `int`).
  3. Đọc và ghi ở phần tử đầu, giữa và cuối với chỉ số hằng và runtime.
  4. Xác nhận không ghi đè trường lân cận hoặc phần tử lân cận.
  5. Gọi hàm truyền `ref arr[i].field`.
- Kiểm tra hội tụ 3-stage bootstrap: `sha256sum bin/virc_stage2 bin/virc_stage3`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Lồng ghép nhiều tầng `arr[i].sub.field = val` | Thấp | Thấp | Parser lặp `while check(cur_p, TokType.Dot)` để thu nạp toàn bộ chuỗi trường |

## 12. Rollback Strategy

Khôi phục các tệp `name_stmt.vri`, `field_layout.vri`, `type_infer.vri`, `calls.vri` về git revision trước và chạy lại `python3 tools/sync_virc.py`.

## 13. Exit Criteria

- [x] Parser nhận diện và sinh AST đúng cho `arr[i].field = expr` và `arr[i].field op= expr`.
- [x] `get_expr_entity_type` trả về đúng kiểu thực thể cho phần tử mảng.
- [x] Đọc và ghi các trường packed entity trong mảng không bị tràn byte hoặc tính sai offset.
- [x] Test `fixed_array_struct_stride_e2e.vri` PASS ở cả 4 mức `-O0`–`-O3`.
- [x] 3-stage bootstrap đạt hội tụ bit-for-bit SHA-256 identical.
- [x] Báo cáo `VIRC-RPT-0089` hoàn tất, đóng `VIRC-ISS-0087`.

## 14. Related Papers

- `VIRC-ISS-0087`: SSA/LIR lowering does not account for multi-field struct stride in fixed arrays.
- `VIRC-RPT-0089`: Multi-field struct layout and indexed lvalue mutation verification report.

## Post-closure Audit — 2026-10-28

0087: index side effects in compound field assignment fail; follow W2.

This plan retains COMPLETED as the historical implementation record. Current
remediation is a separate REVIEW plan, VIRC-PLN-0080, supported by
VIRC-RPT-0097. Historical checked exit criteria are not current certification
after the linked ISSUE was reopened. Do not retrofit the prior architecture
or discard passing controls/failed checkpoints.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-25 | Initial implementation plan for VIRC-ISS-0087 |
| 2026-10-25 | Verified and linked VIRC-RPT-0089 |
| 2026-10-28 | Linked VIRC-PLN-0080 |

| 2026-10-28 | Added post-closure audit pointer to VIRC-PLN-0080 / VIRC-RPT-0097; retained historical COMPLETED status and earlier evidence. |
| 2026-10-28 | Linked VIRC-RPT-0097 |
