---
id: "VIRC-ISS-0142"
type: "ISSUE"
domain: "VIRC"
title: "MIR dominator intersection rescans shared prefixes on serial joins"
status: "CLOSED"
severity: "S3"
priority: "P2"
created: "2026-12-11"
updated: "2026-12-11"
owners: []
components:
  - "mir-cfg"
  - "ssa"
related:
  issues:
    - "VIRC-ISS-0143"
  plans:
    - "VIRC-PLN-0122"
  reports:
    - "VIRC-RPT-0149"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-ISS-0142 — MIR dominator intersection rescans shared prefixes on serial joins

## 1. Summary

The MIR dominator pass performs quadratic ancestor marking on a chain
of short branch/join regions. Every join revisits the already-shared
prefix to the function entry even when both predecessors have an
immediate common ancestor.

## 2. Context

The streaming compiler calls `mir_compute_dominators` after building
the MIR CFG and before phi insertion and variable renaming. It runs
on both O0 and O1. `mir_refresh_cfg` also calls this pass.

## 3. Expected Behavior

On serial diamonds, dominator work should track the number of blocks
and edges without a full prefix walk per join. Dominators, frontiers
and downstream SSA outputs must remain deterministic.

## 4. Actual Behavior

At 600, 1,200 and 2,400 joins, the isolated pass took median 1.827,
7.095 and 27.644 ms on macOS ARM64. Its shallow control has the same
block, edge and join counts and took 0.192, 0.379 and 0.932 ms.

## 5. Reproduction

Build and run the
[native dominator probe](../../../docs/evidence/acceptance-2026-12-11/compile-scaling-62/README.md#native-pass-isolation)
with qualified virc 2026.2.62. The serial graphs have 1,801, 3,601
and 7,201 blocks and a fixed two incoming edges per join.

## 6. Evidence

The probe checks every block's immediate dominator and both arm
frontiers. Three serial samples per size passed. The source-derived
ancestor mark counts for the serial case are 361,800, 1,443,600 and
5,767,200. The shallow control counts are 2,400, 4,800 and 9,600.
[Measurements and work model](../../../docs/evidence/acceptance-2026-12-11/compile-scaling-62/probe-medians.tsv)

## 7. Scope

### Affected

- `compiler/src/ir/mir/mir_cfg.vri` and specifically the
  `intersect_idom_chains` loop inside the immediate-dominator fixed point.
- CFG initialization and refresh paths that call the same routine.

### Not affected / Unknown

The independent Pass 8 scope analysis bottleneck is tracked in
VIRC-ISS-0143. The fraction of total lowering time attributable to
this pass on full programs remains unmeasured.

## 8. Impact

Replacing flat source with a branch-heavy variant of the same arithmetic
reproduced superlinear integrated lowering at both optimization levels.
Median O0 lowering grew 60 → 174 → 559 ms, and O1 grew 128 → 389 →
1,209 ms. The isolated timings establish one contributor in that bucket.

## 9. Preliminary Analysis

- CONFIRMED. `intersect_idom_chains` walks the left predecessor's
  entire ancestor chain and writes one epoch mark per visited block.
  The right predecessor joins that chain after two lookups on these
  graphs. Successive serial joins add one more block to the marked
  chain. Two fixed-point sweeps produce `N * (N + 3)` writes.
- OBSERVED. The native serial measurements grow 3.88× and 3.90×
  per doubling, with equal-size shallow controls substantially cheaper.
- NOT_VERIFIED. Contributions of other lowering passes and behavior on
  different CFG families.

## 10. Acceptance Criteria

- [x] Register a deterministic work-count regression for serial and
  shallow joins at all three sizes. Serial join work must grow by at
  most 2.5× per doubling on the same graph family.
- [x] Preserve immediate dominators, frontier membership and ordering
  on the probes and focused CFG cases including loops and unreachable
  blocks. Preserve valid SSA and native output.
- [x] Re-run the three clean baseline cases and branch-heavy controls
  serially. Report isolated timing, compile CPU, peak RSS and exact
  stdout and machine-text parity at O0 and O1.

## 11. Related Papers

### Issues

- VIRC-ISS-0138 supplies the original compile scaling corpus.
- VIRC-ISS-0143 tracks the other confirmed cost on the branch-heavy replay.

### Plans

VIRC-PLN-0122 records the dominator algorithm decision and the
three-size ordered CFG and SSA verification plan.

### Reports

VIRC-RPT-0148 qualifies the .62 baseline. VIRC-RPT-0149 records
implementation, the ordered parity gates and the qualified
2026.2.63 internal release on macOS ARM64.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-11 | Opened after the clean .62 replay and isolated serial-join probe reproduced quadratic ancestor marking. |
| 2026-12-11 | Linked VIRC-ISS-0143 |
| 2026-12-11 | Linked VIRC-PLN-0122 |
| 2026-12-11 | Started the approved RPO implementation. |
| 2026-12-11 | Linked VIRC-RPT-0149 |
| 2026-12-11 | Moved to VERIFYING after the ordered CFG, SSA, binding and serial native comparison gates passed. |
| 2026-12-11 | Resolved after the clean .63 release passed the registered and differential gates. |
| 2026-12-11 | Closed after release installation, report acceptance and VPS validation. |
