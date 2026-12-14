---
id: "VIRC-ISS-0113"
type: "ISSUE"
domain: "VIRC"
title: "Escaped string literals inside interpolation expressions fail lexing"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-11-19"
updated: "2026-11-19"
owners:
  - "compiler"
components:
  - "lexer"
  - "string-interpolation"
related:
  issues:
    - "VIRC-ISS-0114"
  plans:
    - "VIRC-PLN-0096"
  reports:
    - "VIRC-RPT-0115"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-ISS-0113 — Escaped string literals inside interpolation expressions fail lexing

## 1. Summary

CONFIRMED: an escaped string literal inside a `$(...)` interpolation expression
fails lexing with E0001 instead of evaluating the string-valued call.

## 2. Context

VIR-SPC-0018 §12.3 allows general expressions. §12.6 explicitly demonstrates
escaped inner quotes in `$(m[\"a\"])`. Quotes and parentheses inside the inner
literal must not terminate the outer interpolation or change expression depth.

## 3. Expected Behavior

INTERPEDGE-004 prints `[(ok)]` and `15` and exits zero. Escaped-inner-quote,
nested-parenthesis, field, array-index, dollar-escape, and evaluation-order
cases are independently checked.

## 4. Actual Behavior

Historical pre-fix observation on 2026.2.35; the current repair and acceptance
evidence are recorded in section 10 and VIRC-RPT-0115.

The escaped-inner-quote test fails with E0001 `unterminated string literal`.
INTERPEDGE-008's unescaped inner-quote control prints `[(ok)]`.
INTERPEDGE-007's parentheses/index test passes separately, so the failure is
not justified as unsupported general interpolation.

## 5. Reproduction

Compile `tests/boundary_contract/interpQuoted.vri` at O0 through O3 using
`./bin/virc`. Run the boundary manifest with `--filter INTERPEDGE` for its
positive and negative controls.

## 6. Evidence

Stable tier logs and compiler identity are under
`docs/evidence/acceptance-2026-11-19/boundary-suite-audit/`.
Compiler 2026.2.35 rejects the escaped form at every tested tier on macOS ARM64.

## 7. Scope

### Affected

`frontend/lexer/strings.vri:lex_interpolated_string` and inner string handling
inside interpolation expression tokenization.

### Not affected / Unknown

Plain field interpolation, nested dot paths, numeric indexing expressions,
dollar runs, side-effect order, and the unescaped-quote control pass these new
tests. Other backends' runtime execution is not claimed.

## 8. Impact

Valid specification examples and string/dictionary-key expressions cannot be
used reliably inside interpolation. Unescaped inner quotes are an observed
workaround, not a reason to change the normative expected result.

## 9. Preliminary Analysis

- CONFIRMED: the lexer emits E0001 before semantic or backend processing.
- CONFIRMED: the positive control differs in inner-quote escaping.
- HYPOTHESIS: the expression scanner handles raw quotes but not the escaped
  delimiters at this boundary. A token/escape normalization fix needs its own
  design and verification.
- NOT_VERIFIED: all nested string escape combinations beyond these cases.

## 10. Acceptance Criteria

- [x] INTERPEDGE-004 passes with exact stdout at O0 through O3.
- [x] Escaped quotes containing parentheses and escaped backslashes are covered.
- [x] Existing raw-inner-quote, dollar, field, index, and order controls pass.
- [x] Unterminated interpolation and unknown-field negative oracles remain strict.
- [x] Owner group 12 executes the regression; no fixture/spec weakening.

Current evidence: VIRC-RPT-0115 and
`docs/evidence/acceptance-2026-11-19/boundary-0112-0113-fix/`. Group 12 is
63/63 PASS; host boundary cases pass at all four tiers. Wasm helper-call
branch rejections predate this fix and are independently tracked by
VIRC-ISS-0114; no foreign runtime support is inferred from lexer success.

## 11. Related Papers

### Issues

VIRC-ISS-0051 concerns a different integer-formatting boundary.

### Plans

- VIRC-PLN-0096 — source-preserving escaped interpolation literal scanner.

### Reports

- VIRC-RPT-0115 — implementation and verification evidence in progress.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-19 | Opened from escaped-quote interpolation failure and separate passing inner-quote/parenthesis controls; registered in group 12. |
| 2026-11-19 | OPEN → TRIAGED → PLANNED → IMPLEMENTING under the user's fix request; added two-layer escaped delimiter scanning with original source spans and INTERPEDGE-009/010 escape/unterminated controls. |
| 2026-11-19 | VERIFYING: owner group 12 63/63 PASS and all host O0–O3 cases pass; strict negatives and cross-target compile checks retained, with the independent pre-existing Wasm limitation tracked under VIRC-ISS-0114. |
| 2026-11-19 | VERIFYING → RESOLVED after complete integration groups 3/4/14/15/16/31, version/generated/binary checks and accepted VIRC-RPT-0115 concluded READY_FOR_CLOSE for this issue. |
| 2026-11-19 | RESOLVED → CLOSED after registry parity and full VPS validation passed; all acceptance criteria have direct evidence and independent Wasm limitations remain tracked under VIRC-ISS-0114. |
| 2026-11-19 | Linked VIRC-PLN-0096 |
| 2026-11-19 | Linked VIRC-RPT-0115 |
| 2026-11-19 | Linked VIRC-ISS-0114 |
