---
id: "VIRC-ISS-0069"
type: "ISSUE"
domain: "VIRC"
title: "Unqualified payload enum constructors lower as direct calls and fail at link time"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-10-11"
updated: "2026-10-11"
owners:
  - "compiler"
components:
  - "semantic-name-resolution"
  - "ast-to-mir"
  - "lir"
  - "linker"
  - "enum"
  - "module-resolution"
related:
  issues:
    - "VIRC-ISS-0037"
  plans:
    - "VIRC-PLN-0048"
  reports:
    - "VIRC-RPT-0065"
supersedes: null
superseded_by: null
tags:
  - "enum-constructor"
  - "unqualified-variant"
  - "incorrect-lowering"
  - "unresolved-direct-call"
  - "result"
  - "stdlib-time"
---

# VIRC-ISS-0069 — Unqualified payload enum constructors lower as direct calls and fail at link time

## 1. Summary

Trong cấu hình module đã tái hiện với `stdlib/vir/time/time.vri`, các payload
enum constructor không định danh `Success(...)` và `Failure(...)` vượt qua toàn
bộ semantic pipeline nhưng ít nhất `Failure(...)` bị hạ thành direct function
call. Backend macOS ARM64 sau đó dừng ở linker với:

```text
virc: linker error: unresolved direct function call: Failure
```

Đây là lỗi hạ mã: theo Vir language specification, payload variant không định
danh là hợp lệ khi tên variant duy nhất trong phạm vi chương trình. Compiler
phải hạ nó như enum construction, không phải như lời gọi tới symbol hàm.

## 2. Context

- `VIR-SPC-0018`, mục 8.2–8.3, cho phép cả `Enum.Variant(payload)` và
  `Variant(payload)`; dạng không định danh chỉ hợp lệ khi tên variant duy nhất.
- Module `result` khai báo payload variants `Result.Success(value)` và
  `Result.Failure(error)`, đồng thời export `Result`, `Success`, `Failure`.
- Trạng thái nguồn gây lỗi trong module `time` import các tên trên rồi dùng
  `Success(...)`/`Failure(...)` trong `_sleep_ns` và các method của
  `TimeNamespace`.
- Name-resolution có đường rewrite variant tại
  `compiler/src/semantic/names/rewrite.vri::pass3_rewrite_variant`, đổi node
  sang `AstType.EnumConstruct`.
- AST-to-MIR phân luồng `AstType.Call` qua `lower_expr_calls`, còn
  `AstType.EnumConstruct` qua enum lowering. Nếu rewrite bị bỏ qua hoặc không
  được bảo toàn, constructor sẽ đi vào `MirOp.Call` và trở thành unresolved
  direct function call ở linker.

## 3. Expected Behavior

1. `Failure(error)` và `Success(value)` được resolve về variant duy nhất đã
   import và được rewrite thành `AstType.EnumConstruct` trước AST-to-MIR.
2. MIR/LIR biểu diễn enum tag và payload; không phát sinh `MirOp.Call` hay direct
   call tới symbol tên `Failure`/`Success`.
3. Dạng định danh `Result.Failure(error)` và dạng không định danh
   `Failure(error)` có cùng kết quả runtime khi không nhập nhằng.
4. Nếu tên variant nhập nhằng, compiler phát diagnostic semantic trước lowering
   thay vì để lỗi rơi xuống linker.

## 4. Actual Behavior

Compiler chấp nhận chương trình qua 10 semantic passes, hạ 287 functions tới
LIR và bắt đầu sinh mã macOS ARM64. Linker mới phát hiện `Failure` đang là một
direct function call không có định nghĩa và hủy compilation. Vì semantic stage
không báo lỗi, chế độ chỉ kiểm tra semantic có thể cho kết quả thành công trong
khi full build thất bại.

Workaround hiện tại trong `time.vri` dùng các helper cấp module
`_time_success`/`_time_failure` chứa constructor định danh
`Result.Success(...)`/`Result.Failure(...)`. Workaround này build thành công,
nhưng không sửa lỗi compiler.

## 5. Reproduction

### 5.1. Trạng thái nguồn gây lỗi

Trong `stdlib/vir/time/time.vri`, dùng import và constructor không định danh:

```vir
include result
import Result, Success, Failure from result

func _sleep_ns(ns: int) -> Result:
    if ns < 0 do
        out Failure(TIME_ERR_INVALID)
    end
    if ns == 0 do
        out Success(0)
    end
    # nanosleep setup omitted
    if rc != 0 do
        out Failure(rc)
    end
    out Success(0)
end.
```

Consumer thực tế:

```vir
include cli
include time

func main:
    time.sleepSecs(1)
end.
```

### 5.2. Lệnh

```text
virc /Users/gengyang/Desktop/Repo/test.vri -o /private/tmp/vir_countdown_before
```

### 5.3. Kết quả tái hiện

```text
virc: semantic pass 9 — constant folding
virc: semantic pass 10 — effect analysis
virc: semantic analysis complete — 0 error(s)
virc: 287 function(s) lowered to LIR
virc: generating macos-arm64 machine code...
virc: linker error: unresolved direct function call: Failure
```

File consumer nằm ngoài repository và source `time` hiện đã có workaround, vì
vậy issue yêu cầu bổ sung fixture tối thiểu được check in trước khi đóng.

## 6. Evidence

### 6.1. Môi trường tái hiện

- Repository HEAD: `40746bb560b52cba2f57ffa6adb1bc3d6d4471cd`.
- Compiler: `virc 2026.1.19 (self-hosted)`.
- Compiler binary: `/Users/gengyang/.viron/bin/virc`.
- SHA-256 compiler binary:
  `8a570d01f5c91d8a01aeea3031f558502a71be914869755e9097580c98a84716`.
- Target được xác nhận: `macos-arm64`.

### 6.2. Control observations

- Sau khi route construction qua helper định danh cấp module, cùng consumer
  build và link thành công thành Mach-O executable.
- `./run_tests.sh 3` sau workaround: `62 passed, 0 failed`.
- `stdlib/vir/test/url_ns_smoke.vri` với qualified result constructors build
  thành công.
- `stdlib/vir/test/http_vtest.vri` có unqualified constructors trong free
  functions và vẫn build thành công. Vì vậy lỗi đã biết là phụ thuộc ngữ cảnh,
  không phải mọi unqualified payload constructor đều thất bại.
- Khi thử dùng qualified constructor trực tiếp trong một số nested entity
  methods của `TimeNamespace`, semantic báo `E3021`; helper cấp module tránh
  được lỗi này. Quan sát phụ này có thể liên quan tới `VIRC-ISS-0037`, nhưng
  chưa đủ bằng chứng để khẳng định cùng root cause.

## 7. Scope

### Affected

- Full native compilation của consumer `include time` trên macOS ARM64 ở trạng
  thái source mô tả tại mục 5.
- Payload enum constructors được import không định danh trong ít nhất tổ hợp
  module/function/method trên.
- Tính nhất quán giữa semantic acceptance và AST/MIR/LIR lowering.
- Stdlib APIs trả `Result` như `time.sleep*` khi implementation dùng bare
  variants.

### Resolution findings

- Qualified constructors trong control `url_ns_smoke` build thành công.
- Unqualified constructors trong các free functions của `http_vtest` build
  thành công.
- Fixture sửa lỗi sinh assembly thành công cho macOS ARM64, Linux x86-64 và
  Linux RISC-V64; native runtime được xác minh trên macOS ARM64.
- Trigger tối thiểu đã xác nhận là pass 3 skip toàn bộ nested aggregate method
  body. Selective import và transitive include tái hiện production path nhưng
  không phải nơi làm hỏng node.
- Constructor không payload không nằm trong regression matrix của issue này;
  existing Group 8 enum controls vẫn pass.

## 8. Impact

Mức độ `S1`, ưu tiên `P1`: source hợp lệ được semantic chấp nhận nhưng compiler
phát sinh IR sai và chỉ thất bại ở linker. Người dùng nhận lỗi symbol thấp tầng
không trỏ về source constructor, còn stdlib phải thêm helper để né compiler.
Lỗi cũng làm semantic-only/check pipeline không phản ánh khả năng tạo executable.

## 9. Preliminary Analysis

- **CONFIRMED:** `Failure(...)` trong ca `time` vượt qua semantic, chương trình
  được hạ 287 functions tới LIR, rồi linker báo unresolved direct function call
  tên `Failure`.
- **CONFIRMED:** Vir specification cho phép unqualified variant khi tên duy
  nhất; do đó linker failure không phải diagnostic hợp lệ cho source này.
- **CONFIRMED:** codebase có rewrite từ variant call sang
  `AstType.EnumConstruct`, trong khi ordinary call lowering tạo `MirOp.Call`.
- **CONFIRMED:** helper sử dụng qualified constructor tại cấp module tránh lỗi
  và full native build thành công.
- **OBSERVED:** qualified constructor trực tiếp trong nested `TimeNamespace`
  methods có thể phát `E3021`; đây là giới hạn của workaround, chưa phải root
  cause đã chứng minh của issue này.
- **OBSERVED:** các control `url_ns_smoke` và `http_vtest` thành công, cho thấy
  defect phụ thuộc context.
- **CONFIRMED:** `pass3_walk()` trả về ngay ở aggregate declaration và không đi
  vào nested method `FuncDef`; vì thế variant rewrite chưa từng chạy. Sau khi
  chỉ traverse method children, bare và qualified constructors đều hạ thành
  enum construction và không còn `Call` trong MIR/LIR.
- **CONFIRMED:** direct qualified constructor trong nested method từng phát
  `E3021` cũng pass trong fixture sau cùng một traversal repair. Report không
  suy rộng kết luận này sang mọi historical control-flow case của
  `VIRC-ISS-0037`.

## 10. Acceptance Criteria

- [x] Thêm fixture được check in tái hiện unique unqualified payload variants
      qua đường module/import của lỗi, bao gồm ít nhất free function và entity
      method.
- [x] Name resolution rewrite mọi variant hợp lệ trong fixture thành
      `AstType.EnumConstruct`; IR assertion chứng minh không có `MirOp.Call` hay
      direct callee `Success`/`Failure`.
- [x] Full native build/link/run của fixture thành công và kiểm tra đúng enum
      tag cùng payload.
- [x] Qualified và unqualified forms cho kết quả runtime tương đương khi variant
      duy nhất.
- [x] Tên variant nhập nhằng vẫn bị từ chối ở semantic stage bằng diagnostic
      chuẩn, không rơi xuống linker.
- [x] Regression matrix bao phủ selective `import`, transitive `include`, free
      function và nested entity method; ghi rõ trường hợp nào là trigger thật.
- [x] Semantic-only/check và full build thống nhất trên fixture hợp lệ.
- [x] Chạy focused enum/module/compiler contracts và `./run_tests.sh min` không
      có regression.
- [x] Đồng bộ canonical/generated compiler sources theo contract hiện hành và
      bump `compiler/VERSION` khi implementation thay đổi compiler behavior.
- [x] REPORT đính kèm AST/MIR/LIR evidence trước và sau fix, lệnh verification,
      target matrix và remaining limitations.

## 11. Related Papers

### Issues

- `VIRC-ISS-0037` — lỗi constructor `Result` trong nested control-flow đã đóng;
  direct qualified method control của issue hiện tại dùng chung traversal gap,
  nhưng report không suy rộng sang mọi ca lịch sử của issue đó.

### Plans

- `VIRC-PLN-0048` — completed implementation and verification plan.

### Reports

- `VIRC-RPT-0065` — accepted verification report (`READY_FOR_CLOSE`).

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-11 | Mở issue từ linker reproduction thực tế; ghi control cases, workaround và acceptance criteria |
| 2026-10-11 | Linked VIRC-ISS-0037 |
| 2026-10-11 | Linked VIRC-PLN-0048 |
| 2026-10-11 | Linked VIRC-RPT-0065 |
| 2026-10-11 | Moved to IMPLEMENTING after the checked-in fixture reproduced the semantic/full-build divergence |
| 2026-10-11 | Closed after all acceptance criteria passed and VIRC-RPT-0065 was accepted |
