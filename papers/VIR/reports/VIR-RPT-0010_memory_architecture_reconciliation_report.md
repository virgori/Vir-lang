---
id: "VIR-RPT-0010"
type: "REPORT"
domain: "VIR"
title: "Memory architecture specification reconciliation report"
status: "ACCEPTED"
created: "2026-11-11"
updated: "2026-11-12"
owners:
  - "language-spec"
  - "memory-management"
components:
  - "specification"
  - "memory-architecture"
  - "escape-analysis"
related:
  issues:
    - "VIR-ISS-0021"
  plans:
    - "VIR-PLN-0010"
    - "VIR-PLN-0015"
  reports:
    - "VIR-RPT-0015"
supersedes: null
superseded_by: null
tags:
  - "arena"
  - "escape-analysis"
  - "spec-conformance"
  - "memory-architecture"
  - "report"
---

# VIR-RPT-0010 — Memory architecture specification reconciliation report

## 1. Executive Summary

The 2026-11-12 revision completes the specification-only reconciliation.
VIR-SPC-0017/0018 v3.8.0 and VIR-SPC-0005 v1.1.0 agree on destination ownership,
whole-owned-graph preservation and reclamation of unrelated child temporaries.
Escape is not unconditional heap/static placement. ARC and fixed-cycle/reset
latency claims are not part of the model. Current scanner/reset limitations
are labeled implementation observations and tracked by reopened VIR-ISS-0022.

## 2. Source Issues

- VIR-ISS-0021.

## 3. Source Plans

- VIR-PLN-0010 — original work and historical scope.
- VIR-PLN-0015 — current correction package, reported in VIR-RPT-0015.

## 4. Implementation Summary

Canonical specification text and governance records were corrected. No compiler
algorithm, generated compiler bundle or shipped binary was changed. New
contract text is not represented as executed compiler support.

## 5. Changes by Component

- VIR-SPC-0017/0018 v3.8.0: scoped bilingual normative rules and conformance notes.
- VIR-SPC-0005 v1.1.0: consistent loop/lifetime, cost and evidence boundaries.
- VIR-ISS-0021: current decisions and acceptance disposition.
- VIR-RPT-0015 and its evidence pack: cross-issue verification and limitations.

## 6. Deviations from Plan

The 2026-11-11 report claimed the inspected compiler/runtime was
"100% conforming" and reported no limitations. That claim is withdrawn: the
cross-spec blanket-retention contradiction and stdout-only evidence did not
establish backend conformance. The prior report and history remain recoverable
in the pre-correction snapshot. The current closure is limited to the original
architecture/document reconciliation; it does not close the runtime gates.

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

- [x] English §4.8.5 uses the canonical zero-RC destination-owner model.
- [x] Vietnamese §4.8.5 carries the corresponding rules and qualified costs.
- [x] §§4.5/4.6/4.8.5 and memory §§2.3/3.2/3.5 agree; reset suppression is
  an implementation limitation, not an exception to graph-selective lifetime.
- [x] Version/date/history, registry and paper validation are verified by the
  correction evidence pack.

## 9. Known Limitations

No fresh Windows, FreeBSD, all-backend, O0–O3 full matrix, RSS measurement or
compiler fixed-point conformance is established by this correction. The current
compiler has documented lookup and lifetime-verification gaps. Historical
passing fixtures remain scoped to their actual oracles and recorded targets.

## 10. Remaining Work

VIR-ISS-0022 remains TRIAGED for helper effects, measured memory,
selective graph reclamation, early exits, ownership negatives and target gates.
The specification-only VIR-ISS-0021 may remain CLOSED on this corrected report.

## 11. Conclusion

READY_FOR_CLOSE

This conclusion applies only to specification reconciliation, with remaining
runtime conformance explicitly tracked under VIR-ISS-0022.

## 12. Related Papers

- VIR-ISS-0021, VIR-PLN-0010, VIR-PLN-0015, VIR-RPT-0015.
- VIR-SPC-0005, VIR-SPC-0017 and VIR-SPC-0018.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-11 | Completed verification and closed VIR-ISS-0021 |
| 2026-11-12 | Linked VIR-RPT-0015 |
| 2026-11-12 | Corrected prior acceptance overclaims with preserved historical context; adopted current specification/evidence scope and specification-only closure under VIR-RPT-0015 |
| 2026-11-12 | Linked VIR-PLN-0015 |
