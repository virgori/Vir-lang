---
id: "VIRC-PLN-0101"
type: "PLAN"
domain: "VIRC"
title: "Multiline if and eif missing condition E1004 parser fix plan"
status: "COMPLETED"
created: "2026-11-28"
updated: "2026-11-28"
owners:
  - "compiler"
components:
  - "parser"
  - "diagnostics"
  - "compiler-tests"
related:
  issues:
    - "VIRC-ISS-0104"
  plans: []
  reports:
    - "VIRC-RPT-0121"
supersedes: null
superseded_by: null
tags:
  - "eif"
  - "if"
  - "diagnostics"
  - "parser"
---

# VIRC-PLN-0101 — Multiline if and eif missing condition E1004 parser fix plan

## 1. Objective

Ensure missing conditions in both single-line and multiline `if` / `eif` headers (`if do`, `eif do`, `if\n do`, `eif\n do`) are rejected during parsing with `E1004` (`expected expression, found keyword 'do'`) rather than falling through to semantic analysis as `E2001` (`Undefined variable in current scope`).

## 2. Source Issues

- `VIRC-ISS-0104` — Missing `eif` condition is misdiagnosed as an undefined variable.

## 3. Scope

### In Scope
- `compiler/src/frontend/parser/stmt_control.vri` (`parse_if_stmt`): skip leading newlines before checking for opener/clause tokens (`Do`, `Colon`, `Then`, `End`, `Else`, `Eif`, `Eof`) and emit `E1004`.
- Regression fixtures in `tests/control_precedence/`:
  - `control_if_missing_condition_rejected.vri` (`CONTROL-EDGE-026`, passes on `bin/virc 2026.2.38`)
  - `control_if_multiline_missing_condition_rejected.vri` (`CONTROL-EDGE-027`, passes on Stage-1 compiler with fix)
  - `control_eif_multiline_missing_condition_rejected.vri` (`CONTROL-EDGE-028`, passes on Stage-1 compiler with fix)

### Out of Scope
- Changes to valid `if` / `eif` / `else` grammar or loop control CFA (`VIRC-ISS-0103`, already closed).
- Resolving unrelated pre-existing `VIR-PLN-0016` semantic refactor errors blocking Stage-2 self-host bootstrap.

## 4. Current Architecture

In `bin/virc 2026.2.38`, single-line `if do` and `eif do` (`CONTROL-EDGE-018`, `CONTROL-EDGE-026`) already emit `E1004` (`expected expression, found keyword 'do'`). However, when a newline separates `if` or `eif` from `do`, `parse_if_stmt` calls `parse_expr` on the `Newline` token before checking for clause openers, allowing `do` to be misclassified later in semantic analysis as `E2001`.

## 5. Proposed Architecture

In `parse_if_stmt` (`compiler/src/frontend/parser/stmt_control.vri:395-408`), normalize leading newlines via `p = skip_newlines(p)` immediately after advancing past `if`/`eif`, then reject `TokType.Do | TokType.Colon | TokType.Then | TokType.End | TokType.Else | TokType.Eif | TokType.Eof` directly with `parse_error_code(p, 1004, "expected expression, found keyword 'do'")` (or appropriate opener description).

## 6. Design Decisions

### Decision 1 — Guard inside `parse_if_stmt` after `skip_newlines(p)`

**Decision:** Skip newlines inside `parse_if_stmt` and check for immediate opener/block tokens before calling `parse_expr`.

**Rationale:** Preserves exact line/column diagnostic location at the offending opener while avoiding unintended impacts on contextual keyword usage in unrelated expression positions.

**Alternatives considered:** Disallowing `do` globally inside `parse_primary` (higher risk of collateral parser-recovery regressions).

**Trade-offs:** Narrow, surgical change in one parser function.

## 7. Implementation Plan

### Phase 1 — Parser fix & regression fixtures (Completed in source; Stage-1 verified)

- files/modules: `compiler/src/frontend/parser/stmt_control.vri`, `tests/control_precedence/control_{if,if_multiline,eif_multiline}_missing_condition_rejected.vri`, `tests/control_precedence/control.tsv`.
- changes: Added `skip_newlines(p)` + `E1004` opener guard in `parse_if_stmt`; synchronized into `compiler/generated/virc.vri`; verified all 4 fixtures (`018`, `026`, `027`, `028`) emit `E1004` and zero `E2001` on Stage-1 compiler compiled from `compiler/generated/virc.vri`.
- dependencies: Promotion of `bin/virc` and registration of `CONTROL-EDGE-027` / `028` in `control.tsv` require a clean Stage-2 self-host bootstrap, currently blocked by pre-existing uncommitted `VIR-PLN-0016` WIP changes in `compiler/src/semantic/` (407 Stage-2 semantic errors on `virc.vri` and 26 errors on `stdlib/vir/collections/vec.vri`).
- expected result: Once `VIR-PLN-0016` semantic self-hosting is restored, bump `compiler/version.json` (`+1` internal patch), bootstrap `bin/virc`, register `CONTROL-EDGE-027..028` in `control.tsv`, verify `./run_tests.sh 9`, and publish accepted `VIRC-RPT`.

## 8. Compatibility

No source, ABI, or LSP breaking changes; valid `if`/`eif` statements are unaffected.

## 9. Migration

No migration required.

## 10. Validation Plan

- Verify `CONTROL-EDGE-018`, `026`, `027`, `028` emit `E1004` (`expected expression`) with zero artifacts at `-O0` and `-O3`.
- Verify `./run_tests.sh 9` passes 100% after `bin/virc` bootstrap.
- Verify `python3 tools/sync_virc.py --check`, `python3 tools/bump_virc_version.py --check`, and `python3 tests/test_virc_version_policy.py`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Prematurely overwriting `bin/virc` with Stage-1 built from broken semantic WIP | Low (mitigated) | High | Keep `bin/virc 2026.2.38` untouched until Stage-2 self-host fixpoint succeeds with 0 errors |

## 12. Rollback Strategy

Revert `compiler/src/frontend/parser/stmt_control.vri`, resync `compiler/generated/virc.vri`, and keep `bin/virc 2026.2.38`.

## 13. Exit Criteria

- `CONTROL-EDGE-018` and `CONTROL-EDGE-026..028` emit `E1004` (`expected expression`) with zero `E2001` and zero artifacts at `-O0` and `-O3`.
- Stage-2 self-host bootstrap succeeds cleanly, `bin/virc` is promoted with `+1` internal patch, `./run_tests.sh 9` passes 100%, and accepted `VIRC-RPT` is published.

## 14. Related Papers

- `VIRC-ISS-0104`
- `VIRC-RPT-0121`
- `VIR-PLN-0016`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-28 | Created and approved plan; implemented `stmt_control.vri` fix and verified all 4 fixtures on Stage-1 compiler; `bin/virc` promotion awaits Stage-2 self-host unblock. |
| 2026-11-28 | Completed: unblocked Stage-2/Stage-3 bit-exact self-host fixpoint (`virc 2026.2.40`), registered `CONTROL-EDGE-027..028`, verified `./run_tests.sh 9` (`91/91 PASS`), and published `VIRC-RPT-0121`. |
| 2026-11-28 | Linked VIRC-RPT-0121 |
