---
id: "VIR-PLN-0010"
type: "PLAN"
domain: "VIR"
title: "Memory architecture specification reconciliation plan"
status: "COMPLETED"
created: "2026-11-11"
updated: "2026-11-12"
owners:
  - "language-spec"
  - "memory-management"
components:
  - "specification"
  - "memory-architecture"
  - "escape-analysis"
related:
  issues:
    - "VIR-ISS-0021"
  plans:
    - "VIR-PLN-0015"
  reports:
    - "VIR-RPT-0010"
supersedes: null
superseded_by: null
tags:
  - "arena"
  - "escape-analysis"
  - "spec-conformance"
  - "memory-architecture"
---

# VIR-PLN-0010 — Memory architecture specification reconciliation plan

## 1. Objective

Resolve the normative architectural contradiction documented in `VIR-ISS-0021` by aligning Section 4.8.5 of `VIR-SPC-0017` (Language Specification English) and `VIR-SPC-0018` (Language Specification Vietnamese) with Section 4.5 ("Memory Architecture") and `VIR-SPC-0005` (Memory Management Specification). Reconcile the 3-Tier Escape Analysis table and associated code examples to reflect Vir's true zero-GC, zero-RC architecture governed by compile-time borrow checking and caller/parent arena promotion.

## 2. Source Issues

- `VIR-ISS-0021`: Memory architecture in Section 4.5 contradicts Bacon-Rajan ARC in Section 4.8.5 of VIR-SPC-0017.

## 3. Scope

### In Scope

- `papers/VIR/specs/VIR-SPC-0017_language_specification_english.md`:
  - Update Tier-3 compiler pass inventory line 345 from speculative Bacon-Rajan ARC to Linear Sub-Arena Watermark Reset & Stack/Caller Promotion.
  - Update Section 4.8.5 Level 2 (`GlobalEscape`) allocation target from "Thread-Safe Heap ARC / Bacon–Rajan ARC" to "Parent/Caller Arena or Heap Allocation" with compile-time drop insertion.
  - Update accompanying code example comment.
- `papers/VIR/specs/VIR-SPC-0018_language_specification_vietnamese.md`:
  - Corresponding updates to Vietnamese terminology in lines 342, 889, and 906.
- Paper validation and registry linkage under VPS Paper Standard.

### Out of Scope

- Compiler implementation code changes (the compiler and runtime already implement linear bump arenas, watermark resets, and TLSF without Bacon-Rajan ARC).

## 4. Current Architecture

Section 4.5 of `VIR-SPC-0017` repudiates runtime reference counting, stating Vir uses Stack, Arena, and Static regions with compile-time borrow checking and scope resets. Conversely, §4.8.5 retained speculative references to "Thread-Safe Heap ARC" and "Bacon–Rajan ARC".

## 5. Proposed Architecture

Replace all references to Bacon-Rajan ARC in §4.8.5 and Tier-3 pass lists with linear sub-arena watermark resets and parent/caller arena promotion. Objects escaping local scopes are placed in enclosing arenas or long-lived heap blocks governed by compile-time ownership and drop insertion.

## 6. Design Decisions

- Eliminate speculative ARC terminology entirely from active specifications.
- Maintain exact consistency with `VIR-SPC-0005` (Memory Management) and actual self-hosted compiler behavior.

## 7. Implementation Plan

1. Audit and replace Bacon-Rajan ARC references in `VIR-SPC-0017` and `VIR-SPC-0018`.
2. Verify all references across specifications match the zero-GC / zero-RC model.
3. Validate registry and paper links with `./paper validate`.

## 8. Compatibility

Fully compatible. No breaking changes to Vir source code or binary interfaces. Restores specification alignment with existing compiler implementation.

## 9. Migration

No code migration required; this is a pure specification reconciliation conforming to existing implementation.

## 10. Validation Plan

- Verify `./paper validate` passes with zero errors.
- Confirm grep for "Bacon" in active specifications yields zero results.

## 11. Risks

Low risk. Documentation and specification update only.

## 12. Rollback Strategy

Git revert of specification paper edits if unexpected cross-reference issues arise.

## 13. Exit Criteria

- Section 4.8.5 in `VIR-SPC-0017` and `VIR-SPC-0018` is reconciled.
- `./paper validate` reports clean status.
- `VIR-RPT-0010` is produced and accepted.

## 14. Related Papers

### Issues

- `VIR-ISS-0021`

### Plans

- None

### Reports

- `VIR-RPT-0010`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-11 | Completed plan for memory architecture specification reconciliation |
| 2026-11-12 | Linked VIR-PLN-0015 |
