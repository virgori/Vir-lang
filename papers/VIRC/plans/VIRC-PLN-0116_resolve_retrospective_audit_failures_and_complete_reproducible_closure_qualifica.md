---
id: "VIRC-PLN-0116"
type: "PLAN"
domain: "VIRC"
title: "Resolve retrospective audit failures and complete reproducible closure qualification"
status: "COMPLETED"
created: "2026-12-07"
updated: "2026-12-08"
owners: []
components: []
related:
  issues:
    - "IVIR-ISS-0003"
    - "STLB-ISS-0075"
    - "VIRC-ISS-0130"
    - "VIRC-ISS-0136"
    - "VIRC-ISS-0137"
  plans: []
  reports:
    - "VIRC-RPT-0134"
    - "VIRC-RPT-0135"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-PLN-0116 — Resolve retrospective audit failures and complete reproducible closure qualification

## 1. Objective

Fix all findings from VIRC-RPT-0133 and requalify closures using actual native tests and external oracles.

## 2. Source Issues

VIRC-ISS-0130, VIRC-ISS-0136, VIRC-ISS-0137, STLB-ISS-0075 and IVIR-ISS-0003; link existing async/type owners as required.

## 3. Scope

Repair production defects, valid tests/harnesses, registry integration and missing qualifications. Preserve the dirty shared checkout and historical evidence. No unrelated resets, weakening of gates, or language SPEC changes.

## 4. Current Architecture

Native compiler 2026.2.50 and registered native verification tools. Baseline min has 46 failures, inventory omits 67 modules, InterVir integration has 21 errors, and O0 self-build exceeds 360 MiB. Current source/test paths and logs have been inspected.

## 5. Proposed Architecture

Keep current pipeline and structural identity contracts. Fix exact callee/receiver facts and float folding; reclaim dead owned frontend buffers. Async/port uses a library reference executor with explicit selection and an extensible protocol, as approved by the user. Ask before any additional architecture decision.

## 6. Design Decisions

User authorizes production fixes and tests. User selected the explicit library reference executor on 2026-12-07. Official baseline v2026.2.0 was verified remotely and its canonical metadata retained. No automatic executor selected from import order.

## 7. Implementation Plan

1. Classify and reproduce failures. 2. Repair inventory and test-only compatibility errors. 3. Fix compiler identity/parser/float/lifetime regressions with native controls. 4. Qualify explicit executor and port lifecycle. 5. Add reproducible external DSP/media/case performance oracles. 6. Rebuild/version/self-host and run owning suites, full min and VPS gates; only then close appropriate issues.

## 8. Compatibility

Preserve valid public API naming, syntax, ownership, target ABI and diagnostics. No fake synchronous fallback for unavailable async execution. Keep unsupported capabilities explicit and fail closed.

## 9. Migration

Regenerate compiler bundle through sync_virc.py. Test/runtime/source migrations follow active contracts; no direct generated edits. New modules require module.list or stdlib registry and conformance mappings.

## 10. Validation Plan

Use native registered runners, O0..O3 counterexamples, mutation/negative controls, exact diagnostics/no artifact, independent decoders, isolated RAM/time runs and deterministic self-build. Record current evidence under docs/evidence/acceptance-2026-12-07/audit-fixes/.

## 11. Risks

Large dirty checkout; stale fixtures versus real defects; raw-pointer ownership; optimizer float bits; async suspension/executor lifetime. Isolate counterexamples and retain old logs before fixing. Do not infer a leak or runtime feature from a single PASS.

## 12. Rollback Strategy

Preserve pre-existing edits. Revert only new task-owned changes if a fix is invalid; never overwrite historical accepted reports or promote a compiler failing qualification.

## 13. Exit Criteria

- [x] All requested findings have verified fixes or explicit user-dependent decisions.
- [x] Strengthened registered tests, external qualification and current closure evidence pass.
- [x] Compiler version/bootstrap/source sync and VPS gates pass.
- [x] Accepted report maps results to each issue before closure.

## 14. Related Papers

VIRC-RPT-0133 is the preserved failed-verification audit. This plan is the separately authorized implementation; VIRC-PLN-0115 remains the completed audit.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | DRAFT → REVIEW → APPROVED → ACTIVE under user instruction to fix all findings and explicit library-executor decision; no production closure claimed. |
| 2026-12-07 | Linked VIRC-ISS-0136 |
| 2026-12-07 | Linked VIRC-ISS-0137 |
| 2026-12-07 | Linked STLB-ISS-0075 |
| 2026-12-07 | Linked IVIR-ISS-0003 |
| 2026-12-08 | Linked VIRC-RPT-0134 |
| 2026-12-08 | Accepted `VIRC-RPT-0134` and closed 4/5 linked issues (`STLB-ISS-0075`, `VIRC-ISS-0137`, `IVIR-ISS-0003`, `VIRC-ISS-0130`) on `virc 2026.2.51`; plan remains `ACTIVE` while `VIRC-ISS-0136` remains open. |
| 2026-12-08 | ACTIVE → COMPLETED via accepted `VIRC-RPT-0135`: closed final issue `VIRC-ISS-0136` (`5/5 PASS` on `./run_tests.sh closure-audit external-oracles`); all 5/5 linked issues (`STLB-ISS-0075`, `VIRC-ISS-0137`, `IVIR-ISS-0003`, `VIRC-ISS-0130`, `VIRC-ISS-0136`) are now `CLOSED`. |
| 2026-12-08 | Linked VIRC-RPT-0135 |
