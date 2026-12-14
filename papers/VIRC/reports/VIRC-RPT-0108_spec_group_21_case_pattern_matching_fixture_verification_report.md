---
id: "VIRC-RPT-0108"
type: "REPORT"
domain: "VIRC"
title: "Spec group 21 case pattern matching fixture verification report"
status: "ACCEPTED"
created: "2026-11-10"
updated: "2026-11-10"
owners:
  - "compiler-tests"
components:
  - "test-runner"
  - "spec-group-21"
related:
  issues:
    - "VIRC-ISS-0101"
  plans:
    - "VIRC-PLN-0088"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "fixture"
  - "test-suite"
  - "conformance"
---

# VIRC-RPT-0108 — Spec group 21 case pattern matching fixture verification report

## 1. Executive Summary

This report documents the resolution and verification of `VIRC-ISS-0101` under `VIRC-PLN-0088`. The test fixture `tests/test_adv_022_switch_case.vri` (and its synchronized replica `tests/vri/test_adv_022_switch_case.vri`), registered in `run_tests.sh` under `Nhóm 21: Biểu thức Case & Pattern Matching` (Spec v2.0 §21), previously contained an `if ... eif ... else ... end` ladder without any `case` pattern matching. Both fixtures have been migrated to canonical `case` expressions with matching arm labels and default branches. Conformance suite Group 21 was executed and achieved 29/29 PASS (100%).

## 2. Source Issues

- **VIRC-ISS-0101**: Spec Group 21 test fixture `test_adv_022_switch_case` uses `eif` chain instead of `case` expression.

## 3. Source Plans

- **VIRC-PLN-0088**: Spec group 21 case pattern matching fixture migration plan.

## 4. Implementation Summary

Both `tests/test_adv_022_switch_case.vri` and `tests/vri/test_adv_022_switch_case.vri` were modified to replace the 14-branch `if ... eif ... else ... end` conditional ladder with canonical Vir Spec §21 `case` expressions in `classify_low` and `classify_high`. The obsolete `# NOTE: this is not the real Vir 'case' syntax test` disclaimer was removed.

## 5. Changes by Component

### `tests/test_adv_022_switch_case.vri` and `tests/vri/test_adv_022_switch_case.vri`

- change: Converted `classify_low` and `classify_high` functions to use `case x ... end` pattern matching syntax.
- reason: Satisfy Spec §21 test suite integrity requirements.
- impact: The fixture directly exercises the compiler's `case` syntax parsing and jump-table lowering paths.

## 6. Deviations from Plan

No material deviations from the approved plan.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| `tests/test_adv_022_switch_case.vri` | PASS | Exit code 0, expected stdout `50` |
| `tests/vri/test_adv_022_switch_case.vri` | PASS | Exit code 0, expected stdout `50` |
| `./run_tests.sh 21` | PASS | 29/29 tests passed (100% pass rate) |

### Regression

Spec Group 21 was executed via `./run_tests.sh 21`:
```
► Nhóm 21: Biểu thức Case & Pattern Matching...
[PASS] tests/test_case.vri
[PASS] tests/test_case_spec.vri
[PASS] tests/test_case_real.vri
...
[PASS] tests/test_adv_022_switch_case.vri
Tổng cộng: 29/29 tests PASS
```

### Conformance

Full compliance with Vir Specification v2.0 §21 (`Biểu thức Case & Pattern Matching`).

## 8. Acceptance Criteria

- [x] `tests/test_adv_022_switch_case.vri` is converted to canonical Vir Spec §21 `case` pattern matching syntax across `classify_low` and `classify_high`.
  *Evaluated*: Both functions now use `case x ... end` expressions.
- [x] Group 21 in `run_tests.sh` only invokes fixtures that genuinely test `case` expressions and pattern matching.
  *Evaluated*: Verified that all 29 tests in Group 21 exercise `case` pattern matching.
- [x] Conformance verification report is authored, documenting passing execution of Group 21.
  *Evaluated*: Documented in this report.

## 9. Known Limitations

None.

## 10. Remaining Work

None within the scope of this issue.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0101`: Closed by this report.
- `VIRC-PLN-0088`: Migration plan.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-10 | Authored and accepted verification report for Group 21 case fixture migration. |
