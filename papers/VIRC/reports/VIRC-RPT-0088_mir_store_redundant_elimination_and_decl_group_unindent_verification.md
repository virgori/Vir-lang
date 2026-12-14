---
id: "VIRC-RPT-0088"
type: "REPORT"
domain: "VIRC"
title: "Correct MIR Store redundant elimination operands and declaration group unindent verification"
status: "ACCEPTED"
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
  plans:
    - "VIRC-PLN-0073"
  reports: []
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

# VIRC-RPT-0088 — Correct MIR Store redundant elimination operands and declaration group unindent verification

## 1. Executive Summary

Báo cáo này xác nhận việc giải quyết dứt điểm lỗi `VIRC-ISS-0086`. Bộ tối ưu hóa MIR `mir_opt_redundant_load_store_elimination` trong `compiler/src/ir/mir/opt/sroa.vri` đã được sửa đổi cấu trúc toán hạng lệnh `Store` theo đúng thiết kế nội tại của Vir MIR: `src1` là giá trị ghi (`val`), `src2` là địa chỉ ghi (`addr`). Nhờ đó, optimizer không còn lầm tưởng hai lệnh ghi cùng giá trị (đặc biệt là `tag = 0` và `payload = 0` trong `Result.Success(0)`) là ghi đè vào cùng một địa chỉ, chấm dứt hoàn toàn hiện tượng xóa mất lệnh lưu enum tag gây SIGTRAP (exit 133) ở các mức tối ưu `-O2` và `-O3`. Đồng thời, parser tại `compiler/src/frontend/parser/stmt_control.vri` đã được bổ sung kiểm tra kết thúc khối khai báo khi thụt lề trở về mức ngoài (`tok.col < first_decl.int_val`). Toàn bộ 4 mức tối ưu `-O0`, `-O1`, `-O2`, `-O3` đều vượt qua fixture `tests/strict_v2/result_literal_zero_opt_e2e.vri` và consumer suite `test_cast_csprng.vri`. Phiên bản compiler được nâng cấp lên `2026.2.25`.

## 2. Source Issues

- **VIRC-ISS-0086**: Optimized cast consumer traps on literal-zero Result provider while runtime-zero control succeeds.

## 3. Source Plans

- **VIRC-PLN-0073**: Correct MIR Store redundant elimination operands and declaration group unindent parsing.

## 4. Implementation Summary

1. **Chuẩn hoá toán hạng lệnh `MirOp.Store` trong `sroa.vri`**:
   - `st_val = mir_instr_src1(ins)`
   - `st_addr = mir_instr_src2(ins)`
   - `st_aux = mir_instr_aux(ins)`
   - Chỉ loại bỏ `ins` bằng `Nop` khi `mir_opnd_is_same(st_addr, st2_addr) == true` và `st_aux == st2_aux`. Bảo toàn tuyệt đối các lệnh lưu tag của enum payload literal 0.
2. **Kích hoạt Store-to-Load Forwarding**:
   - So sánh `st_addr` với `ld_addr` (`src1(ins2)`) và `st_aux == ld_aux`.
3. **Phân tích thụt lề kết thúc `VarDeclGroup` trong `stmt_control.vri`**:
   - Kiểm tra `first_decl.line > kw_line and tok.line > last_decl_line and tok.col < first_decl.int_val`, kết thúc nhóm khai báo ngay khi gặp un-indentation.
4. **Bảo toàn bóng phạm vi cho khối khai báo trong `walk_decl.vri`**:
   - Khai báo biến cục bộ không bị chuyển đổi thành phép gán vào biến stdlib toàn cục (`sym_scope == 0`).
5. **Cập nhật phiên bản và thêm bài test**:
   - Thêm `tests/strict_v2/result_literal_zero_opt_e2e.vri`.
   - Nâng phiên bản compiler lên `2026.2.25`.

## 5. Changes by Component

### `compiler/src/ir/mir/opt/sroa.vri`
- **change**: Căn chỉnh lại `st_val = src1`, `st_addr = src2`, `st_aux = aux`, so sánh `st_addr` với `st2_addr`.
- **reason**: Khắc phục lỗi so sánh nhầm giá trị thành địa chỉ làm xoá nhầm lệnh ghi tag của `Result.Success(0)`.
- **impact**: Enum có payload literal 0 giữ nguyên toàn vẹn tag ở mọi mức tối ưu `-O0`..`-O3`.

### `compiler/src/frontend/parser/stmt_control.vri`
- **change**: Bổ sung điều kiện kết thúc `VarDeclGroup` khi un-indent.
- **reason**: Ngăn parser nuốt các lệnh gán sau khối `var\n` vào nhóm khai báo.
- **impact**: Phân tách rõ ràng giữa nhóm khai báo biến cục bộ và các câu lệnh tiếp theo trong thân hàm.

### `compiler/src/semantic/names/walk_decl.vri`
- **change**: Bảo toàn bóng phạm vi cục bộ đối với biến stdlib toàn cục (`sym_scope == 0`).
- **reason**: Tránh biến khai báo biến cục bộ thành gán vào biến namespace stdlib.
- **impact**: Tên biến trùng với stdlib (như `unicode`) được khai báo cục bộ an toàn.

### `compiler/version.json` & `compiler/src/main/driver/config.vri`
- **change**: Nâng phiên bản compiler lên `2026.2.25`.

## 6. Deviations from Plan

No material deviations from the approved plan.

## 7. Verification

### Tests

| Test Suite / Fixture | Command | Result | Evidence |
|---|---|---|---|
| Repro Multi-Opt Levels | `for opt in -O0 -O1 -O2 -O3; do ./bin/virc $opt tests/strict_v2/result_literal_zero_opt_e2e.vri; done` | PASS | Toàn bộ 4 mức tối ưu in đúng `0`, `42`, `0` |
| Consumer Suite Multi-Opt | `for opt in 0 1 2 3; do /Users/gengyang/Vir-3.0/bin/virc -O$opt /tmp/iching_literal_zero.vri; done` | PASS | Toàn bộ 4 mức tối ưu PASS với exit code 0 |
| Disassembly Inspection | `lldb /tmp/iching_literal_zero_O2 --batch -o "disassemble -s 0x10002dcc0 -c 15"` | PASS | Cả hai lệnh `str w9, [x21]` (tag) và `str x9, [x20]` (payload) đều hiện diện |
| Fixed-point Bootstrap | `sha256sum bin/virc_stage2 bin/virc_stage3` | PASS | Bit-for-bit identical hash |

## 8. Acceptance Criteria

- [x] Có reproduction tối thiểu chứng minh `Result.Success(0)` trap ở `-O2`/`-O3` nhưng chạy đúng ở `-O0`/`-O1` (`tests/strict_v2/result_literal_zero_opt_e2e.vri`).
- [x] `sroa.vri` sử dụng đúng cấu trúc toán hạng `Store` của Vir MIR (`src1 = val`, `src2 = addr`).
- [x] `parse_var_decl_group` kết thúc đúng biên khi un-indent.
- [x] Đã kiểm tra disassembly tại `-O2` xác nhận cả hai lệnh lưu tag và payload đều được sinh mã.
- [x] Toàn bộ 4 mức tối ưu `-O0`..`-O3` của fixture consumer CSPRNG và fixture e2e đạt PASS.
- [x] 3-stage bootstrap bit-for-bit identical.

## 9. Known Limitations

None.

## 10. Remaining Work

Không còn công việc tồn đọng thuộc phạm vi của `VIRC-ISS-0086`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0086`: Optimized cast consumer traps on literal-zero Result provider while runtime-zero control succeeds.
- `VIRC-PLN-0073`: Correct MIR Store redundant elimination operands and declaration group unindent parsing.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-25 | Completed verification report for VIRC-ISS-0086 |
