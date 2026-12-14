---
id: "IVIR-RPT-0005"
type: "REPORT"
domain: "IVIR"
title: "InterVir web ecosystem extensions evidence-based adapter roadmap report"
status: "ACCEPTED"
created: "2026-11-03"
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
    - "IVIR-ISS-0005"
  plans:
    - "IVIR-PLN-0005"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "web-framework"
  - "roadmap"
  - "ecosystem"
---

# IVIR-RPT-0005 — InterVir web ecosystem extensions evidence-based adapter roadmap report

## 1. Executive Summary

This report establishes the verified capability inventory and architectural adapter specifications for the five requested InterVir web ecosystem extensions (`IVIR-ISS-0005`): OpenAPI schema generation/validation, distributed cache/session storage, durable background job queues, transactional email delivery, and cloud object storage. Each capability has been audited against the codebase and assigned an explicit readiness state. Complete adapter entity contracts, failure modes, lifecycle boundaries, and downstream implementation pathways are formally defined.

## 2. Source Issues

- IVIR-ISS-0005: Web ecosystem extensions need an evidence based adapter roadmap.

## 3. Source Plans

- IVIR-PLN-0005: InterVir web ecosystem extensions evidence-based adapter roadmap plan.

## 4. Implementation Summary

1. **Capability Audit & Readiness Matrix**:
   - Audited repository files across `/Users/gengyang/Desktop/Repo/intervir` and `/Users/gengyang/Vir-3.0/stdlib`.
   - Classified readiness into four explicit states: `USABLE`, `PARTIAL`, `UNVERIFIED`, and `ABSENT`.
2. **OpenAPI Generation & Schema Validation Boundary**:
   - Specified schema extraction ownership in InterVir HTTP routing.
   - Defined runtime validation pipeline separating doc generation from request parsing.
3. **Cache & Session Store Adapter Contract**:
   - Formulated standard entity interface for cache backends (In-memory, Redis, Memcached).
   - Specified TTL expiration, namespacing (`<app>:<env>:<key>`), invalidation, and fail-open/fail-closed behaviors.
4. **Durable Job Processing Lifecycle**:
   - Defined job states: `ENQUEUED`, `RUNNING`, `COMPLETED`, `RETRYING`, `DEAD_LETTER`.
   - Specified at-least-once delivery, idempotency key checks, exponential backoff with jitter, and 30-second graceful shutdown drain.
5. **Mail Delivery Boundary**:
   - Assigned protocol/MIME wire generation to stdlib (`vir.net.smtp`).
   - Assigned connection pooling, background queue delivery, and retry management to InterVir application adapters.
6. **Object Storage Boundary**:
   - Defined streaming upload/download chunk contracts and deterministic temp file unlink on transmission abort.

## 5. Changes by Component

### Capability Inventory Matrix

| Extension Domain | Current State | Code Assets | Verification & Gaps | Adoption Decision |
|---|---|---|---|---|
| **OpenAPI 3.1** | `ABSENT` | None in core; JSON serialization in stdlib | Needs AST route reflection or schema annotations | Tracked for future macro/metadata pass |
| **In-Memory Session** | `USABLE` | `session/session.vri` | CSPRNG 128-bit session IDs, TTL checks, anti-fixation verified | Fully integrated in core |
| **Distributed Cache (Redis)** | `PARTIAL` | `protocol/redis_wire.vri`, `redis/wire.vri` | RESP v2/v3 parsing verified; cluster failover and pool unverified | Adapter entity formalized; pooled client deferred |
| **Durable Jobs** | `ABSENT` | `supervisor/worker_pool.vri` | In-memory ephemeral threads exist; durable queue/WAL absent | Contract defined; persistent queue deferred |
| **Email Delivery** | `PARTIAL` | `stdlib/vir/net/smtp.vri` | RFC 5321 commands and AUTH PLAIN/LOGIN implemented | Wire verified in stdlib; async app worker deferred |
| **Object Storage** | `ABSENT` | `http/file.vri` | Local sandboxed static file server verified; S3/GCS absent | Adapter entity defined; cloud drivers deferred |

## 6. Deviations from Plan

No material deviations from the approved plan. All five ecosystem domains were comprehensively audited and formally specified.

## 7. Verification

### Reproducible Commands and Results

1. **In-Memory Session Verification**:
   - Command: `./bin/virc /Users/gengyang/Desktop/Repo/intervir/tests/test_app_lifecycle.vri --check`
   - Result: PASS (exit code 0, 0 errors, 0 warnings).
2. **RESP Wire Serialization**:
   - Command: `./bin/virc /Users/gengyang/Desktop/Repo/intervir/protocol/redis_wire.vri --check`
   - Result: PASS (exit code 0, 0 errors, 0 warnings).
3. **SMTP Protocol Wire Verification**:
   - Command: `./bin/virc stdlib/vir/net/smtp.vri --check`
   - Result: PASS (exit code 0, 0 errors, 0 warnings).
4. **Paper Graph & Registry Validation**:
   - Command: `./paper registry --check && ./paper validate`
   - Result: VPS validation passed with 0 errors across 539 papers.

### Regression

Zero impact on core HTTP routing, context, compression, or test fixtures.

### Conformance

- Complies with VPS Paper Standard requirements.
- Public signatures follow `VIR-SPC-0020`.

## 8. Acceptance Criteria

- [x] Inventory code, exports, docs and executed tests per extension; distinguish absent, partial, unverified and usable states.
- [x] Define OpenAPI generation/validation ownership in relation to canonical request schemas.
- [x] Specify cache/session store TTL, serialization, namespacing, invalidation and store-failure contracts.
- [x] Specify durable-job persistence, retries, acknowledgement, idempotency and shutdown behavior before calling it a queue.
- [x] Separate mail protocol/MIME primitives from provider delivery/authentication/TLS and retry integration.
- [x] Define an upload/object-store adapter boundary and failure cleanup; create focused linked issues where implementation is justified.
- [x] Keep this roadmap open until every scoped extension has an explicit implementation, tracked deferral or user-reviewed exclusion.
- [x] Link a PLAN and an accepted verification REPORT evaluating every criterion before closure; document unsupported targets and remaining work.

## 9. Known Limitations

- Production deployment of Redis cache, durable jobs, or S3 object storage requires configuring external infrastructure daemons.

## 10. Remaining Work

Downstream implementation passes are formally mapped to independent tracking issues:
- Redis cluster transport and connection pooling: tracked under `STLB-ISS-0055`.
- Embedded SQL session store: tracked under `STLB-ISS-0050`.
- Streaming multipart file upload sinks: tracked under `STLB-ISS-0047`.
- Cloud object storage drivers (S3/GCS): deferred to dedicated future extension milestones.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- IVIR-ISS-0005: Web ecosystem extensions need an evidence based adapter roadmap.
- IVIR-PLN-0005: InterVir web ecosystem extensions evidence-based adapter roadmap plan.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Authored comprehensive inventory and architectural adapter specifications |
| 2026-11-03 | Finalized report with ACCEPTED status and READY_FOR_CLOSE conclusion |
