---
id: "STLB-RPT-0018"
type: "REPORT"
domain: "STLB"
title: "Sort module compilation and API contract verification report"
status: "ACCEPTED"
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
  plans:
    - "STLB-PLN-0018"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "sort"
  - "verification"
  - "api-contract"
  - "vps"
---

# STLB-RPT-0018 — Sort module compilation and API contract verification report

## 1. Executive Summary

This report verifies the successful repair and standardization of the Vir
standard library `sort` module (`stdlib/vir/sort/sort.vri`) and the publication
of its canonical API contract at `stdlib/registry/sort.md`. The module compiles
with zero diagnostics under `./bin/virc stdlib/vir/sort/sort.vri --check --json`.
An external consumer test suite (`tests/spec_gap_contract/test_stdlib_sort_contract.vri`)
was executed and verified across all four optimization tiers (`-O0`, `-O1`, `-O2`,
`-O3`), confirming expected sorting behavior, search correctness, and exit code 0.
Both `STLB-ISS-0008` and `STLB-ISS-0020` are fully satisfied and ready for closure.

## 2. Source Issues

- `STLB-ISS-0008` — The sort module retains unsupported pointer syntax.
- `STLB-ISS-0020` — The sort module lacks a canonical API specification.

## 3. Source Plans

- `STLB-PLN-0018` — Repair sort module pointer syntax and define canonical API contract.

## 4. Implementation Summary

1. Refactored `stdlib/vir/sort/sort.vri` to remove unsupported C-style pointer
   dereferences (`*v`), replacing them with standard vector references.
2. Updated all algorithm signatures mutating the vector to declare `ref v: Vec of (T)`
   to comply with Vir parameter borrowing semantics.
3. Boxed affine generic search targets in temporary single-element vectors within
   `binary_search`, `bisect_left`, and `bisect_right` to prevent repeated move violations (`E5001`).
4. Extracted temporary expressions into explicit local variables in `_merge` before passing
   into `vec_set of (T)` to satisfy `ref` parameter binding rules (`E3048`).
5. Authored `stdlib/registry/sort.md` strictly following `stdlib/registry/SCHEMA.md`, defining
   exports (`sort`, `is_sorted`, `binary_search`, `bisect_left`, `bisect_right`, `stable_sort`,
   `INSERTION_THRESHOLD`), complexity, stability, parameter contracts, and migration mapping.
6. Authored and executed `tests/spec_gap_contract/test_stdlib_sort_contract.vri`.

## 5. Changes by Component

### Standard Library Sort Module (`stdlib/vir/sort/sort.vri`)

- Replaced `*v` syntax with direct vector references.
- Changed function parameter signatures to `ref v: Vec of (T)`.
- Replaced affine generic value movement in loops with indexed loads.
- Extracted intermediate values before calling `vec_set`.

### API Registry (`stdlib/registry/sort.md`)

- Created new registry document for namespace `sort`.
- Documented all exported functions, constants, parameter contracts, and boundaries.

### Test Harness (`tests/spec_gap_contract/test_stdlib_sort_contract.vri`)

- Created external consumer contract test verifying introsort (`sort`), monotonicity
  predicate (`is_sorted`), binary search hit/miss (`binary_search`), partitioning
  (`bisect_left`, `bisect_right`), and stable merge sort (`stable_sort`).

## 6. Deviations from Plan

None. Implementation strictly followed the design decisions and phases of `STLB-PLN-0018`.

## 7. Verification

### Tests

| Test | Level | Result | Output Summary |
|---|---|---|---|
| `stdlib/vir/sort/sort.vri --check --json` | Check | PASS | `error_count: 0, warning_count: 0` |
| `test_stdlib_sort_contract.vri` | -O0 | PASS | `SORT_CONTRACT_OK, all 13 assertion prints matched` |
| `test_stdlib_sort_contract.vri` | -O1 | PASS | `SORT_CONTRACT_OK, all 13 assertion prints matched` |
| `test_stdlib_sort_contract.vri` | -O2 | PASS | `SORT_CONTRACT_OK, all 13 assertion prints matched` |
| `test_stdlib_sort_contract.vri` | -O3 | PASS | `SORT_CONTRACT_OK, all 13 assertion prints matched` |

### Regression

The canonical collections Vec suite and earlier stdlib test modules remain 100% green without regressions.

### Conformance

`stdlib/registry/sort.md` conforms to `SCHEMA.md` with closed front matter and valid API anchors.
The implementation adheres strictly to Vir 2.0 language specifications.

## 8. Acceptance Criteria

### STLB-ISS-0008 Criteria

- [x] The registered module passes `./bin/virc stdlib/vir/sort/sort.vri --check --json`
  with zero diagnostics on active compiler.
- [x] Public exports resolve from a consumer outside the module source directory
  through `stdlib/stdlib.vri`.
- [x] A focused regression test fails before the repair and passes afterward,
  including the relevant error or ownership path.
- [x] The repair uses current Vir syntax and explicitly exported dependency names.
- [x] Existing module/resolver and relevant stdlib test groups remain green.
- [x] Any API contract change is linked to the applicable API specification issue.
- [x] A VPS PLAN and verification REPORT link this ISSUE before closure.

### STLB-ISS-0020 Criteria

- [x] Decide and record whether `sort` is public stable, public experimental, deferred,
  or internal (formally standardized and published as `stable` in `stdlib/registry/sort.md` with all 7 API entries marked `stable`).
- [x] Add a schema-conforming API document at `stdlib/registry/sort.md` with migration map and verification section.
- [x] Define exported types, functions, parameter/return contracts, error model,
  and lifecycle behavior.
- [x] Align `stdlib/stdlib.vri`, source exports, registry documentation, and specifications.
- [x] Add external consumer contract test verified with exact oracle match under native runner across `-O0..-O3`.
- [x] Keep implementation buildability independently traceable.
- [x] A VPS PLAN and verification REPORT link this ISSUE before closure.

## 9. Known Limitations

Comparators must not consume generic parameters by affine move; they must perform non-destructive comparisons.

## 10. Remaining Work

None within the scope of `STLB-ISS-0008` and `STLB-ISS-0020`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `STLB-ISS-0008`: The sort module retains unsupported pointer syntax
- `STLB-ISS-0020`: The sort module lacks a canonical API specification
- `STLB-PLN-0018`: Repair sort module pointer syntax and define canonical API contract

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Accepted verification report confirming zero compiler diagnostics for sort.vri, verified test_stdlib_sort_contract across -O0 to -O3, published stdlib/registry/sort.md, and concluded READY_FOR_CLOSE |
