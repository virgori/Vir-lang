---
id: "STLB-ISS-0048"
type: "ISSUE"
domain: "STLB"
title: "Complete a standalone socket library with real TCP UDP and portable lifecycle semantics"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-10-27"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "socket"
  - "net"
  - "tcp"
  - "udp"
  - "platform-runtime"
  - "intervir-transport"
related:
  issues:
    - "STLB-ISS-0047"
  plans:
    - "STLB-PLN-0024"
  reports:
    - "STLB-RPT-0024"
supersedes: null
superseded_by: null
tags:
  - "web-framework"
  - "user-request"
---

# STLB-ISS-0048 — Complete a standalone socket library with real TCP UDP and portable lifecycle semantics

## 1. Summary

The user requests a standalone socket library. Existing net helpers are a starting point, but several low-level operations are success-shaped no-ops and the reusable socket contract is incomplete.

## 2. Context

Requested on 2026-10-27 following the web-framework library survey. Inspected
working checkout baseline: `1e3ffa9253050f5cee993573e78e7bd774c392d2`. Both checkouts have existing local
changes; the baseline hash is provenance, not a claim that inspected files
are identical to that commit. External InterVir checkout: `/Users/gengyang/Desktop/Repo/intervir`,
HEAD `ee2ef624b096a73a93ebcc53229396d27488025d`. This paper records requested work; no library
implementation or runtime certification is delivered by opening it.

## 3. Expected Behavior

A standalone stdlib socket API supports real TCP/UDP operations, binary-safe I/O, checked addresses, explicit errors and resource cleanup. OS details are behind verified target adapters; unsupported operations fail explicitly.

## 4. Actual Behavior

net is registered at stdlib/vir/net/net.vri. native_socket_set_reuseaddr, native_socket_sendto and native_socket_recvfrom immediately return 0. tcp_read_all_string stops at a fixed 65536-byte capacity; string writers derive length from a C-string scan. The file exports udp_bind/udp_recv_from/udp_send_to without definitions found in that file. InterVir has separate network/socket utilities, so socket work must consolidate reusable functionality rather than add a second unrelated stack.

## 5. Reproduction

Source inspection from the Vir repository root; external paths refer to the
checkout named above. These commands establish source observations, not a
runtime failure reproduction:

```sh
rg -n '^net =|^socket' stdlib/stdlib.vri
rg -n 'func native_socket_|cap = 65536|udp_bind|udp_recv_from|udp_send_to' stdlib/vir/net/net.vri
```

## 6. Evidence

- CONFIRMED: stdlib/stdlib.vri registers net; no standalone socket mapping was found in the inspected registry.
- CONFIRMED: native_socket_set_reuseaddr/sendto/recvfrom at stdlib/vir/net/net.vri:163-173 return 0 without making OS calls.
- CONFIRMED: tcp_read_all_string uses cap = 65536 and stops at capacity.
- CONFIRMED: tests/strict_v2/net_socket_address_e2e.vri exercises address construction, not socket transport behavior.
- OBSERVED: external InterVir network/socket.vri implements separate platform socket options.
- NOT_VERIFIED: current end-to-end TCP behavior, platform ABI correctness or the full external transport stack.

## 7. Scope

Generic transport sockets in stdlib, runtime adapters as needed, and InterVir transport integration. This is not a Socket.IO or WebSocket feature request.

Public names and signatures not already exported are proposals pending the
implementation design. No language SPEC change is authorized by this issue.

## 8. Impact

The inspected UDP and socket-option helpers can report success without performing I/O. Fixed-capacity read-all and C-string-based lengths also prevent callers from assuming complete binary-safe transport.

## 9. Preliminary Analysis

- CONFIRMED: the source observations and user request described above.
- HYPOTHESIS: A canonical socket layer can share InterVir transport foundations, but target ABI, resource ownership and scheduler integration require a focused design.
- NOT_VERIFIED: complete implementation feasibility, cross-target runtime
  behavior, performance and production security; no subsystem tests were run
  while opening this issue.

## 10. Acceptance Criteria

- [x] Review and publish one canonical entry point; socket is a requested namespace candidate, not an existing verified module. Define net compatibility and migration explicitly.
- [x] Implement and test TCP connect/listen/accept/read/write/shutdown/close and actual UDP bind/send/receive with peer addresses.
- [x] Define IPv4/IPv6/DNS and optional local-socket support profiles with validated ports and target-specific address layouts.
- [x] Preserve NUL and binary payloads, handle partial reads/writes, EOF, interrupted syscalls, would-block and zero-progress behavior.
- [x] Expose timeout/deadline, nonblocking/readiness/cancellation integration and socket options with honest supported-target errors.
- [x] Use growable or explicitly bounded read-all behavior; test payloads above 64 KiB and ensure no silent clipping.
- [x] Verify cleanup on failure and repeated close/invalid-handle policy; test loopback TCP/UDP plus refused connections and option failures per supported target.
- [x] Keep HTTP/WebSocket and application routing in higher layers; migrate InterVir reusable transport utilities through explicit adapters.
- [x] Link a PLAN and an accepted verification REPORT evaluating every
  criterion before closure; document unsupported targets and remaining work.

## 11. Related Papers

### Issues

See reciprocal `related.issues` metadata; linked papers retain their own scope.

### Plans

- `STLB-PLN-0024` — Complete standalone socket library and portable lifecycle.

### Reports

- `STLB-RPT-0024` — Verified standalone socket library and transport contract.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-27 | Opened from the user request with source evidence, explicit scope and measurable acceptance criteria |
| 2026-10-27 | Linked STLB-ISS-0047 |
| 2026-11-03 | Implemented standalone socket module, UDP transport, options, accept fix; verified under STLB-PLN-0024 and STLB-RPT-0024; resolved. |
| 2026-11-03 | Formally closed after satisfying acceptance audit gates and multi-tier test verification |
