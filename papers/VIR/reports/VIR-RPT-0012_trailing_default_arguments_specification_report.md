---
id: "VIR-RPT-0012"
type: "REPORT"
domain: "VIR"
title: "Trailing default arguments specification report"
status: "REVIEW"
created: "2026-11-11"
updated: "2026-11-12"
owners:
  - "language"
  - "compiler"
components:
  - "functions"
  - "parser"
  - "type-checker"
  - "call-resolution"
  - "lowering"
related:
  issues:
    - "VIR-ISS-0015"
  plans:
    - "VIR-PLN-0012"
    - "VIR-PLN-0015"
  reports:
    - "VIR-RPT-0015"
supersedes: null
superseded_by: null
tags:
  - "default-arguments"
  - "functions"
  - "ufcs"
  - "language-spec"
  - "report"
---

# VIR-RPT-0012 — Trailing default arguments specification report

## 1. Executive Summary

The 2026-11-12 correction completes the normative default contract:
declaration-scope symbols, once-per-needed-call runtime evaluation, explicit-
then-default order, typing/ownership/effects/failure, generic boundaries, full
ABI arity and imported metadata. Defaults belong to named declarations;
structural function values and callable fields require full arguments.

## 2. Source Issues

- VIR-ISS-0015.

## 3. Source Plans

- VIR-PLN-0012 — original work and historical scope.
- VIR-PLN-0015 — current correction package, reported in VIR-RPT-0015.

## 4. Implementation Summary

Canonical specification text and governance records were corrected. No compiler
algorithm, generated compiler bundle or shipped binary was changed. New
contract text is not represented as executed compiler support.

## 5. Changes by Component

- VIR-SPC-0017/0018 v3.8.0: scoped bilingual normative rules and conformance notes.
- VIR-SPC-0005 v1.1.0: consistent loop/lifetime, cost and evidence boundaries.
- VIR-ISS-0015: current decisions and acceptance disposition.
- VIR-RPT-0015 and its evidence pack: cross-issue verification and limitations.

## 6. Deviations from Plan

The 2026-11-11 report marked evaluation/scope/ownership/indirect
semantics and comprehensive tests complete from four narrow default fixtures.
That assessment and its no-limitations statement are withdrawn. The previous
AC wording that callable fields inherit declaration defaults is explicitly
revised: structural function types carry no default recipes. No automatic
wrapper, overload or provenance-dependent indirect arity is introduced.

The original PLAN is preserved rather than retrofitted. Its continuation and
compatibility decisions are recorded in VIR-PLN-0015. Full pre-correction text
is retained in the evidence snapshot; this dated revision is an explicit
correction, not an erasure of the original closure history.

## 7. Verification

Current results and per-contract oracle mapping are in VIR-RPT-0015 and
`docs/evidence/acceptance-2026-11-12/vir-contract-correction/`.
Basic default/selector controls and MEM-LOOP functional tests retain their
limited value. The independent declaration-scope/ambiguity/receiver probes
remain failed conformance gates. Paper validation establishes document
structure and traceability, not runtime completeness or measured memory.

## 8. Acceptance Criteria

- [x] Explicit declaration-only trailing grammar; no type-derived defaults
  or defaults on ref/out parameters.
- [x] Declaration scope, runtime evaluation order/time, ownership/effects and
  failure propagation are now normative in both language editions.
- [x] Named ordinary/method/UFCS normalization and structural indirect full
  arity, imported metadata and full ABI identity are defined.
- [ ] Parser/semantic/lowering/bootstrap implement the complete revised rule.
- [ ] Required scope/effect/ownership/import/generic/indirect and O0–O3 target
  positive/negative controls are verified beyond the basic fixtures.

## 9. Known Limitations

No fresh Windows, FreeBSD, all-backend, O0–O3 full matrix, RSS measurement or
compiler fixed-point conformance is established by this correction. The current
compiler has documented lookup and lifetime-verification gaps. Historical
passing fixtures remain scoped to their actual oracles and recorded targets.

## 10. Remaining Work

VIR-ISS-0015 is reopened and TRIAGED. The current declaration-scope
probe returns caller-local 99 where the clarified contract requires the bound
declaration value 7. Historical VIRC-ISS-0062 coverage is retained as narrow
evidence; it does not close the corrected requirements.

## 11. Conclusion

REQUIRES_FOLLOWUP

## 12. Related Papers

- VIR-ISS-0015, VIR-PLN-0012, VIR-PLN-0015, VIR-RPT-0015.
- VIR-SPC-0005, VIR-SPC-0017 and VIR-SPC-0018.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-11 | Completed verification and closed VIR-ISS-0015 |
| 2026-11-12 | Linked VIR-RPT-0015 |
| 2026-11-12 | Corrected prior acceptance overclaims with preserved historical context; adopted current specification/evidence scope and follow-up disposition under VIR-RPT-0015 |
| 2026-11-12 | Linked VIR-PLN-0015 |
