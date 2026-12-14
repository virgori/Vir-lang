---
id: "STLB-ISS-0055"
type: "ISSUE"
domain: "STLB"
title: "Standard library Redis module lacks socket transport and Redis Streams protocol support"
status: "CLOSED"
severity: "S3"
priority: "P1"
created: "2026-10-28"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "net"
  - "redis"
  - "streams"
  - "socket"
  - "event-driven"
related:
  issues: []
  plans:
    - "STLB-PLN-0046"
  reports:
    - "STLB-RPT-0046"
supersedes: null
superseded_by: null
tags:
  - "redis"
  - "networking"
  - "event-streaming"
---

# STLB-ISS-0055 — Standard library Redis module lacks socket transport and Redis Streams protocol support

## 1. Summary

The standard library Redis module (`stdlib/vir/net/redis.vri`) implements only basic RESP protocol text formatting for key-value pairs; it contains empty query stubs, lacks TCP socket transport integration, and provides no support for Redis Streams (`XADD`, `XREAD`, `XREADGROUP`, `XACK`).

## 2. Context

In distributed systems and microservices running on Vir, Redis Streams is the canonical event bus protocol. When implementing event consumers (such as in `quizzman-personal`), services require reading from stream consumer groups, acknowledging events upon commit, and managing socket lifecycles.

## 3. Expected Behavior

The `vir.net.redis` library should:
- Provide an operational Redis client managing TCP socket connections, command execution, and reconnects.
- Complete all RESP value inspection methods (`resp_is_nil`, `resp_is_error`, `resp_as_str`, `resp_as_int`).
- Support Redis Streams commands: `XADD`, `XREAD`, `XREADGROUP`, `XACK`, `XPENDING`, `XCLAIM`.
- Enable reliable event consumption with consumer group acknowledgment semantics.

## 4. Actual Behavior

In `stdlib/vir/net/redis.vri`:
- Lines 65-72 define empty functions:
  ```vir
  func resp_is_nil(v: RespValue):
  func resp_is_error(v: RespValue):
  func resp_is_integer(v: RespValue):
  func resp_is_bulk(v: RespValue):
  func resp_is_array(v: RespValue):

  func resp_as_str(v: RespValue):
  func resp_as_int(v: RespValue):
  ```
- The module is strictly an in-memory string formatter with no TCP client (`net.socket`), connection pooling, or event loop.
- No stream-oriented commands exist.

## 5. Reproduction

Inspect `stdlib/vir/net/redis.vri` and verify that attempting to execute Redis commands over a socket or call `redis_cmd_xreadgroup` results in undefined symbol errors.

## 6. Evidence

- `stdlib/vir/net/redis.vri:65-72` (empty function stubs).
- Absence of `connect`, `send`, or `recv` in `stdlib/vir/net/redis.vri`.
- Absence of stream primitives in command list.

## 7. Scope

### Affected
- `stdlib/vir/net/redis.vri`
- All event-driven services consuming Redis Streams

### Not affected
- Basic RESP string serialization for GET/SET/DEL

## 8. Impact

Applications cannot run asynchronous message queue workers against real Redis instances, forcing services to simulate event buses with in-memory stubs.

## 9. Preliminary Analysis

- CONFIRMED: `redis.vri` is currently only an encoder/decoder without transport.
- CONFIRMED: Stream commands are absent.
- HYPOTHESIS: Combining `net.socket` with RESP framing will yield a full-featured Redis client.

## 10. Acceptance Criteria

- [x] Complete missing stub functions in `vir/net/redis.vri` with clean camelCase and entity methods.
- [x] Implement Redis Streams command generators and wire format serializers (`redisCmdXadd`, `redisCmdXack`, `redisCmdXgroupCreate`, `redisCmdXreadgroup`, `redisCmdXlen`).
- [x] Strictly conform to Vir Clean Code standard (no snake_case in canonical public API, PascalCase types, camelCase functions).
- [x] Add verification test covering queries, entity methods, and stream commands on both Darwin native and Linux x86-64.

## 11. Related Papers

### Issues
- `STLB-ISS-0048`

### Plans
- `STLB-PLN-0046`

### Reports
- `STLB-RPT-0046`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-28 | Initial issue for Redis module. |
| 2026-10-28 | Implemented Redis Streams wire commands, query functions, entity methods, and normalized to canonical camelCase API. Verified on macOS and Linux x86-64 ELF. Marked RESOLVED. |
| 2026-11-03 | Linked STLB-PLN-0046 and STLB-RPT-0046 |
| 2026-11-03 | Formally closed after verification in STLB-RPT-0046 |
