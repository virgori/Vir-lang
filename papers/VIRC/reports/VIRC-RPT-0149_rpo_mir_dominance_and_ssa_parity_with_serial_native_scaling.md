---
id: "VIRC-RPT-0149"
type: "REPORT"
domain: "VIRC"
title: "RPO MIR dominance and SSA parity with serial native scaling"
status: "ACCEPTED"
created: "2026-12-11"
updated: "2026-12-11"
owners: []
components: []
related:
  issues:
    - "VIRC-ISS-0142"
  plans:
    - "VIRC-PLN-0122"
  reports: []
supersedes: null
superseded_by: null
tags: []
---

# VIRC-RPT-0149 — RPO MIR dominance and SSA parity with serial native scaling

## 1. Executive Summary

Release 2026.2.63 computes MIR dominators in reverse postorder and
stops intersection at the common ancestor. It preserves ordered CFG
results, SSA, source diagnostics and emitted code against the qualified
.62 reference. The release replay reduced the isolated 2,400-join
median from 27.489 to 1.413 ms.

## 2. Source Issues

- VIRC-ISS-0142

## 3. Source Plans

- VIRC-PLN-0122

## 4. Implementation Summary

The solver transposes predecessor edges into scratch traversal lists,
then computes postorder and ranks with an explicit stack. The fixed
point visits reachable blocks in RPO, advancing the later-ranked
predecessor along its parent chain during intersection. The root
stays fixed and parent updates converge without an iteration cutoff.
A single-block function bypasses traversal setup. The pass still
publishes parents and children in original block order and uses
the existing frontier construction.

## 5. Changes by Component

- `compiler/src/ir/mir/mir_cfg.vri` implements the per-call traversal
  and rank-based intersection behind the existing entry point.
- `compiler/tests/mirDominatorProbe.vri` checks ordered CFG, exact phi
  predecessors and vregs, SSA validity and deterministic solver work.
  The module registry and `tests/perf_contract/test_hotspots.sh` make the
  probe available to the existing runner.
- The generated compiler source is synchronized from the canonical
  MIR module.

## 6. Deviations from Plan

The implementation follows the user-approved RPO design. The baseline's
private trace counts only ancestor mark writes. The candidate's work
covers setup, graph traversal, sweeps and parent steps. Counts are used
for growth within each compiler. Isolated timing compares the baseline
without the trace against the production candidate. Release version
allocation and the clean replay are recorded separately below.

## 7. Verification

### Tests

- The probe compared all tested immediate dominators and ordered
  children and frontiers against .62, including empty and singleton
  cases, a nonzero entry, unreachable blocks, fan-in, nested loops
  and an irreducible SCC. The independent reachable bitset oracle
  agreed. Refresh after an edge rewrite produced the same phi
  inputs and the production SSA verifier passed.
- `VIRC="$candidate" ./run_tests.sh perf-hotspots` passed on the
  workspace and isolated snapshot. The recorded .62 run failed the
  2.5× solver growth gate as expected. The modified solver passed it
  on both diamond families at all three sizes.
- Nine diagnostic comparisons, five structured IDE comparisons and
  five staged MIR dumps matched. Ten positive fixture pairs at O0
  and O1 matched stdout and native machine text. Native Saga passed
  6/6 with an explicit candidate sysroot.

### Regression

At 600, 1,200 and 2,400 serial joins, isolated medians were
2.557/7.389/29.359 → 0.326/0.711/1.690 ms. The candidate recorded
36,609/73,209/146,409 solver operations. The shallow control also
grew linearly, with added traversal cost. Its 2,400-join median
rose from 1.093 to 1.725 ms.

At 2,400 groups on the branch-heavy O1 source, lowering fell from
1,204 to 1,177 ms and end-to-end wall time from 1,551.301 to
1,513.607 ms. CPU fell from 1,543.621 to 1,508.970 ms and peak RSS
was 231.844 → 231.875 MiB. The width-32 O1 control's wall time was
516.140 → 516.313 ms. Branch-heavy lowering still includes other
costs with superlinear growth in this matrix.

### Conformance

All 54 serial pressure pairs matched stdout and complete Mach-O
`__TEXT,__text` bytes, including across candidate repeats. The
[verification record](../../../docs/evidence/acceptance-2026-12-11/mir-dominators-0142/README.md)
contains both sources and binaries by hash, fixtures, raw samples,
ordered CFG/SSA output and work counts. The isolated source is
`b25ed817c67de72c81be5fdf6cb74764d79e4b24`, with only the 0142
source and test changes above .62.

### Clean release qualification

The authoritative tag `v2026.2.0` resolves to
`5d26482681f774ed21022db1b8cd2c9297bdb1d2`. The ledger allocates
`2026.2.63` once to VIRC-ISS-0142. Qualified commit
`7810100293e2fef74145a02e6252bd0522d4698f` adds release metadata to
the isolated implementation. The .62 compiler built the modular
entry at O0 in 158.633 s. The checkout remained clean before and
after the build and after the gates.

- The release probe matched the .62 ordered parent, child and
  frontier output and exact phi predecessor and vreg pairs. The
  independent dominator-set oracle, CFG refresh and production SSA
  verifier passed. The baseline failed the work growth gate as
  expected. The release measured 36,609/73,209/146,409 solver
  operations on both the serial and shallow graphs.
- Nine ordered diagnostics, five IDE binding and type fact
  comparisons and five staged MIR dumps matched. Comparison
  preserved diagnostic order, locations, related notes and
  contents of the MIR dumps. All 54 serial pressure pairs and 10
  additional positive fixture pairs matched stdout and complete
  Mach-O `__TEXT,__text` at O0 and O1.
- `VIRC=./bin/virc ./run_tests.sh perf-hotspots` ran
  `compiler/tests/mirDominatorProbe.vri` through
  `tests/perf_contract/test_hotspots.sh` on the clean checkout.
  The working tree passed the same gate with the qualified binary.
  The native Saga manifest passed 6/6. Version policy,
  generated-source sync and code signature verification passed.
- Isolated serial-join medians at 600, 1,200 and 2,400 were
  1.912/7.021/27.489 → 0.384/0.740/1.413 ms. At 2,400
  groups on the O1 branch-heavy input, end-to-end wall time was
  1,545.142 → 1,524.301 ms, CPU was 1,540.931 → 1,505.860 ms
  and peak RSS was 231.844 → 231.875 MiB. The shallow isolated
  control at 2,400 joins rose from 0.852 to 1.428 ms.

Workspace `bin/virc` matches the qualified SHA-256
`6bb4077bf573ae94cde4ead17bd0a9bcf40ef31c067cb6a115fda44231691402`.
The [release record](../../../docs/evidence/acceptance-2026-12-11/mir-dominators-0142/README.md#clean-2026263-release)
contains the clean provenance, measured samples, ordered output and
gate logs.

## 8. Acceptance Criteria

- [x] Register and run the bounded work gate and reject baseline
  growth at the three sizes.
- [x] Preserve ordered CFG metadata, valid SSA, binding facts and
  ordered diagnostics.
- [x] Measure isolated and end-to-end time, CPU and peak RSS on the
  three-size serial O0/O1 matrix and verify native output.
- [x] Complete scoped internal release verification under the
  allocated issue version.

## 9. Known Limitations

Native measurements cover macOS ARM64. The shallow isolated control
pays the cost of preparing traversal state. The end-to-end measurements
do not attribute the remaining lowering cost to specific passes.

## 10. Remaining Work

Release 2026.2.63 is the qualified 0142-only baseline for
VIRC-PLN-0123.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- VIRC-RPT-0148 qualifies the .62 baseline.
- VIRC-PLN-0123 records the approved Pass 8 scope lookup follow-up.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-11 | Recorded the RPO implementation, ordered parity, serial benchmark and isolated candidate provenance. |
| 2026-12-11 | Accepted clean 2026.2.63 release verification and verified the installed binary. |
