---
id: "VIRC-RPT-0065"
type: "REPORT"
domain: "VIRC"
title: "Aggregate method enum constructor name-resolution verification report"
status: "ACCEPTED"
created: "2026-10-11"
updated: "2026-10-11"
owners:
  - "compiler"
components:
  - "semantic-name-resolution"
  - "enum"
  - "module-resolution"
  - "ast-to-mir"
  - "regression-suite"
related:
  issues:
    - "VIRC-ISS-0069"
  plans:
    - "VIRC-PLN-0048"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "enum-constructor"
  - "aggregate-method"
  - "selective-import"
  - "bootstrap"
---

# VIRC-RPT-0065 — Aggregate method enum constructor name-resolution verification report

## 1. Executive Summary

`VIRC-ISS-0069` đã được sửa tại đúng điểm mất semantic traversal. Pass 3 trước
đây trả về ngay cho mọi aggregate declaration nên không bao giờ đi vào
`FuncDef` của method. Vì vậy `Failure(code)` trong method còn là `AstType.Call`,
semantic-only thành công nhưng MIR/LIR chứa `Call` và linker báo unresolved
`Failure`.

Bản sửa chỉ duyệt các child `FuncDef` của entity, packed entity, register và
class qua pipeline name-resolution sẵn có. Fixture liên mô-đun mới chứng minh
selective import + transitive include, bare/qualified constructors trong free
function và nested method, full native runtime đúng `11, 11, 22, 22`, và bare
variant nhập nhằng bị chặn bằng `E3038` ở semantic. Group 3 đạt 64/64, Group 8
đạt 32/32, minimum suite đạt 557/557, ba target assembly đều sinh thành công và
unsigned self-host stage 2/stage 3 byte-identical.

## 2. Source Issues

- `VIRC-ISS-0069` — S1/P1 compiler correctness defect.

## 3. Source Plans

- `VIRC-PLN-0048` — focused semantic traversal and regression plan.

## 4. Implementation Summary

- `pass3_walk()` nay mở aggregate declaration vừa đủ để name-resolve nested
  method `FuncDef` children; field/type declarations vẫn giữ đường cũ.
- Thêm project fixture `tests/modules/enum_constructor_import/` với registry,
  provider enum, selective-import bridge, transitive-include consumer và
  ambiguity negative control.
- Đăng ký hai fixture vào Group 3 ở cả minimum và full modes.
- Đồng bộ `compiler/generated/virc.vri` từ canonical modular source.
- Bump internal compiler version đúng một lần, `2026.1.19 -> 2026.1.20`, với
  `last_completed_issue = VIRC-ISS-0069`.

## 5. Changes by Component

### `compiler/src/semantic/names/walk.vri`

- **change:** duyệt member vector cho bốn aggregate kinds và gọi
  `pass3_walk()` chỉ khi member là `AstType.FuncDef`.
- **reason:** nhánh skip cũ bỏ qua toàn bộ method body trước expression walker.
- **impact:** bare/qualified variant calls trong method được rewrite thành
  `AstType.EnumConstruct`; ambiguity được báo trước lowering.

### `tests/modules/enum_constructor_import/`

- **change:** registry cục bộ, `ProbeResult` provider, bridge dùng selective
  import, consumer dùng transitive include, và ambiguity fixture trong method.
- **reason:** thay reproduction ngoài repo/stdlib workaround bằng contract nhỏ,
  deterministic và được check in.
- **impact:** bao phủ free function, nested method, qualified/unqualified forms,
  tag/payload runtime và semantic rejection.

### `run_tests.sh`

- **change:** đăng ký positive và negative fixtures vào Group 3 ở minimum/full.
- **reason:** ngăn lỗi quay lại trong module/compiler regression gates.
- **impact:** minimum suite tăng từ 555 lên 557 contracts.

### `compiler/generated/virc.vri` và `compiler/version.json`

- **change:** sync canonical sources và bump internal patch lên `2026.1.20`.
- **reason:** thay đổi compiler behavior phải phát hành qua generated bundle và
  tuân thủ calendar-version contract.
- **impact:** binary kiểm chứng báo `virc 2026.1.20 (self-hosted)`.

## 6. Deviations from Plan

Không có deviation chức năng. Trong fixed-point check, signed stage 2 và stage
3 có SHA khác nhau do ad-hoc Mach-O signature. Sau khi loại signature trên hai
bản sao tạm, images byte-identical; report ghi unsigned hash thay vì diễn giải
khác biệt signature thành codegen drift.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| Before-fix semantic-only | PASS (reproduction) | `virc 2026.1.19 ... --check`: success, zero errors |
| Before-fix full build | FAIL (reproduction) | linker: `unresolved direct function call: Failure` |
| Before-fix MIR/LIR | FAIL (reproduction) | `ResultFactory.make_failure` contained `Call` in both dumps |
| Final semantic-only | PASS | `virc-fix-0069 ... --check`: success, zero diagnostics |
| Final native build/link/run | PASS | stdout exactly `11`, `11`, `22`, `22` |
| Final MIR/LIR | PASS | bare and qualified method blocks contain no `Call`; enum alloc/tag/payload stores present |
| Ambiguous method variant | PASS | rejected during Semantic with `E3038` at source line 15 |
| Group 3 module/compiler | PASS | 64/64, including both new fixtures and compiler project ingestion |
| Group 8 enum | PASS | 32/32, including macOS ARM64, Linux x86-64 and Linux RISC-V64 MC gates |
| Minimum regression suite | PASS | 557/557, zero failures |
| Fixture target emission | PASS | assembly: macOS ARM64 13,132 B; Linux x86-64 15,139 B; Linux RISC-V64 23,375 B |
| Generated source sync | PASS | `tools/sync_virc.py --check`: identical |
| Generated compiler semantic check | PASS | success, zero errors/warnings |
| Architecture/dependency gate | PASS | 3 orchestrators and 317 module dependencies clean |
| Version metadata/binary | PASS | metadata synchronized; binary reports `2026.1.20` |
| Self-host fixed point | PASS | unsigned stage 2 == stage 3, 22,216,756 B, SHA-256 `c8218a721f85d41f06955746ff125daa725d58ba57c6882234bd4a0dd8acc9bd` |

### Regression

Focused module and enum suites pass without failures. The full minimum suite
passes all 557 contracts. The final fixture was re-run directly after adding
the qualified nested-method control; stdout and IR assertions remained exact.

### Conformance

- `VIR-SPC-0017`/`VIR-SPC-0018` §8.2–8.3 permit an unqualified variant only
  when unique. The positive fixture uses unique `Success`/`Failure`; the
  negative fixture declares two `Value` variants and receives `E3038`.
- No syntax, enum layout, ABI, public API or specification change was required.
- `--check` and full build now agree because the AST rewrite occurs before both
  type checking and lowering.

## 8. Acceptance Criteria

Mapping 1:1 với `VIRC-ISS-0069`:

- [x] Checked-in module/import fixture covers unique payload variants in a free
  function and entity method.
- [x] Name resolution reaches both bare and qualified nested method calls and
  rewrites them before lowering; MIR/LIR contain no constructor `Call`.
- [x] Full macOS ARM64 native build/link/run validates tags and payloads through
  case matching with exact stdout `11, 11, 22, 22`.
- [x] Qualified and unqualified constructors produce equivalent runtime values
  in free functions and nested entity methods.
- [x] Ambiguous `Value(value)` inside a method is rejected at semantic with
  `E3038`, not deferred to linker.
- [x] Matrix covers selective import, transitive include, free function and
  nested method. The confirmed trigger was pass 3 skipping aggregate method
  bodies; selective import/include made the production path reproducible but
  did not itself corrupt IR.
- [x] Semantic-only and full build both accept the valid fixture; full runtime
  oracle passes.
- [x] Focused Group 3 and Group 8 suites plus `run_tests.sh min` pass with zero
  regressions.
- [x] Canonical/generated sources are synchronized and compiler version was
  bumped exactly once to `2026.1.20`.
- [x] This report records before/after AST-path, MIR/LIR, commands/results,
  target matrix, bootstrap evidence and limitations.

## 9. Known Limitations

- Native execution was performed on macOS ARM64. Linux x86-64 and Linux
  RISC-V64 evidence is target assembly generation, not native execution.
- The public `--dump-semantic` formatter is declaration-oriented and does not
  print expression node kinds. AST evidence therefore comes from the confirmed
  pass-3 control-flow delta plus downstream MIR/LIR structure, rather than a
  textual AST dump of `EnumConstruct`.
- The tracked `bin/virc` was intentionally left untouched at `2026.1.19` to
  preserve the user's existing binary; the verified issue artifact is
  `bin/virc-fix-0069` at `2026.1.20`. Metadata sync, direct version output and
  unsigned fixed point all pass.

## 10. Remaining Work

Không còn công việc bắt buộc để đóng `VIRC-ISS-0069`. Native Linux execution
và promotion of the tracked release binary are release-distribution concerns,
not correctness gaps in this change.

## 11. Conclusion

READY_FOR_CLOSE

Root cause đã được chứng minh bằng đối chiếu code path và IR: pass 3 bỏ qua
nested methods. Bản sửa tối thiểu khôi phục traversal, không thêm special-case
enum lowering. Mọi acceptance gate của issue đạt; report sẵn sàng chuyển sang
`ACCEPTED`, plan sang `COMPLETED` và issue sang `CLOSED`.

## 12. Related Papers

- `VIRC-ISS-0069` — source issue and acceptance contract.
- `VIRC-PLN-0048` — implementation and verification plan.
- `VIRC-ISS-0037` — related historical Result constructor resolution issue.
- `VIR-SPC-0017` / `VIR-SPC-0018` §8.2–8.3 — enum constructor contract.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-11 | Initial verification report moved to REVIEW after all implementation gates passed |
| 2026-10-11 | Accepted after final Group 3, IR, target-emission, minimum-suite and unsigned fixed-point gates passed |
