---
id: "VIRC-RPT-0077"
type: "REPORT"
domain: "VIRC"
title: "Payload enum free-function UFCS compatibility verification report"
status: "ACCEPTED"
created: "2026-10-16"
updated: "2026-10-16"
owners:
  - "compiler"
components:
  - "semantic-analysis"
  - "type-checker"
  - "ufcs"
  - "enum"
related:
  issues:
    - "VIRC-ISS-0077"
  plans:
    - "VIRC-PLN-0059"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "ufcs"
  - "payload-enum"
  - "type-compatibility"
  - "regression"
---

# VIRC-RPT-0077 — Payload enum free-function UFCS compatibility verification report

## 1. Executive Summary

Báo cáo này xác nhận `VIRC-PLN-0059` đã sửa đúng lỗi semantic trong
`VIRC-ISS-0077`: free-function UFCS hiện chấp nhận receiver là payload enum
theo cùng quy tắc tương thích nominal mà direct call sử dụng. Đường ưu tiên
method/callable-field không thay đổi, còn receiver thuộc enum khác vẫn bị từ
chối bằng `E3001` tại đúng source span với `expectedType` và `actualType` rõ
ràng.

Các fixture payload-enum tối thiểu direct và dotted đều biên dịch, chạy và in
`1`. Consumer dùng `Result of (int, int)` qua `include result` chạy thành công
cho `isSuccess`, `isFailure`, `unwrapFailure`, `unwrapOr`, `toOption`, và
`error`. Consumer selective-import thật vượt semantic `--check`; việc lower
toàn bộ consumer đó vẫn thuộc `VIRC-ISS-0078`, không phải lỗi còn sót của
0077. Compiler được đồng bộ, bump đúng một lần lên `2026.2.12`, đạt fixed point
stage2/stage3 bit-for-bit và toàn bộ regression suite đạt `1350/1350`.

## 2. Source Issues

- `VIRC-ISS-0077` — Free function UFCS rejects payload enum receivers with
  spurious E3001.

## 3. Source Plans

- `VIRC-PLN-0059` — Implement payload enum free-function UFCS compatibility.

## 4. Implementation Summary

1. Mở rộng nominal fallback của priority-3 free-function UFCS để nhận cả
   entity lẫn enum declaration thay vì chỉ entity.
2. Lấy nominal receiver type string một lần và tái sử dụng
   `pass6_type_strings_compatible`, giữ nguyên generic arguments khi kiểm tra
   parameter zero.
3. Khi receiver nominal không tương thích, nạp diagnostic context với function
   name, expected type và actual type trước khi phát `E3001`, rồi xóa context.
4. Thêm positive direct/dotted parity, real Result receiver matrix và negative
   cross-enum fixture vào Group 11.
5. Đồng bộ generated compiler bundle, bump internal version một lần cho
   `VIRC-ISS-0077`, rebuild compiler và chứng minh fixed point.

## 5. Changes by Component

### `compiler/src/semantic/typecheck/walk_method.vri`

- **change:** Bổ sung `pass6_find_enum_ast` vào nominal parameter-zero fallback,
  so sánh receiver bằng `pass6_type_strings_compatible`, và gắn structured type
  evidence cho mismatch.
- **reason:** Nhánh cũ chỉ nhận entity nên mọi payload enum đều rơi vào
  `pass6_report_ufcs_mismatch`, dù direct call hợp lệ.
- **impact:** Enum receiver hợp lệ được chọn ở đúng priority; enum khác nominal
  vẫn fail closed.

### `tests/strict_v2/`

- **change:** Thêm/hoàn thiện direct control, dotted reproduction, real Result
  receiver E2E và cross-enum rejection fixtures.
- **reason:** Khóa parity direct/UFCS, operation coverage và diagnostic evidence.
- **impact:** Regression được thực thi thường xuyên trong Group 11 thay vì chỉ
  là reproduction thủ công.

### `run_tests.sh`

- **change:** Đăng ký bốn fixture 0077 vào nhóm UFCS.
- **reason:** Đưa positive và negative gates vào regression suite chuẩn.
- **impact:** Các target matrix và optimization matrix hiện cùng kiểm tra đường
  semantic đã sửa.

### Generated compiler and version ledger

- **change:** Đồng bộ `compiler/generated/virc.vri`, cập nhật
  `compiler/version.json` và compiler config lên `2026.2.12`, rebuild
  `bin/virc`.
- **reason:** Tuân thủ source-of-truth và completion policy của compiler.
- **impact:** Compiler phát hành trong worktree chứa đúng semantic fix và tự
  bootstrap ổn định.

## 6. Deviations from Plan

Không có sai lệch vật chất khỏi `VIRC-PLN-0059`.

Fixture selective-import `result_receiver_free_ufcs_repro.vri` được dùng với
`--check` để chứng minh semantic pass vì full lowering của dependency platform
enum đang được theo dõi độc lập bởi `VIRC-ISS-0078`. Runtime coverage dùng
`include result`, cùng implementation và public Result operations. Đây là ranh
giới đã được ghi trước trong validation plan, không phải giảm acceptance scope.

Thử nghiệm bổ sung với receiver call `unwrap()` phát hiện ambiguity giữa các
free function cùng tên của Option và Result trước bước receiver filtering.
`unwrap` không nằm trong acceptance operations của 0077 và general same-name
overload ranking đã được loại khỏi PLAN, nên không mở ISSUE mới trong wave này.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| Direct payload-enum control | PASS | Compile/run `payload_enum_free_direct_control_e2e.vri`; stdout `1` |
| Dotted payload-enum UFCS | PASS | Compile/run `payload_enum_free_ufcs_repro.vri`; stdout `1` |
| Selective-import Result semantic check | PASS | `result_receiver_free_ufcs_repro.vri --check --json`: `success: true`, zero diagnostics |
| Result receiver operation matrix | PASS | Compile/run `canonical_result_receiver_ufcs_e2e.vri`; stdout `1, 1, 9, 42, 7, 9` |
| Cross-enum receiver rejection | PASS | `E3001` at line 20, columns 8–13; expected `ExpectedResult`, actual `OtherResult` |
| UFCS group | PASS | `./run_tests.sh 11`: `78/78` |
| Module/pass group | PASS | `./run_tests.sh 3`: `74/74` |
| Full regression suite | PASS | `./run_tests.sh full`: `1350/1350` |
| Generated-source check | PASS | `python3 tools/sync_virc.py --check` |
| Version policy | PASS | `python3 tools/bump_virc_version.py --check` and `python3 tests/test_virc_version_policy.py` |
| Paper registry/validation | PASS | `./paper registry --check` and `./paper validate` |
| Self-host fixed point | PASS | stage2 == stage3; SHA-256 `951d4cc7bf501df612d4194baca1adce6cbe9022412eedc4b7a62f8603a84028` |

### Regression

Group 11 đạt `78/78`, bao gồm method/callable-field terminal priority,
ambiguity, entity/primitive/generic receiver, qualified enum construction,
multi-target fail-closed gates cho Linux ARM64, Linux x86-64, Linux RISC-V và
Wasm, cùng optimization matrix `-O0..-O3`. Full suite đạt `1350/1350` trên cây
cuối cùng.

### Conformance

Kết quả phù hợp `VIR-SPC-0023`: receiver được inject làm argument zero và
ordinary nominal compatibility quyết định free-function eligibility sau các
tầng ưu tiên cao hơn. Không có thay đổi language spec, public stdlib API, ABI
hay serialized format.

## 8. Acceptance Criteria

Mapping 1:1 với `VIRC-ISS-0077`:

- [x] Direct-call và dotted-call minimal fixtures đều compile/run với stdout
  giống nhau là `1`.
- [x] Real stdlib `Result of (int, int)` vượt selective-import semantic check;
  equivalent include-based consumer chạy và `success.isSuccess()` trả đúng.
- [x] Focused Result receiver coverage có `Success` và `Failure`, bao phủ
  `isFailure`, `unwrapOr`, `toOption`, và `error` cùng `isSuccess` và
  `unwrapFailure`.
- [x] Nominal enum identity và generic arguments được bảo toàn; cross-enum
  receiver bị từ chối.
- [x] Existing method/callable-field priority, terminal no-fallback, ambiguity,
  entity, primitive, generic, và enum constructor gates đều qua Group 11.
- [x] Genuine mismatch phát `E3001` đúng receiver span với stable
  `expectedType: ExpectedResult` và `actualType: OtherResult`.
- [x] Canonical/generated sources đồng bộ, version bump đúng một lần lên
  `2026.2.12`, fixed point và relevant multi-target gates đều PASS.
- [x] `VIRC-PLN-0059` và REPORT này cung cấp đầy đủ closure evidence.

## 9. Known Limitations

- Full lowering của selective-import Result consumer vẫn thất bại ở allocator
  platform enum và tiếp tục thuộc `VIRC-ISS-0078`; semantic UFCS check đã PASS.
- Direct call spelling `error(value)` còn va chạm legacy `error` expression và
  thuộc `VIRC-ISS-0079`; dotted `value.error()` đã chạy đúng trong matrix này.
- Candidate ranking cho nhiều visible free functions cùng tên, ví dụ `unwrap`
  của Option và Result, nằm ngoài phạm vi plan này. Không có ISSUE mới được tạo
  trong wave 0077.

## 10. Remaining Work

- Tiếp tục `VIRC-ISS-0078` cho selective-import lowering.
- Tiếp tục `VIRC-ISS-0079` cho direct `error(...)` parser/semantic collision.
- Không còn công việc bắt buộc nào trong phạm vi `VIRC-ISS-0077`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0077` — source issue.
- `VIRC-PLN-0059` — implementation plan.
- `VIR-SPC-0023` — normative UFCS resolution contract.
- `VIRC-ISS-0078` — independent selective-import lowering blocker.
- `VIRC-ISS-0079` — independent direct `error(...)` collision.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-16 | Initial verification report completed with READY_FOR_CLOSE evidence for VIRC-ISS-0077 |
| 2026-10-16 | Advanced DRAFT → REVIEW → ACCEPTED after registry, VPS, source-sync, version-policy, fixed-point, focused, and full-suite gates passed |
