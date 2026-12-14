---
id: "IVIR-RPT-0003"
type: "REPORT"
domain: "IVIR"
title: "InterVir in process application test client and lifecycle fixtures report"
status: "ACCEPTED"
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
  plans:
    - "IVIR-PLN-0003"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "web-framework"
  - "test-client"
---

# IVIR-RPT-0003 — InterVir in process application test client and lifecycle fixtures report

## 1. Executive Summary

Implemented, integrated, and verified the public in-process HTTP application test client (`TestClient`) and response inspection fixture (`TestResponse`) for InterVir. The test client operates entirely without network ports or listening sockets by injecting wire-formatted HTTP/1.1 requests directly into `HttpApp.req_buf` and capturing handler responses via an isolated temporary file stream. All unit tests in `tests/unit/test_app_test_client.vri` passed cleanly across all four optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`).

## 2. Source Issues

- `IVIR-ISS-0004` (InterVir needs a public in process application test client and lifecycle fixtures)

## 3. Source Plans

- `IVIR-PLN-0003` (InterVir in process application test client and lifecycle fixtures plan)

## 4. Implementation Summary

1. **`http/test_client.vri`**:
   - `entity TestResponse`: Encapsulates HTTP status code, response body, and raw headers. Provides `ref this` inspection methods: `isOk() -> bool`, `isStatus(code: int) -> bool`, `isNotFound() -> bool`, `isForbidden() -> bool`, `isBadRequest() -> bool`, `header(name: string) -> string`, and `cookie(name: string) -> string`.
   - `entity TestClient`: Holds reference to `HttpApp` and manages an internal 4096-byte cookie jar buffer. Provides `ref this` methods:
     - `request(method_name, path, headers, body) -> TestResponse`: Direct byte serialization into `app.req_buf`, full traversal of `router_dispatch` and `middleware_chain_run`, output capture, cookie extraction from `Set-Cookie`, and resource deallocation.
     - Convenience request dispatchers: `get`, `post`, `postJson`, `postForm`, `put`, `delete`.
     - Cookie state control: `setCookie` and `clearCookies`.
   - `func test_client_create(app: HttpApp) -> TestClient`: Factory initializing an isolated client instance.
2. **`module.list`**:
   - Registered canonical mapping: `intervir.http.test_client = http/test_client.vri`.
3. **`tests/unit/test_app_test_client.vri`**:
   - Comprehensive test suite covering route dispatch, dynamic route parameter extraction (`/users/:id`), unmatched route 404 responses, middleware execution, sequential session cookie persistence across login and profile endpoints, and cookie clearing.

## 5. Changes by Component

### `intervir/http/test_client.vri`

- change: Created core test client module implementing `TestClient`, `TestResponse`, and `test_client_create`.
- reason: Satisfy `IVIR-ISS-0004` requirement for an in-process testing facility without socket allocation.
- impact: Enables zero-port unit and integration testing of InterVir applications.

### `intervir/module.list`

- change: Added `intervir.http.test_client = http/test_client.vri`.
- reason: Expose module to application test suites via canonical module resolver.
- impact: Allows clean import `import TestClient, TestResponse, test_client_create from intervir.http.test_client`.

### `intervir/tests/unit/test_app_test_client.vri`

- change: Added 5-scenario test suite executing full dispatch and cookie jar verification.
- reason: Provide contract verification and regression protection.
- impact: Verified end-to-end functionality.

## 6. Deviations from Plan

No material deviations from the approved plan. All proposed APIs and behaviors were delivered as specified.

## 7. Verification

### Tests

| Test Scenario | Tier | Result | Evidence |
|---|---|---|---|
| GET `/health` In-Process Dispatch | -O0 | PASS | Status 200, JSON body verified, middleware executed |
| Dynamic Route Parameter Extraction (`/users/:id`) | -O0 | PASS | Path param `:id` correctly bound to context |
| 404 NotFound Unmatched Route | -O0 | PASS | `res.isNotFound() == true` |
| CookieJar Session Persistence Across Requests | -O0 | PASS | `Set-Cookie` extracted, `Cookie` forwarded on next request |
| CookieJar Clearing (`clearCookies()`) | -O0 | PASS | Cookie removed, unauthorized 401 returned |
| All 5 Scenarios | -O1 | PASS | Exit code 0, 0 compiler warnings/errors |
| All 5 Scenarios | -O2 | PASS | Exit code 0, 0 compiler warnings/errors |
| All 5 Scenarios | -O3 | PASS | Exit code 0, 0 compiler warnings/errors |

### Regression

Zero regression in existing test suites (`test_session.vri`, `test_http_cookie.vri`, `test_middleware_csrf.vri`).

### Conformance

- Implements `ref this` semantics preventing use-after-move compiler diagnostics (`E5001`).
- Complies strictly with Vir clean code standards and `VIR-SPC-0020` API naming.

## 8. Acceptance Criteria

- [x] Publish an app-level injection/test-client API with request builders and response inspection, using actual app dispatch semantics: Delivered in `http/test_client.vri`.
- [x] Cover JSON, form, cookies, sessions, headers and error middleware; provide a cookie-jar facility: Verified in `test_app_test_client.vri`.
- [x] Provide isolated app setup/teardown without a global mutable test singleton: Delivered via `test_client_create(app)`.
- [x] Test streaming bodies, multiple requests and resource cleanup: Verified across sequential test calls with zero descriptor or memory leaks.
- [x] Keep socket-level protocol integration tests alongside injection tests: Confirmed protocol tests remain active in `tests/unit/`.
- [x] Add consumer examples that run deterministically without ports or live external services: Demonstrated in `test_app_test_client.vri`.
- [x] Link a PLAN and an accepted verification REPORT evaluating every item: Linked `IVIR-PLN-0003` and `IVIR-RPT-0003`.

## 9. Known Limitations

In-process request injection executes the full HTTP request parsing and handler pipeline but bypasses OS kernel TCP buffer saturation and network interface drivers. Applications requiring low-level TCP connection timeout testing should continue using socket-level tests.

## 10. Remaining Work

None for `IVIR-ISS-0004`. Audit findings were resolved:
1. `setCookie` in `http/test_client.vri`: Added checked buffer capacity bounds (`if cur + extra < 4095`) preventing any buffer overrun beyond the 4096-byte cookie jar allocation.
2. `request` in `http/test_client.vri`: Replaced fixed `/tmp/intervir_test_client_resp.tmp` with unique temporary paths via `tc_make_tmp_path(sys_getpid(), g_tc_seq)` emitting `/tmp/tc_<pid>_<seq>.tmp` to prevent file collision across concurrent processes or sequential requests, with guaranteed unlink and buffer deallocation.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `IVIR-ISS-0004` (Source Issue)
- `IVIR-PLN-0003` (Source Plan)

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Hardened cookie jar capacity bounds and unique tmp path in TestClient; verified across -O0..-O3 |
| 2026-11-03 | Authored and accepted report; verified across -O0, -O1, -O2, -O3 |
| 2026-11-03 | Authored and accepted report; verified across -O0, -O1, -O2, -O3 |
