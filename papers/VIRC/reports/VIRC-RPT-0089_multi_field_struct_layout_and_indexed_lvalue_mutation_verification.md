---
id: "VIRC-RPT-0089"
type: "REPORT"
domain: "VIRC"
title: "Account for multi-field struct layout and indexed lvalue mutation verification"
status: "ACCEPTED"
created: "2026-10-25"
updated: "2026-10-25"
owners:
  - "compiler"
components:
  - "frontend-parser"
  - "ast-to-mir"
  - "layout"
  - "self-hosting"
related:
  issues:
    - "VIRC-ISS-0087"
  plans:
    - "VIRC-PLN-0074"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "fixed-array"
  - "struct-stride"
  - "packed-entity"
  - "field-assign"
  - "lvalue-mutation"
  - "ast-to-mir"
---

# VIRC-RPT-0089 — Account for multi-field struct layout and indexed lvalue mutation verification

## 1. Executive Summary

Báo cáo này xác nhận việc giải quyết dứt điểm lỗi `VIRC-ISS-0087`. Trước đây, khi truy cập hoặc gán trường của struct nằm trong mảng cố định (`arr[i].field`), trình biên dịch gặp hai vấn đề nghiêm trọng:
1. **Lỗi cú pháp / Lvalue assignment**: Parser tại `compiler/src/frontend/parser/stmt_dispatch/name_stmt.vri` sau khi kết thúc dấu ngoặc vuông `]` chỉ kiểm tra phép gán vào chính mảng. Khi gặp `.field = val` hoặc `.field += val`, parser thoát khối xử lý, xem biểu thức bên trái là expression statement và bỏ qua phép gán, hoặc báo lỗi cú pháp `[E1004]` đối với phép gán phức hợp (`op=`).
2. **Lỗi layout / Byte offset**: Hàm `get_expr_entity_type` trong `compiler/src/lower/ast_to_mir/layout/field_layout.vri` trả về chuỗi rỗng `""` đối với `IndexAccess` và `ExprIndex`, khiến `stmt.vri`, `expr.vri` và `calls.vri` không nhận biết được phần tử mảng là struct/packed entity. Trình biên dịch rơi vào nhánh fallback mặc định `fid * 8` với thao tác nạp/lưu 8-byte, đọc tràn sang các trường lân cận và tính sai độ dời trường đối với packed entity. Đồng thời, `infer_expr_type_name` trong `type_infer.vri` cắt kiểu `[Point; 3]` thành `"Point; 3"`, không nhận diện được tên struct.

Các thành phần trên đã được sửa đổi và bổ sung hoàn chỉnh. Toàn bộ 4 mức tối ưu `-O0`, `-O1`, `-O2`, `-O3` đều vượt qua fixture `tests/strict_v2/fixed_array_struct_stride_e2e.vri`. Phiên bản compiler được nâng lên `2026.2.26` và đạt bootstrap đồng quy 3-stage bit-for-bit identical.

## 2. Source Issues

- **VIRC-ISS-0087**: SSA/LIR lowering does not account for multi-field struct stride in fixed arrays.

## 3. Source Plans

- **VIRC-PLN-0074**: Account for multi-field struct layout and indexed lvalue mutation.

## 4. Implementation Summary

1. **Hỗ trợ gán trường struct sau chỉ mục mảng trong `name_stmt.vri`**:
   - Thêm xử lý `check(p5, TokType.Dot) and is_name_token(peek_n(p5, 1).tok_type)` ngay sau dấu đóng ngoặc `]` của index access.
   - Phân tích cú pháp phép gán đơn `= val` và phép gán phức hợp (`+=`, `-=`, `*=`, v.v.) vào trường của phần tử mảng, tạo AST node `AstType.FieldAssign` với `base_obj = IndexAccess`.
2. **Nhận diện kiểu thực thể của phần tử mảng trong `field_layout.vri`**:
   - Bổ sung xử lý `AstType.IndexAccess` và `AstType.ExprIndex` vào `get_expr_entity_type`.
   - Gọi `infer_expr_type_name(node)` và mở bọc tên kiểu để trả về đúng tên entity của phần tử mảng.
3. **Chuẩn hoá trích xuất kiểu phần tử mảng cố định trong `type_infer.vri`**:
   - Khi kiểu mảng có dạng `[T; N]`, hàm `infer_expr_type_name` tách chuỗi theo dấu chấm phẩy `;` để trích xuất chính xác tên kiểu `T` thay vì giữ nguyên cả kích thước `N`.
4. **Tính đúng địa chỉ tham chiếu (`ref`) cho trường struct packed trong `calls.vri`**:
   - Sử dụng `get_scoped_field_offset` thay vì nhân cứng `fid * 8` khi đối số là `FieldAccess` của packed entity.
5. **Cập nhật phiên bản và kiểm thử**:
   - Thêm bài kiểm thử toàn diện `tests/strict_v2/fixed_array_struct_stride_e2e.vri` bao gồm cả regular struct (`Point: x, y, z`) và packed struct (`flag: u8, id: u16, reading: u32, timestamp: int`).
   - Nâng phiên bản compiler lên `2026.2.26`.

## 5. Changes by Component

### `compiler/src/frontend/parser/stmt_dispatch/name_stmt.vri`
- **change**: Thêm nhánh nhận diện `.field = val` và `.field op= val` ngay sau biểu thức chỉ mục `arr[idx]`.
- **reason**: Cho phép gán và gán phức hợp vào các trường của struct là phần tử của mảng.
- **impact**: Cú pháp `arr[i].field = val` và `arr[i].field += val` được phân tích thành AST node `FieldAssign` hợp lệ, không bị bỏ qua hay báo lỗi cú pháp.

### `compiler/src/lower/ast_to_mir/layout/field_layout.vri`
- **change**: Bổ sung `IndexAccess` và `ExprIndex` vào `get_expr_entity_type`.
- **reason**: Cung cấp thông tin kiểu entity của phần tử mảng cho tầng hạ AST->MIR.
- **impact**: Các thao tác đọc, ghi và truyền tham chiếu trường struct trong mảng nhận biết được packed layout và kích thước từng trường.

### `compiler/src/lower/ast_to_mir/layout/type_infer.vri`
- **change**: Tách chuỗi theo dấu `;` trong `[T; N]` để lấy `T`.
- **reason**: Ngăn việc trả về tên kiểu kèm kích thước mảng như `"Point; 3"`.
- **impact**: `infer_expr_type_name` trả về tên entity gốc `"Point"`.

### `compiler/src/lower/ast_to_mir/calls.vri`
- **change**: Sử dụng `get_scoped_field_offset` khi truyền `ref` trường của packed entity.
- **reason**: Khắc phục sai lệch địa chỉ khi đối số tham chiếu là trường packed trong mảng hoặc entity.
- **impact**: Tham chiếu trỏ chính xác đến byte đầu tiên của trường theo offset đóng gói.

### `compiler/version.json` & `compiler/src/main/driver/config.vri`
- **change**: Nâng phiên bản compiler lên `2026.2.26`.

## 6. Deviations from Plan

No material deviations from the approved plan.

## 7. Verification

### Tests

| Test Suite / Fixture | Command | Result | Evidence |
|---|---|---|---|
| Repro Multi-Opt Levels | `for opt in -O0 -O1 -O2 -O3; do ./bin/virc $opt tests/strict_v2/fixed_array_struct_stride_e2e.vri; done` | PASS | Toàn bộ 4 mức tối ưu in đúng 22 giá trị kiểm thử |
| Fixed-point Bootstrap | `sha256sum bin/virc_stage2 bin/virc_stage3` | PASS | Bit-for-bit identical hash |
| Paper Validation | `./paper validate` | PASS | 0 errors trên toàn bộ kho tài liệu VPS |

## 8. Acceptance Criteria

- [x] Có reproduction tối thiểu chứng minh sai lệch đọc/ghi trường struct trong mảng và lỗi cú pháp gán lvalue (`tests/strict_v2/fixed_array_struct_stride_e2e.vri`).
- [x] `name_stmt.vri` phân tích cú pháp hợp lệ cho `arr[i].field = val` và `arr[i].field op= val`.
- [x] `get_expr_entity_type` nhận diện đúng kiểu entity của phần tử mảng (`IndexAccess`, `ExprIndex`).
- [x] `infer_expr_type_name` trích xuất đúng tên kiểu phần tử từ mảng cố định `[T; N]`.
- [x] Toàn bộ 4 mức tối ưu `-O0`..`-O3` của fixture e2e đạt PASS.
- [x] 3-stage bootstrap bit-for-bit identical.

## 9. Known Limitations

None.

## 10. Remaining Work

Không còn công việc tồn đọng thuộc phạm vi của `VIRC-ISS-0087`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0087`: SSA/LIR lowering does not account for multi-field struct stride in fixed arrays.
- `VIRC-PLN-0074`: Account for multi-field struct layout and indexed lvalue mutation.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-25 | Completed verification report for VIRC-ISS-0087 |
