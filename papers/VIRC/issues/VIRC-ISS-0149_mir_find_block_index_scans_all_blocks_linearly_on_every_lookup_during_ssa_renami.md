---
id: "VIRC-ISS-0149"
type: "ISSUE"
domain: "VIRC"
title: "mir_find_block_index scans all blocks linearly on every lookup during SSA renaming and optimization"
status: "CLOSED"
severity: "S3"
priority: "P2"
created: "2026-12-14"
updated: "2026-12-14"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
related:
  issues: []
  plans:
    - "VIRC-PLN-0127"
  reports:
    - "VIRC-RPT-0154"
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "mir"
---

# VIRC-ISS-0149 — mir_find_block_index scans all blocks linearly on every lookup during SSA renaming and optimization

## 1. Summary

Re-profiling `virc 2026.2.67` on a self-compile showed `mir_find_block_index` accounting for ~8% of inclusive samples (1,713 / 21,711) in the backend window because every call scanned `blocks` linearly from index `0`.

## 2. Context

`mir_find_block_index(blocks, block_id)` in `compiler/src/ir/mir/opt/context.vri` is called across 29 sites in `cfg.vri`, `snapshot.vri`, `target.vri`, `loops.vri`, `inlining.vri`, `loop_tiling_phase2.vri`, and `loop_vectorize.vri`.

## 3. Expected Behavior

Block lookup resolves in O(1) when `blocks[block_id].id == block_id` and O(log B) when blocks remain ordered by ascending id after unreachable-block removal, while preserving exact semantics for unsorted block lists.

## 4. Actual Behavior

Every lookup scanned `0 .. n_blocks - 1` linearly (`O(B)` per call, `O(B^2)` across CFG/snapshot loops).

## 5. Reproduction

`virc compiler/src/entry.vri -o out -O2` on `2026.2.67`, sampled with macOS `sample` across AST→MIR, MIR opts, and regalloc.

## 6. Evidence

- `CONFIRMED`: `mir_find_block_index` accounted for 834 self samples (4.6%) and 1,713 inclusive samples (~7.9%) in the backend sampling window.

## 7. Scope

### Affected
- `compiler/src/ir/mir/opt/context.vri` (`mir_find_block_index`).

### Not affected
- Block layout, block ID assignment, and optimization semantics.

## 8. Impact

MIR optimization latency on large functions; zero language-visible behavior change.

## 9. Preliminary Analysis

Because block IDs are unique within a function, probing `blocks[block_id]` first is exact on hit; probing via binary search on `mir_block_id(blocks[mid])` handles compacted ascending lists in `O(log B)`; falling back to the original linear scan guarantees 100% equivalence even if a pass ever reorders blocks out of ID order.

## 10. Acceptance Criteria

- [x] `mir_find_block_index` uses direct-slot O(1) probe + O(log B) binary-search probe + linear fallback.
- [x] Generated code is bit-identical (Stage 1 == Stage 2).
- [x] Targeted suites pass cleanly on promoted `virc 2026.2.68`.

## 11. Related Papers

- `VIRC-PLN-0127`
- `VIRC-RPT-0154`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-14 | Opened from `2026.2.67` backend profile, implemented, verified bit-exact, and closed. |
