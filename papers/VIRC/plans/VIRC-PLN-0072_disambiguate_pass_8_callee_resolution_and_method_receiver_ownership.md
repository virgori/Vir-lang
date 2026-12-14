---
id: "VIRC-PLN-0072"
type: "PLAN"
domain: "VIRC"
title: "Disambiguate Pass 8 callee resolution and method receiver ownership"
status: "COMPLETED"
created: "2026-10-25"
updated: "2026-10-28"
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
    - "VIRC-PLN-0080"
  reports:
    - "VIRC-RPT-0087"
    - "VIRC-RPT-0097"
supersedes: null
superseded_by: null
tags:
  - "pass8"
  - "borrow-checker"
  - "callee-identity"
  - "e5001"
---

# VIRC-PLN-0072 — Disambiguate Pass 8 callee resolution and method receiver ownership

## 1. Objective

Triển khai cơ chế phân giải callee chính xác theo ngữ cảnh kiểu và namespace trong Pass 8 (Borrow Checker / Ownership Analysis), khắc phục triệt để lỗi tra cứu hàm theo tên đơn (`pass8_find_func(fname)`), sửa lỗi lệch chỉ số tham số khi hàm có receiver `this`, và bật phân tích ownership cho thân method bên trong các thực thể (`EntityDef` và `PackedDef`).

## 2. Source Issues

- **VIRC-ISS-0085**: Pass 8 name-only callee lookup causes spurious ownership moves (462 spurious ownership diagnostics reported on codebase, reproduction confirmed via `HolderA.set` vs `HolderB.set(ref item, 1)` triggering `E5001: Value was moved here`).

## 3. Scope

### In Scope

- **Lập chỉ mục method theo thực thể**: Trong `compiler/src/semantic/borrow/funcs.vri`, khi duyệt `AstType.EntityDef` và `AstType.PackedDef`, lập chỉ mục các method theo định danh đầy đủ `EntityName.methodName`, tuyệt đối không ghi đè vào bảng tên trần toàn cục.
- **Phân giải callee có cấu trúc**: Bổ sung hàm `pass8_resolve_callee(node: &AstNode) -> AstNode` trong `borrow/funcs.vri`:
  - `MethodCall` với `builtin_id == 201`: trích xuất `base_ent_name` từ `node.name2` và tìm `base_ent_name.methodName` trong Pass 8 func map hoặc qua fallback `typecheck_find_entity_method(ent_ast, node.name)`.
  - `MethodCall` với `builtin_id == 203`: tra cứu theo canonical identity hoặc module qualification đã được Pass 6 gắn vào `node.name` / `node.name2`.
  - `Call`: tra cứu trực tiếp theo tên hàm tự do hoặc canonical identity.
- **Chuẩn hoá ánh xạ tham số call site**: Điều chỉnh tính toán `param_idx` và `projected_param_idx` trong `compiler/src/semantic/borrow/walk_call.vri`:
  - Khi callee có khai báo tham số `this` ngầm/tường minh (`pass8_func_has_this(callee_fn) == 1`), đối số thứ nhất (`i = 1`) ánh xạ vào tham số 1 (`param_idx = 1`), bỏ qua `this` ở vị trí 0.
  - Khi callee không có `this` trong danh sách con, đối số thứ nhất ánh xạ vào tham số 0 (`param_idx = 0`).
  - UFCS calls (`builtin_id == 203`): đối số 0 (`i = 0`) là đối số đầu tiên của hàm tự do, ánh xạ vào `param_idx = 0`.
- **Duyệt thân method trong Entity**: Trong `compiler/src/semantic/sem_pass8_borrow.vri`, khi gặp `AstType.EntityDef` hoặc `AstType.PackedDef`, lặp qua các con là `AstType.FuncDef` và gọi `pass8_walk_func_def(symbols, scopes, diag, ch)` để phân tích borrow check cho toàn bộ thân method.
- **Kiểm thử hồi quy**: Tạo bộ fixture e2e kiểm tra va chạm tên method `set`/`get`/`len`, kiểm tra `ref` method argument không bị move, và kiểm tra use-after-move trong method body bị từ chối chính xác với E5001.

### Out of Scope

- Tái cấu trúc pipeline Pass 6 Typecheck (Pass 6 đã gắn đủ `builtin_id = 201 / 203`, `node.name2` và canonical identity).
- Sửa đổi AST allocator hoặc token layout.

## 4. Current Architecture

- `pass8_collect_funcs(node, func_map)` duyệt toàn bộ cây AST bằng hàng đợi phẳng. Bất kỳ `FuncDef` nào (kể cả method con của `EntityDef`) đều được lập chỉ mục chỉ bằng tên trần `pass8_ast_name(cur)`. Bảng băm chèn vào đầu bucket làm method/hàm khai báo sau che khuất hoàn toàn hàm cùng tên khai báo trước.
- `pass8_walk_call` chỉ gọi `pass8_find_func(call_name)` với `call_name = node.name`.
- `walk_call.vri:61-64` áp dụng logic cứng `param_idx = i - 1` cho mọi `MethodCall` (ngoại trừ 203), không kiểm tra xem `callee_fn.children[0]` có phải là `this` hay là tham số thông thường, dẫn đến lệch vị trí kiểm tra `ref` vs by-value move.
- `sem_pass8_borrow.vri:130` bỏ qua toàn bộ `AstType.EntityDef` và `AstType.PackedDef` (`out 0`), khiến thân method không bao giờ được borrow checker kiểm tra.

## 5. Proposed Architecture

- **Chỉ mục hàm phân cấp (Namespaced & Canonical Indexing)**:
  - Bảng `g_pass8_func_map` lưu method dưới dạng `Entity.method`.
  - Free functions lưu dưới dạng `func_name` và `module.func_name`.
  - Hỗ trợ fallback tra cứu qua các bucket Pass 6 đã được xây dựng sẵn (`g_pass6_entity_buckets`, `g_pass6_func_canon_buckets`).
- **Callee Disambiguation**:
  - `pass8_resolve_callee` sử dụng `builtin_id` do Pass 6 thiết lập (201 cho entity method, 203 cho UFCS free function) và thông tin entity từ `node.name2`.
- **Receiver-Aware Parameter Resolution**:
  - `pass8_func_has_this(fn_node)` phát hiện sự tồn tại của `this` ở tham số vị trí 0 của callee.
  - Ánh xạ chính xác argument tại call site sang đúng parameter của declaration.
- **Entity Method Body Traversal**:
  - `AstType.EntityDef` và `AstType.PackedDef` được duyệt các nút con `AstType.FuncDef` bằng `pass8_walk_func_def`.

## 6. Design Decisions

### Decision 1: Phân tách không gian tên Entity Method và Free Function

**Decision:** Không lưu method của entity vào `g_pass8_func_map` bằng tên trần đơn lẻ. Method chỉ được lưu dưới khoá `EntityName.methodName`.
**Rationale:** Loại bỏ triệt để hiện tượng method của một entity vô tình che khuất free function hoặc method của entity khác cùng tên (như `TomlValue.set` vs `BufferNamespace.set`).

### Decision 2: Sử dụng `builtin_id` từ Pass 6 để phân nhánh phân giải

**Decision:** Tại call site trong `walk_call`, sử dụng `node.builtin_id` (201: Entity Method, 203: UFCS Free Function) để định hướng quy trình tìm callee.
**Rationale:** Pass 6 Typecheck đã hoàn tất việc giải quyết nạp chồng, method dispatch, và type compatibility. Pass 8 tái sử dụng quyết định chính xác đó thay vì tự suy đoán lại kiểu receiver từ đầu.

### Decision 3: Chuẩn hoá chỉ số tham số dựa trên `pass8_func_has_this`

**Decision:** Kiểm tra xem `callee_fn` có con đầu tiên là `this` hay không để quyết định bước dịch chỉ số (`i` khi có `this`, `i - 1` khi không có `this`).
**Rationale:** Parser Vir hỗ trợ cả cú pháp method có khai báo `this` tường minh (`method set(this, k, v)`) lẫn cú pháp rút gọn (`method set(k, v)`).

## 7. Implementation Plan

### Phase 1 — Cập nhật `compiler/src/semantic/borrow/funcs.vri`

- Thêm hàm `pass8_extract_base_entity_name(type_str: string) -> string`.
- Thêm hàm `pass8_func_has_this(fn_node: &AstNode) -> int`.
- Cập nhật `pass8_collect_funcs`:
  - Khi gặp `AstType.EntityDef` hoặc `AstType.PackedDef`, duyệt các con `FuncDef` và lập chỉ mục `EntityName.methodName`. Không đẩy các `FuncDef` này vào queue duyệt tự do.
  - Khi gặp `AstType.FuncDef` tự do, lập chỉ mục `fname` và `module.fname`.
- Thêm hàm `pass8_resolve_callee(node: &AstNode) -> AstNode`.

### Phase 2 — Cập nhật `compiler/src/semantic/borrow/walk_call.vri`

- Thay thế `let callee_fn = pass8_find_func(call_name)` bằng `let callee_fn = pass8_resolve_callee(node)`.
- Cập nhật cách tính `param_idx` và `projected_param_idx`:
  - Nếu `node.builtin_id != 203`: kiểm tra `pass8_func_has_this(callee_fn)`.
  - Nếu có `this`: `param_idx = i`.
  - Nếu không có `this`: `param_idx = i - 1`.

### Phase 3 — Bật Borrow Checking cho thân method trong `compiler/src/semantic/sem_pass8_borrow.vri`

- Xử lý riêng `nt == AstType.EntityDef` và `nt == AstType.PackedDef`:
  - Lặp qua các con; nếu con là `AstType.FuncDef`, gọi `pass8_walk_func_def(symbols, scopes, diag, child)`.
  - Trả về 0 để không duyệt qua các trường identifier tự do.

### Phase 4 — Đồng bộ generated compiler, Bootstrap và Regression Tests

- Chạy `python3 tools/sync_virc.py`.
- Thực hiện 3-stage bootstrap (`bin/virc_stage1` -> `bin/virc_stage2` -> `bin/virc_stage3`) và kiểm tra mã băm bit-for-bit giống nhau.
- Thêm test case e2e `tests/strict_v2/pass8_callee_disambiguation_e2e.vri`.
- Chạy toàn bộ test suites (`run_tests.sh`, backend convergence gates).

## 8. Compatibility

- **Source compatibility**: Giữ nguyên cú pháp và quy tắc ngôn ngữ Vir hiện tại. Code hợp lệ trước đây bị từ chối do lỗi giả E5001 nay sẽ biên dịch thành công.
- **Parser compatibility**: Không thay đổi parser hay grammar.
- **LSP / IDE Facts**: Cải thiện độ chính xác của IDE facts loan tracking do callee parameters được nhận diện đúng.

## 9. Migration

No migration required. Codebase được giải phóng khỏi các workaround tạm thời để tránh va chạm tên method.

## 10. Validation Plan

- Tái hiện lỗi trên fixture kiểm soát (`HolderA.set` vs `HolderB.set`) trước và sau khi sửa.
- Chạy `tests/strict_v2/pass8_callee_disambiguation_e2e.vri`.
- Chạy toàn bộ test suites của compiler: Group 27, backend convergence gates (62/62), strict_v2.
- Kiểm tra tính hội tụ 3-stage bootstrap: `sha256sum bin/virc_stage2 bin/virc_stage3` phải trùng khớp tuyệt đối.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Method trong stdlib trước đây có lỗi borrow ẩn nay bị phát hiện khi bật walk method body | Thấp | Trung bình | Kiểm tra kết quả biên dịch toàn bộ stdlib và tests trong stage 1; sửa bất kỳ lỗi borrow thực tế nào nếu có |
| Một số call site không có `builtin_id` (chưa qua Pass 6) | Rất thấp | Thấp | Pass 8 luôn chạy sau Pass 6 trong pipeline chuẩn; cung cấp fallback trích xuất tên entity từ `node.name2` |

## 12. Rollback Strategy

Nếu phát sinh hồi quy bootstrap, hoàn nguyên các thay đổi trong `compiler/src/semantic/borrow/` và `compiler/src/semantic/sem_pass8_borrow.vri`, sau đó chạy lại `python3 tools/sync_virc.py` và khôi phục từ commit gần nhất.

## 13. Exit Criteria

- [x] Lập chỉ mục method theo `Entity.method` hoàn tất trong `funcs.vri`.
- [x] `pass8_resolve_callee` phân giải đúng callee cho cả Entity Method, UFCS và direct call.
- [x] Tham số method và receiver `this` ánh xạ đúng chỉ số trong `walk_call.vri`.
- [x] Thân method trong `EntityDef` và `PackedDef` được borrow-check đầy đủ.
- [x] Test reproduction `tests/strict_v2/pass8_callee_disambiguation_e2e.vri` PASS.
- [x] 3-stage bootstrap hoàn tất với binary hash bit-for-bit identical.
- [x] Toàn bộ 62/62 backend convergence gates và compiler test groups PASS.
- [x] Báo cáo nghiệm thu `VIRC-RPT-0087` được tạo, `VIRC-ISS-0085` chuyển sang CLOSED.

## 14. Related Papers

- `VIRC-ISS-0085`: Pass 8 name-only callee lookup causes spurious ownership moves.
- `VIRC-RPT-0087`: Disambiguate Pass 8 callee resolution and method receiver ownership.
- `VIR-SPC-0017`: Affine ownership, move semantics and borrow checker specification.
- `VIR-SPC-0022`: Lexical method ownership and implicit receiver specification.
- `VIR-SPC-0023`: Callee selection, UFCS, and priority rules.

## Post-closure Audit — 2026-10-28

0085: module-qualified/indirect move negative controls fail; follow W1.

This plan retains COMPLETED as the historical implementation record. Current
remediation is a separate REVIEW plan, VIRC-PLN-0080, supported by
VIRC-RPT-0097. Historical checked exit criteria are not current certification
after the linked ISSUE was reopened. Do not retrofit the prior architecture
or discard passing controls/failed checkpoints.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-25 | Initial implementation plan for VIRC-ISS-0085 |
| 2026-10-25 | Linked VIRC-RPT-0087 |
| 2026-10-28 | Linked VIRC-PLN-0080 |

| 2026-10-28 | Added post-closure audit pointer to VIRC-PLN-0080 / VIRC-RPT-0097; retained historical COMPLETED status and earlier evidence. |
| 2026-10-28 | Linked VIRC-RPT-0097 |
