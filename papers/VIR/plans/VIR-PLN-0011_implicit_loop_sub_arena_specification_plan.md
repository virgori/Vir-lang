---
id: "VIR-PLN-0011"
type: "PLAN"
domain: "VIR"
title: "Implicit loop sub-arena specification and watermark lifecycle plan"
status: "COMPLETED"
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
    - "VIR-PLN-0015"
  reports:
    - "VIR-RPT-0011"
supersedes: null
superseded_by: null
tags:
  - "arena"
  - "loops"
  - "watermark"
  - "spec-conformance"
---

# VIR-PLN-0011 — Implicit loop sub-arena specification and watermark lifecycle plan

## 1. Objective

Specify and normatively document the implicit per-iteration sub-arena watermark mechanism and escape preservation rules for `when ... loop` and `loop` constructs in `VIR-SPC-0017` and `VIR-SPC-0018` §4.6.1, formalizing the compiler's existing AST-to-MIR implementation (`compiler/src/lower/ast_to_mir/stmt_control/loops.vri`) and contract tests (`tests/memory_contract/`).

## 2. Source Issues

- `VIR-ISS-0022`: Clarify implicit sub-arena lifecycle watermark reset and escape preservation for when and loop constructs.

## 3. Scope

### In Scope

- `papers/VIR/specs/VIR-SPC-0017_language_specification_english.md`:
  - Add §4.6.1 documenting implicit loop sub-arenas, local allocation detection (`scan_has_local_arena_alloc`), watermark capture/reset (`MIR_MEM_MARK` / `MIR_MEM_RESET`), and escape preservation.
- `papers/VIR/specs/VIR-SPC-0018_language_specification_vietnamese.md`:
  - Add corresponding §4.6.1 in Vietnamese.
- Registry registration and `./paper validate` verification.

### Out of Scope

- Modifying the compiler lowering passes (already implemented and passing memory contract tests).

## 4. Current Architecture

The language specifications previously only detailed explicit `arena:` blocks in §4.6 without normatively defining the implicit per-iteration watermark mechanism that provides flat $O(1)$ RSS for loops.

## 5. Proposed Architecture

Document §4.6.1 as a first-class language specification section defining both non-escaping watermark resets ($O(1)$ reclamation per iteration) and escape preservation (suppressing watermark resets when loop-carried state is detected).

## 6. Design Decisions

- Maintain clear distinction between implicit loop sub-arenas (automatic, unbounded capacity, watermark rewind) and explicit `arena:` blocks (lexical boundary, optional capacity parameter, full graph promotion).
- Accurately describe compiler scan heuristics.

## 7. Implementation Plan

1. Author §4.6.1 in `VIR-SPC-0017`.
2. Author §4.6.1 in `VIR-SPC-0018`.
3. Validate against compiler contracts in `tests/memory_contract/`.
4. Produce `VIR-RPT-0011` and close `VIR-ISS-0022`.

## 8. Compatibility

Fully compatible. Documents existing compiler behavior with zero syntax or runtime changes.

## 9. Migration

No developer migration required.

## 10. Validation Plan

- Verify `./paper validate` passes cleanly.
- Verify `tests/memory_contract/` loop arena contracts pass.

## 11. Risks

Low risk. Documentation and specification formalization only.

## 12. Rollback Strategy

Revert specification paper edits via git if issues arise.

## 13. Exit Criteria

- §4.6.1 is present in both English and Vietnamese specifications.
- `VIR-ISS-0022` acceptance criteria verified.
- `VIR-RPT-0011` accepted.

## 14. Related Papers

### Issues

- `VIR-ISS-0022`

### Plans

- None

### Reports

- `VIR-RPT-0011`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-11 | Completed plan for implicit loop sub-arena specification |
| 2026-11-12 | Linked VIR-PLN-0015 |
