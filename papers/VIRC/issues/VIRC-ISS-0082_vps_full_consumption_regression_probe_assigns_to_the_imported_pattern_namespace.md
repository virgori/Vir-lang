---
id: "VIRC-ISS-0082"
type: "ISSUE"
domain: "VIRC"
title: "VPS full consumption regression probe assigns to the imported pattern namespace"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-10-18"
updated: "2026-10-18"
owners:
  - "compiler-tests"
components:
  - "vps-regression"
  - "declaration-groups"
related:
  issues:
    - "VIRC-ISS-0054"
    - "VIRC-ISS-0073"
    - "VIRC-ISS-0074"
    - "VIRC-ISS-0081"
  plans:
    - "VIRC-PLN-0055"
  reports:
    - "VIRC-RPT-0081"
supersedes: null
superseded_by: null
tags:
  - "fixture"
  - "name-collision"
---

# VIRC-ISS-0082 — VPS full consumption regression probe assigns to the imported pattern namespace

## 1. Summary

Current correction: probe now uses an explicit local `let pattern`, preserving
the compiler's assignment-versus-shadowing rule. The complete VPS shell gate
passes; final Group 28 is 9/9 and min is 914/914, exit 0. No parser implementation or
language specification was changed. Current evidence is in VIRC-RPT-0081
section 15 under the linked regression-closure plan.

The VPS full-token-consumption gate fails before exercising the parser because
its probe assigns a Pattern value to the included PatternNamespace variable.
This is a fixture defect, not a demonstrated recurrence of ISS-0054.

## 2. Context

`include virgex` composes `pattern.pattern`, which declares module variable
`pattern: PatternNamespace`. VIR-SPC-0018 section 5.1.1 requires a bare binding
candidate to assign an accessible symbol rather than implicitly shadow it.

## 3. Expected Behavior

The probe declares its own local compiled pattern explicitly, builds, then
tests malformed and valid VPS inputs through the actual parser implementation.

## 4. Actual Behavior

`tests/strict_v2/vps_parser_compile_probe.vri:7` uses bare `pattern = ...`
inside a let group. E3007 reports expected PatternNamespace, actual Pattern.
`tests/test_vps_parser_full_consumption.sh` exits 1 at probe compilation.

## 5. Reproduction

Run `./bin/virc tests/strict_v2/vps_parser_compile_probe.vri --check`.
Control: use a separate explicit `let pattern = virgex.compile(source)` after
the source/text group, leaving the parser and library unchanged.

## 6. Evidence

CONFIRMED on 2026-10-18, compiler SHA-256
`8e8912320d625888f2d84ce3e3633a8a1c0f6ab337d171092a74a4c1355a31b8`,
dirty checkout HEAD `37ba196ea26e607b1b6042fd4943f5171d60fc9d`:
original check exits 1; explicit-declaration control exits 0 without diagnostics.
The compiled control prints 1 for `| @AZ |` on A and exits 1 with
`Invalid VPS pattern: unexpected top-level token` for `@AZ | @0` on A.
Evidence: `/private/tmp/vir-19-cause.hd22px/vps-original.json`,
`vps-control.json`, `vps_explicit_shadow.vri`, `vps-malformed.log`.

## 7. Scope

### Affected

- VPS probe and its shell gate; group-28 regression credibility.

### Not affected / Unknown

- Changing declaration semantics or weakening malformed-pattern rejection.
- Complete parser correctness beyond the executed controls is NOT_VERIFIED.

## 8. Impact

One of the 19 failures in the 895/914 minimum-suite run is a false attribution
to parser behavior: the gate never reaches its parser assertions.

## 9. Preliminary Analysis

- CONFIRMED: included namespace name collision plus bare-binding assignment.
- CONFIRMED: explicit local declaration removes the diagnostic without compiler changes.
- NOT_VERIFIED: all valid/invalid forms until the complete owner gate is rerun.

## 10. Acceptance Criteria

- [x] Probe compiles using canonical explicit shadowing or a noncolliding name.
- [x] Full shell gate rejects all malformed cases and preserves valid forms.
- [x] Group 28 passes without weakening compiler assignment diagnostics: 9/9 in final 914/914 minimum suite, exit 0.
- [x] Verification records the distinction from the existing ISS-0054 parser fix.

## 11. Related Papers

### Issues

- ISS-0054 owns parser consumption, not this binding mistake; reciprocal link follows.

### Plans

- VIRC-PLN-0055 regression/cutover verification continuation.

### Reports

- Accepted VIRC-RPT-0081 section 15; complete owner and global gates pass, READY_FOR_CLOSE for this fixture correction.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-18 | CLOSED after all fixture acceptance criteria passed, accepted READY_FOR_CLOSE report, synchronized registry and clean VPS validation. The separate ISS-0054 parser semantics remain unchanged. |
| 2026-10-18 | RESOLVED: full malformed/valid VPS gate, Group 28 9/9 and minimum suite 914/914 pass on the frozen installed compiler; accepted VIRC-RPT-0081 section 15 concludes READY_FOR_CLOSE. No parser semantic change or weakening of assignment diagnostics. |
| 2026-10-18 | IMPLEMENTING then VERIFYING: explicit local declaration fixes the namespace collision; complete owner shell gate passes without weakening parser/assignment diagnostics. Linked existing regression plan and joint verification report; Group 28/min pending. |
| 2026-10-18 | Created and triaged after original/control checks and parser execution proved a fixture namespace collision; no parser implementation change. |
| 2026-10-18 | Linked VIRC-ISS-0054 |
| 2026-10-18 | Linked VIRC-ISS-0074 |
| 2026-10-18 | Linked VIRC-ISS-0073 |
| 2026-10-18 | Linked VIRC-ISS-0081 |
| 2026-10-18 | Linked VIRC-PLN-0055 |
| 2026-10-18 | Linked VIRC-RPT-0081 |
