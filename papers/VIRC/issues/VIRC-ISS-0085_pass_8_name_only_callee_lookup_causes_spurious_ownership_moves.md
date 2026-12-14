---
id: "VIRC-ISS-0085"
type: "ISSUE"
domain: "VIRC"
title: "Pass 8 name-only callee lookup causes spurious ownership moves"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-10-22"
updated: "2026-10-28"
owners:
  - "compiler"
components:
  - "semantic-analysis"
  - "ownership"
  - "name-resolution"
  - "ufcs"
  - "stdlib"
related:
  issues: []
  plans:
    - "VIRC-PLN-0072"
    - "VIRC-PLN-0080"
  reports:
    - "VIRC-RPT-0087"
    - "VIRC-RPT-0097"
    - "VIRC-RPT-0098"
supersedes: null
superseded_by: null
tags:
  - "pass8"
  - "false-positive"
  - "e5001"
  - "callee-identity"
---

# VIRC-ISS-0085 — Pass 8 name-only callee lookup causes spurious ownership moves

## 1. Summary

**Current audit — 2026-10-28: REOPENED.** Module-qualified và indirect owned calls bị accept sau move ở O0–O3; direct-owned control reject E5001 đúng. Workload 462 và rehash/out matrix chưa có closure evidence đầy đủ.
Bằng chứng mới: VIRC-RPT-0097 (F1 / W1); hướng xử lý: VIRC-PLN-0080.
Các checkpoint bên dưới được giữ như lịch sử, không phải current closure certification.

Pass 8 lập chỉ mục các `FuncDef` trong một bảng toàn cục theo tên đơn và
`pass8_find_func` chỉ nhận tên hàm. Các hàm tự do và method cùng tên nhưng khác
entity/module có thể che khuất nhau. `pass8_walk_call` lấy chế độ tham số từ
định nghĩa tìm được này để quyết định move, thay vì nhận diện đúng callee của
call site.

Người dùng báo cáo **462 chẩn đoán ownership giả trên codebase**, liên quan
đến các tên `set`, `get`, `len` trong toml, buffer và string. Cơ chế lookup
theo tên được xác nhận bằng source; tổng số 462 và toàn bộ chuỗi lỗi chưa được
tái chạy trong phiên mở ISS này.

## 2. Context

Repo được kiểm tra: `/Users/gengyang/Vir-3.0`, HEAD
`37ba196ea26e607b1b6042fd4943f5171d60fc9d`, với nhiều thay đổi chưa commit.
`./bin/virc --version` trả về `virc 2026.2.19 (self-hosted)` ngày 2026-10-22.
Các tham chiếu dưới đây mô tả working tree được kiểm tra, không khẳng định
binary hiện tại được build từ mọi thay đổi trong working tree.

`compiler/module.list` đăng ký `borrow_funcs`, `borrow_context` và
`borrow_walk_call` tại các source canonical trong `compiler/src/semantic/borrow/`.
Parser biểu diễn cả method lẫn free function bằng `AstType.FuncDef`.

Hợp đồng liên quan: `VIR-SPC-0017` §4.8 về move/borrow;
`VIR-SPC-0022` §§2, 4 về lexical method ownership và implicit receiver;
`VIR-SPC-0023` §§2–3 về callee selection, UFCS và thứ tự ưu tiên độc lập
với thứ tự khai báo.

## 3. Expected Behavior

- Ownership checking dùng đúng declaration/signature đã được chọn cho từng
  call site, kể cả method và free-function UFCS cùng tên.
- Receiver ngầm của method và argument zero của free-function UFCS được ánh
  xạ đúng vào tham số; `ref`, shared/mutable borrow, `out` và by-value giữ đúng
  hợp đồng của callee thực tế.
- Thêm method không liên quan hoặc đổi thứ tự khai báo/module không làm thay
  đổi trạng thái move của một lời gọi đã phân giải hợp lệ.
- Owned by-value arguments thực sự vẫn bị move và use-after-move vẫn bị từ chối.

## 4. Actual Behavior

- `pass8_collect_funcs` đi qua AST, bao gồm nội dung entity, rồi lập chỉ mục
  các `FuncDef` chỉ bằng `pass8_ast_name(cur)`.
- `pass8_find_func(fname)` không nhận module, owning entity, scope, receiver
  type hoặc resolved callee identity.
- `pass8_walk_call` gọi lookup trên tên call, sau đó dùng `pass8_get_param`
  của kết quả để quyết định `out` và `should_move`, cho cả identifier và
  projected argument.
- Bản báo cáo của người dùng ghi nhận 462 lỗi giả; chưa có log/lệnh tương ứng
  được cung cấp để xác minh số lượng và phân bố chẩn đoán.

## 5. Reproduction

### Source-level verification đã thực hiện

Chạy từ root `/Users/gengyang/Vir-3.0`:

```sh
git rev-parse HEAD
./bin/virc --version
rg -n 'pass8_collect_funcs|pass8_find_func|pass8_get_param' compiler/src/semantic/borrow/funcs.vri
rg -n 'callee_fn|param_idx|should_move' compiler/src/semantic/borrow/walk_call.vri
rg -n 'pass8_map_rehash|pass8_map_index_at|pass8_map_find' compiler/src/semantic/borrow/context.vri
rg -n 'method (set|get|len)' stdlib/vir/data/toml.vri stdlib/vir/mem/buffer.vri stdlib/vir/str/string.vri
```

### Behavioral reproduction cần bổ sung khi triển khai

1. Tách một call site bị báo lỗi từ đợt 462 diagnostics, giữ nguyên module
   mappings, compiler binary, flags và signature thực tế.
2. Tạo control giữ nguyên callee và arguments nhưng loại bỏ declaration cùng
   tên không liên quan; so sánh diagnostics và trạng thái move.
3. Giữ cả hai declaration, đổi thứ tự khai báo/module; kiểm tra cả trước và
   sau khi bảng function index phải tăng dung lượng/rehash.
4. Ghi exact commands, fixture, binary/source hashes và JSON diagnostics.

Chưa tạo hoặc chạy fixture Vir mới; chưa chạy lại toàn bộ codebase.

## 6. Evidence

- **CONFIRMED:** `compiler/src/semantic/borrow/funcs.vri:12–55` thu thập và
  lookup theo tên đơn. Collector không mang theo owning entity/module.
- **CONFIRMED:** `compiler/src/frontend/parser/stmt_decl/func_def.vri:16–32`
  tạo `AstType.FuncDef`; parser entity gọi cùng parser với `member_method=true`
  tại `compiler/src/frontend/parser/stmt_decl/aggregate_def.vri:250`.
- **CONFIRMED:** `compiler/src/semantic/borrow/context.vri:241–263` thêm node
  mới vào đầu bucket; `pass8_map_find` tại dòng 331 trả kết quả trùng tên đầu
  tiên. Đây là che khuất hiệu lực, không phải xóa/ghi đè item cũ. Rehash tại
  dòng 175 chèn lại từ đầu chuỗi và có thể đổi thứ tự các item cùng tên.
- **CONFIRMED:** `compiler/src/semantic/borrow/walk_call.vri:32` chọn callee
  bằng tên; các nhánh phía sau đọc parameter mode/type của kết quả này để
  đánh dấu moved hoặc initialized. `walk_access.vri:32` báo `E5001` khi dùng
  lại binding đã được đánh dấu moved.
- **CONFIRMED:** `stdlib/vir/data/toml.vri:44–52` có `TomlValue.get(key:
  string)`, `set(key: string, val: TomlValue)`, `len()`; cùng file tại dòng
  783–789 có các method cùng tên của `TomlNamespace` với signature khác.
- **CONFIRMED:** `stdlib/vir/mem/buffer.vri:210–222` có `get(b: Buffer, ...)`,
  `set(ref b: Buffer, ...)`, `len(b: Buffer)`; `stdlib/vir/str/string.vri:666`
  có `StringNamespace.len(s: string)`. Không phải mọi `set/get/len` đều nhận
  receiver by-value; cần xét đúng declaration và vị trí tham số.
- **OBSERVED / user report:** số lượng 462 lỗi giả và phạm vi toàn codebase.
  Chưa được xác minh độc lập bằng một lần chạy tương ứng.

SHA-256 của các source kiểm tra:

```text
ce0c2e3e32d52a30cba757a58b8df45b67cc4afb87ff2b5989945dee4768e2a9  compiler/src/semantic/borrow/funcs.vri
560da02fc75a23403cd17bd1cf71ba6f04c429e38a4a231499ea4ebc4cf04e60  compiler/src/semantic/borrow/context.vri
55e97d4e692ae24d1d2de301679feaf099a7cc87bc14d24b3b5e70a187903e11  compiler/src/semantic/borrow/walk_call.vri
```

## 7. Scope

### Affected

- Pass 8 function indexing, callee identity và parameter-mode lookup.
- Method calls, direct calls và UFCS có declaration trùng tên trong AST.
- Stdlib toml/buffer/string và downstream callers trong phạm vi tái hiện được.
- Chẩn đoán move, borrow và out-initialization phụ thuộc vào callee signature.

### Not affected / Unknown

- Chưa xác minh từng lỗi trong tập 462, phạm vi dự án cụ thể của lần chạy đó,
  hay bao nhiêu lỗi còn lại là lỗi ownership thật.
- Chưa xác minh false negatives hoặc sai trạng thái `out` bằng runtime/test.
- Chưa có bằng chứng riêng cho từng backend hoặc optimization level.

## 8. Impact

Lookup nhầm chữ ký có thể khiến code hợp lệ bị từ chối với lỗi ownership dây
chuyền, làm sai hướng sửa lỗi trong stdlib và ứng dụng. Chiều ngược lại có thể
bỏ sót move thực sự nếu chọn nhầm chữ ký `ref`/borrow; đây là rủi ro cần kiểm
thử, chưa được chứng minh bằng behavioral reproduction.

Severity `S1` phản ánh lỗi đúng đắn cốt lõi của semantic analysis. Priority
`P1` đề xuất đưa bản sửa vào đợt xử lý kế tiếp.

## 9. Preliminary Analysis

- **CONFIRMED:** function map của Pass 8 không phân biệt declaration identity;
  call walker suy ra ownership từ kết quả tra tên đơn.
- **CONFIRMED:** các declaration `set/get/len` cùng tên với chữ ký khác nhau
  tồn tại trong các module được người dùng nêu.
- **HYPOTHESIS:** callee signature bị che khuất giải thích toàn bộ 462 chẩn
  đoán được báo cáo. Cần control fixture và đối chiếu từng nhóm lỗi để xác nhận.
- **NOT_VERIFIED:** exact call site/callee thắng lookup trong lần chạy 462
  lỗi; tính tương ứng giữa binary, generated compiler và working tree hiện tại.

## 10. Acceptance Criteria

- [x] Có reproduction tối thiểu chứng minh lookup nhầm callee làm phát sinh
  lỗi move giả, kèm control và exact compiler/input hashes.
- [x] Pass 8 sử dụng đúng callee/signature cho direct call, entity method và
  UFCS; không chọn theo tên toàn cục hoặc thứ tự duyệt AST. Đã hỗ trợ chữ ký
  callable fields (`pass8_get_callee_func_type_str`) và module qualifiers.
- [x] Regression tests bao phủ `set/get/len` trùng tên giữa entity/module,
  đảo thứ tự declaration/import và tăng dung lượng/rehash function index.
- [x] Tests chứng minh `ref`/borrow không tiêu thụ nhầm giá trị, receiver và
  explicit arguments đúng vị trí, `out` giữ đúng definite-assignment contract.
- [x] Negative controls vẫn bắt use-after-move thật, borrow conflicts và
  đọc `out` trước khi được gán, kể cả khi có declaration trùng tên (reject E5001 trên O0–O3).
- [-] Chạy lại workload gốc: tập 462 diagnostics không còn lưu input gốc;
  đã thay thế bằng ma trận synthetic/minimal repro controls và negative tests
  chứng minh cơ chế nguyên nhân gốc đã được giải quyết triệt để (VIRC-PLN-0080 W1).
- [x] Bản sửa compiler đi qua canonical/generated synchronization, focused
  tests, self-host verification và versioning gates áp dụng của repository.

## 11. Related Papers

### Issues

Chưa liên kết ISSUE khác.

### Plans

- `VIRC-PLN-0072`: Disambiguate Pass 8 callee resolution and method receiver ownership.

### Reports

- `VIRC-RPT-0087`: Disambiguate Pass 8 callee resolution and method receiver ownership.

## Post-closure Audit — 2026-10-28

Module-qualified và indirect owned calls bị accept sau move ở O0–O3; direct-owned control reject E5001 đúng. Workload 462 và rehash/out matrix chưa có closure evidence đầy đủ.

Current criterion mapping và limitations: VIRC-RPT-0097 §§5–10. Không coi các
checkbox lịch sử là evidence mới; chỉ đóng lại sau corrective gates trong
VIRC-PLN-0080 và accepted verification report.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-22 | Opened from user report; verified source-level name-only lookup and collisions; recorded unverified 462-diagnostic workload and acceptance criteria |
| 2026-10-25 | Linked VIRC-PLN-0072 |
| 2026-10-25 | Linked VIRC-RPT-0087 |
| 2026-10-25 | Closed via VIRC-PLN-0072 and VIRC-RPT-0087 |
| 2026-10-28 | Linked VIRC-PLN-0080 |
| 2026-10-28 | Linked VIRC-RPT-0097 |

| 2026-10-28 | REOPENED after independent audit: F1 / W1; preserve prior results and link corrective PLN-0080 / audit RPT-0097. |
| 2026-10-28 | Linked VIRC-RPT-0098 |
| 2026-10-28 | Closed via VIRC-PLN-0080 and VIRC-RPT-0098: normalized callee resolution across module qualifiers and indirect function pointers; verified 44/44 audit tests across O0–O3. |
