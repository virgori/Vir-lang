---
id: "VIRC-PLN-0073"
type: "PLAN"
domain: "VIRC"
title: "Correct MIR Store redundant elimination operands and declaration group unindent parsing"
status: "COMPLETED"
created: "2026-10-25"
updated: "2026-10-25"
owners:
  - "compiler"
components:
  - "optimization"
  - "mir-opt"
  - "payload-enum"
  - "parser"
related:
  issues:
    - "VIRC-ISS-0086"
  plans: []
  reports:
    - "VIRC-RPT-0088"
supersedes: null
superseded_by: null
tags:
  - "mir-store"
  - "sroa"
  - "dead-store"
  - "literal-zero"
  - "result-success"
  - "var-decl-group"
---

# VIRC-PLN-0073 — Correct MIR Store redundant elimination operands and declaration group unindent parsing

## 1. Objective

Khắc phục triệt để lỗi optimizer `mir_opt_redundant_load_store_elimination` trong `compiler/src/ir/mir/opt/sroa.vri` gây xóa nhầm lệnh lưu enum tag khi khởi tạo `Result.Success(0)` ở mức tối ưu `-O2` và `-O3`, đồng thời sửa lỗi parser không kiểm tra un-indentation trong khối `parse_var_decl_group` tại `compiler/src/frontend/parser/stmt_control.vri`.

## 2. Source Issues

- **VIRC-ISS-0086**: Optimized cast consumer traps on literal-zero Result provider while runtime-zero control succeeds.

## 3. Scope

### In Scope

- **Sửa cấu trúc toán hạng `MirOp.Store` trong `sroa.vri`**:
  - Chuẩn hoá trích xuất toán hạng lệnh Store trong `mir_opt_redundant_load_store_elimination`: `st_val = src1`, `st_addr = src2`, `st_aux = aux`.
  - Chỉ loại bỏ store khi hai lệnh ghi vào cùng địa chỉ (`st_addr == st2_addr`) và cùng kích thước (`st_aux == st2_aux`).
- **Sửa Store-to-Load Forwarding**:
  - So sánh `st_addr` với `ld_addr` (`src1(ins2)`) và `st_aux == ld_aux` để chuyển đổi Load thành Move.
- **Sửa phân tích biên của Declaration Group trong Parser**:
  - Trong `compiler/src/frontend/parser/stmt_control.vri`, khi nhóm khai báo dạng khối bắt đầu trên dòng mới sau từ khóa (`first_decl.line > kw_line`), nếu token kế tiếp nằm ở cột thụt lề nhỏ hơn (`tok.line > last_decl_line and tok.col < first_decl.int_val`), nhóm khai báo lập tức kết thúc (`break`).
- **Bảo toàn bóng phạm vi cho khai báo khối**:
  - Trong `compiler/src/semantic/names/walk_decl.vri`, bảo vệ biến cục bộ không bị gán vào biến stdlib toàn cục (`sym_scope == 0`).
- **Kiểm thử hồi quy & Bootstrap**:
  - Tạo fixture `tests/strict_v2/result_literal_zero_opt_e2e.vri`.
  - Kiểm tra consumer suite `test_cast_csprng.vri` trong `iching-vir`.
  - 3-stage bootstrap bit-for-bit identical hash convergence.

### Out of Scope

- Tái cấu trúc bộ tối ưu hóa toàn cục hoặc các pha SSA/LIR khác không liên quan đến Store/Load forwarding.

## 4. Current Architecture

- Trong `compiler/src/ir/mir/opt/sroa.vri`:
  - `mir_opt_redundant_load_store_elimination` trích xuất `st_ptr = dst(ins)`, `st_off = src1(ins)`, `st_val = src2(ins)`.
  - Vì Vir MIR định nghĩa `MirOp.Store` có `dst = none`, `src1 = val`, `src2 = addr`, nên `st_ptr` luôn là `none`, và `st_off` thực chất là giá trị được ghi (`val`).
  - Khi hai lệnh Store liên tiếp ghi cùng một giá trị (chẳng hạn `tag = 0` và `payload = 0`), optimizer so sánh `none == none` và `0 == 0`, kết luận sai lầm rằng hai lệnh ghi vào cùng một ô nhớ và xoá bỏ lệnh ghi tag thứ nhất thành `Nop`.
- Trong `compiler/src/frontend/parser/stmt_control.vri`:
  - `parse_var_decl_group` chỉ kiểm tra token có dạng `ident = expr` mà không kiểm tra độ thụt lề cột đối với khối khai báo đa dòng, khiến các câu lệnh gán bên dưới khối khai báo bị nuốt vào nhóm `VarDeclGroup`.

## 5. Proposed Architecture

- **Sửa toán hạng Store trong `sroa.vri`**:
  - `st_val = mir_instr_src1(ins)`
  - `st_addr = mir_instr_src2(ins)`
  - `st_aux = mir_instr_aux(ins)`
  - So sánh `mir_opnd_is_same(st_addr, st2_addr)` và `st_aux == st2_aux`. Bảo toàn tuyệt đối các lệnh Store có địa chỉ đích khác nhau.
- **Un-indentation Boundary Guard trong Parser**:
  - Thêm điều kiện ngắt: `if first_decl.line > kw_line and tok.line > last_decl_line and tok.col < first_decl.int_val do break end`.

## 6. Design Decisions

### Decision 1: Căn chỉnh chính xác theo quy ước Vir MIR Store
**Decision:** Lệnh `Store` trong Vir MIR luôn có `src1 = val` và `src2 = addr`, không có toán hạng offset riêng biệt. `sroa.vri` phải tuân thủ đúng quy ước này.
**Rationale:** Loại bỏ triệt để hành vi xoá nhầm các lệnh ghi khác địa chỉ nhưng vô tình có cùng giá trị.

### Decision 2: Kết thúc nhóm khai báo khi un-indent
**Decision:** Dừng thu nạp vào `VarDeclGroup` khi dòng kế tiếp có cột thụt lề nhỏ hơn cột của thành phần khai báo đầu tiên trong khối.
**Rationale:** Ngăn chặn việc biến các lệnh gán của thân hàm thành một phần của nhóm khai báo biến cục bộ.

## 7. Implementation Plan

### Phase 1 — Sửa `compiler/src/ir/mir/opt/sroa.vri`
- Cập nhật `st_val`, `st_addr`, `st_aux` và điều kiện so sánh giữa hai lệnh Store liên tiếp.
- Cập nhật Store-to-Load forwarding.

### Phase 2 — Sửa `compiler/src/frontend/parser/stmt_control.vri` và `names/walk_decl.vri`
- Thêm kiểm tra un-indentation cho khối `VarDeclGroup`.
- Bảo toàn bóng phạm vi cục bộ đối với biến stdlib toàn cục.

### Phase 3 — Đồng bộ, Kiểm thử và Bootstrap
- Đồng bộ `compiler/generated/virc.vri`.
- Tạo test `tests/strict_v2/result_literal_zero_opt_e2e.vri`.
- Xác nhận chạy thành công `test_cast_csprng.vri` ở `-O0` đến `-O3`.
- Chạy 3-stage bootstrap bit-for-bit identical.

## 8. Compatibility

- **Source compatibility**: 100% tương thích. Các payload enum có giá trị literal 0 hoạt động chính xác ở mọi mức tối ưu.
- **Binary / ABI**: Không thay đổi ABI.

## 9. Migration

Không yêu cầu migration.

## 10. Validation Plan

- Kiểm thử `result_literal_zero_opt_e2e.vri` ở 4 mức `-O0`, `-O1`, `-O2`, `-O3`.
- Kiểm thử fixture `iching-vir` `test_cast_csprng.vri` ở `-O0`, `-O1`, `-O2`, `-O3`.
- Xác minh disassembly ở `-O2` có cả lệnh lưu tag và lưu payload.
- Kiểm tra hội tụ 3-stage bootstrap: `sha256sum bin/virc_stage2 bin/virc_stage3`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Lệnh Store không rõ địa chỉ làm gián đoạn tối ưu | Thấp | Thấp | Dừng tìm kiếm an toàn (`stop = 1`) khi gặp store không trùng khớp địa chỉ |

## 12. Rollback Strategy

Khôi phục `compiler/src/ir/mir/opt/sroa.vri` và `compiler/src/frontend/parser/stmt_control.vri` từ git commit trước đó và chạy `python3 tools/sync_virc.py`.

## 13. Exit Criteria

- [x] Lệnh ghi tag của `Result.Success(0)` không bị xoá ở `-O2`/`-O3`.
- [x] Test `result_literal_zero_opt_e2e.vri` đạt PASS ở cả 4 mức `-O0`–`-O3`.
- [x] Consumer suite `test_cast_csprng.vri` PASS ở cả 4 mức `-O0`–`-O3`.
- [x] 3-stage bootstrap bit-for-bit hash identical.
- [x] Báo cáo `VIRC-RPT-0088` hoàn tất, đóng `VIRC-ISS-0086`.

## 14. Related Papers

- `VIRC-ISS-0086`: Optimized cast consumer traps on literal-zero Result provider while runtime-zero control succeeds.
- `VIRC-RPT-0088`: Correct MIR Store redundant elimination operands and declaration group unindent verification.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-25 | Initial implementation plan for VIRC-ISS-0086 |
| 2026-10-25 | Verified and linked VIRC-RPT-0088 |
