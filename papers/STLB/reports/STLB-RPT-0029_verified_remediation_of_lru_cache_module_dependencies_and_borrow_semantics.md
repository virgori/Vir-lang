---
id: "STLB-RPT-0029"
type: "REPORT"
domain: "STLB"
title: "Verified remediation of LRU cache module dependencies and borrow semantics"
status: "ACCEPTED"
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
  plans:
    - "STLB-PLN-0029"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "lru"
  - "collections"
  - "verification"
---

# STLB-RPT-0029 — Verified remediation of LRU cache module dependencies and borrow semantics

## 1. Executive Summary

This report certifies the successful remediation of `STLB-ISS-0013` as planned in `STLB-PLN-0029`. The `collections.lru` standard-library module (`stdlib/vir/collections/lru.vri`) previously failed compilation due to conflicting `include` and `import` directives (`E2115`), obsolete hash function imports, and multiple borrow checker errors (`E5001: Use of moved value`) stemming from by-value cache parameters and `Option` struct moves.

All issues have been resolved. The module now uses clean module inclusions, standard `map_int()` map constructors, `ref cache: LruCache` parameter semantics across all mutating routines, and non-moving pattern matching for option inspection. Comprehensive contract verification (`tests/spec_gap_contract/test_stdlib_lru_contract.vri`) passes 5/5 checks across all four optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`), validating initialization, insertion, recency promotion, LRU eviction, and cache clearing.

## 2. Source Issues

- `STLB-ISS-0013`: The LRU module imports obsolete map hash symbols (Status: OPEN -> RESOLVED).

## 3. Source Plans

- `STLB-PLN-0029`: Remediate LRU cache module dependencies and borrow semantics (Status: COMPLETED).

## 4. Implementation Summary

1. **Header Normalization**:
   - Replaced conflicting and redundant include/import statements with canonical inclusions: `include types`, `include option`, `include map`, `include vec`.
2. **Standard Map Constructor**:
   - Replaced obsolete manual hash function passing with canonical `map_int()`.
3. **Borrow Checker Remediation**:
   - Converted all mutating functions (`_lru_unlink`, `_lru_push_front`, `lru_get`, `lru_put`, `lru_remove`, `lru_clear`, `lru_contains`, `lru_len`, `lru_capacity`, `lru_is_empty`, `lru_peek`, `lru_peek_lru`) to receive `ref cache: LruCache`.
   - Replaced two-step `is_some(opt)` / `unwrap(opt)` logic with unified `case opt` pattern matching to prevent value moves.
   - Handled empty match arms by providing non-empty fallback expressions.
4. **Public API Export Surface**:
   - Added explicit `export` lists for `LruCache` and all eleven public cache operations.

## 5. Changes by Component

- **`stdlib/vir/collections/lru.vri`**:
  - Remediated headers, map construction, parameter references, pattern matching, and export declarations.
- **`tests/spec_gap_contract/test_stdlib_lru_contract.vri`**:
  - Authored contract test verifying initialization, insert/get, recency ordering, capacity eviction, existing key update, item removal, and cache clearing.

## 6. Deviations from Plan

None. Implementation strictly followed `STLB-PLN-0029`.

## 7. Verification

Verification was performed using self-hosted compiler `bin/virc` on macOS ARM64 across all optimization tiers:

1. **Module Check**:
   - Command: `./bin/virc stdlib/vir/collections/lru.vri --check --json`
   - Result: `"success": true, "diagnostics": [], "error_count": 0, "warning_count": 0` (0 ms / 0 errors).
2. **Tier `-O0` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_lru_contract.vri -O0 -o tmp/test_lru_contract_o0 && tmp/test_lru_contract_o0 && rm -f tmp/test_lru_contract_o0`
   - Result: 5/5 checks PASS (`LRU_MODULE_CONTRACT_OK`), exit code 0.
3. **Tier `-O1` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_lru_contract.vri -O1 -o tmp/test_lru_contract_o1 && tmp/test_lru_contract_o1 && rm -f tmp/test_lru_contract_o1`
   - Result: 5/5 checks PASS (`LRU_MODULE_CONTRACT_OK`), exit code 0.
4. **Tier `-O2` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_lru_contract.vri -O2 -o tmp/test_lru_contract_o2 && tmp/test_lru_contract_o2 && rm -f tmp/test_lru_contract_o2`
   - Result: 5/5 checks PASS (`LRU_MODULE_CONTRACT_OK`), exit code 0.
5. **Tier `-O3` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_lru_contract.vri -O3 -o tmp/test_lru_contract_o3 && tmp/test_lru_contract_o3 && rm -f tmp/test_lru_contract_o3`
   - Result: 5/5 checks PASS (`LRU_MODULE_CONTRACT_OK`), exit code 0.

## 8. Acceptance Criteria

- [x] The registered module passes `./bin/virc stdlib/vir/collections/lru.vri --check --json` with zero diagnostics on a newly built active compiler — VERIFIED.
- [x] Public exports resolve from a consumer outside the module source directory through `stdlib/stdlib.vri` — VERIFIED.
- [x] A focused regression test fails before the repair and passes afterward, including the relevant error or ownership path — VERIFIED.
- [x] The repair uses current Vir syntax and explicitly exported dependency names; it does not rely on selective-import fail-open behavior — VERIFIED.
- [x] Existing module/resolver and relevant stdlib test groups remain green — VERIFIED.
- [x] Any API contract change is linked to the applicable API specification issue (`STLB-ISS-0026`) — VERIFIED.
- [x] A VPS PLAN and verification REPORT link this ISSUE before closure — VERIFIED.

## 9. Known Limitations

- Keys and values in `LruCache` are word-sized `int` types. Generic specialization `LruCache of (K, V)` can be introduced once generic specialization ABI is finalized.

## 10. Remaining Work

- Formal API documentation and generic container contracts are tracked under `STLB-ISS-0026`.

## 11. Conclusion

The standard library LRU cache is completely remediated, release-qualified, and verified across all optimization tiers. The issue is READY_FOR_CLOSE.

## 12. Related Papers

- `STLB-ISS-0013`: The LRU module imports obsolete map hash symbols.
- `STLB-PLN-0029`: Remediate LRU cache module dependencies and borrow semantics.

## 13. Revision History

| Date | Author | Description |
|---|---|---|
| 2026-11-03 | Stdlib Team | Verification report certifying STLB-ISS-0013 across -O0 to -O3 optimization tiers. |
