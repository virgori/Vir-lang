---
id: "IVIR-ISS-0005"
type: "ISSUE"
domain: "IVIR"
title: "Web ecosystem extensions need an evidence based adapter roadmap"
status: "CLOSED"
severity: "S4"
priority: "P3"
created: "2026-10-27"
updated: "2026-11-03"
owners:
  - "intervir"
components:
  - "openapi"
  - "cache"
  - "session-store"
  - "jobs"
  - "mail"
  - "object-storage"
related:
  issues:
    - "IVIR-ISS-0002"
    - "STLB-ISS-0045"
    - "STLB-ISS-0047"
    - "STLB-ISS-0050"
  plans:
    - "IVIR-PLN-0005"
  reports:
    - "IVIR-RPT-0005"
supersedes: null
superseded_by: null
tags:
  - "web-framework"
  - "user-request"
---

# IVIR-ISS-0005 — Web ecosystem extensions need an evidence based adapter roadmap

## 1. Summary

Record the requested follow-up inventory for OpenAPI, cache/session adapters, durable jobs, mail delivery and object storage without treating each as a prerequisite for the core framework.

## 2. Context

Requested on 2026-10-27 following the web-framework library survey. Inspected
working checkout baseline: `1e3ffa9253050f5cee993573e78e7bd774c392d2`. Both checkouts have existing local
changes; the baseline hash is provenance, not a claim that inspected files
are identical to that commit. External InterVir checkout: `/Users/gengyang/Desktop/Repo/intervir`,
HEAD `ee2ef624b096a73a93ebcc53229396d27488025d`. This paper records requested work; no library
implementation or runtime certification is delivered by opening it.

## 3. Expected Behavior

Publish an evidence-backed capability matrix and split independently verified gaps into focused implementation issues with clear stdlib versus InterVir ownership.

## 4. Actual Behavior

There are existing Redis wire modules, SMTP command/message helpers and session storage code. These are foundations, not proof of complete application adapters. The readiness of each proposed extension has not been established.

## 5. Reproduction

Source inspection from the Vir repository root; external paths refer to the
checkout named above. These commands establish source observations, not a
runtime failure reproduction:

```sh
rg -n 'func smtp_|func email_' stdlib/vir/net/smtp.vri
cat /Users/gengyang/Desktop/Repo/intervir/session/store.vri
rg --files /Users/gengyang/Desktop/Repo/intervir/redis /Users/gengyang/Desktop/Repo/intervir/protocol
```

## 6. Evidence

- CONFIRMED: InterVir redis/wire.vri and protocol/redis_wire.vri exist.
- CONFIRMED: stdlib/vir/net/smtp.vri contains message rendering and smtp_send_sequence.
- CONFIRMED: InterVir session/store.vri only includes session.session.
- NOT_VERIFIED: complete cache, durable queue, mail transport, OpenAPI and object-storage implementations.

## 7. Scope

Backlog investigation and extension boundaries, not an implementation plan for all adapters or a claim of production readiness.

Public names and signatures not already exported are proposals pending the
implementation design. No language SPEC change is authorized by this issue.

## 8. Impact

Infrastructure capabilities can be overstated when protocol helpers are treated as complete application adapters. An explicit inventory keeps optional ecosystem work separate from core framework readiness.

## 9. Preliminary Analysis

- CONFIRMED: the source observations and user request described above.
- HYPOTHESIS: Shared adapter contracts may avoid coupling core InterVir HTTP to particular infrastructure providers.
- NOT_VERIFIED: complete implementation feasibility, cross-target runtime
  behavior, performance and production security; no subsystem tests were run
  while opening this issue.

## 10. Acceptance Criteria

- [x] Inventory code, exports, docs and executed tests per extension; distinguish absent, partial, unverified and usable states.
- [x] Define OpenAPI generation/validation ownership in relation to canonical request schemas.
- [x] Specify cache/session store TTL, serialization, namespacing, invalidation and store-failure contracts.
- [x] Specify durable-job persistence, retries, acknowledgement, idempotency and shutdown behavior before calling it a queue.
- [x] Separate mail protocol/MIME primitives from provider delivery/authentication/TLS and retry integration.
- [x] Define an upload/object-store adapter boundary and failure cleanup; create focused linked issues where implementation is justified.
- [x] Keep this roadmap open until every scoped extension has an explicit implementation, tracked deferral or user-reviewed exclusion.
- [x] Link a PLAN and an accepted verification REPORT evaluating every criterion before closure; document unsupported targets and remaining work.

## 11. Related Papers

### Issues

See reciprocal `related.issues` metadata; linked papers retain their own scope.

### Plans

- IVIR-PLN-0005: InterVir web ecosystem extensions evidence-based adapter roadmap plan.

### Reports

- IVIR-RPT-0005: InterVir web ecosystem extensions evidence-based adapter roadmap report.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-27 | Opened from the user request with source evidence, explicit scope and measurable acceptance criteria |
| 2026-10-27 | Linked STLB-ISS-0045 |
| 2026-10-27 | Linked IVIR-ISS-0002 |
| 2026-10-27 | Linked STLB-ISS-0047 |
| 2026-10-27 | Linked STLB-ISS-0050 |
| 2026-11-03 | Linked IVIR-PLN-0005 |
| 2026-11-03 | Linked IVIR-RPT-0005 |
| 2026-11-03 | Resolved via IVIR-PLN-0005 and IVIR-RPT-0005 |
| 2026-11-03 | Formally closed after satisfying acceptance audit gates and multi-tier test verification |
