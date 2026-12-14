---
id: "VIR-RPT-0011"
type: "REPORT"
domain: "VIR"
title: "Implicit loop sub-arena specification and watermark lifecycle report"
status: "REVIEW"
created: "2026-11-11"
updated: "2026-11-12"
owners:
  - "language-spec"
  - "memory-management"
components:
  - "specification"
  - "memory-architecture"
  - "control-flow"
related:
  issues:
    - "VIR-ISS-0022"
  plans:
    - "VIR-PLN-0011"
    - "VIR-PLN-0015"
  reports:
    - "VIR-RPT-0015"
supersedes: null
superseded_by: null
tags:
  - "arena"
  - "loops"
  - "watermark"
  - "spec-conformance"
  - "report"
---

# VIR-RPT-0011 — Implicit loop sub-arena specification and watermark lifecycle report

## 1. Executive Summary

The 2026-11-12 correction defines per-iteration lexical lifetime,
required owned-graph preservation and reclamation of unrelated temporaries.
It removes unconditional flat-RSS/zero-latency claims and any requirement to
wrap ordinary loops in explicit arenas. Current array-literal scanning and
blanket reset suppression are documented as incomplete implementation.

## 2. Source Issues

- VIR-ISS-0022.

## 3. Source Plans

- VIR-PLN-0011 — original work and historical scope.
- VIR-PLN-0015 — current correction package, reported in VIR-RPT-0015.

## 4. Implementation Summary

Canonical specification text and governance records were corrected. No compiler
algorithm, generated compiler bundle or shipped binary was changed. New
contract text is not represented as executed compiler support.

## 5. Changes by Component

- VIR-SPC-0017/0018 v3.8.0: scoped bilingual normative rules and conformance notes.
- VIR-SPC-0005 v1.1.0: consistent loop/lifetime, cost and evidence boundaries.
- VIR-ISS-0022: current decisions and acceptance disposition.
- VIR-RPT-0015 and its evidence pack: cross-issue verification and limitations.

## 6. Deviations from Plan

The 2026-11-11 report treated the two MEM-LOOP stdout fixtures as
exact memory/reclamation conformance and recorded no limitations. That closure
assessment is withdrawn. MEM-LOOP-001 does not measure RSS, and preservation of
an accumulator is not proof that unrelated graph storage is reclaimed.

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

- [x] Both language editions define per-iteration lifetime, all exit paths,
  owned escape, borrow barriers, optional arenas and conditional memory bounds.
- [x] The actual scanner reach and reset-suppression limitation are explicit.
- [x] Paper versions, links and structural validation are maintained.
- [ ] A structural/live-memory or OS RSS oracle establishes reclamation.
- [ ] Helpers, nested graphs, accumulator replacement, borrow/alias negatives,
  early exits and O0–O3/per-backend behavior have sufficient executed evidence.
- [ ] An accepted implementation report supports re-closing VIR-ISS-0022.

## 9. Known Limitations

No fresh Windows, FreeBSD, all-backend, O0–O3 full matrix, RSS measurement or
compiler fixed-point conformance is established by this correction. The current
compiler has documented lookup and lifetime-verification gaps. Historical
passing fixtures remain scoped to their actual oracles and recorded targets.

## 10. Remaining Work

VIR-ISS-0022 is reopened and TRIAGED. Its current acceptance criteria
own the remaining runtime/verification work. No current backend is newly
certified by this documentation revision.

## 11. Conclusion

REQUIRES_FOLLOWUP

## 12. Related Papers

- VIR-ISS-0022, VIR-PLN-0011, VIR-PLN-0015, VIR-RPT-0015.
- VIR-SPC-0005, VIR-SPC-0017 and VIR-SPC-0018.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-11 | Completed report and verified closure of VIR-ISS-0022 |
| 2026-11-12 | Linked VIR-RPT-0015 |
| 2026-11-12 | Corrected prior acceptance overclaims with preserved historical context; adopted current specification/evidence scope and follow-up disposition under VIR-RPT-0015 |
| 2026-11-12 | Linked VIR-PLN-0015 |
