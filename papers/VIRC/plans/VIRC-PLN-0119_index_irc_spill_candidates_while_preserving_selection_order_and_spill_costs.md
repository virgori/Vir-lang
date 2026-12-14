---
id: "VIRC-PLN-0119"
type: "PLAN"
domain: "VIRC"
title: "Index IRC spill candidates while preserving selection order and spill costs"
status: "COMPLETED"
created: "2026-12-11"
updated: "2026-12-11"
owners: []
components: []
related:
  issues:
    - "VIRC-ISS-0139"
  plans: []
  reports:
    - "VIRC-RPT-0146"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-PLN-0119 — Index IRC spill candidates while preserving selection order and spill costs

## 1. Objective

Reduce repeated spill-candidate rescoring in native George–Appel IRC.
For identical LIR and target configuration, each selection must choose
the same virtual register as the current scan, including equal scores
and the existing fallback. Preserve the resulting allocation, output
and determinism.

## 2. Source Issues

- VIRC-ISS-0139 covers repeated spill-worklist scans.

## 3. Scope

### In Scope

- Replace the spill selector in `lir_irc_round` with an indexed min-heap.
- Record degree and membership changes at their existing mutation sites
  and refresh affected candidates before spill selection.
- Add a bounded selection oracle, work counters and native regressions.

### Out of Scope

- Changes to the spill cost model, register palettes, liveness, graph
  construction, Briggs and George criteria, simplify/coalesce/freeze
  order, spill rewrite policy, O0 linear scan, and language or ABI contracts.

## 4. Current Architecture

`compiler/src/ir/lir/lir_regalloc_color.vri` computes the weights for each
round before seeding `spill_wl` in ascending vreg order. The loop drains
simplify, coalesce and freeze work before trying spill selection. The
selector stably compacts inactive entries, computes the integer score
`(weight * 1000) / (degree + 1)` for each remaining entry, and replaces
its tentative winner only when the score is strictly smaller. With equal
scores, the first surviving list entry wins. The threshold
`999999999999999` and the no-winner fallback are part of that behavior.

`compiler/src/ir/lir/regalloc/irc_helpers.vri` decrements degree and can
move a spill node to simplify or freeze at the palette boundary. Coalescing
can retire a node, increase the surviving node's degree or append a
freeze-to-spill node. An older entry for a node can survive a departure
and re-entry if both occur before the next compaction. The allocator
builds fresh state after a spill rewrite.

The VIRC-ISS-0139 trace measured 3,456,322 and 13,644,049 candidate visits
at 1,200 and 2,400 groups. More work falls into this scan as pressure grows.

## 5. Proposed Architecture

Use one indexed binary min-heap per IRC round. Store vreg IDs in heap order,
with a vreg-to-position table for key updates and removal. Rank the live
entries by the existing integer score and the ordinal of their earliest
surviving legacy worklist entry. Compute weights as before. Record updates
in a deduplicated pending list, then reconcile membership and changed
scores before a spill selection reads the heap minimum. Points at which
the priority remains unchanged may skip a heap adjustment. The existing
empty or ineligible-minimum path retains the fallback order.

Keep ordinal bookkeeping separate from heap membership. The initial
ordinals follow the original seed order. Later promotions obtain append
ordinals. A previously queued node that leaves spill membership retains
its earliest ordinal if it re-enters before the next selection boundary.
If a boundary occurs while it is inactive, the next entry gets a new
ordinal. Advance this boundary for each selection attempt, including
an attempt that falls through to the existing fallback. Coalescing
retires the absorbed node's rank and preserves the surviving node's own
history. Use one heap entry per vreg even when the old worklist contains
duplicate entries for it.

Allocate scratch state in the existing round arena. Heap entries scale with
the candidate set and position, ordinal and pending metadata scale with
the round's vreg slots. Build initial heap order once. After initialization
a selection reads the minimum after processing pending changes, with
logarithmic adjustment per changed or removed entry. The measured cost
must include pending processing and heap maintenance.

## 6. Design Decisions

### Decision 1 — Mutable spill priority

The user approved a vreg-indexed min-heap with batched updates on
2026-12-11. An indexed minimum tree over all vreg slots could also
preserve the exact choice. It would provide direct updates with a
larger storage cost for sparse candidates. A priority queue with repeated
snapshots would need stale-entry management and would complicate the
memory bound.

### Decision 2 — Exact ordering

Preserve native integer division, weights, eligibility cutoff and the
first surviving entry on ties. Computing a fractional ratio, sorting by
vreg ID or assigning a fresh rank on every re-entry can change the result.
Use the current scan as a test-only differential oracle. Any intentional
change to the heuristic, tie order or allocator architecture requires
the user's prior decision.

## 7. Implementation Plan

1. Capture the reference candidate sequence and spill decisions for the
   existing bounded fixtures. Build a test-only oracle that replays the
   current scan and compaction from the same state-change events.
2. Implement the indexed queue and batched reconciliation within
   `compiler/src/ir/lir/regalloc/`. Wire the degree and membership
   updates through the existing callers in `lir_regalloc_color.vri`
   and `irc_helpers.vri`. Register any new compiler source in
   `compiler/module.list` and regenerate the bundle through the canonical
   sync tool.
3. Cover initial seeding, simplify's degree decrements, coalescing's
   removals and degree increments, threshold transitions, optimistic
   selection, fallback and fresh state in spill retry rounds. Validate
   the heap position and membership invariants against the oracle after
   applying pending changes. Keep the reference scan out of normal timing.
4. Register the bounded regression under `run_tests.sh perf-hotspots`.
   Verify native parity, phase timing, work counters and peak RSS.
   Collect results for the applicable version and paper closure gates.

## 8. Compatibility

For a fixed LIR and target, maintain the original selected-node and fallback
sequence, physical register and stack assignments, and deterministic
emitted instructions. The existing typed LIR verifier remains part of the
gate. Keep allocation order on retry, the existing high weight for spill
temporaries and the exact state transitions around calls and coalescing.

## 9. Migration

The implementation requires no source or artifact format migration.
New state is initialized and reclaimed per allocation round within the
existing scratch arena.

## 10. Validation Plan

- Differential oracle cases cover unequal exact ratios that truncate to
  the same integer score, a degree change in both directions, unchanged
  scores, candidate insertion and removal, coalesced aliases, duplicate
  legacy entries, re-entry both before and after a selection boundary,
  empty and ineligible selections, and retry reset. Require equality
  of every selected vreg and fallback with the reference scan.
- Run `tests/test_irc_contract.sh` and the registered `perf-hotspots`
  gate. Check the native verifier and byte-for-byte machine-code sections
  for matched baseline and candidate inputs and repeated candidate builds.
- Use the existing 600, 1,200 and 2,400 group fixtures under O1, plus the
  240-small-functions control. Compare exact program output and allocation
  traces. Run three samples per pressure size in alternating serial order
  with the established five-second compiler process limit. Keep B06
  measurement scoped to the existing six-workload native harness and
  retain its checksum and performance thresholds.
- Record full-list scans, candidate scores, distinct pending updates,
  heap adjustments, spent time including maintenance, total coloring
  time, CPU and peak RSS. Execute only bounded tests, one at a time.
  Native macOS ARM64 is the primary qualification host. Record any
  additional target compile or execution evidence separately.

## 11. Risks

- A missing degree or state notification can leave a stale winner.
  Compare the heap and slow oracle at each selection boundary and cover
  all existing mutation sites.
- An incorrect ordinal change on re-entry can alter equally scored
  choices. Replay the legacy compaction behavior and compare full
  ordered selection traces.
- Per-round indexes could cost more than a short list on sparse inputs.
  Measure memory and time on the small-functions control and account
  for all queue maintenance on the pressure fixtures.

## 12. Rollback Strategy

Keep the previous compiler binary and reference sources for parity
and rollback. If validation fails, revert the spill selector and its
notification hooks as one change and regenerate the compiler bundle.

## 13. Exit Criteria

- The selector matches every reference choice and fallback. Native
  output and allocation legality pass, and repeated matched builds
  produce identical machine-code sections.
- No full spill-list traversal remains in the production selection path.
  The registered deterministic work-count case fails against the baseline
  and passes after the change. A dirty node is reconciled at most once per
  selection boundary. Report key evaluations and heap comparisons.
- Median total coloring and spill-queue time, including maintenance,
  improve on the 2,400-group baseline. Report CPU, RSS and the sparse
  control alongside the 600 and 1,200 group trend so an overhead shift
  remains visible.
- Focused serial gates, generated-source sync, issue-owned compiler
  versioning and an accepted verification report satisfy closure.

## 14. Related Papers

- VIRC-ISS-0002 retains IRC correctness criteria.
- VIRC-ISS-0138 and VIRC-RPT-0145 establish the qualified scalar MIR baseline.
- VIRC-PLN-0103 records the earlier worklist compaction and the independent
  O0 linear-scan path.
- VIRC-SPC-0003 records the allocation and determinism contract.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-11 | Created the plan from VIRC-ISS-0139 and recorded the user's approval of the indexed min-heap design. |
| 2026-12-11 | Activated the plan for compiler implementation and serial native verification. |
| 2026-12-11 | Linked VIRC-RPT-0146 |
| 2026-12-11 | Completed the plan after the registered regression and clean 2026.2.60 release verification passed. |
