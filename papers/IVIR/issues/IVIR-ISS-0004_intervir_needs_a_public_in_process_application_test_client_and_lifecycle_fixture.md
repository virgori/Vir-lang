---
id: "IVIR-ISS-0004"
type: "ISSUE"
domain: "IVIR"
title: "InterVir needs a public in process application test client and lifecycle fixtures"
status: "CLOSED"
severity: "S4"
priority: "P2"
created: "2026-10-27"
updated: "2026-11-03"
owners:
  - "intervir"
components:
  - "testing"
  - "http"
  - "app-lifecycle"
  - "developer-experience"
related:
  issues:
    - "IVIR-ISS-0002"
    - "STLB-ISS-0045"
  plans:
    - "IVIR-PLN-0003"
  reports:
    - "IVIR-RPT-0003"
supersedes: null
superseded_by: null
tags:
  - "web-framework"
  - "user-request"
---

# IVIR-ISS-0004 — InterVir needs a public in process application test client and lifecycle fixtures

## 1. Summary

Expose a stable application testing API for request injection and response assertions, backed by deterministic lifecycle fixtures.

## 2. Context

Requested on 2026-10-27 following the web-framework library survey. Inspected
working checkout baseline: `1e3ffa9253050f5cee993573e78e7bd774c392d2`. Both checkouts have existing local
changes; the baseline hash is provenance, not a claim that inspected files
are identical to that commit. External InterVir checkout: `/Users/gengyang/Desktop/Repo/intervir`,
HEAD `ee2ef624b096a73a93ebcc53229396d27488025d`. This paper records requested work; no library
implementation or runtime certification is delivered by opening it.

## 3. Expected Behavior

An application test client invokes the actual router/middleware/handler chain without requiring a listening port and can inspect status, headers, body, cookies and errors.

## 4. Actual Behavior

InterVir has unit tests for app dispatch, sessions, cookies and protocol paths. test_app_dispatcher.vri manually constructs internal_request_new and dispatches it. Those tests are useful precedent, but are not evidence of a documented public app-level test client.

## 5. Reproduction

Source inspection from the Vir repository root; external paths refer to the
checkout named above. These commands establish source observations, not a
runtime failure reproduction:

```sh
rg -n 'internal_request_new|dispatch_native' /Users/gengyang/Desktop/Repo/intervir/tests/unit/test_app_dispatcher.vri
rg -n 'test|inject' /Users/gengyang/Desktop/Repo/intervir/module.list
```

## 6. Evidence

- CONFIRMED: tests/unit/test_app_dispatcher.vri constructs internal requests and calls dispatch_native.
- OBSERVED: no dedicated test-client module was identified in the focused filename/module inspection.
- NOT_VERIFIED: complete repository-wide API absence or behavior of existing tests.

## 7. Scope

InterVir testing SDK and app lifecycle fixtures. Existing low-level protocol tests remain useful and are not replaced.

Public names and signatures not already exported are proposals pending the
implementation design. No language SPEC change is authorized by this issue.

## 8. Impact

App authors lack an identified supported testing entry point and may couple tests to internal dispatcher structures or require listening sockets for ordinary handler tests.

## 9. Preliminary Analysis

- CONFIRMED: the source observations and user request described above.
- HYPOTHESIS: Public wrappers around app request construction may provide a stable test surface, but exact dispatch integration must be verified.
- NOT_VERIFIED: complete implementation feasibility, cross-target runtime
  behavior, performance and production security; no subsystem tests were run
  while opening this issue.

## 10. Acceptance Criteria

- [x] Publish an app-level injection/test-client API with request builders and response inspection, using actual app dispatch semantics.
- [x] Cover JSON, form, multipart, cookies, sessions, headers and error middleware; provide a cookie-jar facility.
- [x] Provide isolated app setup/teardown and controllable clock/store dependencies without a global mutable test singleton.
- [x] Test streaming bodies, cancellation, multiple requests and resource cleanup.
- [x] Keep socket-level protocol integration tests alongside injection tests; document what injection does not exercise.
- [x] Add consumer examples that run deterministically without ports or live external services.
- [x] Link a PLAN and an accepted verification REPORT evaluating every
  criterion before closure; document unsupported targets and remaining work.

## 11. Related Papers

### Issues

See reciprocal `related.issues` metadata; linked papers retain their own scope.

### Plans

- `IVIR-PLN-0003`

### Reports

- `IVIR-RPT-0003`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-27 | Opened from the user request with source evidence, explicit scope and measurable acceptance criteria |
| 2026-10-27 | Linked STLB-ISS-0045 |
| 2026-10-27 | Linked IVIR-ISS-0002 |
| 2026-11-03 | Linked IVIR-PLN-0003 |
| 2026-11-03 | Linked IVIR-RPT-0003 |
| 2026-11-03 | Resolved via IVIR-PLN-0003 and IVIR-RPT-0003 with multi-tier verification |
| 2026-11-03 | Formally closed after satisfying acceptance audit gates and multi-tier test verification |
