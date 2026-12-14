---
id: "STLB-PLN-0029"
type: "PLAN"
domain: "STLB"
title: "Remediate LRU cache module dependencies and borrow semantics"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "collections"
  - "lru"
  - "map"
  - "borrow-checker"
related:
  issues:
    - "STLB-ISS-0013"
  plans: []
  reports:
    - "STLB-RPT-0029"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "lru"
  - "collections"
  - "borrow-checker"
---

# STLB-PLN-0029 — Remediate LRU cache module dependencies and borrow semantics

## 1. Objective

Restore compilation and full runtime correctness for the registered standard library
module `collections.lru` (`stdlib/vir/collections/lru.vri`). The module previously
failed compiler analysis due to conflicting include/import directives, obsolete map
import references, and multiple borrow checker violations (`E5001: Use of moved value`)
caused by passing mutating cache references by value and moving `Option` values before unwrapping.

## 2. Source Issues

- `STLB-ISS-0013`: The LRU module imports obsolete map hash symbols (Status: OPEN).

## 3. Scope

### In Scope
- Canonical dependency resolution in `stdlib/vir/collections/lru.vri` (`include types`, `include option`, `include map`, `include vec`).
- Adoption of canonical `map_int()` constructor instead of obsolete hash function passing.
- Systematic conversion of all mutating LRU method signatures to `ref cache: LruCache`.
- Replacement of unsafe `is_some` / `option.unwrap` value moves with idiomatic pattern matching (`case opt`).
- Explicit public export surface for `LruCache` and all associated operations.
- Creation of contract test suite `tests/spec_gap_contract/test_stdlib_lru_contract.vri`.
- Multi-tier verification across optimization levels `-O0`, `-O1`, `-O2`, `-O3`.

### Out of Scope
- LRU cache formal API documentation paper (tracked separately under `STLB-ISS-0026`).

## 4. Current Architecture

`stdlib/vir/collections/lru.vri` implemented an $O(1)$ LRU cache using a hash map
(`Map`) for key-to-index lookup and a doubly-linked list of `_LruEntry` nodes
stored in a `Vec`. However:
1. It attempted to both `include` and `import` from `option`, `map`, and `vec`, violating `E2115`.
2. It imported `native_hash_i64` instead of using standard map constructors.
3. Functions modifying cache state took `cache: LruCache` by value, causing the compiler
   to treat `cache` as moved on the first helper call (`_lru_unlink`) and invalidating subsequent accesses.
4. Calling `is_none(opt)` followed by `option.unwrap(opt)` moved the `Option` struct on the predicate check.

## 5. Proposed Architecture

1. **Standard Inclusions**:
   Include standard library modules cleanly:
   `include types`, `include option`, `include map`, `include vec`.
2. **Standard Integer Map Initialization**:
   Use `index: map_int()` from `collections.map` for initializing and clearing key indexes.
3. **Reference-Based Cache Mutation**:
   All operations modifying cache state take `ref cache: LruCache`:
   `_lru_unlink`, `_lru_push_front`, `lru_get`, `lru_put`, `lru_remove`, `lru_clear`.
4. **Pattern-Matching Option Unwrapping**:
   Use `case opt` with `Option.Some(val)` and `_` arms to avoid premature moves of option values.
5. **Full Export Surface**:
   Publish `LruCache`, `lru_new`, `lru_get`, `lru_put`, `lru_remove`, `lru_contains`,
   `lru_len`, `lru_capacity`, `lru_is_empty`, `lru_clear`, `lru_peek`, and `lru_peek_lru`.

## 6. Design Decisions

- **In-place Entry Reuse on Eviction**: When capacity is reached, the evicted tail slot is
  reused in-place for the incoming key-value pair, maintaining constant memory overhead.
- **UFCS and Ref Semantics**: Methods take `ref cache: LruCache` to permit both direct calls
  and UFCS member calls without copying the cache record.

## 7. Implementation Plan

1. Remediate `stdlib/vir/collections/lru.vri`:
   - Replace conflicting headers with canonical `include` lines.
   - Refactor function signatures to use `ref cache: LruCache`.
   - Update `lru_get`, `lru_put`, `lru_remove`, `lru_contains`, `lru_peek` to pattern-match on `Option`.
   - Use `map_int()` in `lru_new` and `lru_clear`.
   - Add comprehensive `export` statement.
2. Author contract test `tests/spec_gap_contract/test_stdlib_lru_contract.vri`.
3. Validate compilation and execution across `-O0..-O3`.
4. Update VPS papers and validate registry.

## 8. Compatibility

- Fully preserves all existing function names and signatures.
- Call sites can pass mutable `var cache` without changes.

## 9. Migration

- No user migration required. Existing consumers gain working LRU caching.

## 10. Validation Plan

- `./bin/virc stdlib/vir/collections/lru.vri --check --json` passes with 0 diagnostics.
- Contract test passes 5/5 assertions across `-O0`, `-O1`, `-O2`, `-O3`.

## 11. Risks

- None. The changes adhere to active borrow checker and compiler semantics.

## 12. Rollback Strategy

- Revert `stdlib/vir/collections/lru.vri` via Git revision tracking if unforeseen regressions occur.

## 13. Exit Criteria

- [x] Zero diagnostics on `./bin/virc stdlib/vir/collections/lru.vri --check --json`.
- [x] All public exports accessible from external consumer.
- [x] Multi-tier build passes `-O0..-O3`.
- [x] Reciprocal paper links established and verified via `./paper validate`.

## 14. Related Papers

### Issues
- `STLB-ISS-0013`: The LRU module imports obsolete map hash symbols.

### Plans
- None.

### Reports
- `STLB-RPT-0029`: Verified remediation of LRU cache module dependencies and borrow semantics.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Authored STLB-PLN-0029 for LRU cache module remediation |
