---
id: "VIRC-PLN-0076"
type: "PLAN"
domain: "VIRC"
title: "Trailing default argument parsing type checking and call normalization"
status: "COMPLETED"
created: "2026-10-25"
updated: "2026-10-25"
owners:
  - "compiler"
components:
  - "frontend-parser"
  - "type-checker"
  - "call-resolution"
  - "ast-to-mir"
related:
  issues:
    - "VIRC-ISS-0062"
  plans: []
  reports:
    - "VIRC-RPT-0091"
supersedes: null
superseded_by: null
tags:
  - "default-arguments"
  - "call-lowering"
  - "parser"
  - "typecheck"
---

# VIRC-PLN-0076 — Trailing default argument parsing type checking and call normalization

## 1. Objective

Triển khai đầy đủ ngữ nghĩa tham số có giá trị mặc định đứng cuối (trailing default arguments) cho trình biên dịch tự lưu trữ Vir (`virc`) theo quy chuẩn đã được khoá tại `VIR-ISS-0015` và `VIRC-ISS-0062`. Hỗ trợ cú pháp khai báo explicit `= expression`, lưu trữ biểu thức mặc định trên AST, kiểm tra tính hợp lệ và thứ tự trailing trong kiểm tra kiểu ngữ nghĩa, và tự động điền các đối số bị lược bỏ tại call site trong quá trình hạ AST sang MIR mà không tạo ra overload set hay sinh thêm symbol định danh hàm.

## 2. Source Issues

- VIRC-ISS-0062: Compiler does not parse type check or lower explicit trailing default arguments
- VIR-ISS-0015: Trailing default arguments are not specified or implemented

## 3. Scope

### In Scope

- **Cú pháp Parser (`compiler/src/frontend/parser/stmt_decl/func_def.vri`)**:
  - Hỗ trợ cú pháp gán giá trị mặc định `= expression` trên từng tham số trong danh sách `(param: Type = expr)`.
  - Lưu biểu thức AST của giá trị mặc định vào danh sách `children` của `AstType.ParamDef`.
  - Báo lỗi cú pháp ổn định (Mã `3052`) nếu một tham số bắt buộc (không có giá trị mặc định) đứng sau một tham số đã có giá trị mặc định.
  - Từ chối giá trị mặc định trên các tham số có bổ từ `ref` hoặc `out`.
- **Kiểm tra kiểu ngữ nghĩa (`compiler/src/semantic/typecheck/`)**:
  - `compiler/src/semantic/typecheck/walk_stmt.vri`: Cho phép số lượng đối số tại call site nằm trong khoảng `[min_params, total_params]`. Báo lỗi `3004` nếu `arg_count < min_params` hoặc `arg_count > total_params`.
  - `compiler/src/semantic/typecheck/walk_method.vri`: Áp dụng kiểm tra dải arity tương tự cho method calls và UFCS calls.
  - Kiểm tra kiểu của biểu thức mặc định tương thích với kiểu đã khai báo của tham số.
- **Hạ giải pháp gọi hàm (`compiler/src/lower/ast_to_mir/calls.vri`)**:
  - Trong `lower_call_with_ref_support_ast`, khi số lượng đối số cung cấp tại call site `n_args < total_params`, trích xuất biểu thức mặc định từ `fn_ast` cho các tham số bị khuyết từ `n_args` đến `total_params - 1`, hạ biểu thức đó qua `lower_expr` và nạp vào danh sách `staged_args`.
  - Bảo toàn trật tự đánh giá từ trái sang phải: các đối số cung cấp tường minh được đánh giá trước, sau đó lần lượt đến các giá trị mặc định còn thiếu.
- **Tương thích tự lưu trữ & Đồng bộ**:
  - Đồng bộ `compiler/generated/virc.vri` qua `tools/sync_virc.py`.
  - Biên dịch và xác thực self-hosting bootstrap fixed-point.

### Out of Scope

- Function overloading dựa trên số lượng hoặc kiểu đối số.
- Tự động suy diễn giá trị mặc định từ kiểu dữ liệu (không có implicit default cho int, bool, pointer, string, entity, hay trait `Default`).
- Cú pháp tham số theo tên (named arguments) tại call site.

## 4. Current Architecture

Hiện tại trong `virc`:
- `compiler/src/frontend/parser/stmt_decl/func_def.vri` chỉ phân tích `name: Type` rồi kỳ vọng dấu phân cách `,` hoặc `)`. Khi gặp dấu `=`, parser báo lỗi `E1001: expected ')' after parameters, found '='`.
- AST node `AstType.ParamDef` không chứa biểu thức con nào trong `children`.
- Trong `compiler/src/semantic/symbols/walk.vri`, `sym.param_count` lưu số lượng tham số cố định.
- Trong `compiler/src/semantic/typecheck/walk_stmt.vri` (dòng 494) và `walk_method.vri` (dòng 84, 437), compiler so sánh bằng tuyệt đối `sym.param_count != arg_count` và báo lỗi `E3004` / `E3022` ngay khi thiếu đối số.
- Trong `compiler/src/lower/ast_to_mir/calls.vri`, `lower_call_with_ref_support_ast` chỉ lặp qua `n_args` có tại call site, không hề có cơ chế điền giá trị mặc định cho tham số khuyết.

## 5. Proposed Architecture

1. **Parser & AST Representation**:
   - Khi phân tích từng tham số trong `parse_func_def_mode`, sau khi phân tích `name` và kiểu tuỳ chọn `: Type`, nếu gặp `TokType.Assign` (`=`):
     - Kiểm tra nếu tham số là `ref` hoặc `out`: báo lỗi không hợp lệ.
     - Phân tích biểu thức tiếp theo bằng `parse_expr`.
     - Thêm `expr_node` vào `param.children` bằng `param = ast_add_child(param, expr_node)`.
     - Đánh dấu cờ `has_default = true`.
   - Nếu một tham số tiếp theo không có dấu `=` sau khi `has_default == true`: báo lỗi `3052: Tham số bắt buộc không được đứng sau tham số có giá trị mặc định`.
2. **Semantic Arity & Type Check**:
   - Xác định `min_params` (số tham số bắt buộc không có default) và `total_params` (tổng số tham số).
   - Khi kiểm tra lời gọi hàm trong `walk_stmt.vri` và `walk_method.vri`:
     - Chấp nhận lời gọi nếu `arg_count >= min_params && arg_count <= total_params`.
     - Báo lỗi `3004` / `3022` nếu nằm ngoài dải `[min_params, total_params]`.
3. **AST-to-MIR Call Normalization**:
   - Trong `lower_call_with_ref_support_ast`:
     - Nếu hàm có `fn_ast` và `total_params > n_args`:
       - Sau khi đã duyệt hết `arg_i < n_args` từ call site, tiếp tục vòng lặp `arg_i` từ `n_args` đến `total_params - 1`.
       - Lấy `param_node = ast_node_child(fn_ast, arg_i)`.
       - Lấy `default_expr = ast_node_child(param_node, 0)`.
       - Hạ `default_expr` bằng `lower_expr(b_cur, default_expr)` và đẩy kết quả operand vào `staged_args`.
     - Toàn bộ backend ABI giữ nguyên một định danh hàm duy nhất nhận đủ `total_params` đối số.

## 6. Design Decisions

### Decision 1: Điền giá trị mặc định tại tầng hạ giải pháp gọi hàm (Call Lowering)
**Decision:** Materialize biểu thức mặc định vào `staged_args` trong `lower_call_with_ref_support_ast` thay vì nhân bản hàm (synthesizing wrappers) hay tạo overload set.
**Rationale:** Bảo toàn nguyên tắc 1 hàm = 1 identity của Vir. Không làm phình to binary code, tương thích 100% với backend ABI hiện tại và không ảnh hưởng đến liên kết symbol.

### Decision 2: Lưu biểu thức mặc định trực tiếp trong `children` của `ParamDef`
**Decision:** `ParamDef` là một `AstNode`, sử dụng trường `children` sẵn có để chứa AST của biểu thức mặc định (phần tử con index 0).
**Rationale:** Tránh thay đổi cấu trúc bộ nhớ `AstNode` hoặc định dạng cấp phát AST arena, đảm bảo an toàn tuyệt đối cho self-hosting.

## 7. Implementation Plan

### Phase 1 — Parser (`compiler/src/frontend/parser/stmt_decl/func_def.vri`)
- Bổ sung kiểm tra `TokType.Assign` sau khai báo kiểu tham số.
- Phân tích biểu thức mặc định bằng `parse_expr` và lưu vào `param.children`.
- Enforce ràng buộc trailing: cấm required parameter đứng sau defaulted parameter (Mã lỗi `3052`).
- Cấm default expression trên `ref` và `out` parameters.

### Phase 2 — Type Checker (`compiler/src/semantic/typecheck/`)
- Cập nhật kiểm tra arity trong `walk_stmt.vri` và `walk_method.vri` từ so sánh bằng `arg_count == param_count` sang kiểm tra khoảng `arg_count >= min_params && arg_count <= total_params`.
- Kiểm tra kiểu dữ liệu của `default_expr` tương thích với kiểu tham số.

### Phase 3 — AST-to-MIR Lowering (`compiler/src/lower/ast_to_mir/calls.vri`)
- Trong `lower_call_with_ref_support_ast`, bổ sung vòng lặp điền các đối số khuyết từ `default_expr` của `fn_ast`.

### Phase 4 — Kiểm Thử & Tự Lưu Trữ (Self-Hosting Bootstrap)
- Tạo test suite strict:
  - `tests/strict_v2/default_arg_basic_e2e.vri`: gọi hàm có 1, 2 default arguments, cung cấp đủ / khuyết đối số.
  - `tests/strict_v2/default_arg_ufcs_e2e.vri`: kiểm tra UFCS receiver kết hợp default arguments.
  - `tests/strict_v2/default_arg_non_trailing_rejected.vri`: kiểm tra từ chối tham số bắt buộc đứng sau default.
  - `tests/strict_v2/default_arg_ref_rejected.vri`: kiểm tra từ chối default trên ref/out.
- Đồng bộ `compiler/generated/virc.vri` và biên dịch stage 1 compiler.
- Xác nhận chạy `./run_tests.sh min` đạt 100% PASS.

## 8. Compatibility

- **Source compatibility**: Hoàn toàn tương thích ngược. Các hàm không khai báo `= expr` giữ nguyên hành vi 100%.
- **Binary / ABI**: Không thay đổi quy ước gọi hàm native ABI; backend luôn nhìn thấy đủ số lượng đối số hoàn chỉnh.

## 9. Migration

Không yêu cầu migration cho mã nguồn hiện có.

## 10. Validation Plan

- Kiểm thử đơn vị cho cú pháp parser và AST dump.
- Kiểm thử âm tính (negative reject) cho các trường hợp vi phạm quy tắc trailing và ref/out.
- Kiểm thử end-to-end thực thi mã nhị phân macOS ARM64 và Linux ARM64.
- Bootstrap 3 tầng xác nhận hội tụ bit-for-bit.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Biểu thức mặc định có side-effect đánh giá sai thứ tự | Thấp | Trung bình | Đánh giá tuần tự từ trái sang phải trong `lower_call_with_ref_support_ast` |
| Quên truyền `fn_ast` trong một nhánh call đặc biệt | Thấp | Cao | Fallback kiểm tra tra cứu `find_func_ast(callee)` nếu `fn_ast == 0` |

## 12. Rollback Strategy

Khôi phục `func_def.vri`, `walk_stmt.vri`, `walk_method.vri`, và `calls.vri` về git revision trước đó và chạy `python3 tools/sync_virc.py`.

## 13. Exit Criteria

- [ ] Parser chấp nhận `= expr` trên trailing parameters và từ chối non-trailing/ref/out.
- [ ] Type checker cho phép gọi hàm với arity linh hoạt trong dải `[min_params, total_params]`.
- [ ] Call lowering điền đầy đủ đối số mặc định khi bị lược bỏ tại call site.
- [ ] Các test fixtures e2e và reject kiểm thử đạt 100% PASS.
- [ ] Compiler tự lưu trữ thành công và vượt qua `./run_tests.sh min`.
- [ ] Báo cáo xác minh `VIRC-RPT-0091` được tạo và chấp nhận, đóng `VIRC-ISS-0062`.

## 14. Related Papers

- VIRC-ISS-0062: Compiler does not parse type check or lower explicit trailing default arguments
- VIR-ISS-0015: Trailing default arguments are not specified or implemented

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-25 | Initial plan drafting and acceptance for VIRC-ISS-0062 |
