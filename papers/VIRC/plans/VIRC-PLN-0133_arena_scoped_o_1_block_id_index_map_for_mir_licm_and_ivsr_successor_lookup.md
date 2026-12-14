---
id: "VIRC-PLN-0133"
type: "PLAN"
domain: "VIRC"
title: "Arena-scoped O(1) block-ID index map for MIR LICM and IVSR successor lookup"
status: "COMPLETED"
created: "2026-12-15"
updated: "2026-12-15"
owners:
  - "compiler"
components:
  - "mir"
  - "loop-optimization"
related:
  issues:
    - "VIRC-ISS-0145"
  plans: []
  reports:
    - "VIRC-RPT-0160"
supersedes: null
superseded_by: null
tags:
  - "mir"
  - "performance"
  - "loop-optimization"
---

# VIRC-PLN-0133 — Arena-scoped O(1) block-ID index map for MIR LICM and IVSR successor lookup

## 1. Objective

Eliminate superlinear successor block-ID lookups in `mir_opt_licm` and `mir_opt_ivsr` (`compiler/src/ir/mir/opt/loops.vri`) for all block-ID layouts — including sequential, non-dense, and unsorted/permuted block IDs — while preserving exact candidate order, loop optimization decisions, SSA validity, and emitted native machine code.

## 2. Source Issues

- `VIRC-ISS-0145`

## 3. Scope

### In Scope
- Add an O(B)-build, O(1)-lookup bump-arena block-ID index map (`mirLoopBuildBlockMap`, `mirLoopLookupBlockIndex`) in `compiler/src/ir/mir/opt/loops.vri` supporting both dense (`min_id >= 0` & `max_id < 4 * B + 64`) and arbitrary sparse/unsorted block IDs (open-addressing hash table, zero arbitrary hard limits).
- Short-circuit `mir_opt_licm` back-edge filtering by checking `hdr_preds[0] == body_id || hdr_preds[1] == body_id` before block lookup, and resolve `body_idx` and `pre_idx` via `mirLoopLookupBlockIndex`.
- Resolve every successor `body_idx` in `mir_opt_ivsr` via `mirLoopLookupBlockIndex`.
- Expose deterministic lookup-work counter `mirLoopLastLookupWork()` for regression verification.
- Add native regression probe `compiler/tests/mirLoopLookupProbe.vri` covering 3-size (600/1200/2400) diamond, chain, non-dense unsorted block IDs, and real LICM/IVSR loop transformations, registered in `tests/perf_contract/test_hotspots.sh` (`./run_tests.sh perf-hotspots`).

### Out of Scope
- Changing LICM or IVSR transformation legality, candidate order, or unrelated MIR passes.

## 4. Current Architecture

In `compiler/src/ir/mir/opt/loops.vri`, `mir_opt_licm` calls `mir_find_block_index(blocks, body_id)` on every successor of every 2-predecessor block before checking whether `body_id` is even a predecessor of `hdr`, and `mir_opt_ivsr` calls `mir_find_block_index(blocks, body_id)` on every edge. Although `VIRC-ISS-0149` added direct-slot and ascending-binary-search probes to `mir_find_block_index`, non-dense unsorted block IDs still fall back to O(B) linear scanning (`O(B * E)`), and `VIRC-ISS-0145` has no registered three-size work gate.

## 5. Proposed Architecture

1. **Bump-Arena O(1) Block-ID Map (`loops.vri`):**
   - `mirLoopBuildBlockMap(blocks)` scans `blocks` once to find `min_id` and `max_id`.
   - If `min_id >= 0 & max_id < n_blocks * 4 + 64`: allocates a dense table `avec_new_zeroed_rt(max_id + 1)` storing `index + 1`.
   - Otherwise (non-dense / negative / huge / unsorted IDs): allocates power-of-two `keys` and `vals` tables (`cap >= n_blocks * 2`) with multiplicative 64-bit hash and linear probing, storing `index + 1` in `vals`.
   - All scratch vectors use `avec_*` in the caller's existing per-function arena (zero TLSF allocations, zero escaping nested-arena hazards per `VIR-SPC-0005`).
2. **Early Back-Edge Check in `mir_opt_licm`:**
   - Only look up `body_idx` when `body_id == hdr_preds[0] || body_id == hdr_preds[1]`, eliminating unnecessary lookups on acyclic diamonds while preserving exact iteration order and hoisting behavior.
3. **Deterministic Work Accounting (`mirLoopLastLookupWork`):**
   - Counts every build insertion and every lookup probe step across `mir_opt_licm` and `mir_opt_ivsr`, verifying linear `O(B + E)` scaling at 600, 1,200, and 2,400 groups across diamond, chain, and non-dense unsorted graphs.

## 6. Design Decisions

- **Per-pass bump-arena map vs mutating `MirFunc`:** Building the map in `avec` costs one linear pass (`O(B)`), requires zero changes to `MirFunc` layout, works for synthetic block vectors with no `MirFunc`, and reclaims in O(1) with the enclosing per-function arena.
- **Dual dense + hash representation:** Dense array gives 1-load lookup for standard sequential/near-dense MIR block IDs; open-addressing hash gives O(1) expected lookup for arbitrary sparse/unsorted block IDs with zero hard-coded ID ceiling.

## 7. Implementation Plan

1. Implement `mirLoopBuildBlockMap`, `mirLoopLookupBlockIndex`, `mirLoopLastLookupWork`, and wire them into `mir_opt_licm` and `mir_opt_ivsr` in `compiler/src/ir/mir/opt/loops.vri`.
2. Sync `compiler/generated/virc.vri`, bump internal compiler version (`2026.2.74`), and verify bit-exact 3-stage self-host bootstrap.
3. Add `compiler/tests/mirLoopLookupProbe.vri` and register it in `tests/perf_contract/test_hotspots.sh` (`./run_tests.sh perf-hotspots`).
4. Run branch-heavy O1 serial 3-size verification (600/1200/2400) comparing stdout, machine text (`__TEXT,__text`), pass/total compile time, CPU, and peak RSS.
5. Run `./run_tests.sh perf-hotspots`, `./bin/vir-pass-check`, `sync_virc.py --check`, `check_noncanonical_vir_syntax.pl`, and core regression suites, then close `VIRC-ISS-0145` with `VIRC-RPT-0160` and 1 dedicated git commit.

## 8. Compatibility

100% backward compatible. Candidate traversal order, hoisted instructions, IVSR rewrites, SSA invariants, and emitted machine code are unchanged.

## 9. Migration

None required.

## 10. Validation Plan

- `compiler/tests/mirLoopLookupProbe.vri` registered in `tests/perf_contract/test_hotspots.sh` and executed via `./run_tests.sh perf-hotspots`:
  - Three-size linear work gate (`600`, `1200`, `2400` groups) for acyclic diamonds, straight chains, and non-dense unsorted block IDs (`2 * mid <= 5 * small` and `2 * large <= 5 * mid`).
  - Functional parity tests for real LICM hoisting (canonical 2-block loop with non-dense unsorted block IDs) and IVSR strength reduction, verifying SSA validity and unchanged results.
- Serial 3-size O1 branch-heavy fixture comparison (`600`, `1200`, `2400` groups) verifying identical stdout and Mach-O `__TEXT,__text` hash vs pre-change `virc 2026.2.73`.
- Bit-exact self-host bootstrap + `./bin/vir-pass-check` + `sync_virc.py --check` + `check_noncanonical_vir_syntax.pl`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Block-map lookup differs from `mir_find_block_index` on duplicate/missing IDs | Low | High | Preserve first-match semantics (`if vals[slot] == 0`) and return `-1` on miss; test missing, duplicate, negative, and sparse unsorted IDs in probe. |
| Inner `arena:` accidentally freeing hoisted `MirInstr` | Low | High | Do not introduce an inner `arena:` around mutating loops; allocate `avec` map directly in caller's per-function arena. |

## 12. Rollback Strategy

Revert `compiler/src/ir/mir/opt/loops.vri` and `compiler/tests/mirLoopLookupProbe.vri` cleanly in isolation.

## 13. Exit Criteria

- [x] Deterministic 3-size work gate registered in `./run_tests.sh perf-hotspots` and passing on diamond, chain, and non-dense unsorted graphs.
- [x] Real LICM and IVSR loop transformations and no-loop cases verified with ordered successor handling and valid SSA.
- [x] O1 branch-heavy 3-size serial benchmarks and exact stdout / `__TEXT,__text` parity recorded.
- [x] Self-host bootstrap, `./bin/vir-pass-check`, `./paper validate`, and closure report accepted; 1 dedicated git commit created.

## 14. Related Papers

- `VIRC-ISS-0145`
- `VIRC-RPT-0160`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-15 | Created and approved plan for `VIRC-ISS-0145`. |
| 2026-12-15 | Marked `COMPLETED` with accepted closure report `VIRC-RPT-0160` (`virc 2026.2.74`). |
| 2026-12-15 | Linked VIRC-RPT-0160 |
