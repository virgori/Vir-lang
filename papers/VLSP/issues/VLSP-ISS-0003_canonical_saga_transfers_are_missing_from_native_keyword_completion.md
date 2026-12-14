---
id: "VLSP-ISS-0003"
type: "ISSUE"
domain: "VLSP"
title: "Canonical Saga transfers are missing from native keyword completion"
status: "CLOSED"
severity: "S3"
priority: "P2"
created: "2026-11-20"
updated: "2026-12-07"
owners: []
components: []
related:
  issues:
    - "VIR-ISS-0003"
  plans:
    - "VIR-PLN-0016"
    - "VIRC-PLN-0115"
  reports:
    - "VIRC-RPT-0133"
    - "VLSP-RPT-0003"
supersedes: null
superseded_by: null
tags: []
---

# VLSP-ISS-0003 — Canonical Saga transfers are missing from native keyword completion

## 1. Summary

Native keyword completion omits canonical Saga transfers `retry` and `rethrow`.

## 2. Context

VIR-SPC-0017/0018 §13.7 selects these forms; VIR-ISS-0003 requires tooling parity.

## 3. Expected Behavior

Completion offers both canonical keywords, with kind 14, while retaining normal
lexical completion and the compiler's declaration/handler validity checks.

## 4. Actual Behavior

The keyword JSON in tools/vir-lsp/src/main.vri contains try/revert/throw but
neither canonical transfer. The existing completion contract only checks func.

## 5. Reproduction

Run native vir-lsp-test with --suite completion_contract after adding explicit
keyword assertions; inspect textDocument/completion on an ordinary source file.

## 6. Evidence

CONFIRMED by direct inspection of lsp completion keyword construction and
tools/vir-lsp-test/src/suite/suite.vri. Baseline server version is 1.3.1.

## 7. Scope

### Affected

- Native keyword completion and its registered native protocol regression.

### Not affected / Unknown

- No new language syntax, cancellation or scheduling behavior is introduced.

## 8. Impact

Users discover obsolete spellings instead of the canonical compensation forms.

## 9. Preliminary Analysis

CONFIRMED: the fixed keyword list is missing both entries. NOT_VERIFIED:
updated native protocol result and version handshake until rebuild completes.

## 10. Acceptance Criteria

- [ ] Native completion returns both entries with keyword kind and preserves symbols.
- [ ] Registered completion_contract mode detects the omission and passes after fix.
- [ ] Rebuilt server CLI and initialize agree after one independent version bump.

## 11. Related Papers

### Issues

- VIR-ISS-0003 — canonical Saga implementation and migration.

### Plans

- VIR-PLN-0016 — seven language issue implementation phases.

### Reports

- `VLSP-RPT-0003` (`ACCEPTED` / `READY_FOR_CLOSE`)

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CLOSED at the recorded original regression scope/target; no whole-repository or unexecuted-target certification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (VLSP-ISS-0003). |
| 2026-11-20 | Captured confirmed keyword omission and began registered native regression. |
| 2026-11-20 | Linked VIR-ISS-0003 |
| 2026-11-20 | Linked VIR-PLN-0016 |
| 2026-11-28 | Linked VLSP-RPT-0003; CLOSED after rebuilding `./bin/vir-lsp` 1.3.2 and verifying `./run_tests.sh lsp-completion`. |
| 2026-11-28 | Linked VLSP-RPT-0003 |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
