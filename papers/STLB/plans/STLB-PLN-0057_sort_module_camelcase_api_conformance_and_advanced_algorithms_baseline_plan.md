---
id: "STLB-PLN-0057"
type: "PLAN"
domain: "STLB"
title: "Sort module camelCase API conformance and advanced algorithms baseline plan"
status: "COMPLETED"
created: "2026-11-28"
updated: "2026-11-28"
owners:
  - "stdlib"
components:
  - "sort"
  - "public-api"
  - "api-registry"
  - "algorithms"
  - "regression-tests"
related:
  issues:
    - "STLB-ISS-0067"
  plans: []
  reports:
    - "STLB-RPT-0057"
supersedes: null
superseded_by: null
tags:
  - "naming"
  - "camelCase"
  - "sorting"
  - "selection"
  - "documentation"
---

# STLB-PLN-0057 — Sort module camelCase API conformance and advanced algorithms baseline plan

## 1. Objective

Bring `stdlib/vir/sort/sort.vri`, its callers, tests, and `stdlib/registry/sort.md` into full `VIR-SPC-0020` camelCase/PascalCase conformance, deliver the complete advanced sorting and selection algorithm baseline specified in `STLB-ISS-0067`, verify every behavior against independent oracles and reproducible benchmarks, and document exact implemented invariants, complexity, memory, and edge contracts in `stdlib/registry/sort.md`.

## 2. Source Issues

- `STLB-ISS-0067` — Sort API naming conformance, advanced algorithms, and implementation registry documentation.

## 3. Scope

### In Scope
- Remove all public `snake_case` and `UPPER_SNAKE_CASE` exports from `stdlib/vir/sort/sort.vri` and replace with canonical `VIR-SPC-0020` names (`isSorted`, `binarySearch`, `bisectLeft`, `bisectRight`, `stableSort`, `insertionThreshold`).
- Implement and export the full baseline: `SortAlgorithm`, `SortOrder`, `SortStatus`, `EqualRange`, `insertionThreshold`, `sort`, `sortWith`, `sortOrder`, `stableSort`, `timSort`, `mergeSort`, `sortRange`, `sorted`, `sortedStable`, `sortedOrder`, `sortByKey`, `sortedByKey`, `radixSort`, `countingSort`, `bucketSort`, `bucketSortFloat`, `partialSort`, `nthElement`, `topKSmallest`, `topKLargest`, `isSorted`, `isSortedOrder`, `binarySearch`, `bisectLeft`, `bisectRight`, `equalRange`.
- Rewrite `stdlib/registry/sort.md` conforming to `SCHEMA.md` and `VIR-SPC-0020`.
- Register oracle-based regression contracts in `tests/stdlib_contract/manifest.tsv` (`./run_tests.sh 3`) and add reproducible benchmark `tests/bench/bench_sort.vri`.

### Out of Scope
- Parallel/SIMD/GPU/external-memory sorting and Unicode collation (`STLB-ISS-0067` §7).
- Compiler or language SPEC changes.

## 4. Current Architecture

Prior to this plan, `stdlib/vir/sort/sort.vri` exported `snake_case` and `UPPER_SNAKE_CASE` names (`is_sorted`, `binary_search`, `bisect_left`, `bisect_right`, `stable_sort`, `INSERTION_THRESHOLD`), lacked public TimSort, Radix, Counting, Bucket, selection, top-k, subrange, and copy-returning APIs, and diverged from `stdlib/registry/sort.md` which already claimed camelCase names as `stable`.

## 5. Proposed Architecture

Expose one unified, 100% camelCase/PascalCase `sort` module backed by typed enums (`SortAlgorithm`, `SortOrder`, `SortStatus`), `EqualRange`, comparison sorting engines (`Introsort`, `Quicksort`, `Heapsort`, `Insertion`, `Merge`, `TimSort`), distribution sorts (`radixSort`, `countingSort`, `bucketSort`, `bucketSortFloat`), selection/top-K (`nthElement`, `partialSort`, `topKSmallest`, `topKLargest`), and search bounds, documented in full in `stdlib/registry/sort.md`.

## 6. Design Decisions

### Decision 1 — Strict `VIR-SPC-0020` breaking rename without `snake_case` aliases

**Decision:** Remove all legacy `snake_case` and `UPPER_SNAKE_CASE` exports and document the breaking renames in `stdlib/registry/sort.md`'s `Migration map`.

**Rationale:** Directly satisfies `VIR-SPC-0020` and `STLB-ISS-0067` §7 forbidding duplicate `snake_case` aliases.

**Alternatives considered:** Retaining deprecated `snake_case` wrappers (rejected by `STLB-ISS-0067`).

**Trade-offs:** Callers using old names must update imports once; existing stdlib caller `bench.vri` (`import sort from sort`) is unaffected.

### Decision 2 — Explicit `SortStatus` for fallible range/domain/float contracts

**Decision:** Return `SortStatus` (`Ok`, `InvalidRange`, `OutOfBounds`, `RangeTooWide`, `InvalidBucketCount`, `AllocationFailed`, `InvalidInput`) from fallible entry points and guarantee zero input mutation on error.

**Rationale:** Eliminates silent clamping, overflow panics, or `NaN` corruption.

**Alternatives considered:** Panicking on invalid inputs or clamping silently.

**Trade-offs:** Callers inspect `SortStatus` for fallible operations while total comparison sorts remain void.

## 7. Implementation Plan

### Phase 1 — Core implementation (`stdlib/vir/sort/sort.vri`)
- files/modules: `stdlib/vir/sort/sort.vri`.
- changes: Implement all 31 canonical public symbols, algorithms, overflow guards, finite-float validation, and deterministic cleanup.
- dependencies: `collections.vec`, `option`, `types`.
- expected result: Zero diagnostics from `./bin/virc stdlib/vir/sort/sort.vri --check --json`.

### Phase 2 — Contract tests, benchmark & registry (`tests/`, `stdlib/registry/sort.md`)
- files/modules: `tests/spec_gap_contract/test_stdlib_sort_contract.vri`, `tests/spec_gap_contract/test_stdlib_sort_advanced_contract.vri`, `tests/stdlib_contract/manifest.tsv`, `tests/bench/bench_sort.vri`, `stdlib/registry/sort.md`.
- changes: Upgrade core test to actual output oracles, add comprehensive advanced oracle/stability/distribution/killer-fallback test, register both in `./run_tests.sh 3`, rewrite registry to `SCHEMA.md` + `VIR-SPC-0020`, and capture `-O3` benchmark timings.
- dependencies: Phase 1.
- expected result: All tests pass `-O0`..`-O3`, registry naming gate and `bin/vir-stdlib-check` pass, and `STLB-RPT-0057` records verified evidence.

## 8. Compatibility

- Breaking source rename for legacy `is_sorted`, `binary_search`, `bisect_left`, `bisect_right`, `stable_sort`, `INSERTION_THRESHOLD`; `sort` signature unchanged.
- No compiler ABI, parser, or LSP protocol impact.

## 9. Migration

Replace legacy imports according to `stdlib/registry/sort.md` `## Migration map` (`is_sorted` -> `isSorted`, `binary_search` -> `binarySearch`, `bisect_left` -> `bisectLeft`, `bisect_right` -> `bisectRight`, `stable_sort` -> `stableSort`, `INSERTION_THRESHOLD` -> `insertionThreshold`).

## 10. Validation Plan

- Execute `STD-SORT-001` and `STD-SORT-002` across `-O0`, `-O1`, `-O2`, `-O3` and via `./run_tests.sh 3`.
- Run `tests/bench/bench_sort.vri` at `-O3` across `n = 1,000` and `n = 10,000` and 5 distributions.
- Run `bash tests/test_registry_naming_gate.sh`, `./bin/vir-stdlib-check`, and `./paper registry --check && ./paper validate`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Temporary scratch buffer leaks on early/error exits | Low | Medium | Explicit cleanup on every return path in merge/TimSort/Radix/Counting/Bucket/key/search helpers |
| Eager `and`/`or` evaluation causing OOB `vec_get` | Medium | High | Guard all bounds checks with nested `if` statements rather than compound `and`/`or` |
| Untyped `vec_get of (float)` hiding `NaN` comparison | Medium | High | Annotate float reads explicitly (`: float`) and test `NaN` & `±Infinity` rejection |

## 12. Rollback Strategy

Revert `stdlib/vir/sort/sort.vri`, `stdlib/registry/sort.md`, and the sort test additions via git if regressions arise.

## 13. Exit Criteria

- All 12 acceptance criteria of `STLB-ISS-0067` verified with passing `-O0`..`-O3` contract tests, naming gate, conformance check, reproducible benchmark, and accepted `STLB-RPT-0057`.

## 14. Related Papers

- `STLB-ISS-0067`
- `STLB-RPT-0057`
- `STLB-ISS-0020`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-28 | Authored, approved, implemented, and completed plan for `STLB-ISS-0067`; linked `STLB-RPT-0057`. |
