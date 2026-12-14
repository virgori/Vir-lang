---
id: "VIRC-PLN-0083"
type: "PLAN"
domain: "VIRC"
title: "Pass 8 projection root partitioning and loop dataflow scalability"
status: "COMPLETED"
created: "2026-10-31"
updated: "2026-11-03"
owners:
  - "compiler"
  - "semantic"
components:
  - "borrow-analysis"
  - "path-overlap"
  - "loop-dataflow"
  - "compiler-performance"
  - "tests"
related:
  issues:
    - "VIRC-ISS-0028"
  plans: []
  reports:
    - "VIRC-RPT-0103"
supersedes: null
superseded_by: null
tags:
  - "borrow-checker"
  - "pass8"
  - "projection"
  - "root-partition"
  - "loop-dataflow"
  - "scalability"
---

# VIRC-PLN-0083 — Pass 8 projection root partitioning and loop dataflow scalability

## 1. Objective

Implement phase-2 scalability optimizations for Pass 8 borrow analysis per `VIRC-ISS-0028`:
partition active loans and moved-path queries by root owner to eliminate full-vector
scans in the presence of projections, instrument loop fixed-point iteration with deterministic
round and state-operation counters, commit an increasing-size projection and loop corpus,
and verify that all memory and performance contracts pass deterministically across all
optimization levels (`-O0` through `-O3`).

## 2. Source Issues

- `VIRC-ISS-0028` — Pass 8 projection overlap and loop dataflow need second-phase scalability optimization.

## 3. Scope

### In Scope

- Add dynamically resized root-owner hash index to `pass8_box` maintained by every mutator
  (`push`, `pop`, `swap_remove`, `truncate_to`, `set`, `copy_into`, `clone`).
- Replace full-vector scans in `pass8_conflicting_borrow_line`, `pass8_borrow_count`,
  `pass8_is_moved`, and `pass8_moved_line` with root-partitioned candidate queries.
- Add deterministic counters `loop_rounds` and `loop_state_ops` to Pass 8 statistics and
  emit them in `--borrow-stats`.
- Preserve exact, ancestor/descendant, disjoint-field, constant-index, and dynamic-index
  alias semantics across all existing and new memory fixtures.
- Add a projection-heavy increasing-size scaling harness (`tests/perf_contract/test_borrow_checker_scaling.py`)
  and loop fixed-point dependency chain corpus.
- Pass full memory contract at `-O0`, `-O1`, `-O2`, and `-O3` with deterministic diagnostics.
- Synchronize generated compiler sources and verify self-host fixed point.

### Out of Scope

- Changes to language ownership, borrow, or alias semantics.
- Non-borrow semantic passes (type inference, MIR optimizations, backend codegen).
- Unrelated target platform work.

## 4. Current Architecture

Currently in `compiler/src/semantic/borrow/`:
- `g_pass8_has_proj_loans` is a function-wide integer flag. When any projection loan exists
  anywhere in a function, `pass8_conflicting_borrow_line` and `pass8_borrow_count` fall back
  to linear scans of all active loans, invoking `pass8_paths_overlap` on every loan entry
  regardless of whether its root owner matches.
- `pass8_is_moved` and `pass8_moved_line` scan all `moved_vars` unconditionally for path overlap.
- `pass8_walk_loop` iterates fixed-point lattice transfers until convergence, but Pass 8
  telemetry does not record fixed-point rounds or transfer state operations.

## 5. Proposed Architecture

- Expand `pass8_box` to 24 bytes: `[0] = vec`, `[8] = ht` (exact name hash table), `[16] = root_ht`
  (dynamically resized root-owner hash table mapping `root_owner` to bucket chains).
- In `root_ht`, each node contains `[0] = next`, `[8] = item`, `[16] = item_index`, `[24] = root`.
  Rehash dynamically when `item_count * 4 > bucket_count * 3` (75% load factor).
- `pass8_conflicting_borrow_line`, `pass8_borrow_count`, `pass8_is_moved`, and `pass8_moved_line`
  extract `target_root = pass8_root_owner(target_key)` and search only items registered under
  `target_root` in `root_ht`. Items belonging to unrelated root owners are never inspected.
- `pass8_walk_loop` increments `g_pass8_stat_loop_rounds` on each iteration of the monotone
  header join and increments `g_pass8_stat_loop_state_ops` on state operations and element merges.
- Telemetry emits `loop_rounds` and `loop_state_ops` alongside existing counters under `--borrow-stats`.

## 6. Design Decisions

### Decision 1 — Unified root-owner index in pass8_box

**Decision:** Embed `root_ht` directly in `pass8_box` alongside the existing exact `ht`.

**Rationale:** Every collection of paths (`borrows`, `moved_vars`, `bound_borrows`) is a `pass8_box`.
Updating `root_ht` inside the existing `pass8_box` mutators guarantees that all mutations
(`push`, `pop`, `swap_remove`, `truncate_to`, `set`) keep root-owner buckets perfectly synchronized
with the underlying vector without ad-hoc side structures.

**Alternatives considered:** An external root index passed separately to each loan/move function.
Rejected because it increases parameter lists and creates desynchronization hazards across nested scopes.

### Decision 2 — Mathematical necessity of root matching for path overlap

**Decision:** Restrict path-overlap candidate testing strictly to entries matching `target_root`.

**Rationale:** In Vir path semantics (`compiler/src/semantic/borrow/paths.vri`), two paths can
overlap if and only if they share identical root owners. An entry with root owner `x` can never
overlap with a path whose root owner is `y` ($x \neq y$). Pre-filtering by root owner preserves
100% of overlap semantics while reducing candidate count from $O(N)$ to $O(K)$ where $K$ is the
number of paths sharing that specific root owner.

### Decision 3 — Deterministic operation counters for performance assertions

**Decision:** Use absolute Pass 8 operation counters (`ast_nodes`, `hash_bytes`, `map_probes`,
`overlap_checks`, `loop_rounds`, `loop_state_ops`) as the primary asymptotic oracle, with wall-clock
time as a secondary safeguard.

**Rationale:** Wall-clock timing is subject to OS scheduling and CPU frequency scaling noise,
whereas Pass 8 counters measure the exact discrete computational work performed by the compiler.

## 7. Implementation Plan

### Phase 1 — Root-owner hash table in context.vri

- Implement `pass8_root_map_new`, `pass8_root_map_rehash`, `pass8_root_map_index_at`,
  `pass8_root_map_unindex_one`, `pass8_root_map_set_item_index`, and `pass8_box_ensure_root_map`.
- Update `pass8_box_new`, `pass8_box_push`, `pass8_box_pop`, `pass8_box_swap_remove`,
  `pass8_box_truncate_to`, and `pass8_box_set` to maintain `root_ht`.
- Add counters `g_pass8_stat_loop_rounds` and `g_pass8_stat_loop_state_ops` and reset/emit logic.

### Phase 2 — Root-partitioned queries in loans.vri and moves.vri

- Update `pass8_conflicting_borrow_line` and `pass8_borrow_count` to query `root_ht` by `target_root`.
- Update `pass8_is_moved` and `pass8_moved_line` to query `root_ht` by `target_root`.
- Update `pass8_walk_loop` to count loop fixed-point rounds and state operations.

### Phase 3 — Scaling harness and regression verification

- Add `tests/perf_contract/test_borrow_checker_scaling.py` covering:
  1. Independent named borrows ($N=32..1024$).
  2. Projection-heavy borrows ($N=32..1024$) with multiple field/index projections per root.
  3. Loop fixed-point dependency chains ($N=8..128$).
- Run memory contract suite across `-O0`, `-O1`, `-O2`, `-O3`.

### Phase 4 — Compiler synchronization and self-hosting

- Synchronize `compiler/generated/virc.vri`.
- Verify self-host fixed point (Stage 2 == Stage 3 bit-identical or payload-convergent).
- Validate VPS papers and submit verification report `VIRC-RPT-0103`.

## 8. Compatibility

No language syntax, ABI, or public API changes. `--borrow-stats` is an internal compiler diagnostic
flag used by the performance contract harness.

## 9. Migration

No user code migration required.

## 10. Validation Plan

- Verify memory contract: all memory test fixtures pass at `-O0`, `-O1`, `-O2`, and `-O3`.
- Verify alias semantics: exact, ancestor, descendant, disjoint-field, constant-index, and dynamic-index tests pass.
- Verify scaling assertions: peak operation growth ratio $\le 2.50\times$ per doubling on projection corpus.
- Verify loop convergence: finite loop rounds bounded by chain length.
- Verify compiler self-hosting fixed point.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Stale root index on swap-remove | Low | High | Explicitly test swap-remove index updates in regression test |
| Increased memory for root_ht | Low | Low | Nodes are small (32 bytes); only allocated for boxes with $N > 8$ |
| Non-deterministic counters | Low | High | All counters derive from deterministic AST traversals and hash tables |

## 12. Rollback Strategy

Changes are isolated to `compiler/src/semantic/borrow/`. Revert commits to restore previous vector
scan behavior and re-synchronize `compiler/generated/virc.vri`.

## 13. Exit Criteria

- [x] Dynamically resized root-owner indices implemented and maintained across all mutators.
- [x] Projection loan and move queries partitioned by root owner.
- [x] Loop fixed-point rounds and state operations instrumented and emitted.
- [x] Projection-heavy scaling corpus committed and passing $\le 2.50\times$ operation growth.
- [x] Full memory test suite passes across `-O0` through `-O3`.
- [x] Compiler generated source synchronized and self-host fixed point verified.
- [x] VPS paper validation passes with 0 errors.

## 14. Related Papers

- `VIRC-ISS-0028` — source issue.
- `VIRC-PLN-0013` — phase 1 plan.
- `VIRC-RPT-0029` — phase 1 report.
- `VIRC-RPT-0103` — phase 2 verification report.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-31 | Initial active implementation plan for VIRC-ISS-0028 |
| 2026-11-03 | Completed implementation, verified memory contracts and self-host fixed point, linked VIRC-RPT-0103 |
