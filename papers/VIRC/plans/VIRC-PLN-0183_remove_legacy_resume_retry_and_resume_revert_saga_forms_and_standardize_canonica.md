---
id: "VIRC-PLN-0183"
type: "PLAN"
domain: "VIRC"
title: "Remove legacy resume retry and resume revert Saga forms and standardize canonical Saga tests"
status: "COMPLETED"
created: "2026-12-24"
updated: "2026-12-24"
owners:
  - "compiler"
components:
  - "compiler/src/frontend/parser"
  - "compiler/src/semantic/cfa"
  - "compiler/src/semantic/diagnostics"
  - "tests"
related:
  issues:
    - "VIRC-ISS-0206"
  plans: []
  reports:
    - "VIRC-RPT-0216"
supersedes: null
superseded_by: null
tags:
  - "saga"
  - "retry"
  - "rethrow"
  - "cleanup"
  - "vir3"
---

# VIRC-PLN-0183 — Remove legacy resume retry and resume revert Saga forms and standardize canonical Saga tests

## 1. Objective

Retire deprecated Vir 2.x `resume retry` and `resume revert` spellings in favor of canonical `retry` / `rethrow`, migrate remaining positive test fixtures, and expand canonical Saga positive/negative regression coverage across `-O0`..`-O3` before starting `VIRC-ISS-0205`.

## 2. Source Issues

- `VIRC-ISS-0206`

## 3. Scope

- `compiler/src/frontend/parser/stmt_dispatch/concurrency.vri` (`parseResumeStatement`)
- `compiler/src/semantic/cfa/error_flow.vri`, `compiler/src/semantic/diagnostics/msg_semantic.vri`
- `compiler/src/lower/ast_to_mir/stmt_control/async_arena.vri` (comments)
- `tests/language_closure/`, `tests/strict_v2/`, `tests/vri/`, `tests/test_try_isolate_retry.vri`, `tests/test_saga_diagnostics.sh`

## 4. Current Architecture

`parseResumeStatement` accepts `resume retry` and `resume revert` as `AstType.ResumeStmt` (`int_val = 1`), and `error_flow.vri:200` emits warning `W4010` while permitting compilation to succeed. Several positive test fixtures still use the legacy spelling.

## 5. Proposed Architecture

1. Retain `TokType.ResumeKw` in the lexer so `parseResumeStatement` emits an explicit fail-closed parse error `[E3062]` ("legacy 'resume retry' / 'resume revert' was removed in Vir 3.0; use standalone 'retry' or 'rethrow'") and preserves `compiler/src/tools/saga_migrate.vri`.
2. Remove `W4010` warning emission in `error_flow.vri` and update `msg_semantic.vri` (`3061`, `3062`).
3. Migrate remaining positive fixtures (`error_resume_revert_saga_e2e.vri`, `tests/vri/test_try_isolate_retry.vri`, `tests/test_try_isolate_retry.vri`, `error_resume_outside_revert_rejected.vri`) to canonical `retry`/`rethrow`.
4. Flip `SAGA-LEGACY-001` / `SAGA-LEGACY-002` in `tests/language_closure/saga.tsv` and `tests/test_saga_diagnostics.sh` to assert `[E3062]` compile failure, and add 6 new canonical fixtures (`sagaNestedCompensation.vri`, `sagaIsolateMultiVar.vri`, `sagaDirtyStateWarning.vri`, `sagaErxOutsideRejected.vri`, `sagaTryNoRevertRejected.vri`, `sagaIsolateAtomicRejected.vri`).

## 6. Design Decisions

Keeping `TokType.ResumeKw` for diagnostic clarity avoids cryptic unexpected-identifier parse errors while preserving offline migration via `saga_migrate.vri`.

## 7. Implementation Plan

1. Update parser, CFA, diagnostics, and MIR comments.
2. Migrate positive fixtures and add canonical positive/negative Saga tests in `tests/language_closure/saga.tsv` and `tests/test_saga_diagnostics.sh`.
3. Bump `virc` to `2026.2.127`, run 3-stage bit-exact bootstrap, run `./run_tests.sh 13` and `./bin/vir-test`.

## 8. Compatibility

Intentional Vir 3.0 removal of Vir 2.x deprecated `resume retry` / `resume revert` per `VIR-ISS-0003` and `VIR-SPC-0026`. Offline migration remains supported via `compiler/src/tools/saga_migrate.vri`.

## 9. Migration

Run `saga_migrate.vri` or replace `resume retry` -> `retry` and `resume revert` -> `rethrow`.

## 10. Validation Plan

- `./run_tests.sh 13` passes `78/78` (including `saga.tsv` `11/11` across `-O0`..`-O3`, `test_saga_migration.sh`, `test_saga_diagnostics.sh`, `test_lsp_saga_completion.sh`).
- `./bin/vir-test` passes `120/120` with 0 regressions.
- 3-stage bit-exact bootstrap (`virc 2026.2.127`) and `bump_virc_version.py --check`.

## 11. Risks

Low; zero `stdlib/` files used legacy `resume retry` / `resume revert`.

## 12. Rollback Strategy

Revert the `VIRC-ISS-0206` commit.

## 13. Exit Criteria

- `resume retry` / `resume revert` fail closed with `[E3062]`.
- Group 13 (`78/78`) and `vir-test` (`120/120`) pass with 0 failures.

## 14. Related Papers

- Issue: `VIRC-ISS-0206`
- Report: `VIRC-RPT-0216`

## 15. Revision History

- 2026-12-24: Created and completed.
