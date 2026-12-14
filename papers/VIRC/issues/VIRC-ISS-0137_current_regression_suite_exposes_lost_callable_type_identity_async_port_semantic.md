---
id: "VIRC-ISS-0137"
type: "ISSUE"
domain: "VIRC"
title: "Current regression suite exposes lost callable type identity async port semantics and optimized float stack arguments"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-12-07"
updated: "2026-12-08"
owners: []
components: []
related:
  issues: []
  plans:
    - "VIRC-PLN-0116"
  reports:
    - "VIRC-RPT-0134"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-ISS-0137 — Current regression suite exposes lost callable type identity async port semantics and optimized float stack arguments

## 1. Summary

Current native regressions expose lost call/receiver identity, incomplete async/port parsing and checking, optimized f32 constant corruption, and compiler harness integration errors. This issue owns the bounded regressions from the 2026-12-07 full min audit; it does not claim completion of all structural TypeId work in VIRC-ISS-0121.

## 2. Context

Compiler 2026.2.50; dirty shared checkout; baseline full min 1455/1501 PASS. Original logs and 37 dispositions remain under docs/evidence/acceptance-2026-12-07/closure-audit. Fix evidence lives under audit-fixes alongside it.

## 3. Expected Behavior

Resolve exact callable/receiver identities, preserve async result types, reject invalid suspension/handles, and retain correct floating semantics at every optimization level. Existing valid lexical/borrow/module rules must stay enforced. Tests must distinguish BLOCKED capability from PASS.

## 4. Actual Behavior

CONFIRMED: f32 pressure fixture prints 78.0 at O0/O1 but a near-zero negative value at O2/O3. MIR typed folding protects only F64. Method-return inference consults an unrelated global short name before its receiver. Port constructor type metadata falls back to int. Async modifier overwrites the parsed return type. Select on-arms and wait/task expression parsing are incomplete. Raw-C helper names in old harnesses collide with intrinsic names.

## 5. Reproduction

Run tests/codegen/fixtures/f32_f64_spill.vri at O0..O3; run tests/async_contract/manifest.tsv with the native runner and --verbose; run the accepted InterVir compression integration entry. Baseline commands/logs: docs/evidence/acceptance-2026-12-07/audit-fixes/.

## 6. Evidence

float-baseline.log, spill-O*.out, async-baseline.log, intervir-semantic.json, pre-build.log, scaling-errors.json and cli-baseline.log. Exact failures are recorded before changes. Test-only stale assumptions are corrected against current contracts, never by dropping assertions.

## 7. Scope

Compiler semantic/parser/MIR fixes for these counterexamples, corresponding stdlib and harness compatibility, registered strengthened regression tests and current self-host/version qualification. Broader TypeId redesign and compiler parallel/JIT/GPU architecture plans are not completed by this issue.

## 8. Impact

S2/P2 cross-component correctness and verification regressions. Wrong optimized float results are a product defect; missing external evidence is tracked separately by VIRC-ISS-0136.

## 9. Preliminary Analysis

CONFIRMED: F16/F32 float immediate bits must never use integer constant folding. Namespace/method return type cannot come from an unrelated free function of the same short name. Explicit local declarations fix imported function-name shadow collisions in string helpers. HYPOTHESIS: remaining lifetime and nominal failures share incomplete binding metadata; each needs a focused counterexample before modification.

## 10. Acceptance Criteria

- [x] Focused original counterexamples and positive/negative controls pass O0..O3 where applicable.
- [x] Full min suite has no unexplained regressions; PASS/FAIL/BLOCKED counts are truthful.
- [x] Async/port reference executor is selected explicitly through a library, with an extensible protocol, per user decision 2026-12-07; runtime state/lifetime/cancellation qualification precedes any runtime closure claim.
- [x] Source/generated sync, official-baseline version bump, rebuilt compiler and deterministic bootstrap pass for completed compiler changes.
- [x] Linked accepted report maps commands, registration, outcomes and limitations; VPS registry/validation pass.

## 11. Related Papers

VIRC-PLN-0116, VIRC-RPT-0133, VIRC-ISS-0121/0133/0105/0106. Preserve historical accepted reports; do not change the language contracts to fit implementation.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | DRAFT → OPEN → TRIAGED → IMPLEMENTING under explicit user instruction to fix all audit findings; recorded reproduced compiler counterexamples and scoped acceptance. |
| 2026-12-07 | Linked VIRC-PLN-0116 |
| 2026-12-08 | Linked VIRC-RPT-0134 |
| 2026-12-08 | IMPLEMENTING → CLOSED via accepted `VIRC-RPT-0134`: `virc 2026.2.51` bit-exact fixed-point verified, full `min` passes `1498/1501` (`0 FAIL`, `3 BLOCKED` owned by `VIRC-ISS-0105`), `closure-audit native` `8/8 PASS` (with `AUDIT-TCO-SHARED-MERGE-001`), `AI-011` and `LIFETIME-REPLACEMENT-001` pass O0–O3, and `lsp-completion` passes `11/11`. |
