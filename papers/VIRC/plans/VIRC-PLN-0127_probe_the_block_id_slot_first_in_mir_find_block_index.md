---
id: "VIRC-PLN-0127"
type: "PLAN"
domain: "VIRC"
title: "Probe the block-id slot first in mir_find_block_index"
status: "COMPLETED"
created: "2026-12-14"
updated: "2026-12-14"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
related:
  issues:
    - "VIRC-ISS-0149"
  plans: []
  reports:
    - "VIRC-RPT-0154"
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "mir"
---

# VIRC-PLN-0127 — Probe the block-id slot first in mir_find_block_index

## 1. Objective

Eliminate unnecessary O(B) linear block scans in `mir_find_block_index` without introducing mutable cache state or changing output for any block ordering.

## 2. Source Issues

- `VIRC-ISS-0149`

## 3. Scope

### In Scope
- `compiler/src/ir/mir/opt/context.vri` (`mir_find_block_index`).

### Out of Scope
- Rewriting `lirExtendCfgIntervals` dataflow or codegen/link phases.

## 4. Current Architecture

`mir_find_block_index` linearly scans `0 .. n_blocks - 1` on every call.

## 5. Proposed Architecture

Stateless 3-stage lookup in `mir_find_block_index`:
1. O(1) direct-slot probe: if `0 <= block_id < n_blocks` and `mir_block_id(blocks[block_id]) == block_id`, return `block_id`.
2. O(log B) binary-search probe: handles compacted lists after unreachable-block deletion where remaining blocks stay sorted by ascending ID.
3. O(B) linear fallback: preserves exact behavior if blocks are out of ascending order or `block_id` is absent.

## 6. Design Decisions

### Decision 1

**Decision:** Use stateless direct + binary-search probing with linear fallback instead of a global hash cache.

**Rationale:** `blocks` vectors are mutated in place across CFG passes; a stateless lookup cannot go stale, allocates zero memory, and is provably equivalent on every possible input.

**Alternatives considered:** Global map keyed by `(blocks, block_id)` — rejected due to in-place mutation invalidation risk.

**Trade-offs:** Missing `block_id` still falls back to a linear scan, which is rare in valid MIR.

## 7. Implementation Plan

### Phase 1
- `compiler/src/ir/mir/opt/context.vri`: update `mir_find_block_index`.
- Bump internal version (`2026.2.68`), sync `compiler/generated/virc.vri`, verify Stage 1 == Stage 2 bit-exact, promote, rebuild `vir-lsp` & `viron`, run verification suites.

## 8. Compatibility

No language, ABI, serialized format, or LSP changes.

## 9. Migration

No migration required.

## 10. Validation Plan

Stage 1 (`2026.2.67`) vs Stage 2 (`2026.2.68`) raw SHA-256 bit-exact comparison, timed self-compile comparison, Groups 30/10/9, `module-resolver-test`, and `lsp-completion`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Out-of-order block IDs miss binary search | Low | Low | Exact linear scan fallback preserves 100% identical return value. |

## 12. Rollback Strategy

Revert the edit in `compiler/src/ir/mir/opt/context.vri`.

## 13. Exit Criteria

- [x] implementation completed;
- [x] bit-exact Stage 1 == Stage 2 verified;
- [x] verification suites pass;
- [x] report generated and issue closed.

## 14. Related Papers

- `VIRC-ISS-0149`
- `VIRC-RPT-0154`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-14 | Initial plan implemented and completed. |
