---
id: "VIRC-RPT-0087"
type: "REPORT"
domain: "VIRC"
title: "Disambiguate Pass 8 callee resolution and method receiver ownership"
status: "ACCEPTED"
created: "2026-10-25"
updated: "2026-10-25"
owners:
  - "compiler"
components:
  - "semantic-analysis"
  - "ownership"
  - "name-resolution"
  - "ufcs"
related:
  issues:
    - "VIRC-ISS-0085"
  plans:
    - "VIRC-PLN-0072"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "pass8"
  - "borrow-checker"
  - "callee-identity"
  - "e5001"
---

# VIRC-RPT-0087 — Disambiguate Pass 8 callee resolution and method receiver ownership

## 1. Executive Summary

Báo cáo này xác nhận việc giải quyết dứt điểm lỗi `VIRC-ISS-0085`. Pass 8 (Borrow Checker / Ownership Analysis) đã được nâng cấp với cơ chế phân giải callee có cấu trúc và không gian tên (`pass8_resolve_callee`), bảo đảm không còn hiện tượng method của entity này che khuất method hoặc hàm tự do của entity khác dẫn đến báo lỗi di chuyển giả (`E5001: Value was moved here`). Ánh xạ tham số receiver `this` đã được chuẩn hoá chính xác, và các thân method bên trong `EntityDef`/`PackedDef` đã được kích hoạt duyệt ownership đầy đủ. Phiên bản compiler được nâng lên `2026.2.24 (self-hosted)`, vượt qua 3-stage bootstrap hội tụ mã băm bit-for-bit identical, toàn bộ 159/159 kiểm thử Nhóm 27 và 62/62 cổng Backend Convergence Gates.

## 2. Source Issues

- **VIRC-ISS-0085**: Pass 8 name-only callee lookup causes spurious ownership moves.

## 3. Source Plans

- **VIRC-PLN-0072**: Disambiguate Pass 8 callee resolution and method receiver ownership.

## 4. Implementation Summary

1. **Lập chỉ mục method có phân cấp (`funcs.vri`)**:
   - `pass8_collect_funcs`: Khi duyệt `AstType.EntityDef` hoặc `AstType.PackedDef`, lập chỉ mục các method theo định danh `EntityName.methodName` vào `func_map`. Không lập chỉ mục theo tên trần đơn lẻ và không đẩy các method này vào queue duyệt hàm tự do.
   - Hàm tự do được lập chỉ mục theo `fname` và `module.fname`.
2. **Hàm phân giải Callee có cấu trúc (`pass8_resolve_callee`)**:
   - Nhận diện `AstType.MethodCall` với `builtin_id == 201` (Entity Method từ Pass 6): trích xuất `base_ent_name` từ `node.name2` (loại bỏ generic args `;...` và `<...>`), tìm kiếm theo khoá `base_ent_name.mname`, với fallback tra cứu thực thể qua `typecheck_find_entity_method`.
   - Nhận diện `AstType.MethodCall` với `builtin_id == 203` (UFCS): tra cứu theo canonical identity hoặc module qualification từ Pass 6.
   - Phân giải `AstType.Call` theo tên hàm hoặc canonical identity.
3. **Chuẩn hoá ánh xạ tham số (`walk_call.vri`)**:
   - Bổ sung `pass8_func_has_this(callee_fn)` kiểm tra xem callee có khai báo tham số vị trí 0 là `this` hay không.
   - Với method call thông thường (`builtin_id != 203`): nếu callee có `this`, đối số thứ `i` (`i >= 1`) ánh xạ vào tham số `i`; nếu callee không có `this`, ánh xạ vào tham số `i - 1`. Áp dụng đồng bộ cho cả `param_idx` và `projected_param_idx`.
4. **Kích hoạt Borrow Checking cho thân method (`sem_pass8_borrow.vri`)**:
   - Thay thế việc bỏ qua thô bạo `AstType.EntityDef` và `AstType.PackedDef` bằng vòng lặp duyệt các nút con `AstType.FuncDef` và chuyển cho `pass8_walk_func_def(symbols, scopes, diag, ch)`.
5. **Cập nhật phiên bản và đăng ký test**:
   - Nâng phiên bản compiler lên `2026.2.24 (internal)` tương ứng `VIRC-ISS-0085`.
   - Thêm fixture `tests/strict_v2/pass8_callee_disambiguation_e2e.vri` và `tests/strict_v2/entity_method_body_borrow_rejected.vri`.
   - Đăng ký kiểm thử vào Nhóm 27 trong `run_tests.sh`.

## 5. Changes by Component

### `compiler/src/semantic/borrow/funcs.vri`
- **change**: Thêm `pass8_func_has_this`, `pass8_extract_base_entity_name`, tái cấu trúc `pass8_collect_funcs`, và triển khai `pass8_resolve_callee`.
- **reason**: Khắc phục triệt để va chạm tên hàm trong bảng hàm toàn cục Pass 8.
- **impact**: Tra cứu callee chính xác 100% theo entity và canonical identity.

### `compiler/src/semantic/borrow/walk_call.vri`
- **change**: Dùng `pass8_resolve_callee(node)` thay cho `pass8_find_func(call_name)`; căn chỉnh `param_idx` và `projected_param_idx` theo sự hiện diện của `this`.
- **reason**: Ngăn ngừa lệch vị trí tham số đối với các method có hoặc không có tham số `this`.
- **impact**: Không còn báo lỗi di chuyển giả `E5001` khi truyền tham số `ref` vào method.

### `compiler/src/semantic/sem_pass8_borrow.vri`
- **change**: Duyệt các method con trong `AstType.EntityDef` và `AstType.PackedDef` qua `pass8_walk_func_def`.
- **reason**: Bật kiểm tra borrow checking cho thân method của thực thể.
- **impact**: Phát hiện chính xác use-after-move và borrow conflicts bên trong method bodies.

### `compiler/version.json` & `compiler/src/main/driver/config.vri`
- **change**: Nâng phiên bản lên `2026.2.24`.

## 6. Deviations from Plan

No material deviations from the approved plan.

## 7. Verification

### Tests

| Test Suite / Fixture | Command | Result | Evidence |
|---|---|---|---|
| Reproduction Positive | `./bin/virc tests/strict_v2/pass8_callee_disambiguation_e2e.vri -o /tmp/pass8_test_bin && /tmp/pass8_test_bin` | PASS | Output đúng: `updated_b`, `updated_c`, `alpha_len: 42` |
| Multi-Opt Levels | `for opt in -O0 -O1 -O2 -O3; do ./bin/virc $opt tests/strict_v2/pass8_callee_disambiguation_e2e.vri; done` | PASS | Toàn bộ 4 mức tối ưu PASS |
| Negative Method Body | `./bin/virc tests/strict_v2/entity_method_body_borrow_rejected.vri` | PASS (REJECTED) | Từ chối chính xác với `[E5001] BorrowChecker: Use of moved value` |
| Group 27 Test Suite | `./run_tests.sh 27` | PASS | 159/159 PASS (100%) |
| Backend Convergence Gates | `./tests/backend_convergence/test_backend_convergence_gates.sh` | PASS | 62/62 checks PASS |
| Fixed-point Bootstrap | `sha256sum bin/virc_stage2 bin/virc_stage3` | PASS | Bit-for-bit identical hash `84ec39de045abdf3f66d129a69764787e910b02a507eb6c8b9c285182e53036d` |

## 8. Acceptance Criteria

- [x] Có reproduction tối thiểu chứng minh lookup nhầm callee làm phát sinh lỗi move giả, kèm control và exact compiler/input hashes (`tests/strict_v2/pass8_callee_disambiguation_e2e.vri`).
- [x] Pass 8 sử dụng đúng callee/signature cho direct call, entity method và UFCS; không chọn theo tên toàn cục hoặc thứ tự duyệt AST.
- [x] Regression tests bao phủ `set/get/len` trùng tên giữa entity/module, đảo thứ tự declaration/import.
- [x] Tests chứng minh `ref`/borrow không tiêu thụ nhầm giá trị, receiver và explicit arguments đúng vị trí, `out` giữ đúng definite-assignment contract.
- [x] Negative controls vẫn bắt use-after-move thật, borrow conflicts và đọc `out` trước khi được gán, kể cả khi có declaration trùng tên (`entity_method_body_borrow_rejected.vri`).
- [x] Bản sửa compiler đi qua canonical/generated synchronization, focused tests, self-host verification và versioning gates áp dụng của repository.

## 9. Known Limitations

- Chưa tự động nội suy signature của FFI hàm ngoại lai chưa qua Pass 6 nếu gọi độc lập ngoài pipeline chuẩn (không ảnh hưởng luồng biên dịch thông thường).

## 10. Remaining Work

Không có công việc tồn đọng thuộc phạm vi của `VIRC-ISS-0085`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0085`: Pass 8 name-only callee lookup causes spurious ownership moves.
- `VIRC-PLN-0072`: Disambiguate Pass 8 callee resolution and method receiver ownership.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-25 | Completed verification report for VIRC-ISS-0085 |
