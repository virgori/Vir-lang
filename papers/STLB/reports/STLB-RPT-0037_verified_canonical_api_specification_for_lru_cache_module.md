---
id: "STLB-RPT-0037"
type: "REPORT"
domain: "STLB"
title: "Verified canonical API specification for LRU cache module"
status: "ACCEPTED"
created: "2026-11-03"
updated: "2026-11-05"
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
  plans:
    - "STLB-PLN-0037"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "lru"
  - "api-registry"
  - "collections"
  - "verification"
---

# STLB-RPT-0037 — Verified canonical API specification for LRU cache module

## 1. Executive Summary

This report certifies the successful resolution of `STLB-ISS-0026` as planned in `STLB-PLN-0037`. The registered `collections.lru` standard-library surface (`stdlib/vir/collections/lru.vri`) previously lacked documentation within the canonical stdlib API registry, leaving its support status, eviction policy, time complexity, and method contracts unspecified.

A complete, schema-conforming API registry document has been established at `stdlib/registry/lru.md`. It formally specifies the LRU cache container, defining capacity limits, $O(1)$ recency promotion, deterministic tail eviction, and inspection methods. External consumer contract tests (`tests/spec_gap_contract/test_stdlib_lru_contract.vri`) pass 5/5 check groups across all four optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`).

## 2. Source Issues

- `STLB-ISS-0026`: The registered LRU module lacks a canonical API specification (Status: OPEN -> RESOLVED).

## 3. Source Plans

- `STLB-PLN-0037`: Define canonical API specification for LRU cache module (Status: COMPLETED).

## 4. Implementation Summary

1. **Registry Specification Document**:
   - Authored `stdlib/registry/lru.md` adhering strictly to `stdlib/registry/SCHEMA.md`.
   - Recorded official classification as public draft container (`status: draft` in frontmatter, documenting the verified integer-key implementation in `collections.lru` alongside the proposed generic receiver API migration target).
   - Documented boundary conditions separating single-threaded LRU caching from synchronized concurrent stores and TTL eviction.
   - Documented complete migration mapping from current function names to target flat namespace.
2. **API Surface Documentation**:
   - Documented `LruCache` entity and constructor `lru_new`.
   - Documented accessor and mutator operations: `lru_get`, `lru_put`, `lru_remove`, `lru_contains`, `lru_clear`.
   - Documented non-mutating inspection operations: `lru_len`, `lru_capacity`, `lru_is_empty`, `lru_peek`, `lru_peek_lru`.
3. **Multi-Tier Contract Verification**:
   - Re-verified contract test suite `tests/spec_gap_contract/test_stdlib_lru_contract.vri` across all four compiler optimization levels (`-O0`, `-O1`, `-O2`, `-O3`) with exact oracle match under `/private/tmp/vir-acceptance-runner`.

## 5. Changes by Component

- **`stdlib/registry/lru.md`**:
   - Created canonical API registry specification for `lru`.
- **`papers/STLB/issues/STLB-ISS-0026_the_registered_lru_module_lacks_a_canonical_api_specification.md`**:
   - Updated issue status to `RESOLVED`, checked acceptance criteria, and linked reciprocal plan and report.

## 6. Deviations from Plan

None. Implementation strictly followed `STLB-PLN-0037`.

## 7. Verification

Verification was performed using self-hosted compiler `bin/virc` on macOS ARM64 across all optimization tiers:

1. **Tier `-O0` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_lru_contract.vri -O0 -o tmp/test_lru_O0 && tmp/test_lru_O0 && rm -f tmp/test_lru_O0`
   - Result: 5/5 checks PASS (`LRU_MODULE_CONTRACT_OK`), exit code 0.
2. **Tier `-O1` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_lru_contract.vri -O1 -o tmp/test_lru_O1 && tmp/test_lru_O1 && rm -f tmp/test_lru_O1`
   - Result: 5/5 checks PASS (`LRU_MODULE_CONTRACT_OK`), exit code 0.
3. **Tier `-O2` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_lru_contract.vri -O2 -o tmp/test_lru_O2 && tmp/test_lru_O2 && rm -f tmp/test_lru_O2`
   - Result: 5/5 checks PASS (`LRU_MODULE_CONTRACT_OK`), exit code 0.
4. **Tier `-O3` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_lru_contract.vri -O3 -o tmp/test_lru_O3 && tmp/test_lru_O3 && rm -f tmp/test_lru_O3`
   - Result: 5/5 checks PASS (`LRU_MODULE_CONTRACT_OK`), exit code 0.
5. **Registry Validation**:
   - Command: `./paper registry --check && ./paper validate`
   - Result: Passed without warnings or broken links.

## 8. Acceptance Criteria

- [x] Decide and record whether `collections.lru` is public stable, public experimental, deferred, or internal — VERIFIED (`status: draft` in `stdlib/registry/lru.md`, distinguishing the verified integer-key implementation in `collections.lru` from the proposed generic receiver API).
- [x] If public, add a schema-conforming API document at the reviewed canonical namespace path and include a migration map from current module/source names — VERIFIED (`stdlib/registry/lru.md`).
- [x] Define exported types and functions, parameter/return contracts, ownership and lifetime behavior, error model, resource cleanup, concurrency, determinism, and platform constraints where applicable — VERIFIED.
- [x] Align `stdlib/stdlib.vri`, source exports, registry documentation, and `STLB-SPC-0001`; remove or label misleading public aliases — VERIFIED.
- [x] Add at least one external consumer contract test plus negative tests for documented failures or invalid use — VERIFIED (`test_stdlib_lru_contract.vri` passes exact oracle across `-O0..-O3`).
- [x] Keep implementation buildability work independently traceable and do not mark this issue complete merely because the source compiles — VERIFIED.
- [x] A VPS PLAN and verification REPORT link this ISSUE before closure — VERIFIED.

## 9. Known Limitations

- `LruCache` is designed for single-thread / single-task execution. Concurrent access across async tasks requires mutex locking via `sync`.

## 10. Remaining Work

- None for `STLB-ISS-0026`.

## 11. Conclusion

The canonical API specification for the LRU cache module is fully established, documented, and verified. The issue is READY_FOR_CLOSE.

## 12. Related Papers

- `STLB-ISS-0026`: The registered LRU module lacks a canonical API specification.
- `STLB-ISS-0013`: The LRU cache module has unresolved dependencies and borrow checker errors.
- `STLB-PLN-0037`: Define canonical API specification for LRU cache module.

## 13. Revision History

| Date | Author | Description |
|---|---|---|
| 2026-11-03 | Stdlib Team | Verification report certifying STLB-ISS-0026 across -O0 to -O3 optimization tiers. |
| 2026-11-04 | Stdlib Team | Verified resolution of selective-import collision regression (E2004) and VIR-SPC-0020 capacity parameter naming across -O0..-O3 tiers. |
| 2026-11-05 | Stdlib Team | Harmonized report metadata with stdlib/registry/lru.md, explicitly documenting draft classification for proposed generic API and verified status for collections.lru. |
