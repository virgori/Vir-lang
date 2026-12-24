---
id: "VIRC-ISS-0206"
type: "ISSUE"
domain: "VIRC"
title: "Remove legacy resume retry and resume revert Saga forms, standardize corpus, and add canonical regression tests"
status: "CLOSED"
severity: "S2"
priority: "P1"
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
    - "VIR-ISS-0003"
    - "VIRC-ISS-0205"
  plans:
    - "VIRC-PLN-0183"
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
  - "prerequisite"
---

# VIRC-ISS-0206 — Remove legacy resume retry and resume revert Saga forms, standardize corpus, and add canonical regression tests

## 1. Summary

Before implementing the `async` / `task` / `port` and Saga runtime cooperation policy (`VIR-SPC-0030` / `VIRC-ISS-0205`), remove acceptance of the deprecated two-token legacy Saga transfers (`resume retry` and `resume revert`), migrate remaining legacy test fixtures and compiler comments to canonical `retry` / `rethrow`, and add comprehensive canonical positive/negative Saga regression tests so `VIRC-ISS-0205` builds on a single, clean Saga surface.

## 2. Context

- `VIR-ISS-0003` standardized Saga control transfers in Vir 2.1 to standalone `retry` and `rethrow`, temporarily accepting legacy `resume retry` / `resume revert` with deprecation warning `W4010` during Vir 2.x and permitting removal at the Vir 3.0 boundary.
- Repository `Vir-3.0` is now targeting Vir 3.0 and preparing for `VIR-SPC-0030` (`VIRC-ISS-0205`). Keeping dual syntax (`resume retry` / `resume revert` alongside `retry` / `rethrow`) adds unnecessary parser/CFA branching and duplicate test matrices ahead of the `async`/`task`/`port` integration.

## 3. Expected Behavior

1. **Fail-closed rejection of legacy Saga forms:**
   - `resume retry` and `resume revert` are rejected at compile time with an explicit, actionable diagnostic directing callers to `retry` / `rethrow` (no longer accepted with `W4010` warning).
   - `compiler/src/tools/saga_migrate.vri` remains available as an offline migration tool for legacy source files.
2. **Corpus & test standardization:**
   - Zero active stdlib or positive test fixtures use `resume retry` or `resume revert`.
   - Remaining positive fixtures (`tests/strict_v2/error_resume_revert_saga_e2e.vri`, `tests/vri/test_try_isolate_retry.vri`, `tests/test_try_isolate_retry.vri`) are migrated to canonical `retry` / `rethrow`.
   - Legacy rejection fixtures (`tests/language_closure/sagaLegacyRetry.vri`, `tests/language_closure/sagaLegacyRethrow.vri`, `tests/language_closure/saga.tsv`, `tests/test_saga_diagnostics.sh`) assert compile-time error rejection (and no binary artifact produced) instead of `W4010` warning + execution.
3. **Expanded canonical Saga regression suite (pre-`VIRC-ISS-0205` baseline):**
   - Nested multi-level `try: ... revert ... end` with `retry`, `rethrow`, `erx` preservation across levels, function-level `revert` and `ensure`.
   - `try(isolate: [...])` with multiple `Copy` variables across multiple `retry` iterations and normal commit vs `rethrow` discard.
   - `W302` dirty-state warning when an outer variable is mutated inside `try` with `retry` and omitted from `isolate` / `revert` reset.
   - Negative tests: `retry` / `rethrow` outside local `revert` (`E3061`), `erx` outside `revert`/`ensure` (`E3060`), `try` without `revert` (`E3069`), duplicate `try` options, invalid `isolate` entries (`E3071`), and legacy `resume retry` / `resume revert` rejection.
   - All tests registered and passing across `-O0`..`-O3`.

## 4. Actual Behavior

- `compiler/src/frontend/parser/stmt_dispatch.vri:267` and `compiler/src/frontend/parser/stmt_dispatch/concurrency.vri:187` (`parseResumeStatement`) still parse `resume retry` / `resume revert` into `AstType.ResumeStmt` (`int_val = 1`).
- `compiler/src/semantic/cfa/error_flow.vri:200` emits warning `W4010` (`msg_semantic.vri:204`) and allows compilation to succeed.
- Active positive test files (`tests/strict_v2/error_resume_revert_saga_e2e.vri`, `tests/vri/test_try_isolate_retry.vri`, `tests/test_try_isolate_retry.vri`) and `tests/language_closure/saga.tsv` still execute legacy `resume retry` / `resume revert`.

## 5. Reproduction

```sh
./bin/virc tests/language_closure/sagaLegacyRetry.vri --check
./bin/virc tests/language_closure/sagaLegacyRethrow.vri --check
```

Both currently return `"success": true` with `"code": "W4010"` (`severity: "warning"`) instead of failing compilation.

## 6. Evidence

- `CONFIRMED`: Audit on 2026-12-24 found 0 occurrences of `resume retry` / `resume revert` in `stdlib/`.
- `CONFIRMED`: Parser entry at `compiler/src/frontend/parser/stmt_dispatch.vri:267` and `compiler/src/frontend/parser/stmt_dispatch/concurrency.vri:187`.
- `CONFIRMED`: CFA warning `W4010` at `compiler/src/semantic/cfa/error_flow.vri:200` and `compiler/src/semantic/diagnostics/msg_semantic.vri:204`.
- `CONFIRMED`: Positive fixtures still using legacy syntax: `tests/strict_v2/error_resume_revert_saga_e2e.vri`, `tests/vri/test_try_isolate_retry.vri`, `tests/test_try_isolate_retry.vri`, `tests/language_closure/saga.tsv`.

## 7. Scope

- `compiler/src/frontend/parser/stmt_dispatch.vri`, `compiler/src/frontend/parser/stmt_dispatch/concurrency.vri`
- `compiler/src/semantic/cfa/error_flow.vri`, `compiler/src/semantic/diagnostics/msg_semantic.vri`
- `compiler/src/lower/ast_to_mir/stmt_control/async_arena.vri` (update comments/internal string checks from legacy `"ResumeRetry"`/`"ResumeRevert"` if unused)
- `tests/language_closure/`, `tests/strict_v2/`, `tests/vri/`, `tests/test_saga_diagnostics.sh`, `tests/test_saga_migration.sh`

## 8. Impact

Removes obsolete Vir 2.x syntax debt and establishes a clean, well-tested canonical Saga baseline as a direct prerequisite before implementing `VIR-SPC-0030` / `VIRC-ISS-0205`.

## 9. Preliminary Analysis

- Keeping `TokType.ResumeKw` in the lexer solely to emit a clear parse error ("`resume retry` / `resume revert` were removed in Vir 3.0; use `retry` or `rethrow`") provides much better diagnostics than removing the token and emitting a generic unexpected-identifier error, while also preserving `compiler/src/tools/saga_migrate.vri`.
- `VIRC-ISS-0206` should be completed and closed before starting `VIRC-ISS-0205`.

## 10. Acceptance Criteria

- [x] `resume retry` and `resume revert` are rejected with a clear compile-time error diagnostic (`[E3062]`, no binary produced) at `-O0`..`-O3`.
- [x] Zero active stdlib or positive test fixtures use `resume retry` or `resume revert`.
- [x] `compiler/src/tools/saga_migrate.vri` and `tests/test_saga_migration.sh` continue to pass (migrating legacy input into canonical output that compiles cleanly at `-O0`..`-O3`).
- [x] Expanded canonical Saga positive/negative regression tests (nested `try`/`revert`/`retry`/`rethrow`/`ensure`, `erx`, `try(isolate:)`, `W0302`, `E3060`, `E3061`, `E3062`, `E3069`, `E3071`) are registered in `./run_tests.sh 13` and passing `78/78` across `-O0`..`-O3`.
- [x] 3-stage bit-exact self-host bootstrap (`virc 2026.2.127`), full `vir-test` (`120/120`), and `./paper validate` pass with 0 regressions.

## 11. Related Papers

- Specs: `VIR-SPC-0017` (§13.7), `VIR-SPC-0026`, `VIR-SPC-0030`
- Issues: `VIR-ISS-0003`, `VIRC-ISS-0205` (prerequisite)

## 12. Revision History

| 2026-12-24 | Linked VIRC-PLN-0183 |
| 2026-12-24 | Linked VIRC-RPT-0216 |
- 2026-12-24: Opened per user direction as prerequisite before `VIRC-ISS-0205` (`VIR-SPC-0030` async/task/port Saga synchronization).
- 2026-12-24: Closed (`VIRC-RPT-0216` ACCEPTED / `READY_FOR_CLOSE`, `virc 2026.2.127` bit-exact bootstrap, `./run_tests.sh 13` `78/78 PASS`, `./bin/vir-test` `120/120 PASS`).
