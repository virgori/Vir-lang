---
id: "VIRC-ISS-0103"
type: "ISSUE"
domain: "VIRC"
title: "Break and skip outside loops are accepted and produce executables"
status: "CLOSED"
severity: "S1"
priority: "P2"
created: "2026-11-12"
updated: "2026-12-07"
owners:
  - "compiler"
components:
  - "semantic-cfa"
  - "control-flow"
  - "compiler-tests"
related:
  issues:
    - "VIRC-ISS-0104"
  plans:
    - "VIRC-PLN-0100"
    - "VIRC-PLN-0115"
  reports:
    - "VIRC-RPT-0120"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "conformance"
  - "break"
  - "skip"
  - "negative-test"
---

# VIRC-ISS-0103 — Break and skip outside loops are accepted and produce executables

## 1. Summary

CONFIRMED: compiler chấp nhận hai chương trình có `break` hoặc `skip` bên
ngoài mọi vòng lặp, trả exit 0 và sinh executable. Hai negative fixture
`CONTROL-EDGE-013` và `CONTROL-EDGE-014` thất bại ở cả `-O0` và `-O3`.

## 2. Context

Hợp đồng luồng điều khiển nằm trong
`papers/VIR/specs/VIR-SPC-0018_language_specification_vietnamese.md` §9.6:
`break` thoát vòng lặp gần nhất, `skip` sang lượt tiếp theo. Khi không có
vòng lặp bao ngoài, compiler đã có chẩn đoán `E4004` trong
`compiler/src/semantic/diagnostics/msg_semantic.vri` và nhánh kiểm tra
`loop_depth == 0` trong `compiler/src/semantic/sem_pass7_cfa.vri`.

Bộ test mới đăng ký cả hai fixture trong
`tests/control_precedence/control.tsv`, được nhóm 9 chạy bằng native
`vir-test` ở hai mức tối ưu.

## 3. Expected Behavior

- Từ chối chương trình với exit khác 0, chẩn đoán `E4004` tại lệnh vi phạm.
- Không sinh executable cho đầu vào không hợp lệ.
- `if` không tạo loop scope; `skip` trong `if` ngoài loop vẫn phải bị từ chối.
- Các lệnh hợp lệ bên trong `when`, `for`, `loop` vẫn nhắm vòng gần nhất.

## 4. Actual Behavior

CONFIRMED trên `macos-arm64`, compiler `2026.2.32`:

- `control_break_outside_rejected.vri`: exit 0, artifact có, không có diagnostic.
- `control_skip_outside_rejected.vri`: exit 0, artifact có, không có diagnostic.
- Kết quả giống nhau ở `-O0` và `-O3`.
- Native runner báo `Compiler unexpectedly generated an artifact for negative test`.

Không thực thi các executable không hợp lệ; ISSUE này ghi nhận lỗi chấp nhận
đầu vào, không suy đoán hành vi runtime của chúng.

## 5. Reproduction

Từ repository root, chạy lần lượt với `-O0` và `-O3`:

```sh
for opt in -O0 -O3; do
    for name in control_break_outside_rejected control_skip_outside_rejected; do
        VIRC_UI=classic ./bin/virc "tests/control_precedence/$name.vri" \
            "$opt" --target macos-arm64 -o "/tmp/$name-$opt.out"
    done
done
```

Mỗi lệnh hiện trả 0 và tạo artifact tại đường dẫn `-o` (được ghi trong log).
Chạy `./run_tests.sh 9` để kiểm tra qua oracle từ chối biên dịch.

## 6. Evidence

- CONFIRMED: [kết quả sáu lượt kiểm tra](../../../docs/evidence/acceptance-2026-11-12/control-flow-edge-issues/results.tsv);
  các dòng tương ứng với hai fixture có exit 0 và artifact `yes`.
- Log đầy đủ nằm tại `docs/evidence/acceptance-2026-11-12/control-flow-edge-issues/`:
  `control_break_outside_rejected-O0.log`,
  `control_break_outside_rejected-O3.log`,
  `control_skip_outside_rejected-O0.log`,
  `control_skip_outside_rejected-O3.log`.
- `compiler-version.txt`, `revision.txt`, `inputs.sha256` trong cùng thư mục
  ghi phiên bản, HEAD và SHA-256 của binary cùng cả ba fixture.
- HEAD khi tái hiện: `1e3ffa9253050f5cee993573e78e7bd774c392d2`.
  Checkout có thay đổi chưa commit; SHA-256 xác định binary/fixture thực sự được
  kiểm tra. Không khẳng định HEAD sạch tái hiện cùng kết quả.
- CONFIRMED ở lượt kiểm tra trước: nhóm 9 đạt 73/79, exit 1;
  riêng hợp đồng mới đạt 19 PASS / 3 FAIL / 0 BLOCKED ở mỗi mức tối ưu.
  Hai thất bại thuộc ISSUE này; thất bại thứ ba thuộc VIRC-ISS-0104.

## 7. Scope

### Affected

- Kiểm tra loop context trong thân hàm; đường từ chối biên dịch trước codegen.
- Hai fixture trong `tests/control_precedence/` và oracle nhóm 9.

### Not affected / Unknown

- OBSERVED: các positive fixture vòng lồng và target của `break`/`skip`
  trong cùng suite đã PASS ở hai mức tối ưu.
- NOT_VERIFIED: target khác, các vị trí ngoài loop khác, function/method/closure
  boundaries và hành vi chạy các artifact không hợp lệ.

## 8. Impact

S1: compiler bỏ qua ràng buộc luồng điều khiển cốt lõi và phát executable cho
chương trình không hợp lệ. P2 ghi nhận công việc đã lên backlog xử lý có kế
hoạch; không hàm ý đã bắt đầu sửa hoặc là release blocker.

## 9. Preliminary Analysis

- CONFIRMED qua source: `pass7_walk` có nhánh phát `E4004` cho
  `BreakStmt`/`ContinueStmt` khi `loop_depth == 0`.
- OBSERVED qua source: nhánh `FuncDef` chuyển thân hàm cho
  `pass7_walk_block_check_return`; vòng gọi đệ quy `pass7_walk` bắt đầu ở
  `body_idx + 1`, nên không trực tiếp đi vào body bằng walker này.
- HYPOTHESIS: đường duyệt thân hàm bỏ sót kiểm tra loop-depth, khiến các nhánh
  `E4004` không được gọi cho hai fixture. Cần xác minh call graph trước khi sửa.
- NOT_VERIFIED: nguyên nhân cuối cùng, tính đồng bộ binary với canonical source
  và các đường CFA khác. Không sửa compiler trong lần mở ISSUE này.

## 10. Acceptance Criteria

- [x] Cả hai fixture hiện có bị từ chối bằng `E4004`, không sinh artifact,
  tại `-O0` và `-O3` trên `macos-arm64`.
- [x] Diagnostic trỏ đúng lệnh `break`/`skip` và phân loại lỗi loop context.
- [x] Bổ sung kiểm tra sau khi một loop đã kết thúc và ở hàm được gọi từ loop,
  để loop scope không rò ra ngoài hoặc xuyên qua function boundary.
- [x] Các positive fixture vòng lồng tiếp tục PASS và giữ đúng target gần nhất.
- [x] Nhóm 9 không còn thất bại do hai fixture này; ghi riêng kết quả ISSUE
  VIRC-ISS-0104 để không đánh đồng lỗi độc lập.
- [x] Hoàn thành verification/report và compiler version gate theo quy trình
  repository nếu triển khai sửa compiler; chưa đóng ISSUE chỉ vì thay oracle.

## 11. Related Papers

### Issues

- VIRC-ISS-0104 — lỗi chẩn đoán độc lập phát hiện trong cùng suite.

### Plans

- VIRC-PLN-0100 — Control flow E4004 CFA verification and regression plan.

### Reports

- VIRC-RPT-0120 — Break and skip outside loop E4004 CFA verification.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CLOSED at the recorded original regression scope/target; no whole-repository or unexecuted-target certification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (VIRC-ISS-0103). |
| 2026-11-12 | Mở ISSUE, nhóm hai fixture break/skip cùng loại lỗi loop context; lưu tái hiện O0/O3 và tiêu chí nghiệm thu. |
| 2026-11-12 | Linked VIRC-ISS-0104 |
| 2026-11-28 | Closed via `VIRC-PLN-0100` and `VIRC-RPT-0120` after verifying `E4004` enforcement and registering `CONTROL-EDGE-023..025` (`./run_tests.sh 9` 85/85 PASS). |
| 2026-11-28 | Linked VIRC-PLN-0100 |
| 2026-11-28 | Linked VIRC-RPT-0120 |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
