---
id: "VIRC-ISS-0145"
type: "ISSUE"
domain: "VIRC"
title: "MIR LICM and IVSR linearly search blocks for successor lookup"
status: "CLOSED"
severity: "S3"
priority: "P2"
created: "2026-12-11"
updated: "2026-12-16"
owners:
  - "compiler"
components:
  - "mir"
  - "loop-optimization"
related:
  issues:
    - "VIRC-ISS-0144"
    - "VIRC-ISS-0158"
  plans:
    - "VIRC-PLN-0133"
  reports:
    - "VIRC-RPT-0160"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-ISS-0145 — MIR LICM and IVSR linearly search blocks for successor lookup

## 1. Summary

Loop-invariant code motion (LICM) and induction variable strength
reduction (IVSR) resolve MIR successors by repeatedly scanning
the function's block vector. Large acyclic graphs trigger quadratic
lookup work even when neither pass transforms a single instruction.

## 2. Context

Both passes run on the .64 O1 MIR path. In
`compiler/src/ir/mir/opt/loops.vri`, LICM resolves successor
blocks of two-predecessor candidates and IVSR resolves each
successor. The existing `mir_find_block_index` helper in
`compiler/src/ir/mir/opt/context.vri` scans from the first
block until it finds the given ID.

## 3. Expected Behavior

Successor resolution should avoid walking the same block prefix
for each edge. Preserve candidate order, selected transformations,
CFG identity, diagnostics and emitted code.

## 4. Actual Behavior

On the isolated .64 serial-diamond graphs at 600, 1,200 and 2,400
groups, median LICM time was 2.672, 10.430 and 41.327 ms. IVSR
took 3.960, 15.560 and 61.653 ms. Both passes reported zero
transformations on all three acyclic inputs.

## 5. Reproduction

Use the
[native loop lookup probe](../../../docs/evidence/acceptance-2026-12-11/lowering-scaling-64/README.md#isolated-native-probes)
with the qualified .64 compiler and sysroot. The probe times the
production functions on the diamond and straight-chain graphs
and accounts for their block lookups.

## 6. Evidence

LICM's source-derived lookup comparisons are 721,795/2,883,595/
11,527,195 on the diamond graph. IVSR's are 1,083,000/4,326,000/
17,292,000. The chain retains the same blocks and instruction
count. It removes LICM's join-triggered lookups but leaves IVSR's
per-edge scans. At 2,400 groups, its LICM and IVSR medians were
0.365 and 41.092 ms respectively.
[Probe medians](../../../docs/evidence/acceptance-2026-12-11/lowering-scaling-64/mir-loop-probe-medians.tsv)

## 7. Scope

### Affected

- `mir_opt_licm` and `mir_opt_ivsr` successor resolution.
- The repeated block-ID lookup in their current call paths.

### Not affected / Unknown

Other callers of the shared lookup helper have separate eligibility
and control-flow conditions. Their contribution has not been
measured here.

## 8. Impact

The .64 O1 staged SSA and MIR optimization interval rose from
17.417 to 48.771 to 153.223 ms. The production optimization trace
confirms both loop passes run in the O1 pressure compilations.
The isolated probe establishes an O1 contributor and preserves
the distinct LIR liveness investigation in VIRC-ISS-0144.

## 9. Preliminary Analysis

- CONFIRMED. LICM resolves each successor of a two-predecessor
  candidate before checking whether it forms a loop. IVSR resolves
  successors even on a straight chain. With sequential IDs, a
  successful lookup for the block at position `k` examines
  `k + 1` entries.
- OBSERVED. Diamond execution time grew about 4× per doubling
  in both passes and no instructions changed on the probe graphs.
- NOT_VERIFIED. The exact share of total streaming lowering
  attributable to these scans.

## 10. Acceptance Criteria

- [x] Register deterministic three-size work gates for both passes
  on the acyclic diamond and chain inputs. Eliminate superlinear
  repeated block-vector lookup on these inputs.
- [x] Verify loop and no-loop behavior against .64 with ordered
  successor handling, non-dense block IDs, and unchanged
  optimization decisions and SSA.
- [x] Re-run the O1 branch-heavy performance and native code
  comparison serially at all three sizes. Record pass and total
  compile time, CPU, peak RSS and exact stdout and machine text.

## 11. Related Papers

### Issues

- VIRC-ISS-0142 tracks the separately fixed dominator intersection.
- VIRC-ISS-0144 tracks LIR CFG liveness in the same .64 replay.

### Plans

- `VIRC-PLN-0133`

### Reports

- `VIRC-RPT-0150` qualifies the .64 baseline.
- `VIRC-RPT-0160` verifies the `virc 2026.2.74` closure (`READY_FOR_CLOSE`).

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-11 | Opened after .64 native probes reproduced quadratic block lookup in LICM and IVSR. |
| 2026-12-11 | Linked VIRC-ISS-0144 |
| 2026-12-15 | Linked VIRC-PLN-0133 |
| 2026-12-15 | Approved `VIRC-PLN-0133` and moved to `IMPLEMENTING`. |
| 2026-12-15 | Closed as `virc 2026.2.74` with accepted closure report `VIRC-RPT-0160`. |
| 2026-12-15 | Linked VIRC-RPT-0160 |
| 2026-12-16 | Linked VIRC-ISS-0158 |
