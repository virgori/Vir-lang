---
id: "STLB-PLN-0038"
type: "PLAN"
domain: "STLB"
title: "Define canonical API specification for web router module"
status: "COMPLETED"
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
  plans: []
  reports:
    - "STLB-RPT-0038"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "router"
  - "api-registry"
  - "web"
---

# STLB-PLN-0038 — Define canonical API specification for web router module

## 1. Objective

Establish an authoritative, schema-conforming standard library API specification for the
web router module (`web.router` at `stdlib/vir/web/router.vri`) at `stdlib/registry/router.md`,
documenting its HTTP request/response entities, route pattern parsing, parametric and wildcard
matching rules, sub-router prefix mounting, and error behavior to resolve `STLB-ISS-0027`.

## 2. Source Issues

- `STLB-ISS-0027`: The web router module lacks a canonical API specification (Status: OPEN).

## 3. Scope

### In Scope
- Authoring a schema-conforming API registry document `stdlib/registry/router.md` adhering to `stdlib/registry/SCHEMA.md`.
- Classification of `web.router` as public experimental module (`status: draft`).
- Documenting entities (`Request`, `Response`, `Route`, `RouteSegment`, `RouteMatch`, `Router`).
- Documenting constants (HTTP methods and status codes).
- Documenting request/response helper functions (`request_new`, `response_new`, `response_json`, `response_html`, `response_redirect`).
- Documenting router configuration and dispatch operations (`router_new`, `router_add`, `router_get`, `router_post`, `router_put`, `router_delete`, `router_patch`, `router_match`, `router_mount`).
- Verification of external consumer contract test `tests/spec_gap_contract/test_stdlib_router_contract.vri` across `-O0..-O3`.
- Linking reciprocal VPS papers and updating registry.

### Out of Scope
- Wire-level HTTP protocol serialization or chunked socket I/O (belongs in `intervir.http`).
- Template rendering engine (provided by `html` or external template packages).

## 4. Current Architecture

`stdlib/vir/web/router.vri` was remediated under `STLB-PLN-0030` and `STLB-RPT-0030` to eliminate keyword collisions on entity field names and stabilize URL segment matching. Although registered in `stdlib/stdlib.vri:285`, `stdlib/registry/router.md` was absent, leaving the public interface, segment parsing precedence, and mount semantics unformalized.

## 5. Proposed Architecture

1. **Registry Document (`stdlib/registry/router.md`)**:
   Author the specification matching `SCHEMA.md` with:
   - Frontmatter defining module `router`, display title `Web Router`, source mapping `web.router`, and `status: draft`.
   - Boundary table clearly distinguishing URL pattern matching from TCP socket transport.
   - Comprehensive migration map and API index tables.
   - Per-symbol markdown specifications for entities and routing routines.
2. **Multi-Tier Contract Testing**:
   Rely on `tests/spec_gap_contract/test_stdlib_router_contract.vri` verifying constants, request/response creation, exact routing, parameter extraction (`:id`), wildcard segments (`*`), and prefix mounting across `-O0..-O3`.

## 6. Design Decisions

- **Deterministic Route Precedence**: Literal path segments take highest priority, followed by named parameters (`:id`), followed by wildcard globbing (`*`).
- **Compositional Prefix Mounting**: `router_mount` allows modular service design where sub-routers are developed independently and mounted under API prefixes.

## 7. Implementation Plan

1. Author `stdlib/registry/router.md` conforming to `SCHEMA.md`.
2. Verify contract test `tests/spec_gap_contract/test_stdlib_router_contract.vri` across `-O0`, `-O1`, `-O2`, `-O3`.
3. Author verification report `STLB-RPT-0038`.
4. Update `STLB-ISS-0027` status to `RESOLVED`.
5. Validate paper registry with `./paper registry --write && ./paper validate`.

## 8. Compatibility

- Fully backward-compatible with existing consumers importing from `web.router`.

## 9. Migration

- External consumers continue importing from `web.router`. Future flat namespace `router` will map identically.

## 10. Validation Plan

- `./paper registry --check` and `./paper validate` pass without schema or broken link errors.
- Contract test passes 6/6 checks across all four optimization tiers.

## 11. Risks

- None. Documentation update reflecting existing verified source code.

## 12. Rollback Strategy

- Revert `stdlib/registry/router.md` via Git revision tracking if documentation changes are rejected.

## 13. Exit Criteria

- [x] Canonical registry specification `stdlib/registry/router.md` created.
- [x] All exported entities and routing functions documented.
- [x] External consumer contract tests pass across `-O0..-O3`.
- [x] Reciprocal paper links verified via `./paper validate`.

## 14. Related Papers

### Issues
- `STLB-ISS-0027`: The web router module lacks a canonical API specification.
- `STLB-ISS-0015`: The web router module fails on reserved keyword collisions.

### Plans
- None.

### Reports
- `STLB-RPT-0038`: Verified canonical API specification for web router module.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Authored STLB-PLN-0038 for web router canonical API specification |
