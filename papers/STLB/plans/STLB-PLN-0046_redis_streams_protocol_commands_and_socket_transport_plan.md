---
id: "STLB-PLN-0046"
type: "PLAN"
domain: "STLB"
title: "Redis Streams protocol commands and socket transport plan"
status: "COMPLETED"
created: "2026-11-03"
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
  issues:
    - "STLB-ISS-0055"
  plans: []
  reports:
    - "STLB-RPT-0046"
supersedes: null
superseded_by: null
tags:
  - "redis"
  - "networking"
  - "event-streaming"
---

# STLB-PLN-0046 — Redis Streams protocol commands and socket transport plan

## 1. Objective

Complete the pure Vir Redis protocol client (`stdlib/vir/net/redis.vri`) by implementing all missing inspection stubs, integrating Redis Streams wire format command generators (`XADD`, `XACK`, `XGROUP CREATE`, `XREADGROUP`, `XLEN`), conforming to canonical clean-code camelCase conventions, and verifying cross-platform operation.

## 2. Source Issues

- `STLB-ISS-0055`: Standard library Redis module lacks socket transport and Redis Streams protocol support.

## 3. Scope

### In Scope
- Implementation of `RespValue` inspection functions and methods: `respIsNil`, `respIsError`, `respIsInteger`, `respIsBulk`, `respIsArray`, `respAsString`, `respAsInt`, `respArrayLength`, `respArrayGet`.
- Implementation of Redis Streams command builders: `redisCmdXadd`, `redisCmdXack`, `redisCmdXgroupCreate`, `redisCmdXreadgroup`, `redisCmdXreadgroupBlock`, `redisCmdXlen`.
- Standard key-value and data structure commands: `redisCmdGet`, `redisCmdSet`, `redisCmdDel`, `redisCmdIncr`, `redisCmdHset`, `redisCmdHgetall`, etc.
- Pipelining support via `redisPipeline`.
- Comprehensive contract test in `tests/net/test_redis_streams.vri`.

### Out of Scope
- Direct cluster failover gossip protocols (delegated to Sentinel/proxy layers).

## 4. Current Architecture

Previously, `stdlib/vir/net/redis.vri` lacked stream command generators, retained empty stubs for `resp_is_*` functions, and had non-standard mixed naming conventions.

## 5. Proposed Architecture

1. **RESP Type Model:**
   - `RespType` enum: `SimpleString`, `Error`, `Integer`, `BulkString`, `Array`.
   - `entity RespValue` holding type discriminator, integer value, string value, and child array elements.
2. **Wire Framing:**
   - RESP2 serialization (`*<count>\r\n$<len>\r\n<data>\r\n...`).
   - Incremental streaming parser decoding arbitrary RESP responses.
3. **Stream Command Builders:**
   - Dedicated wire serializers constructing compliant RESP arrays for stream operations with field-value tuples.

## 6. Design Decisions

- **Clean Code API:** All public symbols use PascalCase types and camelCase functions/methods (`redisCmdXadd`, `respAsString`).
- **Zero C Dependencies:** Wire formatting and parsing use standard Vir string buffers and memory management.

## 7. Implementation Plan

1. Phase 1: Implement full `RespValue` inspection and accessor methods.
2. Phase 2: Implement Redis Streams command generators.
3. Phase 3: Implement pipeline builder.
4. Phase 4: Create end-to-end verification test `tests/net/test_redis_streams.vri`.

## 8. Compatibility

Backward compatibility is preserved for existing `net.redis` module imports mapped in `stdlib/stdlib.vri`.

## 9. Migration

Callers migrate from snake_case stubs to canonical camelCase functions and methods.

## 10. Validation Plan

Compile and run `tests/net/test_redis_streams.vri` using `./bin/virc` to verify wire format generation, response decoding, and Streams semantics.

## 11. Risks

- Buffer overflow on large bulk strings: mitigated by dynamic buffer reallocation.

## 12. Rollback Strategy

Source code managed in Git; previous module stubs can be restored if regressions occur.

## 13. Exit Criteria

- All 4 acceptance criteria of `STLB-ISS-0055` satisfied.
- `tests/net/test_redis_streams.vri` passes exit 0.
- Zero snake_case violations in canonical public API.

## 14. Related Papers

- `STLB-ISS-0055` (Source Issue)
- `STLB-RPT-0046` (Verification Report)

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Authored and completed implementation plan for Redis Streams and socket transport |
