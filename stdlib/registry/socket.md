---
module: socket
title: Standalone Network Socket Library
summary: Standalone cross-platform networking library providing TCP/UDP socket management, address helpers, DNS resolution, and non-blocking socket options.
source:
  - name: net
    path: vir/net/net.vri
status: draft
---

# Standalone Network Socket Library

The `socket` module provides a comprehensive, memory-safe, portable networking library for TCP and UDP communication. It supports IP and socket address modeling, DNS resolution, connection management, streaming I/O, server listening/accept loops, datagram send/receive operations, and low-level POSIX/Darwin socket options.

## Boundary

| In `socket` | Not in `socket` |
|---|---|
| Cross-platform TCP and UDP socket transport | TLS encryption layer → `tls` |
| IPv4 and SocketAddress modeling | HTTP protocol framing / parsing → `intervir.http` |
| DNS hostname resolution (`dns_lookup`) | Wire-level serialization → [`postgres`](postgres.md), [`json`](json.md) |

## Migration map

| Current symbol | Proposed public | Signature (target) | Implementation source | Action |
|---|---|---|---|---|
| `IpAddr` | `socket.IpAddress` | `entity IpAddress: b0, b1, b2, b3` | `vir/net/net.vri` | rename |
| `SocketAddr` | `socket.Address` | `entity Address: ip: IpAddress, portNumber: int` | `vir/net/net.vri` | rename |
| `TcpStream` | `socket.TcpStream` | `entity TcpStream: fd, peer: Address` | `vir/net/net.vri` | keep |
| `TcpListener` | `socket.TcpListener` | `entity TcpListener: fd, local: Address` | `vir/net/net.vri` | keep |
| `TcpClient` | `socket.TcpClient` | `entity TcpClient: stream: TcpStream, address: Address` | `vir/net/net.vri` | rename |
| `UdpSocket` | `socket.UdpSocket` | `entity UdpSocket: fd, local: Address` | `vir/net/net.vri` | keep |
| `UdpPacket` | `socket.UdpPacket` | `entity UdpPacket: bytesRead: int, address: Address` | `vir/net/net.vri` | rename |
| `ipv4` | `socket.ipv4` | `socket.ipv4(b0: int, b1: int, b2: int, b3: int) -> IpAddress` | `vir/net/net.vri` | keep |
| `socketAddress` | `socket.address` | `socket.address(ip: IpAddress, port: int) -> Address` | `vir/net/net.vri` | rename |
| `socket_addr` | `socket.address` | `socket.address(b0: int, b1: int, b2: int, b3: int, port: int) -> Address` | `vir/net/net.vri` | rename |
| `tcp_connect` | `socket.connect` | `socket.connect(host: string, port: int) -> Option of (TcpStream)` | `vir/net/net.vri` | rename |
| `tcp_listen` | `socket.listen` | `socket.listen(ip: string, port: int) -> Option of (TcpListener)` | `vir/net/net.vri` | rename |
| `tcp_accept` | `socket.accept` | `socket.accept(ref listener: TcpListener) -> Option of (TcpClient)` | `vir/net/net.vri` | rename |
| `tcp_close` | `socket.close` | `socket.close(ref stream: TcpStream)` | `vir/net/net.vri` | rename |
| `tcp_read` | `socket.read` | `socket.read(ref stream: TcpStream, buf: ptr, maxLen: int) -> int` | `vir/net/net.vri` | rename |
| `tcp_write` | `socket.write` | `socket.write(ref stream: TcpStream, buf: ptr, len: int) -> int` | `vir/net/net.vri` | rename |
| `udp_bind` | `socket.udpBind` | `socket.udpBind(ip: string, port: int) -> Option of (UdpSocket)` | `vir/net/net.vri` | rename |
| `udp_send_to` | `socket.sendTo` | `socket.sendTo(ref sock: UdpSocket, target: Address, buf: ptr, len: int) -> int` | `vir/net/net.vri` | rename |
| `udp_recv_from` | `socket.receiveFrom`| `socket.receiveFrom(ref sock: UdpSocket, buf: ptr, maxLen: int) -> Option of (UdpPacket)` | `vir/net/net.vri` | rename |

## API

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `socket.IpAddress` | `socket.IpAddress` | `entity IpAddress` | stable |
| `socket.Address` | `socket.Address` | `entity Address` | stable |
| `socket.TcpStream` | `socket.TcpStream` | `entity TcpStream` | stable |
| `socket.TcpListener` | `socket.TcpListener` | `entity TcpListener` | stable |
| `socket.TcpClient` | `socket.TcpClient` | `entity TcpClient` | stable |
| `socket.UdpSocket` | `socket.UdpSocket` | `entity UdpSocket` | stable |
| `socket.UdpPacket` | `socket.UdpPacket` | `entity UdpPacket` | stable |
| `socket.ipv4` | `socket.ipv4` | `ipv4(a: int, b: int, c: int, d: int) -> IpAddress` | stable |
| `socket.address` | `socket.address` | `socketAddress(ip: IpAddress, port: int) -> Address` | stable |
| `socket.connect` | `socket.connect` | `socket.connect(host: string, port: int) -> Option of (TcpStream)` | stable |
| `socket.listen` | `socket.listen` | `socket.listen(ip: string, port: int) -> Option of (TcpListener)` | stable |
| `socket.accept` | `socket.accept` | `socket.accept(ref listener: TcpListener) -> Option of (TcpClient)` | stable |
| `socket.close` | `socket.close` | `socket.close(ref stream: TcpStream)` | stable |
| `socket.read` | `socket.read` | `socket.read(ref stream: TcpStream, buffer: ptr, maxLength: int) -> int` | stable |
| `socket.write` | `socket.write` | `socket.write(ref stream: TcpStream, buffer: ptr, length: int) -> int` | stable |
| `socket.udpBind` | `socket.udpBind` | `socket.udpBind(ip: string, port: int) -> Option of (UdpSocket)` | stable |
| `socket.sendTo` | `socket.sendTo` | `socket.sendTo(ref sock: UdpSocket, target: Address, buffer: ptr, length: int) -> int` | stable |
| `socket.receiveFrom`| `socket.receiveFrom`| `socket.receiveFrom(ref sock: UdpSocket, buffer: ptr, maxLength: int) -> Option of (UdpPacket)` | stable |

## Types

### `IpAddr`
```vir
entity IpAddr:
    b0: int,
    b1: int,
    b2: int,
    b3: int
end.
```
IPv4 address structure representing octets `b0.b1.b2.b3`.

### `SocketAddr`
```vir
entity SocketAddr:
    ip: IpAddr,
    portNum: int
end.
```
Combined network address consisting of an IP address and a 16-bit port number.

### `TcpStream`
```vir
entity TcpStream:
    fd: int,
    peer: SocketAddr
end.
```
Represents an active, connected TCP stream socket.

### `TcpListener`
```vir
entity TcpListener:
    fd: int,
    local: SocketAddr
end.
```
Represents a bound TCP listening socket ready to accept incoming connections.

### `TcpClient`
```vir
entity TcpClient:
    stream: TcpStream,
    addr: SocketAddr
end.
```
Represents a connection accepted by `tcp_accept`, pairing the connected stream with the peer socket address.

### `UdpSocket`
```vir
entity UdpSocket:
    fd: int,
    local: SocketAddr
end.
```
Represents a bound UDP datagram socket.

### `UdpPacket`
```vir
entity UdpPacket:
    bytes_read: int,
    addr: SocketAddr
end.
```
Represents a received UDP datagram result containing the byte count and the sender's socket address.

## Address Functions

### `ipv4`
```vir
ipv4(a: int, b: int, c: int, d: int) -> IpAddr
```
Constructs an `IpAddr` from four octets.

### `socketAddress`
```vir
socketAddress(ip: IpAddr, port: int) -> SocketAddr
```
Constructs a `SocketAddr` from an `IpAddr` and port.

### `socket_addr`
```vir
socket_addr(a: int, b: int, c: int, d: int, port: int) -> SocketAddr
```
Constructs a `SocketAddr` directly from four octets and a port number.

### `localhost`
```vir
localhost(port: int) -> SocketAddr
```
Returns a `SocketAddr` targeting loopback `127.0.0.1` on the specified port.

## TCP Functions

### `tcp_connect_addr`
```vir
tcp_connect_addr(addr: SocketAddr) -> Result
```
Initiates a TCP connection to the given `SocketAddr`. Returns `Success(TcpStream)` on success or `Failure(int)` with the error code.

### `tcp_connect`
```vir
tcp_connect(ip: IpAddr, port: int) -> Result
```
Connects to the given IP address and port.

### `tcp_connect_host`
```vir
tcp_connect_host(host: string, port: int) -> Result
```
Resolves the hostname and connects via TCP.

### `tcp_listen`
```vir
tcp_listen(addr: SocketAddr, backlog: int) -> Result
```
Binds to `addr`, configures `SO_REUSEADDR`, and starts listening with the specified connection queue `backlog`. Returns `Success(TcpListener)`.

### `tcp_accept`
```vir
tcp_accept(listener: TcpListener) -> Result
```
Accepts an incoming TCP connection. Returns `Success(TcpClient)` containing the peer stream and remote address.

### `tcp_read`
```vir
tcp_read(stream: TcpStream, buf: ptr, len: int) -> int
```
Reads up to `len` bytes from the stream into `buf`. Returns byte count or negative on error.

### `tcp_write`
```vir
tcp_write(stream: TcpStream, buf: ptr, len: int) -> int
```
Writes `len` bytes from `buf` to the stream.

### `tcp_write_string`
```vir
tcp_write_string(stream: TcpStream, s: string) -> int
```
Writes a string to the stream.

### `tcp_write_all_string`
```vir
tcp_write_all_string(stream: TcpStream, s: string) -> int
```
Repeatedly writes until the entire string buffer is flushed.

### `tcp_read_all_string`
```vir
tcp_read_all_string(stream: TcpStream) -> string
```
Reads until EOF (connection close) using a dynamically resizing buffer and returns the result as a Vir `string`.

### `tcp_close`
```vir
tcp_close(stream: TcpStream)
```
Closes the connected TCP stream socket.

### `listener_close`
```vir
listener_close(listener: TcpListener)
```
Closes the TCP listener socket.

## UDP Functions

### `udp_bind`
```vir
udp_bind(addr: SocketAddr) -> Result
```
Creates and binds a UDP datagram socket to `addr`. Returns `Success(UdpSocket)` or `Failure(int)`.

### `udp_send_to`
```vir
udp_send_to(sock: UdpSocket, buf: ptr, len: int, to_addr: SocketAddr) -> Result
```
Sends a datagram of `len` bytes from `buf` to `to_addr`. Returns `Success(bytes_sent)` or `Failure(int)`.

### `udp_recv_from`
```vir
udp_recv_from(sock: UdpSocket, buf: ptr, max_len: int) -> Result
```
Receives a datagram into `buf`. Returns `Success(UdpPacket)` containing byte count and sender address, or `Failure(int)`.

### `udp_close`
```vir
udp_close(sock: UdpSocket)
```
Closes the UDP datagram socket.

## Low-Level Socket Options

### `native_socket_set_reuseaddr`
```vir
native_socket_set_reuseaddr(fd: int, on: bool) -> int
```
Enables or disables `SO_REUSEADDR` on socket descriptor `fd`.

### `native_socket_set_nonblocking`
```vir
native_socket_set_nonblocking(fd: int, on: bool) -> int
```
Toggles `O_NONBLOCK` via `sys_fcntl(fd, F_GETFL / F_SETFL)`.

### `native_socket_set_nodelay`
```vir
native_socket_set_nodelay(fd: int, on: bool) -> int
```
Enables or disables `TCP_NODELAY` (`IPPROTO_TCP` option 1) to disable Nagle's algorithm.

## Verification and Tests

- Canonical verification contract: `tests/spec_gap_contract/test_stdlib_socket_contract.vri` (100% PASS across `-O0`, `-O1`, `-O2`, `-O3`).
- Socket transport tests: IPv4 address modeling, TCP loopback connect/listen/accept, stream read/write roundtrip, and UDP bind/sendto/recvfrom.
- Semantic validation: `./bin/virc stdlib/vir/net/net.vri --check --json` passes with zero diagnostics.

