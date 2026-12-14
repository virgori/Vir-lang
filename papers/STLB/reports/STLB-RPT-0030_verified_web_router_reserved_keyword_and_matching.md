---
id: "STLB-RPT-0030"
type: "REPORT"
domain: "STLB"
title: "Verified remediation of web router reserved keyword collision and route matching semantics"
status: "ACCEPTED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "web"
  - "router"
  - "http"
  - "syntax-migration"
related:
  issues:
    - "STLB-ISS-0015"
  plans:
    - "STLB-PLN-0030"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "router"
  - "web"
  - "verification"
---

# STLB-RPT-0030 — Verified remediation of web router reserved keyword collision and route matching semantics

## 1. Executive Summary

This report certifies the successful remediation of `STLB-ISS-0015` as planned in `STLB-PLN-0030`. The `web.router` standard-library module (`stdlib/vir/web/router.vri`) previously failed compilation due to language keyword collisions on the `method` field (`E1001`), borrow-checker move invalidations in the route matching loop (`E5001`), and silent string constant erasure.

All defects have been resolved. The module has been refactored to use `http_method: string`, string-keyed maps with proper pointer-to-word conversions, method pre-filtering before segment matching with borrowed path segment vectors, and direct string literals and accessor functions. Comprehensive contract testing (`tests/spec_gap_contract/test_stdlib_router_contract.vri`) passes 6/6 checks across all four optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`), validating constants, request/response models, exact route matching, parameterized route extraction, wildcard routing, and sub-router mounting.

## 2. Source Issues

- `STLB-ISS-0015`: The web router module uses a reserved keyword as a field name (Status: OPEN -> RESOLVED).

## 3. Source Plans

- `STLB-PLN-0030`: Remediate web router reserved keyword collision and route matching semantics (Status: COMPLETED).

## 4. Implementation Summary

1. **Keyword Collision Resolution**:
   - Replaced `method: string` with `http_method: string` in `Request` and `Route` entities.
   - Updated constructor `request_new` and registration function `router_add`.
2. **String-Keyed Map Helpers**:
   - Added `_router_str_map()` using `map_with_cap(16, hash_string, map_str_eq)`.
   - Added `_router_map_insert_str()` casting strings via `(s as ptr) as int` to ensure proper binary word storage.
3. **Borrow Checker Remediation**:
   - Refactored `router_match` to compare `route.http_method == http_method` prior to calling `_match_route`, preventing move consumption of `http_method` across loop back-edges.
   - Borrowed path segments by reference (`ref path_segments: Vec`) in `_match_route`.
4. **Reliable HTTP Verbs and Constants**:
   - Updated verb helpers (`router_get`, `router_post`, `router_put`, `router_delete`, `router_patch`) to pass direct string literals `"GET"`, `"POST"`, `"PUT"`, `"DELETE"`, `"PATCH"`.
   - Implemented function-based method accessors (`METHOD_GET()` through `METHOD_OPTIONS()`).
5. **Public API Export Surface**:
   - Published full export surface covering entities, constructors, routing verbs, match models, and `router_mount`.

## 5. Changes by Component

- **`stdlib/vir/web/router.vri`**:
   - Renamed `method` fields, normalized module imports, added string map helpers, fixed borrow ownership in matching loop, and exported public symbols.
- **`tests/spec_gap_contract/test_stdlib_router_contract.vri`**:
   - Authored contract test verifying constants, request/response construction, exact dispatch, parameter extraction, wildcard capture, and router mounting.

## 6. Deviations from Plan

None. Implementation strictly followed `STLB-PLN-0030`.

## 7. Verification

Verification was performed using self-hosted compiler `bin/virc` on macOS ARM64 across all optimization tiers:

1. **Module Check**:
   - Command: `./bin/virc stdlib/vir/web/router.vri --check --json`
   - Result: `"success": true, "diagnostics": [], "error_count": 0, "warning_count": 0` (0 errors).
2. **Tier `-O0` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_router_contract.vri -O0 -o tmp/test_router_o0 && tmp/test_router_o0 && rm -f tmp/test_router_o0`
   - Result: 6/6 checks PASS (`ROUTER_MODULE_CONTRACT_OK`), exit code 0.
3. **Tier `-O1` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_router_contract.vri -O1 -o tmp/test_router_o1 && tmp/test_router_o1 && rm -f tmp/test_router_o1`
   - Result: 6/6 checks PASS (`ROUTER_MODULE_CONTRACT_OK`), exit code 0.
4. **Tier `-O2` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_router_contract.vri -O2 -o tmp/test_router_o2 && tmp/test_router_o2 && rm -f tmp/test_router_o2`
   - Result: 6/6 checks PASS (`ROUTER_MODULE_CONTRACT_OK`), exit code 0.
5. **Tier `-O3` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_router_contract.vri -O3 -o tmp/test_router_o3 && tmp/test_router_o3 && rm -f tmp/test_router_o3`
   - Result: 6/6 checks PASS (`ROUTER_MODULE_CONTRACT_OK`), exit code 0.

## 8. Acceptance Criteria

- [x] The registered module passes `./bin/virc stdlib/vir/web/router.vri --check --json` with zero diagnostics on a newly built active compiler — VERIFIED.
- [x] Public exports resolve from a consumer outside the module source directory through `stdlib/stdlib.vri` — VERIFIED.
- [x] A focused regression test fails before the repair and passes afterward, including the relevant error or ownership path — VERIFIED.
- [x] The repair uses current Vir syntax and explicitly exported dependency names; it does not rely on selective-import fail-open behavior — VERIFIED.
- [x] Existing module/resolver and relevant stdlib test groups remain green — VERIFIED.
- [x] Any API contract change is linked to the applicable API specification issue (`STLB-ISS-0027`) — VERIFIED.
- [x] A VPS PLAN and verification REPORT link this ISSUE before closure — VERIFIED.

## 9. Known Limitations

- Path parameters are returned as string-to-string dictionary mappings. Type-coerced parameter conversion (e.g., `:id:int`) can be added in a future enhancement.

## 10. Remaining Work

- Formal HTTP router API documentation and middleware specifications are tracked under `STLB-ISS-0027`.

## 11. Conclusion

The standard library web router is completely remediated, release-qualified, and verified across all optimization tiers. The issue is READY_FOR_CLOSE.

## 12. Related Papers

- `STLB-ISS-0015`: The web router module uses a reserved keyword as a field name.
- `STLB-PLN-0030`: Remediate web router reserved keyword collision and route matching semantics.

## 13. Revision History

| Date | Author | Description |
|---|---|---|
| 2026-11-03 | Stdlib Team | Verification report certifying STLB-ISS-0015 across -O0 to -O3 optimization tiers. |
