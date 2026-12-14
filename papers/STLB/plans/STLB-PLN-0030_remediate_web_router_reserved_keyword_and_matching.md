---
id: "STLB-PLN-0030"
type: "PLAN"
domain: "STLB"
title: "Remediate web router reserved keyword collision and route matching semantics"
status: "COMPLETED"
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
  plans: []
  reports:
    - "STLB-RPT-0030"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "router"
  - "web"
  - "reserved-keyword"
  - "borrow-checker"
---

# STLB-PLN-0030 — Remediate web router reserved keyword collision and route matching semantics

## 1. Objective

Restore compilation, module integrity, and multi-tier runtime execution for the registered
standard library HTTP router module `web.router` (`stdlib/vir/web/router.vri`). The module
previously failed with parser error `E1001` due to using the language keyword `method` as an
entity field name in `Request` and `Route`, failed with `E5001` borrow-checker errors in the
dispatch loop, and suffered constant evaluation silent erasure for string HTTP methods.

## 2. Source Issues

- `STLB-ISS-0015`: The web router module uses a reserved keyword as a field name (Status: OPEN).

## 3. Scope

### In Scope
- Refactor the reserved keyword `method` to `http_method: string` across `Request`, `Route`, and constructor functions in `stdlib/vir/web/router.vri`.
- Normalization of module imports (`types`, `option`, `vec`, `map`, `string.legacy`).
- Creation of string-keyed map constructor and insertion helpers with string pointer word casting (`(s as ptr) as int`).
- Remediation of borrow checker move errors in `router_match` by evaluating method equality before route segment matching and passing path segment vectors by reference (`ref path_segments: Vec`).
- Elimination of silent constant string erasure by implementing `METHOD_GET()` through `METHOD_OPTIONS()` accessor functions and passing direct literals in HTTP verbs (`router_get`, `router_post`, `router_put`, `router_delete`, `router_patch`).
- Authoring of comprehensive contract test `tests/spec_gap_contract/test_stdlib_router_contract.vri`.
- Multi-tier validation across optimization levels `-O0`, `-O1`, `-O2`, and `-O3`.

### Out of Scope
- Formal API specification documentation paper for `web.router` (tracked separately under `STLB-ISS-0027`).

## 4. Current Architecture

`stdlib/vir/web/router.vri` implemented an HTTP request dispatcher supporting exact routes,
parameter extraction (`:param`), wildcard paths (`*`), route groups, and sub-router mounting.
However:
1. `method` was used as a field name in `Request` and `Route`. Because `method` is a reserved
   language keyword for entity member definitions (`TokType.MethodKw`), the parser aborted with `E1001`.
2. Map insertion expected integer word keys and values, while route parameters and headers were strings,
   causing semantic type mismatch errors when storing string metadata.
3. The route matching loop in `router_match` moved the owned `http_method` parameter into `_match_route`
   on the first iteration, triggering `E5001: Use of moved value` on subsequent loop iterations.
4. Constants defined with `const METHOD_GET: string = "GET"` were evaluated via `eval_const_expr` which
   only handles numeric types, returning `0` and breaking route registration.

## 5. Proposed Architecture

1. **Identifier Modernization**:
   Rename all field names and function parameters from `method` to `http_method: string`, aligning
   with canonical conventions in `stdlib/vir/protocol/http_types.vri`.
2. **String-Keyed Map Support**:
   Implement `_router_str_map()` using `map_with_cap(16, hash_string, map_str_eq)` and helper
   `_router_map_insert_str(ref m: Map, key: string, val: string)` using explicit word casting
   `((key as ptr) as int, (val as ptr) as int)`.
3. **Loop Borrow Invariance**:
   Perform method comparison in `router_match` using `if route.http_method == http_method` before
   invoking `_match_route`, avoiding parameter moves across loop back-edges, and pass `ref path_segments: Vec`
   into `_match_route`.
4. **Reliable Method Verbs**:
   Implement `METHOD_GET()` through `METHOD_OPTIONS()` accessor functions and pass direct string
   literals in `router_get`, `router_post`, `router_put`, `router_delete`, and `router_patch`.
5. **Full Export Surface**:
   Export all HTTP method helpers, status code constants, entities (`Request`, `Response`, `Route`, `RouteSegment`, `RouteMatch`, `Router`), constructors, routing verbs, and `router_mount`.

## 6. Design Decisions

- **String-Based Methods**: Retain string representation (`"GET"`, `"POST"`, etc.) for HTTP methods
  to support custom HTTP extension methods while preserving simple equality checks.
- **Pre-Filtering in Router Loop**: Filtering routes by HTTP method before segment tokenization and
  parameter extraction significantly reduces dispatch overhead for unmatched verbs while ensuring
  zero move invalidations.

## 7. Implementation Plan

1. Remediate `stdlib/vir/web/router.vri`:
   - Replace field `method` with `http_method` in `Request` and `Route`.
   - Update `request_new`, `router_add`, `router_match`, and `_match_route`.
   - Implement `_router_str_map()` and `_router_map_insert_str()`.
   - Fix loop borrow ownership in `router_match`.
   - Implement method functions and update verb helpers.
2. Author contract test `tests/spec_gap_contract/test_stdlib_router_contract.vri`.
3. Validate compilation and execution across `-O0..-O3`.
4. Update VPS papers and validate registry.

## 8. Compatibility

- Replaces invalid syntax (`method` keyword field) with valid Vir syntax (`http_method`).
- Compatible with all standard web handler conventions and external HTTP parsers.

## 9. Migration

- Call sites referencing `.method` on `Request` or `Route` must update to `.http_method`.

## 10. Validation Plan

- `./bin/virc stdlib/vir/web/router.vri --check --json` passes with 0 diagnostics.
- Contract test passes 6/6 assertions (`ROUTER_MODULE_CONTRACT_OK`) across `-O0`, `-O1`, `-O2`, `-O3`.

## 11. Risks

- None. Fixes existing non-compiling source and adheres strictly to Vir 2.0 language specifications.

## 12. Rollback Strategy

- Revert `stdlib/vir/web/router.vri` via Git revision tracking if regressions occur.

## 13. Exit Criteria

- [x] Zero diagnostics on `./bin/virc stdlib/vir/web/router.vri --check --json`.
- [x] All public exports accessible from external consumer.
- [x] Multi-tier build passes `-O0..-O3`.
- [x] Reciprocal paper links established and verified via `./paper validate`.

## 14. Related Papers

### Issues
- `STLB-ISS-0015`: The web router module uses a reserved keyword as a field name.

### Plans
- None.

### Reports
- `STLB-RPT-0030`: Verified remediation of web router reserved keyword collision and route matching semantics.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Authored STLB-PLN-0030 for web router module remediation |
