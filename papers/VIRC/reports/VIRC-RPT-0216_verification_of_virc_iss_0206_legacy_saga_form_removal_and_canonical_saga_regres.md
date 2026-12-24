---
id: "VIRC-RPT-0216"
type: "REPORT"
domain: "VIRC"
title: "Verification of VIRC-ISS-0206 (Legacy Saga Form Removal and Canonical Saga Regression Suite)"
status: "ACCEPTED"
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
  plans:
    - "VIRC-PLN-0183"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "saga"
  - "retry"
  - "rethrow"
  - "verification"
---

# VIRC-RPT-0216 — Verification of VIRC-ISS-0206 (Legacy Saga Form Removal and Canonical Saga Regression Suite)

## 1. Executive Summary

Completed `VIRC-ISS-0206` (`virc 2026.2.127`, 3-stage bit-exact self-host bootstrap). Legacy `resume retry` and `resume revert` are now rejected fail-closed at parse time with `[E3062]`, all remaining positive fixtures are standardized to canonical `retry` / `rethrow`, and 6 new canonical Saga positive/negative regression tests are registered in `tests/language_closure/saga.tsv` and `tests/test_saga_diagnostics.sh` (invoked by `./run_tests.sh 13`).

## 2. Source Issues

- `VIRC-ISS-0206`

## 3. Source Plans

- `VIRC-PLN-0183`

## 4. Implementation Summary

- `compiler/src/frontend/parser/stmt_dispatch/concurrency.vri`: `parseResumeStatement` now emits fail-closed parse error `[E3062]` on `resume retry`, `resume revert`, and bare `resume`.
- `compiler/src/semantic/cfa/error_flow.vri`: removed obsolete `W4010` warning path.
- `compiler/src/semantic/diagnostics/msg_semantic.vri`: updated `3061` and `3062` messages for Vir 3.0 canonical `retry` / `rethrow`.
- `compiler/src/lower/ast_to_mir/stmt_control/async_arena.vri`: updated comments to canonical `retry` / `rethrow`.
- Migrated remaining positive fixtures: `tests/strict_v2/error_resume_revert_saga_e2e.vri`, `tests/strict_v2/error_resume_outside_revert_rejected.vri`, `tests/vri/test_try_isolate_retry.vri`, `tests/test_try_isolate_retry.vri`.
- Added canonical tests registered in `tests/language_closure/saga.tsv` and `tests/test_saga_diagnostics.sh`: `sagaNestedCompensation.vri`, `sagaIsolateMultiVar.vri`, `sagaDirtyStateWarning.vri`, `sagaErxOutsideRejected.vri`, `sagaTryNoRevertRejected.vri`, `sagaIsolateAtomicRejected.vri`; flipped `SAGA-LEGACY-001`/`002` to `compile_fail` asserting `E3062`.

## 5. Changes by Component

- `compiler/src/frontend/parser/stmt_dispatch/concurrency.vri`
- `compiler/src/semantic/cfa/error_flow.vri`, `compiler/src/semantic/diagnostics/msg_semantic.vri`
- `compiler/src/lower/ast_to_mir/stmt_control/async_arena.vri`
- `compiler/src/main/driver/config.vri`, `compiler/version.json`, `compiler/version-ledger-2026.2.tsv`, `compiler/generated/virc.vri`
- `tests/language_closure/`, `tests/strict_v2/`, `tests/vri/test_try_isolate_retry.vri`, `tests/test_try_isolate_retry.vri`, `tests/test_saga_diagnostics.sh`

## 6. Deviations from Plan

- `sagaDirtyStateWarning.vri` emits JSON code `"W0302"` (zero-padded 4-digit warning code), verified in `tests/test_saga_diagnostics.sh`.

## 7. Verification

- **Version gate (`python3 tools/bump_virc_version.py --check && ./bin/virc --version`):** `Vir compiler version metadata is synchronized.` / `virc 2026.2.127 (self-hosted)`.
- **3-stage bit-exact bootstrap:** `BIT-EXACT 2026.2.127` (`6,790,012` bytes code).
- **Registered Group 13 suite (`./run_tests.sh 13`):** **`78 / 78 PASS (100% PASS)`** — includes:
  - `tests/test_saga_migration.sh`: `PASS` (offline migration preserves text, idempotent, compiles & runs at `-O0`..`-O3`)
  - `tests/test_saga_diagnostics.sh`: `PASS` (`sagaLegacyRetry`/`sagaLegacyRethrow` fail with `E3062`; canonical fixtures 0 errors; `sagaDirtyStateWarning` emits `W0302`)
  - `tests/test_lsp_saga_completion.sh`: `PASS`
  - `tests/language_closure/saga.tsv`: `11/11 PASS` × `-O0`, `-O1`, `-O2`, `-O3` (`44/44`)
  - All `tests/strict_v2/error_*` and `tests/vri/test_try_*` fixtures: `PASS`
- **Full spec gap contract suite (`./bin/vir-test`):** **`120 PASS / 0 FAIL / 2 BLOCKED / 122 TOTAL`**.

## 8. Acceptance Criteria

- [x] `resume retry` and `resume revert` fail closed with `[E3062]` across `-O0`..`-O3`.
- [x] Zero active stdlib or positive test fixtures use `resume retry` or `resume revert`.
- [x] `saga_migrate.vri` and `tests/test_saga_migration.sh` pass.
- [x] Expanded canonical Saga positive/negative regression tests are registered in `./run_tests.sh 13` and pass `78/78`.
- [x] 3-stage bit-exact bootstrap (`2026.2.127`), `vir-test` (`120/120`), and `./paper validate` pass with 0 regressions.

## 9. Known Limitations

None. Ready to proceed to `VIRC-ISS-0205` (`VIR-SPC-0030`).

## 10. Remaining Work

- Implement `VIRC-ISS-0205` per `VIR-SPC-0030`.

## 11. Conclusion

`READY_FOR_CLOSE`

## 12. Related Papers

- Issue: `VIRC-ISS-0206`
- Plan: `VIRC-PLN-0183`

## 13. Revision History

- 2026-12-24: Created and accepted.
