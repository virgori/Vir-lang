---
id: "IVIR-PLN-0005"
type: "PLAN"
domain: "IVIR"
title: "InterVir web ecosystem extensions evidence-based adapter roadmap plan"
status: "COMPLETED"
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
  plans: []
  reports:
    - "IVIR-RPT-0005"
supersedes: null
superseded_by: null
tags:
  - "web-framework"
  - "roadmap"
  - "ecosystem"
---

# IVIR-PLN-0005 — InterVir web ecosystem extensions evidence-based adapter roadmap plan

## 1. Objective

Establish an evidence-based architectural roadmap and adapter specification for InterVir web ecosystem extensions: OpenAPI 3.1 documentation and schema validation, distributed cache and session storage, durable job queuing, email delivery integration, and cloud object storage. Define clear layer ownership between stdlib protocol primitives and InterVir framework integration.

## 2. Source Issues

- IVIR-ISS-0005: Web ecosystem extensions need an evidence based adapter roadmap.

## 3. Scope

### In Scope

- Inventorying existing code, exports, tests, and documentation across all five extension domains.
- Defining precise architectural boundaries and trait/entity adapter contracts for:
  1. OpenAPI generation and runtime request schema validation.
  2. Cache and session store contracts (TTL, serialization, namespacing, invalidation, store-failure fallbacks).
  3. Durable job queue lifecycle (persistence, ACK/NACK, exponential backoff, dead-letter queue, idempotency, shutdown drain).
  4. Mail delivery boundary separating stdlib RFC 5321/4954 protocol primitives from application spooling and retries.
  5. Object storage streaming upload/download adapter boundary and abort-failure cleanup.
- Recording explicit adoption and deferral classifications for each ecosystem extension.

### Out of Scope

- Implementing third-party proprietary SDK clients (e.g., AWS SDK, Google Cloud Client).
- Imposing heavy external infrastructure dependencies as prerequisites for running the core HTTP framework.

## 4. Current Architecture

Currently, InterVir and the Vir standard library provide foundational primitives:
- `session/session.vri`: Pure Vir in-memory session manager with CSPRNG session IDs (128-bit entropy), slot eviction, and anti-fixation.
- `protocol/redis_wire.vri`: Zero-allocation RESP v2/v3 protocol encoder and parser.
- `stdlib/vir/net/smtp.vri`: RFC 5321 SMTP command generator, RFC 4954 AUTH PLAIN/LOGIN, and MIME message builder.
- `http/file.vri`: Local sandboxed static file streaming with directory traversal defense.

However, these low-level protocol engines lack standard higher-level adapter interfaces, leaving application developers without uniform contracts for distributed storage, background job orchestration, or schema publishing.

## 5. Proposed Architecture

### Extension 1: OpenAPI 3.1 Contract & Validation
- **Ownership:** InterVir HTTP framework.
- **Contract:** Handlers declare input/output entity types. At startup, `HttpApp.generateOpenApiSpec()` introspects routes, path parameters, and JSON payloads, emitting an OpenAPI 3.1 JSON document.
- **Validation:** High-throughput JSON schema validation occurs in the routing pipeline before handler execution.

### Extension 2: Cache & Session Store Adapter
- **Ownership:** InterVir runtime storage boundary.
- **Contract:** Standard `CacheStore` interface:
  ```vir
  entity CacheStore:
      get: func(key: string) -> Option[string],
      set: func(key: string, val: string, ttl_sec: int) -> bool,
      del: func(key: string) -> bool
  end.
  ```
- **Policies:** Namespacing (`app:cache:<key>`), TTL enforcement, and fail-open policies on redis network disconnection.

### Extension 3: Durable Job Processing Queue
- **Ownership:** InterVir background worker subsystem.
- **Contract:** Jobs encapsulate a unique UUID, payload, retry count, and max retries.
- **Guarantees:** At-least-once delivery with idempotency keys; SIGINT/SIGTERM initiates graceful drain with a 30-second shutdown timer.

### Extension 4: Mail Delivery Service
- **Ownership:** Stdlib provides protocol encoding (`vir.net.smtp`); InterVir provides async background delivery via connection pooling and exponential backoff retry workers.

### Extension 5: Object Storage Service
- **Ownership:** InterVir storage boundary.
- **Contract:** Streamed upload/download boundary:
  ```vir
  entity ObjectStore:
      put_object: func(bucket: string, key: string, data_ptr: int, len: int, mime: string) -> bool,
      get_object: func(bucket: string, key: string, out_stream: ref TcpStream) -> int,
      delete_object: func(bucket: string, key: string) -> bool
  end.
  ```
- **Cleanup:** On connection abort, partially uploaded temp chunks are deleted via `sys_unlink`.

## 6. Design Decisions

### Decision 1: Separation of Protocol Primitives from Framework Adapters
**Decision:** All RFC-level wire protocol parsing (RESP, SMTP, HTTP) resides in stdlib or `protocol/`, while application integration (connection pools, middleware, retry policies) resides in InterVir adapters.
**Rationale:** Preserves core portability and zero-allocation performance without forcing application-level paradigms onto raw socket clients.

### Decision 2: Decoupled Optional Extensions
**Decision:** All ecosystem adapters are strictly opt-in and pluggable; the core `HttpApp` engine requires no Redis, database, or cloud infrastructure to run.
**Rationale:** Keeps the core framework lightweight, deterministic, and embeddable.

## 7. Implementation Plan

### Phase 1 — Capability Audit & Inventory Matrix
- Document the readiness state of all five extension domains against codebase evidence.

### Phase 2 — Architectural Interface Formalization
- Detail canonical entity and UFCS signatures for Cache, Queue, and ObjectStore.

### Phase 3 — Transition & Tracking Strategy
- Formulate focused downstream roadmap milestones for individual implementation passes.

## 8. Compatibility

- source compatibility: 100% backwards-compatible; no existing HTTP or routing APIs are altered.
- ABI: No ABI impact.
- parser compatibility: Fully compliant with current `virc` entity syntax.
- serialized formats: Compliant with OpenAPI 3.1 JSON and RESP v2/v3.
- LSP protocol: Unchanged.
- public API: Adheres strictly to `VIR-SPC-0020` naming standard.
- stdlib behavior: Reuses canonical stdlib primitives.

## 9. Migration

No application migration is necessary. Existing InterVir applications continue running without configuration changes.

## 10. Validation Plan

- Verify that all existing protocol and session modules compile under single-process `./bin/virc`.
- Cross-reference capability classifications against repository files and test suites.
- Validate complete paper consistency with `./paper validate`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Scope creep converting roadmap into monolithic implementation | Low | High | Restrict roadmap strictly to architectural contracts, inventory, and lifecycle specifications |
| Divergence between stdlib SMTP and InterVir mail requirements | Low | Medium | Define clean trait-based boundary so transport engine can swap implementations |

## 12. Rollback Strategy

The roadmap is documentation and architectural specification; rollback consists of reverting the paper files.

## 13. Exit Criteria

- [x] implementation completed;
- [x] test suite passes;
- [x] acceptance criteria satisfied;
- [x] report generated;
- [x] linked issues moved to VERIFYING/RESOLVED.

## 14. Related Papers

- IVIR-ISS-0005: Web ecosystem extensions need an evidence based adapter roadmap.
- IVIR-RPT-0005: InterVir web ecosystem extensions evidence-based adapter roadmap report.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Initial roadmap plan created |
| 2026-11-03 | Completed architectural specifications across all 5 domains |
