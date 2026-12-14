---
id: "VIRC-PLN-0088"
type: "PLAN"
domain: "VIRC"
title: "Spec group 21 case pattern matching fixture migration plan"
status: "APPROVED"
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
  plans: []
  reports:
    - "VIRC-RPT-0108"
supersedes: null
superseded_by: null
tags:
  - "fixture"
  - "test-suite"
  - "conformance"
---

# VIRC-PLN-0088 — Spec group 21 case pattern matching fixture migration plan

## 1. Objective

Migrate the Group 21 test fixture `tests/test_adv_022_switch_case.vri` (and its sync replica `tests/vri/test_adv_022_switch_case.vri`) from a legacy 14-branch `if ... eif ... else ... end` ladder to canonical Vir Specification v2.0 §21 `case` pattern matching expressions.

## 2. Source Issues

- **VIRC-ISS-0101**: Spec Group 21 test fixture `test_adv_022_switch_case` uses `eif` chain instead of `case` expression.

## 3. Scope

### In Scope

- `tests/test_adv_022_switch_case.vri`
- `tests/vri/test_adv_022_switch_case.vri`
- Conformance validation under `./run_tests.sh 21`.

### Out of Scope

- Compiler parser, AST, or lowering changes (the compiler already fully supports Spec §21 `case`).
- Other test fixtures in Group 21.

## 4. Current Architecture

Spec Group 21 tests Vir Spec §21 (`Biểu thức Case & Pattern Matching`). The fixture `test_adv_022_switch_case.vri` was created during bootstrap with an `if ... eif ... else` chain and a note stating `# NOTE: this is not the real Vir 'case' syntax test`. Running `./run_tests.sh 21` counted this fixture as a passing `case` test, which degraded the rigor of the test suite.

## 5. Proposed Architecture

Replace the conditional branching ladder in `classify_low` and `classify_high` with canonical `case` expressions:
```vir
func classify_low(x: int) -> int
    ret case x
        0: 10
        1: 20
        2: 30
        3: 40
        else: 99
    end
end
```
Ensure exact semantic parity (expected result `50`) while genuinely exercising the compiler's `case` parsing and AST-to-MIR jump lowering.

## 6. Design Decisions

### Decision 1: Rewrite Fixture in Place vs Rename

**Decision:** Rewrite the fixture in place using canonical `case` pattern matching.

**Rationale:** The filename `test_adv_022_switch_case.vri` is already referenced across `run_tests.sh` (lines 2685, 2695, 2699) and Windows runner lists. Preserving the filename avoids breaking external runner configs while guaranteeing real `case` coverage.

**Alternatives considered:** Moving the file to Group 5 and creating a new file for Group 21. Rejected to avoid altering suite test numbers unnecessarily.

## 7. Implementation Plan

### Phase 1 — Fixture Conversion

- files: `tests/test_adv_022_switch_case.vri`, `tests/vri/test_adv_022_switch_case.vri`
- changes: Rewrite `classify_low` and `classify_high` using `case` expressions. Remove the `# NOTE: this is not the real Vir 'case' syntax test` disclaimer.
- expected result: Clean compilation and identical execution output `50`.

### Phase 2 — Conformance Verification

- files: `run_tests.sh`
- changes: Run `./run_tests.sh 21` to verify 29/29 tests pass.
- expected result: 100% pass rate in Spec Group 21.

## 8. Compatibility

- Full backward compatibility; tests verify standard Vir §21 syntax.
- No impact on compiler ABI, parser, or stdlib.

## 9. Migration

No migration required for external users.

## 10. Validation Plan

- Execute `./run_tests.sh 21` on macOS ARM64.
- Verify binary execution produces stdout `50` and return code 0.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Mismatch in expected return value | Low | Low | Verified expected total sum remains 50 |

## 12. Rollback Strategy

Revert changes to `tests/test_adv_022_switch_case.vri` and `tests/vri/test_adv_022_switch_case.vri` via git checkout.

## 13. Exit Criteria

- [x] Implementation completed in both fixtures.
- [x] Test suite Group 21 passes with 29/29 PASS.
- [x] Acceptance criteria of VIRC-ISS-0101 satisfied.
- [x] Verification report VIRC-RPT-0108 generated and accepted.

## 14. Related Papers

- `VIRC-ISS-0101`: Source issue.
- `VIRC-RPT-0108`: Verification report.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-10 | Initial approved plan for migrating Group 21 switch case test fixture. |
| 2026-11-10 | Linked VIRC-RPT-0108 |
