---
id: "VIRC-PLN-0100"
type: "PLAN"
domain: "VIRC"
title: "Control flow E4004 CFA verification and regression plan"
status: "COMPLETED"
created: "2026-11-28"
updated: "2026-11-28"
owners:
  - "compiler"
components:
  - "semantic-cfa"
  - "control-flow"
  - "compiler-tests"
related:
  issues:
    - "VIRC-ISS-0103"
  plans: []
  reports:
    - "VIRC-RPT-0120"
supersedes: null
superseded_by: null
tags:
  - "conformance"
  - "break"
  - "skip"
  - "cfa"
---

# VIRC-PLN-0100 — Control flow E4004 CFA verification and regression plan

## 1. Objective

Verify that `sem_pass7_cfa.vri` in `bin/virc 2026.2.38` rejects `break` and `skip` outside active loop contexts with `E4004` and zero artifacts across `-O0` and `-O3`, and add post-loop and cross-function negative regressions to `tests/control_precedence/control.tsv`.

## 2. Source Issues

- `VIRC-ISS-0103` — Break and skip outside loops are accepted and produce executables.

## 3. Scope

### In Scope
- Verify `pass7_walk` in `compiler/src/semantic/sem_pass7_cfa.vri:88-93` against `CONTROL-EDGE-013` and `CONTROL-EDGE-014` on `bin/virc 2026.2.38`.
- Add `CONTROL-EDGE-023` (post-loop `break`), `CONTROL-EDGE-024` (post-loop `skip`), and `CONTROL-EDGE-025` (cross-function `break` called from a loop) to `tests/control_precedence/control.tsv`.
- Run `./run_tests.sh 9` (`-O0` and `-O3`).

### Out of Scope
- `VIRC-ISS-0104` (tracked separately under `VIRC-PLN-0101`).

## 4. Current Architecture

`compiler/src/semantic/sem_pass7_cfa.vri:88-93` already traverses `FuncDef` bodies starting at `body_idx` with `loop_depth = 0`, emitting `E4004` on `BreakStmt` and `ContinueStmt` outside loops, but `tests/control_precedence/control.tsv` previously covered only top-level `main` `break`/`skip` without post-loop or cross-function boundary cases.

## 5. Proposed Architecture

Retain the verified `sem_pass7_cfa.vri` enforcement without modifying compiler sources (no compiler version bump required) and expand `tests/control_precedence/control.tsv` with `CONTROL-EDGE-023..025`.

## 6. Design Decisions

### Decision 1 — Verification + boundary regressions without redundant compiler bump

**Decision:** Confirm `bin/virc 2026.2.38` already satisfies the CFA invariant and expand negative boundary regressions in Group 9.

**Rationale:** Follows `compiler/VERSIONING.md` (no version bump when compiler code does not change).

**Alternatives considered:** Unnecessarily touching compiler code.

**Trade-offs:** Zero churn in compiler binary while hardening automated regression coverage.

## 7. Implementation Plan

### Phase 1 — Verify CFA & register regressions
- files/modules: `tests/control_precedence/control_break_after_loop_rejected.vri`, `tests/control_precedence/control_skip_after_loop_rejected.vri`, `tests/control_precedence/control_break_in_called_func_rejected.vri`, `tests/control_precedence/control.tsv`.
- changes: Added three negative boundary fixtures and registered them in `control.tsv`.
- dependencies: None.
- expected result: `./run_tests.sh 9` passes 100% across `-O0` and `-O3`.

## 8. Compatibility

No breaking changes; valid loop `break`/`skip` constructs remain accepted.

## 9. Migration

No migration required.

## 10. Validation Plan

- Run `./run_tests.sh 9` (`-O0` and `-O3` on `macos-arm64`) verifying `CONTROL-EDGE-013`, `014`, `023..025` emit `E4004` with zero executable artifacts and all positive loop fixtures pass.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| False positives on valid nested loops | Low | Medium | Positive nested loop fixtures (`CONTROL-EDGE-009`, `022`) verified in the same Group 9 run |

## 12. Rollback Strategy

Remove `CONTROL-EDGE-023..025` from `tests/control_precedence/control.tsv` if needed.

## 13. Exit Criteria

- `./run_tests.sh 9` passes 100% with all `VIRC-ISS-0103` acceptance criteria verified in accepted `VIRC-RPT-0120`.

## 14. Related Papers

- `VIRC-ISS-0103`
- `VIRC-RPT-0120`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-28 | Created, executed, and completed plan for `VIRC-ISS-0103`. |
