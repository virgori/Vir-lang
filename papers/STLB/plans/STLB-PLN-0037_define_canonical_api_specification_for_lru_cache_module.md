---
id: "STLB-PLN-0037"
type: "PLAN"
domain: "STLB"
title: "Define canonical API specification for LRU cache module"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "collections"
  - "lru"
  - "public-api"
  - "api-registry"
related:
  issues:
    - "STLB-ISS-0026"
  plans: []
  reports:
    - "STLB-RPT-0037"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "lru"
  - "api-registry"
  - "collections"
---

# STLB-PLN-0037 — Define canonical API specification for LRU cache module

## 1. Objective

Establish an authoritative, schema-conforming standard library API specification for the
LRU cache module (`collections.lru` at `stdlib/vir/collections/lru.vri`) in `stdlib/registry/lru.md`,
documenting its generic data structures, recency semantics, eviction policy, inspection operations,
and memory safety contracts to resolve `STLB-ISS-0026`.

## 2. Source Issues

- `STLB-ISS-0026`: The registered LRU module lacks a canonical API specification (Status: OPEN).

## 3. Scope

### In Scope
- Authoring a schema-conforming API registry document `stdlib/registry/lru.md` adhering to `stdlib/registry/SCHEMA.md`.
- Classification of `collections.lru` as public experimental container (`status: draft`).
- Documenting `LruCache` entity and all operations (`lru_new`, `lru_get`, `lru_put`, `lru_remove`, `lru_contains`, `lru_len`, `lru_capacity`, `lru_is_empty`, `lru_clear`, `lru_peek`, `lru_peek_lru`).
- Documenting recency update rules on `get` and `put`, eviction of least recently accessed entry on capacity overflow, and non-mutating `peek` operations.
- Verification of external consumer contract test `tests/spec_gap_contract/test_stdlib_lru_contract.vri` across `-O0..-O3`.
- Linking reciprocal VPS papers and updating registry.

### Out of Scope
- Concurrent / multi-threaded synchronized wrapper (belongs in `sync` module).
- TTL-based time expiration eviction (tracked under separate caching features).

## 4. Current Architecture

`stdlib/vir/collections/lru.vri` was remediated under `STLB-PLN-0029` and `STLB-RPT-0029` to eliminate borrow checker conflicts and missing dependencies. While registered in `stdlib/stdlib.vri:228`, the module lacked an entry in `stdlib/registry/`, leaving its public status, eviction invariants, and method contracts unspecified.

## 5. Proposed Architecture

1. **Registry Document (`stdlib/registry/lru.md`)**:
   Author the specification matching `SCHEMA.md` with:
   - Frontmatter defining module `lru`, display title `LRU Cache`, source `collections.lru`, and `status: draft`.
   - Boundary table defining pure in-memory cache operations versus concurrent or persisted stores.
   - Comprehensive migration map from free functions to canonical names.
   - Detailed symbol specifications describing time complexity, recency modifications, and return types.
2. **Multi-Tier Contract Testing**:
   Utilize `tests/spec_gap_contract/test_stdlib_lru_contract.vri` verifying initialization, insertion, lookup, recency promotion, capacity eviction, and element clearing across `-O0..-O3`.

## 6. Design Decisions

- **Deterministic Eviction Invariant**: Accessing an item with `lru_get` or updating it with `lru_put` moves it to the head (MRU). New insertions when `len == capacity` strictly evict the item at the tail (LRU).
- **Non-Mutating Peeking**: `lru_peek` and `lru_peek_lru` inspect cache contents without mutating order, allowing cache state diagnostics.

## 7. Implementation Plan

1. Author `stdlib/registry/lru.md` conforming to `SCHEMA.md`.
2. Verify contract test `tests/spec_gap_contract/test_stdlib_lru_contract.vri` across `-O0`, `-O1`, `-O2`, `-O3`.
3. Author verification report `STLB-RPT-0037`.
4. Update `STLB-ISS-0026` status to `RESOLVED`.
5. Validate paper registry with `./paper registry --write && ./paper validate`.

## 8. Compatibility

- Fully backward-compatible. Preserves all exports and signatures in `collections.lru`.

## 9. Migration

- External consumers continue importing from `collections.lru`. Future flat namespace `lru` will provide identical bindings.

## 10. Validation Plan

- `./paper registry --check` and `./paper validate` pass without schema or broken link errors.
- Contract test passes 5/5 check groups across all four optimization tiers.

## 11. Risks

- None. Documentation update reflecting existing verified source code.

## 12. Rollback Strategy

- Revert `stdlib/registry/lru.md` via Git revision tracking if changes are rejected.

## 13. Exit Criteria

- [x] Canonical registry specification `stdlib/registry/lru.md` created.
- [x] Recency and eviction invariants formally defined.
- [x] External consumer contract tests pass across `-O0..-O3`.
- [x] Reciprocal paper links verified via `./paper validate`.

## 14. Related Papers

### Issues
- `STLB-ISS-0026`: The registered LRU module lacks a canonical API specification.
- `STLB-ISS-0013`: The LRU cache module has unresolved dependencies and borrow checker errors.

### Plans
- None.

### Reports
- `STLB-RPT-0037`: Verified canonical API specification for LRU cache module.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Authored STLB-PLN-0037 for LRU cache canonical API specification |
