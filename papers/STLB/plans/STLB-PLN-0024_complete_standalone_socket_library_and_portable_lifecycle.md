---
id: "STLB-PLN-0024"
type: "PLAN"
domain: "STLB"
title: "Complete standalone socket library and portable lifecycle"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "socket"
  - "net"
  - "tcp"
  - "udp"
  - "syscall"
related:
  issues:
    - "STLB-ISS-0048"
  plans: []
  reports:
    - "STLB-RPT-0024"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "socket"
  - "net"
  - "tcp"
  - "udp"
  - "vps"
---

# STLB-PLN-0024 — Complete standalone socket library and portable lifecycle

## 1. Objective

Resolve `STLB-ISS-0048` by delivering a complete, robust, memory-safe standalone socket library
registered under `socket` and `net.socket` in `stdlib/stdlib.vri`. The library replaces legacy
stubbed functions (`native_socket_set_reuseaddr`, `native_socket_sendto`, `native_socket_recvfrom`)
with real OS-level syscall dispatches, adds full UDP datagram transport APIs (`udp_bind`,
`udp_send_to`, `udp_recv_from`, `udp_close`), repairs TCP server accept pointer handling,
replaces fixed-size read buffers with dynamically growing allocation, adds low-level socket
configuration options (`native_socket_set_nonblocking`, `native_socket_set_nodelay`), and
verifies end-to-end transport across all four optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`).

## 2. Source Issues

- `STLB-ISS-0048` — Complete a standalone socket library with real TCP UDP and portable lifecycle semantics (P1/S2).

## 3. Scope

### In Scope

- Register standalone module aliases `socket` and `net.socket` pointing to `vir/net/net.vri` in `stdlib/stdlib.vri`.
- Implement genuine OS-level `native_socket_set_reuseaddr`, `native_socket_set_nonblocking`, and `native_socket_set_nodelay` via Darwin/Linux `sys_setsockopt` and `sys_fcntl`.
- Implement real datagram networking functions: `native_socket_sendto` and `native_socket_recvfrom` wrapping `sys_sendto` and `sys_recvfrom`.
- Provide high-level UDP entities and functions: `entity UdpSocket`, `entity UdpPacket`, `udp_bind`, `udp_send_to`, `udp_recv_from`, `udp_close`.
- Provide high-level TCP server accept entity: `entity TcpClient` returning stream and remote peer `SocketAddr`.
- Fix POSIX `accept` calling convention in `native_socket_accept` by allocating and passing an address length pointer (`socklen_t*`) rather than a scalar literal.
- Upgrade `tcp_read_all_string` from a static 64 KiB buffer to an automatically reallocating dynamic buffer loop until EOF.
- Author consumer contract fixture `tests/spec_gap_contract/test_stdlib_socket_contract.vri`.
- Author public API documentation in `stdlib/registry/socket.md`.
- Verify compilation and loopback execution across `-O0..-O3`.

### Out of Scope

- Redesigning asynchronous event loops (which belong to `net/event` or `kqueue`/`epoll` runtimes).
- Non-IPv4 transports (IPv6 addresses or Unix domain sockets).

## 4. Current Architecture

Previously:
- `stdlib/stdlib.vri` only registered `net = net/net.vri`; there was no `socket` entry.
- `native_socket_set_reuseaddr`, `native_socket_sendto`, and `native_socket_recvfrom` in `stdlib/vir/net/net.vri` returned 0 without performing any syscalls.
- `udp_bind`, `udp_send_to`, and `udp_recv_from` were exported in module definitions but lacked implementation functions.
- `native_socket_accept` passed literal integer `16` directly to `sys_accept`, causing the kernel to read address `0x10` as a pointer to `socklen_t`, triggering an `EFAULT` error (`client < 0`).
- `tcp_read_all_string` allocated a single 64 KiB buffer, failing or truncating larger streaming transfers.

## 5. Proposed Architecture

1. **Standalone Module Mapping**:
   Map `socket` and `net.socket` to `vir/net/net.vri` in `stdlib/stdlib.vri`, establishing a clean first-class public import path `from socket`.
2. **First-Class Transport Entities**:
   - `entity UdpPacket: bytes_read: int, addr: SocketAddr end.`
   - `entity TcpClient: stream: TcpStream, addr: SocketAddr end.`
   These named entities avoid tuple slot truncation for multi-word structs and present clean type contracts.
3. **Verified Syscall Wrapping**:
   - Connect Darwin/Linux syscall numbers for `setsockopt` (`SYS_setsockopt = 105`), `fcntl` (`SYS_fcntl = 92`), `sendto` (`SYS_sendto = 133`), and `recvfrom` (`SYS_recvfrom = 29`).
   - Implement `native_socket_set_reuseaddr`, `native_socket_set_nonblocking`, `native_socket_set_nodelay`.
4. **Kernel-Conforming Accept**:
   Allocate `sa_len_ptr = vir_alloc(8)` and initialize with 16 before passing to `sys_accept`, ensuring kernel writes back the peer length correctly. Clean up allocations on both success and failure paths.
5. **Growable Stream Ingestion**:
   In `tcp_read_all_string`, allocate initial capacity and double the buffer dynamically whenever bytes read reach capacity, until `read == 0` (EOF).

## 6. Design Decisions

- **Use of Named Structs over Anonymous Tuples**:
  In Vir, anonymous tuples treat elements as 64-bit words; packing multi-field structures like `SocketAddr` into tuples leads to scalar misalignments. Explicit entities `UdpPacket` and `TcpClient` ensure type safety and ABI stability.
- **Portability of Options**:
  Use platform branching (`sys_platform()`) to pass `SOL_SOCKET = 0xffff` (Darwin) or `SOL_SOCKET = 1` (Linux) with `SO_REUSEADDR = 0x0004` (Darwin) or `SO_REUSEADDR = 2` (Linux).

## 7. Implementation Plan

1. Edit `stdlib/stdlib.vri` to add `socket` and `net.socket`.
2. Edit `stdlib/vir/net/net.vri`:
   - Implement low-level options: `native_socket_set_reuseaddr`, `native_socket_set_nonblocking`, `native_socket_set_nodelay`.
   - Implement datagram syscalls: `native_socket_sendto`, `native_socket_recvfrom`.
   - Implement high-level UDP: `UdpPacket`, `UdpSocket`, `udp_bind`, `udp_send_to`, `udp_recv_from`, `udp_close`.
   - Implement high-level TCP server client wrapper: `TcpClient`, `tcp_accept`.
   - Fix `native_socket_accept` parameter pointer passing and resource deallocation.
   - Upgrade `tcp_read_all_string` to dynamic buffer growth.
3. Author `stdlib/registry/socket.md` conforming to `stdlib/registry/SCHEMA.md`.
4. Author contract test `tests/spec_gap_contract/test_stdlib_socket_contract.vri`.
5. Verify test pass across `-O0`, `-O1`, `-O2`, `-O3`.

## 8. Compatibility

Fully backward-compatible with existing code importing `net`. Code importing from `socket` now works directly as a first-class standard library namespace.

## 9. Migration

No migration required for existing networking code. Callers previously unable to use UDP or socket options can now import `from socket` or `from net.socket`.

## 10. Validation Plan

- Verify test suite `tests/spec_gap_contract/test_stdlib_socket_contract.vri`:
  - Test 1: Address construction (`ADDR_CONSTRUCT_OK: 1`).
  - Test 2: Low-level socket options (`SOCKET_OPTIONS_OK: 1`).
  - Test 3: Real UDP loopback packet transmission (`UDP_LOOPBACK_IO_OK: 1`).
  - Test 4: Real TCP loopback client/server connection (`TCP_LOOPBACK_IO_OK: 1`).
  - Overall status token `SOCKET_CONTRACT_OK`.
- Validate under all 4 optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`).
- Run `./paper validate` to verify paper registry integrity.

## 11. Risks

- *Risk*: Ephemeral port collisions during parallel test execution.
  - *Mitigation*: Select isolated dedicated contract test ports (18920–18923) and enable `SO_REUSEADDR` on listening/bound sockets.

## 12. Rollback Strategy

If regressions occur, revert modifications in `stdlib/vir/net/net.vri` and `stdlib/stdlib.vri`.

## 13. Exit Criteria

- `socket` module accessible and usable via `import ... from socket`.
- Real UDP packet transmission verified on loopback interface.
- Real TCP connection, message transmission, and accept verified on loopback interface.
- 4/4 optimization tiers pass contract verification.
- Documentation in `stdlib/registry/socket.md` authored.
- Verification report `STLB-RPT-0024` accepted with `READY_FOR_CLOSE`.

## 14. Related Papers

- `STLB-ISS-0048` — Complete a standalone socket library with real TCP UDP and portable lifecycle semantics.
- `STLB-RPT-0024` — Verified standalone socket library and transport contract.

## 15. Revision History

| Date | Author | Description |
|---|---|---|
| 2026-11-03 | Stdlib Team | Initial authored plan and completed implementation. |
