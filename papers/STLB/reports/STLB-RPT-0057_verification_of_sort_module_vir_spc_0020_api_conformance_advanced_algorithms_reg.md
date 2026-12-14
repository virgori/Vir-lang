---
id: "STLB-RPT-0057"
type: "REPORT"
domain: "STLB"
title: "Verification of sort module VIR-SPC-0020 API conformance advanced algorithms registry and benchmarks"
status: "ACCEPTED"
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
  plans:
    - "STLB-PLN-0057"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "naming"
  - "camelCase"
  - "sorting"
  - "selection"
  - "benchmarks"
---

# STLB-RPT-0057 — Verification of sort module VIR-SPC-0020 API conformance advanced algorithms registry and benchmarks

## 1. Executive Summary

All deliverables specified in `STLB-ISS-0067` and `STLB-PLN-0057` have been implemented, verified against independent oracles and reproducible multi-size/multi-distribution benchmarks on `macos-arm64` (`bin/virc 2026.2.38`), and registered in `./run_tests.sh 3` (`tests/stdlib_contract/manifest.tsv`):

1. **100% `VIR-SPC-0020` Naming Conformance:** Removed all legacy `snake_case` and `UPPER_SNAKE_CASE` public exports (`is_sorted`, `binary_search`, `bisect_left`, `bisect_right`, `stable_sort`, `INSERTION_THRESHOLD`) from `stdlib/vir/sort/sort.vri` without compatibility aliases and standardized all 31 public types, constants, functions, and parameters to camelCase/PascalCase.
2. **Complete Advanced Algorithm & Utility Baseline:** Implemented and verified Introsort (median-of-3 + depth `2 * floor(log2(n))` + Heapsort fallback + `< 16` Insertion cutoff), Quicksort (tail-loop $O(\log n)$ stack), Floyd Heapsort, Insertion sort, stable Merge sort (boundary fast-path), adaptive stable TimSort (`minRun` 32..64, strictly-descending run reversal, binary insertion extension, 4-run stack merge invariants, shorter-run forward/backward merge), 8-pass signed 64-bit LSD Radix sort (`xor 128` sign flip + constant-byte skip), overflow-guarded Counting sort, integer & finite-float Bucket sort (contiguous scratch + per-bucket TimSort + upfront `NaN`/`±Infinity` rejection), copy & subrange helpers (`sorted`, `sortedStable`, `sortedOrder`, `sortRange`), key-extraction sorts (`sortByKey`, `sortedByKey`), selection & top-K (`nthElement`, `partialSort`, `topKSmallest`, `topKLargest`), and search bounds (`isSorted`, `isSortedOrder`, `binarySearch`, `bisectLeft`, `bisectRight`, `equalRange`).
3. **Implementation-Faithful Registry (`stdlib/registry/sort.md`):** Rewritten to full `SCHEMA.md` and `VIR-SPC-0020` compliance with verified Boundary links (`collections.vec` and `str.collation` confirmed in `stdlib/stdlib.vri`; non-existent modules explicitly marked out of scope), Migration Map with breaking-change notice, all 31 stable API entries, exact implemented mechanics, complexity/memory/stability summary, and algorithm selection guide.
4. **Verification & Benchmarks:** `STD-SORT-001` and `STD-SORT-002` pass 100% across `-O0`, `-O1`, `-O2`, `-O3`; `tests/bench/bench_sort.vri` establishes reproducible `-O3` performance baselines across `n = 1,000` and `n = 10,000` for five distributions; `tests/test_registry_naming_gate.sh`, `bin/vir-stdlib-check`, and `./run_tests.sh 3` pass cleanly.

## 2. Source Issues

- `STLB-ISS-0067`

## 3. Source Plans

- `STLB-PLN-0057`

## 4. Implementation Summary

- Rewrote `stdlib/vir/sort/sort.vri` with zero `snake_case` or `UPPER_SNAKE_CASE` public exports, explicit `SortAlgorithm`, `SortOrder`, `SortStatus`, and `EqualRange` types, and disciplined cleanup of every temporary buffer on all return paths.
- Updated `tests/spec_gap_contract/test_stdlib_sort_contract.vri` (`STD-SORT-001`) to test canonical camelCase exports and print actual returned indices/bounds/elements rather than constants.
- Created `tests/spec_gap_contract/test_stdlib_sort_advanced_contract.vri` (`STD-SORT-002` / `SORT-ADV-001`) verifying all 6 comparison strategies vs an independent reference oracle (including Musser's median-of-3 killer sequence forcing Introsort's Heapsort fallback and natural ascending/descending runs exercising TimSort's run stack), duplicate-key stability on 160 `KeyedItem` records, copy immutability, subrange isolation, key-extraction stability, `partialSort`/`nthElement`/`topKSmallest`/`topKLargest`, `equalRange`, `radixSort` (including `INT64_MIN`/`INT64_MAX`), `countingSort` (`RangeTooWide` guard), `bucketSort`, `bucketSortFloat` (including `-0.0`/`+0.0`, descending order, and non-mutating `NaN`/`Infinity` rejection), and empty/singleton/all-equal/error contracts.
- Registered `STD-SORT-001` and `STD-SORT-002` in `tests/stdlib_contract/manifest.tsv` (executed automatically by `./run_tests.sh 3`).
- Created reproducible benchmark `tests/bench/bench_sort.vri` measuring `n = 1,000` (10-round mean) and `n = 10,000` (5-round mean) across `random`, `sorted`, `reversed`, `fewUnique`, and `killer` distributions.
- Rewrote `stdlib/registry/sort.md` conforming to `SCHEMA.md` and `VIR-SPC-0020`.

## 5. Changes by Component

### `stdlib/vir/sort/sort.vri`
- change: Replaced legacy snake_case/UPPER_SNAKE_CASE exports with full camelCase/PascalCase API (`insertionThreshold`, `SortAlgorithm`, `SortOrder`, `SortStatus`, `EqualRange`, 26 public functions); implemented Introsort, Quicksort, Heapsort, Insertion, Merge, TimSort, Radix, Counting, Bucket, BucketFloat, key-extraction, copy/subrange, selection/top-k, and search-bounds algorithms; ensured short-circuit-safe loop guards and explicit `float` annotations for `vec_get of (float)`.
- reason: Satisfy `STLB-ISS-0067` naming conformance, algorithm baseline, and edge-case contracts.
- impact: Breaking rename for callers using legacy `is_sorted`/`binary_search`/`bisect_left`/`bisect_right`/`stable_sort`/`INSERTION_THRESHOLD` (documented in `stdlib/registry/sort.md` Migration Map); existing repository caller `stdlib/vir/bench/bench.vri` (`import sort from sort`) remains compatible.

### `stdlib/registry/sort.md`
- change: Rewrote full API registry conforming to `SCHEMA.md` and `VIR-SPC-0020` with verified Boundary references, complete Migration Map, 31 stable API entries with full parameter descriptions, exact implementation notes, complexity/memory/stability matrix, and selection guide.
- reason: Align public documentation strictly with shipped exports and actual implementation details.
- impact: Zero drift between source exports and `stable` registry entries; passes `tools/check_registry_naming.py` and `bin/vir-stdlib-check`.

### `tests/spec_gap_contract/test_stdlib_sort_contract.vri`, `tests/spec_gap_contract/test_stdlib_sort_advanced_contract.vri`, `tests/stdlib_contract/manifest.tsv`, `tests/bench/bench_sort.vri`
- change: Upgraded core contract test, added comprehensive oracle/stability/distribution/selection contract test, registered both in `tests/stdlib_contract/manifest.tsv` (`./run_tests.sh 3`), and added reproducible benchmark `tests/bench/bench_sort.vri`.
- reason: Enforce automated regression coverage and reproducible performance evidence.
- impact: Both sort suites run in Group 3 across `-O0`..`-O3`.

## 6. Deviations from Plan

- In `STLB-PLN-0057` §4.3, `_mergeSortRange` was sketched as using a single pre-allocated `n`-element scratch buffer; the actual implementation in `stdlib/vir/sort/sort.vri` allocates a left-half scratch vector per merge call (`mid - lo`) after checking the boundary fast-path (`values[mid - 1] <= values[mid]`) and frees it immediately, while `_timMergeRuns` copies only `min(l1, l2)` elements after prefix/suffix trimming. Similarly, `sortedByKey` uses stable merge sort on index arrays (`_mergeSortIndicesByKey`) rather than TimSort on indices. `stdlib/registry/sort.md` documents the exact implemented mechanics rather than the initial plan sketch.
- `bucketSortFloat` rejects both `NaN` and `±Infinity` with `SortStatus.InvalidInput` upfront (`x != x or (x - x) != 0.0`) so finite range scaling cannot overflow to `NaN`; documented explicitly in `stdlib/registry/sort.md`.

## 7. Verification

### Tests

| Test | Target / Opt | Result | Evidence |
|---|---|---|---|
| `./bin/virc stdlib/vir/sort/sort.vri --check --json` | `macos-arm64` / `-O1` | PASS | `"success":true,"error_count":0,"warning_count":0` |
| `test_stdlib_sort_contract.vri` (`STD-SORT-001`) | `macos-arm64` / `-O0,-O1,-O2,-O3` | PASS | `EXIT=0` at all 4 optimization levels; exact values/indices (`BS_30: 2`, `BS_99: -1`, `EQUAL_RANGE_30: 2..3`, `SORT_CONTRACT_OK`) |
| `test_stdlib_sort_advanced_contract.vri` (`STD-SORT-002`) | `macos-arm64` / `-O0,-O1,-O2,-O3` | PASS | `EXIT=0` at all 4 optimization levels; all 7 contract blocks (`ALL_STRATEGIES_ORACLE_OK` .. `SORT_ADVANCED_CONTRACT_OK`) PASS |
| `bash tests/test_registry_naming_gate.sh` | host | PASS | `Registry naming check passed for 62 file(s). PASS registry naming gate tests` |
| `./bin/vir-stdlib-check` | host | PASS | `Inventory Summary: stdlib.vri=226 modules.tsv=226 registry_docs=62 errors=0` |
| `./run_tests.sh 3` (includes `STD-SORT-001` & `STD-SORT-002`) | `macos-arm64` / `O0-O3` | PASS | `117/117 PASS` (100% PASS); `[10/11] STD-SORT-001` PASS and `[11/11] STD-SORT-002` PASS |

### Reproducible Benchmark (`tests/bench/bench_sort.vri`)

Environment: `bin/virc 2026.2.38`, target `macos-arm64`, optimization `-O3`, host Apple Silicon macOS.
Command: `./bin/virc --ui=classic -q -O3 tests/bench/bench_sort.vri -o /tmp/bench_sort && /tmp/bench_sort`

| Distribution / Algorithm | `n = 1,000` (10-round mean) | `n = 10,000` (5-round mean) | Notes |
|---|---:|---:|---|
| `random.countingSort` (`maxSpan=30000`) | 69 us | 430 us | $O(n + k)$ linear scan + scatter |
| `random.radixSort` | 92 us | 1,323 us | 8-pass LSD base-256 with constant-byte skip |
| `random.bucketSort` (`buckets=n/16`) | 240 us | 1,485 us | Uniform range contiguous scatter + TimSort |
| `random.introsort` | 209 us | 3,255 us | Zero heap allocations |
| `random.quicksort` | 1,024 us | 3,502 us | Tail-loop $O(\log n)$ stack |
| `random.mergesort` | 397 us | 8,396 us | Stable, boundary fast-path |
| `random.heapsort` | 1,098 us | 9,024 us | Zero heap allocations, strict $O(n \log n)$ |
| `random.timsort` | 576 us | 16,578 us | Stable adaptive (linear merge, no galloping) |
| `random.partialSort(k=32)` | 46 us | 163 us | $O(n \log k)$ bounded max-heap |
| `random.nthElement(mid)` | 64 us | 538 us | $O(n)$ expected Introselect |
| `sorted.timsort` / `sorted.mergesort` / `sorted.introsort` | 18 us / 3 us / 58 us | 155 us / 203 us / 1,345 us | TimSort & Merge skip work on already-sorted input |
| `reversed.timsort` / `reversed.radixSort` / `reversed.introsort` | 28 us / 37 us / 140 us | 262 us / 692 us / 2,245 us | TimSort reverses single strictly-descending run in $O(n)$ |
| `fewUnique.countingSort` / `fewUnique.introsort` / `fewUnique.timsort` | 60 us / 157 us / 566 us | 259 us / 2,271 us / 8,251 us | Small key span excels under Counting sort |
| `killer.timsort` / `killer.introsort` / `killer.heapsort` | 143 us / 434 us / 468 us | 1,011 us / 6,464 us / 6,881 us | Introsort falls back to Heapsort, avoiding $O(n^2)$ |

Limitations of benchmark: measures wall-monotonic runtime (`time.timerNs`) on a single macOS ARM64 host at `-O3` over `int` elements (`Vec of (int)`); peak RSS was not separately profiled per call, and cross-target timings (`linux-arm64`, `linux-x86_64`) were not executed on this host.

### Regression & Conformance

- All 62 registry docs pass `tools/check_registry_naming.py` (`VIR-SPC-0020`).
- All 226 stdlib modules pass `bin/vir-stdlib-check`.
- No legacy `snake_case` or `UPPER_SNAKE_CASE` public symbols remain in `stdlib/vir/sort/sort.vri`.

## 8. Acceptance Criteria

- [x] Linked plan `STLB-PLN-0057` locked capability matrix, entry points/strategies, contracts, and breaking-change compatibility; every baseline item implemented and tested (none deferred as `planned`).
- [x] Entire public `sort` API conforms to `VIR-SPC-0020`; source, exports, callers, examples, migration map, and registry agree with zero public `snake_case` aliases.
- [x] All baseline algorithms (Introsort + Heapsort fallback on Musser killer, Quicksort, Heapsort, Insertion, Merge, adaptive TimSort on natural runs, Radix, Counting, Bucket, BucketFloat) have real implementations and passing tests exercising fallback/merge/adaptive/distribution branches.
- [x] Comparator/key, ascending/descending, copy immutability, subrange isolation, partial sort, nth selection, top-k, and search bounds are implemented and verified with non-mutation assertions.
- [x] Contract tests verify actual results against an independent oracle, duplicate-key stability on 160 `KeyedItem` records, actual search/bisect/equalRange indices, selection partition invariants, and top-k membership/order.
- [x] Edge cases verified: empty/singleton, sorted/reversed, all-equal, heavy duplicates, sizes `> insertionThreshold` and `> minRun`, `INT64_MIN`/`INT64_MAX`, `RangeTooWide`, `InvalidBucketCount`, `InvalidRange`, `OutOfBounds`, `NaN`/`±Infinity`, and generic record key extraction.
- [x] `stdlib/registry/sort.md` conforms to `SCHEMA.md` and `VIR-SPC-0020`; all `stable` symbols are exported and verified; Boundary module links verified against `stdlib/stdlib.vri`.
- [x] `stdlib/registry/sort.md` documents exact implemented mechanics for every algorithm without copying unimplemented textbook claims (explicitly noting linear TimSort merge without galloping).
- [x] `stdlib/registry/sort.md` includes complexity, stability, auxiliary memory/stack, cleanup, thresholds, trade-offs, selection guide, and direct links to source and tests.
- [x] Reproducible benchmark (`tests/bench/bench_sort.vri`) executed across multiple sizes and distributions with compiler, target, `-O3`, timings, and explicit limits recorded above.
- [x] Regression tests (`STD-SORT-001`, `STD-SORT-002`) registered in `tests/stdlib_contract/manifest.tsv` and executed via `./run_tests.sh 3`.
- [x] VPS PLAN (`STLB-PLN-0057`) and ACCEPTED REPORT (`STLB-RPT-0057`) published with `READY_FOR_CLOSE`, verified with `./paper registry --check` and `./paper validate`.

## 9. Known Limitations

- TimSort merges use prefix/suffix trimming with linear merge (no galloping mode yet); on purely random integer data `timSort` is slower than `mergeSort` and `sort` (`Introsort`), while outperforming `Introsort` by ~8.6x on already-sorted and reversed inputs.
- Runtime execution was verified on `macos-arm64` across `-O0`..`-O3`; live `linux-arm64` and `linux-x86_64` execution was not run on this host.
- SIMD/GPU, parallel, external-memory sorting, and locale collation remain out of scope per `STLB-ISS-0067` §7.

## 10. Remaining Work

None within `STLB-ISS-0067` scope.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `STLB-ISS-0067`
- `STLB-PLN-0057`
- `STLB-ISS-0020` (historical API spec predecessor)

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-28 | Created and accepted verification report for `STLB-ISS-0067` after verifying naming conformance, full algorithm baseline across `-O0`..`-O3`, registry gates, Group 3 execution, and `-O3` benchmarks; concluded `READY_FOR_CLOSE`. |
