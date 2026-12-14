---
id: "STLB-PLN-0018"
type: "PLAN"
domain: "STLB"
title: "Repair sort module pointer syntax and define canonical API contract"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "sort"
  - "collections"
  - "syntax-migration"
  - "public-api"
  - "api-registry"
related:
  issues:
    - "STLB-ISS-0008"
    - "STLB-ISS-0020"
  plans: []
  reports:
    - "STLB-RPT-0018"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "sort"
  - "api-contract"
  - "vps"
---

# STLB-PLN-0018 — Repair sort module pointer syntax and define canonical API contract

## 1. Objective

Restore buildability and semantic conformance to the registered standard library
`sort` module (`stdlib/vir/sort/sort.vri`) by eliminating unsupported legacy pointer
syntax (`*v`), updating vector parameter passing to reference semantics (`ref v: Vec of (T)`),
ensuring loop target durability against affine moves, and authoring a canonical API specification
in `stdlib/registry/sort.md` to resolve `STLB-ISS-0008` and `STLB-ISS-0020`.

## 2. Source Issues

- `STLB-ISS-0008` — The sort module retains unsupported pointer syntax (P1/S2).
- `STLB-ISS-0020` — The sort module lacks a canonical API specification (P1/S4).

## 3. Scope

### In Scope

- eliminate unsupported C-style pointer dereferences (`*v`) in `stdlib/vir/sort/sort.vri`;
- update all vector mutating functions to use `ref v: Vec of (T)`;
- box loop search targets (`target: T`) in single-element vectors in `binary_search`, `bisect_left`,
  and `bisect_right` to uphold Vir affine move semantics;
- extract temporary results into local bindings before passing to `ref` parameters in `_merge`;
- establish schema-conforming API registry contract at `stdlib/registry/sort.md`;
- create external consumer contract test `tests/spec_gap_contract/test_stdlib_sort_contract.vri`.

### Out of Scope

- modifying compiler code generation or parser semantics;
- altering vector memory layout in `collections.vec`;
- Unicode collation or natural sorting (reserved for `str.collation`).

## 4. Current Architecture

`stdlib/stdlib.vri:108` registers `sort = sort/sort.vri`. The source implementation retained
unsupported pointer dereference syntax (`*v`) resulting in `E1004` compiler failures.
Furthermore, mutating functions accepted `in v: Vec of (T)` rather than `ref v: Vec of (T)`,
search loops repeatedly moved affine generic `target: T` values (`E5001`), and no canonical
specification existed at `stdlib/registry/sort.md`.

## 5. Proposed Architecture

`sort` provides generic in-place sorting and search primitives operating over `Vec of (T)`.
It exports `sort` (introsort: quicksort + heapsort fallback + insertion sort for $\le 16$),
`stable_sort` (merge sort with insertion sort optimization), `is_sorted` (verification predicate),
`binary_search` (returns `Option of (int)`), `bisect_left`, `bisect_right`, and `INSERTION_THRESHOLD`.
The module is documented in `stdlib/registry/sort.md` conforming to `SCHEMA.md`.

## 6. Design Decisions

### Decision 1 — Vector reference passing for in-place algorithms

**Decision:** Define all mutating and non-mutating algorithms over `ref v: Vec of (T)`.

**Rationale:** Vir 2.0 enforces explicit parameter borrowing contracts (§14). Mutating in-place
algorithms must receive vectors by `ref` rather than value or unsupported pointer dereferencing.

### Decision 2 — Affine target preservation in search loops

**Decision:** Box `target: T` in a temporary 1-element vector `t_box` during binary search and bisect.

**Rationale:** Generic values of type `T` are treated as affine by Vir type checking. Passing
`target` to comparator calls inside `when ... loop` consumes the value on the first iteration,
triggering `E5001: Use of moved value`. A 1-element vector permits repeated reads via `vec_get`.

## 7. Implementation Plan

### Phase 1 — Implementation repair

- files/modules: `stdlib/vir/sort/sort.vri`;
- changes: replace `*v` with `v`, mark vector parameters `ref v: Vec of (T)`, isolate intermediate
  values in `_merge`, box affine search targets in `binary_search` and `bisect`;
- dependencies: active `./bin/virc`;
- expected result: `./bin/virc stdlib/vir/sort/sort.vri --check --json` passes with 0 diagnostics.

### Phase 2 — API registry specification

- files/modules: `stdlib/registry/sort.md`;
- changes: author schema-conforming specification defining exported symbols, complexity,
  stability, parameter contracts, and migration mapping;
- dependencies: `stdlib/registry/SCHEMA.md`;
- expected result: complete and valid API specification.

### Phase 3 — Verification and VPS closure

- files/modules: `tests/spec_gap_contract/test_stdlib_sort_contract.vri`, `STLB-RPT-0018`;
- changes: execute consumer test across `-O0`, `-O1`, `-O2`, `-O3`, validate paper registry,
  and update linked issues;
- dependencies: `./paper registry --write`, `./paper validate`;
- expected result: 100% green verification, 0 paper validation errors.

## 8. Compatibility

- Retains canonical algorithm names: `sort`, `is_sorted`, `binary_search`, `bisect_left`,
  `bisect_right`, `stable_sort`, and constant `INSERTION_THRESHOLD`.
- Fully compatible with `collections.vec.Vec of (T)`.

## 9. Migration

Callers pass `ref v` directly without manual pointer dereferencing. Comparator functions
continue to accept `(T, T) -> int`.

## 10. Validation Plan

- Verify module check: `./bin/virc stdlib/vir/sort/sort.vri --check --json` exits 0 with 0 diagnostics.
- Verify consumer contract execution: `tests/spec_gap_contract/test_stdlib_sort_contract.vri`
  at `-O0`, `-O1`, `-O2`, `-O3`.
- Verify VPS integrity: `./paper registry --write && ./paper validate`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Comparator moves affine values | Medium | Medium | Test with primitive types (`int`); document comparator contract requiring non-destructive comparisons |
| Merge sort temporary allocation failure | Low | High | Merge sort allocates temporary buffer sized to left partition; guarded by standard allocator |

## 12. Rollback Strategy

Revert changes to `stdlib/vir/sort/sort.vri` and remove `stdlib/registry/sort.md`.
Leave issues `STLB-ISS-0008` and `STLB-ISS-0020` in `OPEN` status.

## 13. Exit Criteria

- [x] `stdlib/vir/sort/sort.vri` compiles with zero diagnostics under `./bin/virc --check --json`.
- [x] `stdlib/registry/sort.md` authored according to `SCHEMA.md`.
- [x] External consumer contract test passes across `-O0`, `-O1`, `-O2`, and `-O3`.
- [x] `STLB-RPT-0018` accepted with conclusion `READY_FOR_CLOSE`.
- [x] VPS validation succeeds with 0 errors.

## 14. Related Papers

- `STLB-ISS-0008`: The sort module retains unsupported pointer syntax
- `STLB-ISS-0020`: The sort module lacks a canonical API specification
- `STLB-RPT-0018`: Sort module compilation and API contract verification report

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Authored and completed plan resolving STLB-ISS-0008 and STLB-ISS-0020 with verified sort module implementation and canonical API registry |
