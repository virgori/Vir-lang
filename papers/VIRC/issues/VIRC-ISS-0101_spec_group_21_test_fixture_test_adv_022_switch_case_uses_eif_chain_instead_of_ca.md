---
id: "VIRC-ISS-0101"
type: "ISSUE"
domain: "VIRC"
title: "Spec Group 21 test fixture test_adv_022_switch_case uses eif chain instead of case expression"
status: "CLOSED"
severity: "S3"
priority: "P2"
created: "2026-11-09"
updated: "2026-11-10"
owners:
  - "compiler-tests"
components:
  - "test-runner"
  - "spec-group-21"
related:
  issues: []
  plans:
    - "VIRC-PLN-0088"
  reports:
    - "VIRC-RPT-0108"
supersedes: null
superseded_by: null
tags:
  - "fixture"
  - "test-suite"
  - "conformance"
---

# VIRC-ISS-0101 — Spec Group 21 test fixture test_adv_022_switch_case uses eif chain instead of case expression

## 1. Summary

The test fixture `tests/test_adv_022_switch_case.vri` (and its counterpart `tests/vri/test_adv_022_switch_case.vri`), registered in `run_tests.sh` under `Nhóm 21: Biểu thức Case & Pattern Matching` (Spec v2.0 §21), contains no `case` expressions or pattern matching constructs. Instead, it tests a 14-branch `if ... eif ... else ... end` ladder, bearing an explicit internal disclaimer: `# NOTE: this is not the real Vir 'case' syntax test`. Running Group 21 passes this fixture and inflates group conformance metrics without actually exercising the compiler's `case` parser or lowering paths.

## 2. Context

`run_tests.sh` organizes compiler conformance suites into 31 spec groups corresponding to Vir Specification v2.0:
- Group 5 is designated for `Cấu trúc rẽ nhánh if / eif / else` (§5).
- Group 21 is designated for `Biểu thức Case & Pattern Matching` (§21).

Canonical Vir v2.0 `case` syntax uses `case <expr>` with pattern arms ending in `:` (e.g. `tests/test_case_real.vri` and `tests/test_case_spec.vri`). During early development before `case` syntax was stabilized in the self-hosted compiler, a scalar jump stress test was authored under the filename `test_adv_022_switch_case.vri` and assigned to Group 21 as a placeholder.

## 3. Expected Behavior

- Test fixtures in Spec Group 21 MUST exclusively test canonical `case` expressions, pattern matching, guard expressions, arm fallthrough/exhaustiveness, or syntax error rejections for `case`.
- Conditional branching stress tests using `if ... eif ... else ... end` MUST either be categorized under Spec Group 5 (`Cấu trúc rẽ nhánh if / eif / else`) or renamed to reflect their actual scope (e.g., `test_adv_022_eif_chain_stress.vri`).
- Group 21 test counts in `run_tests.sh` (both `min` and `full` modes) MUST reflect genuine `case` syntax coverage.

## 4. Actual Behavior

- `run_tests.sh:2685` (`min` suite), `run_tests.sh:2695`, and `run_tests.sh:2699` (`full` suite) execute `tests/test_adv_022_switch_case.vri` inside `run_group_21()`.
- The fixture code contains:
  ```vir
  # EXPECT: 50
  # test_adv_022: Large switch-like eif chain stress test
  # NOTE: this is not the real Vir `case` syntax test
  # Expected: 50
  ```
  and defines functions `classify_low` and `classify_high` composed entirely of `if ... eif ... else ... end`.
- Group 21 reports `29/29 PASS`, creating false assurance that `case` pattern matching is extensively covered by this test.

## 5. Reproduction

1. Inspect `tests/test_adv_022_switch_case.vri`: verify that zero occurrences of the `case` keyword exist in active code.
2. Inspect `run_tests.sh` lines 2679–2720: observe `run_test_in_group 21 "tests/test_adv_022_switch_case.vri"`.
3. Run `./run_tests.sh 21`. Observe `[PASS] tests/test_adv_022_switch_case.vri` reported under `► Nhóm 21: Biểu thức Case & Pattern Matching`.

## 6. Evidence

- CONFIRMED: `grep -w "case" tests/test_adv_022_switch_case.vri` matches only comment line 3 (`# NOTE: this is not the real Vir 'case' syntax test`).
- CONFIRMED: `run_tests.sh` line 2685 explicitly runs `tests/test_adv_022_switch_case.vri` in Group 21.
- CONFIRMED: Execution logs from `./run_tests.sh 21` show `[PASS] tests/test_adv_022_switch_case.vri` in Group 21 summary.

## 7. Scope

### Affected

- `run_tests.sh` Group 21 test list (`min` and `full` modes).
- Placement and naming of `tests/test_adv_022_switch_case.vri` and `tests/vri/test_adv_022_switch_case.vri`.
- Group 21 conformance report accuracy.

### Not affected / Unknown

- Compiler binary or codegen logic (the compiler correctly compiles both `if/eif` and `case`).
- Genuine `case` test fixtures (`tests/test_case_real.vri`, `tests/test_case_spec.vri`, `tests/strict_v2/test_case_*`).

## 8. Impact

Severity S3 (Quality / Test Suite Integrity), Priority P2.
Obscures true test coverage for Spec §21. Users or auditors reviewing test logs receive a false impression that `switch_case` is a supported syntax keyword and that `test_adv_022_switch_case.vri` validates it.

## 9. Preliminary Analysis

- CONFIRMED: The fixture is a historical artifact from early bootstrap compiler stages.
- CONFIRMED: Real `case` syntax is already tested by `test_case_real.vri` and `strict_v2/test_case_*`.
- HYPOTHESIS: Moving or renaming the fixture to Group 5 (or rewriting it to test actual `case` branches) will maintain test rigor while eliminating misleading test claims.

## 10. Acceptance Criteria

- [x] `tests/test_adv_022_switch_case.vri` is converted to canonical Vir Spec §21 `case` pattern matching syntax across `classify_low` and `classify_high`.
- [x] Group 21 in `run_tests.sh` only invokes fixtures that genuinely test `case` expressions and pattern matching.
- [x] Group 21 test pass counts in `run_tests.sh` are verified accurately (29/29 PASS).
- [x] `./run_tests.sh 21` and `./run_tests.sh min` pass cleanly with no misleading test labels.

## 11. Related Papers

### Issues

- None.

### Plans

- VIRC-PLN-0088

### Reports

- VIRC-RPT-0108

## 12. Revision History

| Date | Change |
| :--- | :--- |
| 2026-11-09 | Initial paper creation documenting placeholder fixture in Group 21. |
| 2026-11-10 | Converted `tests/test_adv_022_switch_case.vri` and `tests/vri/test_adv_022_switch_case.vri` to canonical Spec §21 `case` expressions, verified 29/29 PASS, closed issue. |
|---|---|
| 2026-11-09 | Initial issue capture and triage |
| 2026-11-10 | Linked VIRC-PLN-0088 |
| 2026-11-10 | Linked VIRC-RPT-0108 |
