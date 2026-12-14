---
id: "IVIR-PLN-0003"
type: "PLAN"
domain: "IVIR"
title: "InterVir in process application test client and lifecycle fixtures plan"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "intervir"
components:
  - "testing"
  - "http"
  - "app-lifecycle"
related:
  issues:
    - "IVIR-ISS-0004"
  plans: []
  reports:
    - "IVIR-RPT-0003"
supersedes: null
superseded_by: null
tags:
  - "web-framework"
  - "test-client"
---

# IVIR-PLN-0003 — InterVir in process application test client and lifecycle fixtures plan

## 1. Objective

Provide a robust, zero-socket, in-process HTTP application test client (`TestClient`) and deterministic lifecycle test fixtures for InterVir web applications. This enables testing router dispatch, path parameter extraction, middleware execution, JSON/form payloads, header assertions, and multi-request session cookie jars without network port binding or OS socket lifecycle conflicts.

## 2. Source Issues

- `IVIR-ISS-0004` (InterVir needs a public in process application test client and lifecycle fixtures)

## 3. Scope

### In Scope

- Expose `TestClient`, `TestResponse`, and factory `test_client_create` under `intervir.http.test_client`.
- In-process request construction into `HttpApp.req_buf` with direct byte serialization without socket networking.
- Full execution of `middleware_chain_run`, `router_dispatch`, and registered application route handlers.
- `TestResponse` assertions (`isOk`, `isStatus`, `isNotFound`, `isForbidden`, `isBadRequest`, `header`, `cookie`).
- Automatic CookieJar tracking across sequential requests with `Set-Cookie` header parsing and `clearCookies` support.
- Multi-tier contract test coverage across all four optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`).

### Out of Scope

- Low-level TCP socket listen/accept loop testing (covered separately by protocol tests in `tests/unit/test_transport_tcp.vri`).
- External network HTTP/2 TLS handshake verification.

## 4. Current Architecture

InterVir provides `HttpApp` in `http/app.vri` which runs an HTTP/1.1 server via `transport/tcp.vri`. Previously, unit tests either manually constructed low-level `ValidatedRequest` objects or spawned real TCP server sockets. This caused port collision flakes in concurrent environments and lacked a high-level test surface for asserting status codes, headers, cookies, and JSON payloads across sequential user interactions.

## 5. Proposed Architecture

Introduce `http/test_client.vri`:
- `entity TestResponse`: Encapsulates `status: int`, `body: string`, `raw_headers: string`. Implements `ref this` inspection methods: `isOk`, `isStatus`, `isNotFound`, `isForbidden`, `isBadRequest`, `header`, and `cookie`.
- `entity TestClient`: Holds `app: HttpApp`, `cookies_buf: ptr`, and `cookies_len: int`. Provides `ref this` methods:
  - `request(method_name, path, headers, body) -> TestResponse`: Synthesizes an HTTP wire buffer directly into `app.req_buf`, parses it with `parse_into`, dispatches through `router_dispatch` and `middleware_chain_run`, streams output into an isolated temporary file descriptor, reads the response, auto-updates the cookie jar, and cleans up all resources.
  - Convenience dispatchers: `get(path)`, `post(path, body, content_type)`, `postJson(path, json_body)`, `postForm(path, form_body)`, `put(path, body)`, and `delete(path)`.
  - Cookie lifecycle: `setCookie(name, value)` and `clearCookies()`.
- Export mappings registered in `module.list` as `intervir.http.test_client = http/test_client.vri`.

## 6. Design Decisions

### Decision 1: Direct Buffer Synthesis vs Network Loopback

**Decision:** Synthesize HTTP wire frames directly in `app.req_buf` and execute handlers in-process via stream file descriptors rather than opening loopback TCP sockets (`127.0.0.1:0`).

**Rationale:** In-process dispatch eliminates port contention, OS kernel socket allocation latency, and listen/close race conditions during fast unit test execution.

**Alternatives considered:** Ephemeral OS TCP port binding. Rejected due to flakiness and high execution overhead.

**Trade-offs:** In-process dispatch does not test OS kernel TCP backlog saturation, which remains covered by low-level transport tests.

### Decision 2: Ref This Method Receivers for Zero-Copy Invariance

**Decision:** Declare all `TestResponse` and `TestClient` methods using explicit `ref this: <Type>` receiver semantics.

**Rationale:** Vir moves entities by value by default. Without `ref this`, calling `.isOk()` or `.header()` would consume and invalidate the response entity, preventing multiple assertions.

## 7. Implementation Plan

### Phase 1 — Core TestClient Implementation

- files/modules: `http/test_client.vri`
- changes: Implement `TestResponse`, `TestClient`, cookie jar storage, HTTP header extraction, in-process request dispatch, and response capture.
- dependencies: `intervir.http.app`, `intervir.http.context`, `intervir.routing.router`, `intervir.middleware.chain`, `intervir.transport.tcp`.
- expected result: Clean compilation under `virc`.

### Phase 2 — Module Registry & Unit Test Suite

- files/modules: `module.list`, `tests/unit/test_app_test_client.vri`
- changes: Register module mapping `intervir.http.test_client = http/test_client.vri`. Write unit test suite covering health checks, dynamic route parameter extraction, 404 handling, middleware traversal, session cookie jar tracking, and cookie jar resetting.
- dependencies: `virc` compiler.
- expected result: 100% test pass rate across all tiers.

## 8. Compatibility

- source compatibility: Fully backwards-compatible additive feature.
- ABI: Preserves native arm64 ABI.
- parser compatibility: Fully compliant with Vir v2.0 parser.
- serialized formats: No serialized schema modifications.
- LSP protocol: Standard symbol export.
- public API: Exports `TestClient`, `TestResponse`, and `test_client_create`.
- stdlib behavior: Uses standard library syscalls and memory allocation.

## 9. Migration

No migration required. Existing tests continue to function unmodified. New test suites import `TestClient` from `intervir.http.test_client`.

## 10. Validation Plan

- Unit test `tests/unit/test_app_test_client.vri`:
  - Test 1: GET `/health` with middleware verification and body assertion.
  - Test 2: Dynamic route parameter extraction (`/users/:id` -> `42`).
  - Test 3: Unmatched route 404 response.
  - Test 4: Multi-step login flow with automatic `Set-Cookie` capture and authenticated profile access.
  - Test 5: `clearCookies()` verification.
- Compilation and test execution across all four optimization tiers: `-O0`, `-O1`, `-O2`, `-O3`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Temporary file descriptor leak on test panic | Low | Medium | Strict cleanup of file descriptor and `sys_unlink` before return |
| Buffer overflow on large test payloads | Low | High | Enforce buffer bounds (`TEST_CLIENT_MAX_RESP = 131072`) |

## 12. Rollback Strategy

If regressions occur, remove `intervir.http.test_client` from `module.list` and delete `http/test_client.vri`. No existing framework code depends on `test_client.vri`.

## 13. Exit Criteria

- [x] implementation completed;
- [x] test suite passes across `-O0`, `-O1`, `-O2`, `-O3`;
- [x] acceptance criteria satisfied;
- [x] report generated;
- [x] linked issues moved to RESOLVED.

## 14. Related Papers

- `IVIR-ISS-0004` (Issue)
- `IVIR-RPT-0003` (Report)

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Initial plan authored |
| 2026-11-03 | Implementation completed and verified across all four optimization tiers |
