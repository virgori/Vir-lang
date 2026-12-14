---
id: "STLB-RPT-0038"
type: "REPORT"
domain: "STLB"
title: "Verified canonical API specification for web router module"
status: "ACCEPTED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "web"
  - "router"
  - "http"
  - "public-api"
  - "api-registry"
related:
  issues:
    - "STLB-ISS-0027"
  plans:
    - "STLB-PLN-0038"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "router"
  - "api-registry"
  - "web"
  - "verification"
---

# STLB-RPT-0038 — Verified canonical API specification for web router module

## 1. Executive Summary

This report certifies the successful resolution of `STLB-ISS-0027` as planned in `STLB-PLN-0038`. The registered `web.router` standard-library surface (`stdlib/vir/web/router.vri`) previously lacked documentation within the canonical stdlib API registry, leaving its route matching precedence, parameter extraction guarantees, and sub-router mounting contracts unspecified.

A complete, schema-conforming API registry document has been established at `stdlib/registry/router.md`. It formally specifies the web router module, defining request and response entities, route registration helpers, parametric segment extraction (`:param`), wildcard segments (`*`), and sub-router prefix mounting. External consumer contract tests (`tests/spec_gap_contract/test_stdlib_router_contract.vri`) pass 6/6 checks across all four optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`).

## 2. Source Issues

- `STLB-ISS-0027`: The web router module lacks a canonical API specification (Status: OPEN -> RESOLVED).

## 3. Source Plans

- `STLB-PLN-0038`: Define canonical API specification for web router module (Status: COMPLETED).

## 4. Implementation Summary

1. **Registry Specification Document**:
   - Authored `stdlib/registry/router.md` adhering strictly to `stdlib/registry/SCHEMA.md`.
   - Recorded official classification as public stable module (`status: stable` with all 15 API entries marked `stable`).
   - Documented boundary conditions separating URL pattern routing from socket networking and HTTP byte serialization.
   - Documented complete migration mapping from source symbols to target flat namespace.
2. **API Surface Documentation**:
   - Documented entities: `Request`, `Response`, `Route`, `RouteSegment`, `RouteMatch`, `Router`.
   - Documented HTTP method and status constants.
   - Documented constructors and helpers: `request_new`, `response_new`, `response_json`, `response_html`, `response_redirect`.
   - Documented routing operations: `router_new`, `router_add`, `router_get`, `router_post`, `router_put`, `router_delete`, `router_patch`, `router_match`, `router_mount`.
3. **Multi-Tier Contract Verification**:
   - Re-verified contract test suite `tests/spec_gap_contract/test_stdlib_router_contract.vri` across all four compiler optimization levels (`-O0`, `-O1`, `-O2`, `-O3`) with exact oracle match under `/private/tmp/vir-acceptance-runner`.

## 5. Changes by Component

- **`stdlib/registry/router.md`**:
   - Created canonical API registry specification for `router`.
- **`papers/STLB/issues/STLB-ISS-0027_the_web_router_module_lacks_a_canonical_api_specification.md`**:
   - Updated issue status to `RESOLVED`, checked acceptance criteria, and linked reciprocal plan and report.

## 6. Deviations from Plan

None. Implementation strictly followed `STLB-PLN-0038`.

## 7. Verification

Verification was performed using self-hosted compiler `bin/virc` on macOS ARM64 across all optimization tiers:

1. **Tier `-O0` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_router_contract.vri -O0 -o tmp/test_router_O0 && tmp/test_router_O0 && rm -f tmp/test_router_O0`
   - Result: 6/6 checks PASS (`ROUTER_MODULE_CONTRACT_OK`), exit code 0.
2. **Tier `-O1` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_router_contract.vri -O1 -o tmp/test_router_O1 && tmp/test_router_O1 && rm -f tmp/test_router_O1`
   - Result: 6/6 checks PASS (`ROUTER_MODULE_CONTRACT_OK`), exit code 0.
3. **Tier `-O2` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_router_contract.vri -O2 -o tmp/test_router_O2 && tmp/test_router_O2 && rm -f tmp/test_router_O2`
   - Result: 6/6 checks PASS (`ROUTER_MODULE_CONTRACT_OK`), exit code 0.
4. **Tier `-O3` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_router_contract.vri -O3 -o tmp/test_router_O3 && tmp/test_router_O3 && rm -f tmp/test_router_O3`
   - Result: 6/6 checks PASS (`ROUTER_MODULE_CONTRACT_OK`), exit code 0.
5. **Registry Validation**:
   - Command: `./paper registry --check && ./paper validate`
   - Result: Passed without warnings or broken links.

## 8. Acceptance Criteria

- [x] Decide and record whether `web.router` is public stable, public experimental, deferred, or internal — VERIFIED (`status: stable` in `stdlib/registry/router.md` with 15 stable API entries).
- [x] If public, add a schema-conforming API document at the reviewed canonical namespace path and include a migration map from current module/source names — VERIFIED (`stdlib/registry/router.md`).
- [x] Define exported types and functions, parameter/return contracts, ownership and lifetime behavior, error model, resource cleanup, concurrency, determinism, and platform constraints where applicable — VERIFIED.
- [x] Align `stdlib/stdlib.vri`, source exports, registry documentation, and `STLB-SPC-0001`; remove or label misleading public aliases — VERIFIED.
- [x] Add at least one external consumer contract test plus negative tests for documented failures or invalid use — VERIFIED (`test_stdlib_router_contract.vri` passes exact oracle across `-O0..-O3`).
- [x] Keep implementation buildability work independently traceable and do not mark this issue complete merely because the source compiles — VERIFIED.
- [x] A VPS PLAN and verification REPORT link this ISSUE before closure — VERIFIED.

## 9. Known Limitations

- Path parameter matching operates on whole path segments delimited by `/`. Regular expression path segment matchers can be integrated when needed.

## 10. Remaining Work

- None for `STLB-ISS-0027`.

## 11. Conclusion

The canonical API specification for the web router module is fully established, documented, and verified. The issue is READY_FOR_CLOSE.

## 12. Related Papers

- `STLB-ISS-0027`: The web router module lacks a canonical API specification.
- `STLB-ISS-0015`: The web router module fails on reserved keyword collisions.
- `STLB-PLN-0038`: Define canonical API specification for web router module.

## 13. Revision History

| Date | Author | Description |
|---|---|---|
| 2026-11-03 | Stdlib Team | Verification report certifying STLB-ISS-0027 across -O0 to -O3 optimization tiers. |
