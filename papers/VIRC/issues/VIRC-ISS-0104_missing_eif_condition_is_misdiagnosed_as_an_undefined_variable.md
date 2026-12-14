---
id: "VIRC-ISS-0104"
type: "ISSUE"
domain: "VIRC"
title: "Missing eif condition is misdiagnosed as an undefined variable"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-11-12"
updated: "2026-12-07"
owners:
  - "compiler"
components:
  - "parser"
  - "diagnostics"
  - "compiler-tests"
related:
  issues:
    - "VIRC-ISS-0103"
  plans:
    - "VIRC-PLN-0101"
    - "VIRC-PLN-0115"
  reports:
    - "VIRC-RPT-0121"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "eif"
  - "diagnostics"
  - "syntax"
  - "negative-test"
---

# VIRC-ISS-0104 — Missing eif condition is misdiagnosed as an undefined variable

## 1. Summary

CONFIRMED: fixture `CONTROL-EDGE-018` có `eif do` thiếu biểu thức điều kiện.
Compiler từ chối bằng `E2001` (undefined variable) trong semantic analysis,
thay vì lỗi cú pháp biểu thức `E1004`. Kết quả lặp lại ở `-O0` và `-O3`.

## 2. Context

Grammar `if`/`eif` có biểu thức trước `do` được quy định ở
`papers/VIR/specs/VIR-SPC-0018_language_specification_vietnamese.md` §9.1
và `papers/VIR/specs/VIR-SPC-0011_control_flow_ai_spec.md`.

`compiler/src/frontend/parser/stmt_control.vri` có `parse_if_stmt`, dùng
`parse_expr` để lấy điều kiện và đệ quy xử lý `eif`.
`compiler/src/frontend/parser/expr/primary.vri` có đường lỗi
`parse_error_code(p, 1004, "expected expression")` cho token không tạo
được biểu thức. Oracle dùng hợp đồng diagnostic hiện hữu này; không đề xuất
thay đổi cú pháp Vir.

## 3. Expected Behavior

- Từ chối `eif` thiếu điều kiện trong parser, với `E1004` và nội dung
  chỉ rõ thiếu biểu thức điều kiện / `expected expression`.
- Chỉ đúng vị trí thiếu biểu thức hoặc token `do` đang xuất hiện ở vị trí đó.
- Exit khác 0, không sinh artifact; không diễn giải token mở body thành biến.
- `eif` hợp lệ và các chuỗi nhánh hiện có tiếp tục hoạt động.

## 4. Actual Behavior

CONFIRMED trên `macos-arm64`, compiler `2026.2.32`:

- Fixture `control_eif_missing_condition_rejected.vri` đi qua parsing và
  tới semantic analysis.
- Exit 1, không có artifact; diagnostic `E2001`, `Undefined variable in
  current scope`, tại dòng 4, cột 9 (`do`).
- Kết quả giống nhau ở cả hai mức tối ưu.
- Đây là lỗi phân loại/nội dung diagnostic; chưa có bằng chứng fixture này
  được compiler chấp nhận hoặc thực thi.

## 5. Reproduction

Từ repository root:

```sh
for opt in -O0 -O3; do
    VIRC_UI=classic ./bin/virc \
        tests/control_precedence/control_eif_missing_condition_rejected.vri \
        "$opt" --target macos-arm64 -o "/tmp/missing-eif-condition-$opt.out"
done
```

Mỗi lệnh hiện trả 1 và báo `E2001`.
Fixture được đăng ký trong `tests/control_precedence/control.tsv`;
`./run_tests.sh 9` kiểm tra mã cùng chuỗi diagnostic và hiện báo
`diagnostic does not match oracle` cho `CONTROL-EDGE-018`.

## 6. Evidence

- CONFIRMED: [kết quả sáu lượt kiểm tra](../../../docs/evidence/acceptance-2026-11-12/control-flow-edge-issues/results.tsv);
  hai dòng fixture này có exit 1, artifact `no`, diagnostic `E2001`.
- Log đầy đủ:
  `docs/evidence/acceptance-2026-11-12/control-flow-edge-issues/control_eif_missing_condition_rejected-O0.log` và
  `docs/evidence/acceptance-2026-11-12/control-flow-edge-issues/control_eif_missing_condition_rejected-O3.log`.
- `compiler-version.txt`, `revision.txt`, `inputs.sha256` trong thư mục
  evidence ghi phiên bản, HEAD và SHA-256 của binary cùng fixture.
- HEAD khi tái hiện: `1e3ffa9253050f5cee993573e78e7bd774c392d2`.
  Checkout có thay đổi chưa commit, bao gồm parser; không khẳng định binary
  được tạo từ đúng source HEAD hoặc checkout sạch sẽ cho cùng kết quả.
- OBSERVED ở lượt kiểm tra trước: hai mức tối ưu đều thất bại riêng
  `CONTROL-EDGE-018` vì sai oracle diagnostic; các fixture if/eif hợp lệ
  trong bộ test mới đều PASS.

## 7. Scope

### Affected

- Parser điều kiện `eif` và diagnostic cho biểu thức bị thiếu.
- Fixture `CONTROL-EDGE-018` trong nhóm 9.

### Not affected / Unknown

- CONFIRMED: fixture vẫn bị từ chối, không sinh executable.
- NOT_VERIFIED: dạng `if do`, thiếu điều kiện ở các opener khác, mọi token
  thay thế `do`, recovery sau nhiều lỗi và target ngoài `macos-arm64`.

## 8. Impact

S2: diagnostic sai hướng dẫn người dùng khai báo biến trong khi nguồn lỗi là
thiếu điều kiện. Điều này che mất lỗi cú pháp và làm test conformance thất bại.
P2 phản ánh công việc được ghi nhận để xử lý có kế hoạch; chưa ấn định thời gian.

## 9. Preliminary Analysis

- CONFIRMED qua source: `parse_if_stmt` gọi `parse_expr` trước khi tiêu thụ
  opener và tái sử dụng cùng hàm khi gặp `eif`.
- OBSERVED: log cho thấy parsing hoàn tất, sau đó semantic analysis phát
  `E2001` tại token `do`.
- HYPOTHESIS: đường primary/contextual-name parsing chấp nhận `do` như một
  identifier ở vị trí điều kiện, thay vì kết thúc với lỗi biểu thức bị thiếu.
  Chưa xác nhận AST hoặc call path chi tiết.
- NOT_VERIFIED: nguyên nhân cuối cùng và ảnh hưởng của parser recovery.
  Không sửa compiler hoặc nới oracle trong lần mở ISSUE này.

## 10. Acceptance Criteria

- [x] Fixture hiện có bị từ chối bằng `E1004` với `expected expression`
  hoặc hướng dẫn rõ thiếu điều kiện; không xuất hiện `E2001` cho token opener.
- [x] Diagnostic thuộc parser và có source location đúng tại dòng thiếu
  điều kiện; exit khác 0, không sinh artifact ở `-O0` và `-O3`.
- [x] Thêm regression cho `if do` và `eif do` với nhiều kiểu xuống dòng;
  xác nhận thiếu điều kiện không bị coi là lookup biến (`CONTROL-EDGE-026..028`).
- [x] Các fixture nhánh hợp lệ, empty body, nested else và thứ tự xét eif
  tiếp tục PASS ở hai mức tối ưu (`./run_tests.sh 9`: `91/91 PASS`).
- [x] `CONTROL-EDGE-018` PASS qua oracle diagnostic mà không nới sang chấp
  nhận undefined-variable; tách kết quả lỗi loop-context VIRC-ISS-0103.
- [x] Có verification/report (`VIRC-RPT-0121`) và compiler version gate theo quy trình
  repository (`virc 2026.2.40`, `Stage-2 === Stage-3` bit-exact `__TEXT` fixpoint).

## 11. Related Papers

### Issues

- VIRC-ISS-0103 — lỗi loop-context độc lập trong cùng suite.

### Plans

- `VIRC-PLN-0101`

### Reports

- `VIRC-RPT-0121`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CLOSED at the recorded original regression scope/target; no whole-repository or unexecuted-target certification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (VIRC-ISS-0104). |
| 2026-11-12 | Mở ISSUE diagnostic eif thiếu điều kiện, lưu log O0/O3 và xác định tiêu chí nghiệm thu. |
| 2026-11-12 | Linked VIRC-ISS-0103 |
| 2026-11-28 | Linked VIRC-PLN-0101; implemented multiline `if`/`eif` `E1004` guard in `stmt_control.vri` and verified `CONTROL-EDGE-018,026..028` on Stage-1 compiler; `bin/virc` promotion blocked on pre-existing `VIR-PLN-0016` semantic Stage-2 self-host errors (`IMPLEMENTING`). |
| 2026-11-28 | Promoted self-hosted `./bin/virc 2026.2.40` (`Stage-2 === Stage-3` bit-exact `__TEXT`), verified `./run_tests.sh 9` (`91/91 PASS`) and version policy, published accepted `VIRC-RPT-0121`, and closed `VIRC-ISS-0104`. |
| 2026-11-28 | Linked VIRC-RPT-0121 |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
