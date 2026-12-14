---
id: "VIRC-RPT-0145"
type: "REPORT"
domain: "VIRC"
title: "Internal release qualification and compiler patch ledger reconciliation for O1 scaling"
status: "ACCEPTED"
created: "2026-12-11"
updated: "2026-12-11"
owners: []
components: []
related:
  issues:
    - "VIRC-ISS-0138"
  plans:
    - "VIRC-PLN-0118"
  reports: []
supersedes: null
superseded_by: null
tags: []
---


# VIRC-RPT-0145 — Internal release qualification and compiler patch ledger reconciliation for O1 scaling

## 1. Executive Summary

VIRC-ISS-0138 owns internal compiler version `2026.2.59`. The installed
binary matches the clean candidate that passed the bounded native gates.
The reconciled ledger preserves the historical version numbers and has
54 distinct internal allocation owners across 60 observed version records.

## 2. Source Issues

- VIRC-ISS-0138

## 3. Source Plans

- VIRC-PLN-0118

## 4. Implementation Summary

The original remediation indexed constant and copy propagation and cached
local common expressions in MIR. The follow-up measured liveness,
interference-graph construction and coloring in the production streaming
path. This release finalizes the compiler version and the corresponding
historical ledger. No allocator change was required for the measured
scalar-pass correction.

## 5. Changes by Component

- `compiler/version-ledger-2026.2.tsv` reconstructs the series from the
  authoritative tag, original reports and recovered schema-one version
  records. The official `v2026.2.0` dereferences to
  `5d26482681f774ed21022db1b8cd2c9297bdb1d2` and declares patch zero.
- VIRC-ISS-0036 retains `2026.2.30` and VIRC-ISS-0065 retains
  `2026.2.13`. Their later `2026.2.34`, `2026.2.49`,
  `2026.2.53` and `2026.2.57` builds remain in the timeline as
  follow-ups.
- The original `2026.2.48` version record was recovered from Git
  object `20feb00343dca03db4d87a0ac1e80a7fcd19b5e5`. It names
  VIRC-ISS-0125. VIRC-RPT-0130 also qualifies VIRC-ISS-0126 and
  VIRC-ISS-0127 on the same build.
- `2026.2.55` records intermediate qualification under
  VIRC-RPT-0139. VIRC-RPT-0142 records the completed allocation for
  VIRC-ISS-0133 at `2026.2.58`. The user approved preserving those
  historical numbers and assigning `2026.2.59` to VIRC-ISS-0138.
- The ordinary versioning command updated canonical metadata and
  regenerated the compiler bundle. The installed binary came from
  clean source snapshot `a390f473a76225b69ecdd942ad66aed2ff8245c9`.

## 6. Deviations from Plan

The verification used focused serial tests and an existing clean native
build with exact source and binary parity. A separate trace build added
instrumentation for phase attribution. The trace code did not ship in the
release candidate.

## 7. Verification

### Tests

- `VIRC=./bin/virc ./run_tests.sh perf-hotspots` passed all six checks
  on the installed release. The scalar-pass oracle and limit cover
  VIRC-ISS-0138.
- `VIRC=./bin/virc bash tests/test_irc_contract.sh` passed all seven
  checks on the installed release.
- The installed compiler matched the 300, 600 and 1,200 group
  execution checksums at O1. The 1,200-group release replay took
  0.360 seconds wall, 0.355 seconds CPU and 42.16 MiB peak RSS.
- `./bin/virc --version`, `tools/bump_virc_version.py --check`,
  `tools/sync_virc.py --check`, and `tests/test_virc_version_policy.py`
  passed. The installed executable passed signature verification and
  has SHA-256 `51bd2c2628b9a8c26bf8d6d71c31fca5cbcd47ab497783bc515acd6308f62797`.
- The ledger check verified a continuous sequence through .59, unique
  issue allocations, retention of the .48 owner and the .55
  classification, and exact agreement with `compiler/version.json`.

### Regression

VIRC-RPT-0143 preserves the original baseline, the matched four-size
instrumented O1 runs and static frame-access counts. At 1,200 groups the
trace measured 3.81 ms initial liveness, 4.33 ms spill-retry liveness,
21.35 ms graph construction and 60.00 ms coloring. It counted 124,682
first-round edges and one spill rewrite. The O1 2,048-call runtime
oracle matched before and after, with 11.04 and 10.85 ms process wall
time. VIRC-RPT-0144 preserves the separate clean-tree B06 qualification.

### Conformance

The observed tag, historical object records, clean candidate hash,
promotion output and exact small serial test results are under
`docs/evidence/acceptance-2026-12-11/performance-fixes/release/`.
The ledger has one new issue allocation for VIRC-ISS-0138. The
existing VIRC-ISS-0041 allocation remains `2026.2.6`.

## 8. Acceptance Criteria

- [x] Record integrated semantic, MIR, liveness, interference graph and
  coloring measurements, plus CPU, peak RSS, virtual registers, edges and
  spill rounds across at least three sizes.
- [x] Verify the large-function, many-small-functions and overlapping
  live-range cases against exact outputs.
- [x] Register and pass the bounded before/after scalar-pass gate under
  `perf-hotspots`.
- [x] Compare the same-level generated runtime, frame accesses, spills and
  code size. Retain the approved architecture decisions.
- [x] Verify the official base, historical allocations, current version
  metadata, generated source, rebuilt executable and its installed hash.

## 9. Known Limitations

Integrated per-pass instrumentation describes the corrected compiler. The
original compiler provides the end-to-end baseline and standalone pass
measurements. Native release verification covers the measured Apple M2 host.
The original .55 owner metadata remains unavailable. VIRC-RPT-0139
establishes the build's intermediate verification role.

## 10. Remaining Work

None for the VIRC-ISS-0138 native release gate.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- VIRC-RPT-0143 records implementation and integrated allocator evidence.
- VIRC-RPT-0144 records the accepted clean-tree B06 requalification.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-11 | Accepted the reconciled ledger and installed 2026.2.59 with passing focused serial gates. |
