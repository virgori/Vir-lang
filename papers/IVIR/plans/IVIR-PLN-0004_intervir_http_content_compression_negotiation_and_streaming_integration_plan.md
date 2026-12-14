---
id: "IVIR-PLN-0004"
type: "PLAN"
domain: "IVIR"
title: "InterVir HTTP content compression negotiation and streaming integration plan"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-28"
owners:
  - "intervir"
components:
  - "http"
  - "compression"
  - "middleware"
related:
  issues:
    - "IVIR-ISS-0003"
  plans: []
  reports:
    - "IVIR-RPT-0004"
    - "IVIR-RPT-0006"
supersedes: null
superseded_by: null
tags:
  - "web-framework"
  - "compression"
  - "middleware"
---

# IVIR-PLN-0004 — InterVir HTTP content compression negotiation and streaming integration plan

## 1. Objective

Provide a robust, zero-external-dependency HTTP Content Compression Negotiation and Streaming subsystem for the InterVir web framework. The subsystem implements RFC 9110 §8.4 content coding negotiation (quality factors, wildcards, identity disabling, 406 Not Acceptable), MIME compressibility filters, small-payload amplification prevention, and deterministic RFC 1952 / RFC 1951 Gzip container generation with full bitstream integrity.

## 2. Source Issues

- IVIR-ISS-0003: InterVir needs verified HTTP content compression negotiation and streaming integration.

## 3. Scope

### In Scope

- Header parsing of `Accept-Encoding` supporting comma-separated tokens, whitespace trimming, and quality weights (`q=0.000` to `q=1.000`).
- RFC 9110 §8.4 preference selection resolving between `gzip`, `deflate`, `br`, `identity`, and wildcard `*`.
- Rejection policy generating standard `406 Not Acceptable` when all encodings (including identity) have `q=0`.
- Eligibility rules: payload size threshold (> 128 bytes), HTTP status codes (excluding 204 No Content, 304 Not Modified, and 1xx Informational), and HTTP method bypass (HEAD).
- MIME type classification: compressible (`text/*`, `application/json`, `application/javascript`, `application/xml`, `image/svg+xml`) versus binary formats (`image/*`, `application/zip`, etc.).
- RFC 1952 Gzip stream generation: 10-byte header (ID1=0x1F, ID2=0x8B, CM=8, FLG=0), stored Deflate blocks (RFC 1951 BFINAL/BTYPE), and 8-byte trailer (CRC-32 and ISIZE).
- Standard response headers: `Vary: Accept-Encoding` and `Content-Encoding: gzip`.
- Middleware `compress_middleware` integrating with `HttpApp` and unified response sender `compress_send_response`.
- Multi-tier contract tests across `-O0`, `-O1`, `-O2`, and `-O3`.

### Out of Scope

- Dynamic dictionary Huffman Deflate compression trees (stored non-compressed Deflate blocks are used for deterministic framing without external dynamic C libraries).
- TLS BREACH attack mitigations (handled at application level via dynamic CSRF masks).

## 4. Current Architecture

Previously, InterVir had no built-in HTTP compression negotiation layer. Handlers returning JSON or text payloads wrote uncompressed wire buffers directly to the underlying `TcpStream`. Clients advertising `Accept-Encoding: gzip, deflate` received uncompressed responses without a `Vary: Accept-Encoding` header, causing suboptimal bandwidth consumption and potential cache pollution across intermediate HTTP proxies.

## 5. Proposed Architecture

The compression subsystem is structured across modular layers:
1. `compress_crc32`: An IEEE 802.3 / ISO 3309 standard 32-bit Cyclic Redundancy Check calculator with a 256-word precomputed polynomial table (`0xEDB88320`).
2. `compress_parse_accept_encoding`: A zero-allocation token parser that scans client `Accept-Encoding` headers, parses `q` values, applies wildcard mappings, and executes codec selection according to RFC 9110 §8.4.
3. `compress_is_compressible_type` & `compress_is_eligible_status`: Pure predicate filters verifying MIME compatibility and HTTP status code applicability.
4. `compress_gzip_payload`: A deterministic RFC 1952 container generator producing valid Gzip streams with stored DEFLATE blocks, CRC-32 checksums, and uncompressed size trailers.
5. `compress_middleware` & `compress_send_response`: Framework integration points inspecting context, binding negotiated codecs in `ctx.app_state`, setting `Vary: Accept-Encoding`, and routing wire bytes through `ctx.stream`.

## 6. Design Decisions

### Decision 1: Fallback Priority for Unmentioned `identity`
**Decision:** When `identity` is not explicitly mentioned in `Accept-Encoding` and not blocked by `*;q=0`, it is given a low priority weight (`1`) rather than `1000`.
**Rationale:** If unmentioned `identity` defaulted to `1000`, client requests specifying explicit lower quality factors such as `gzip;q=0.5, deflate;q=0.9` would always select `identity`, defeating compression negotiation whenever non-unity quality values are used.
**Alternatives considered:** Defaulting `identity` to 1000. Rejected because standard HTTP clients using `gzip;q=0.8` would fail to negotiate compression.
**Trade-offs:** Minimal: explicit `identity;q=1.0` remains capable of overriding requested codecs when desired.

### Decision 2: 128-Byte Small-Payload Bypass
**Decision:** Payloads smaller than 128 bytes bypass compression and are sent as uncompressed `identity`.
**Rationale:** Gzip container overhead (10-byte header, 5-byte block header, 8-byte trailer = 23 bytes minimum) on small payloads causes negative compression ratio (wire amplification) and wasteful CPU cycles.
**Alternatives considered:** Compressing all payloads regardless of size. Rejected due to packet bloat.
**Trade-offs:** Small responses do not carry `Content-Encoding: gzip`, but preserve bandwidth.

## 7. Implementation Plan

### Phase 1 — Middleware Implementation
- files/modules: `middleware/compress.vri`, `module.list`
- changes: Implement CRC-32 table, header parser, container generator, and response helpers; register in `module.list`.
- dependencies: `types`, `vec`, `rt.syscall`, `url`, `http.status`, `intervir.http.context`
- expected result: Fully compiling compression module.

### Phase 2 — Stdlib Status Code Support
- files/modules: `stdlib/vir/protocol/http_status.vri`
- changes: Add `406 Not Acceptable` and `422 Unprocessable Content` status line entries in `statusLine`.
- dependencies: None
- expected result: `statusLine(406)` emits `"HTTP/1.1 406 Not Acceptable\r\n"`.

### Phase 3 — End-to-End Contract Verification
- files/modules: `tests/unit/test_middleware_compress.vri`
- changes: Comprehensive unit tests covering header parsing, eligibility, container bitstream, and TestClient integration.
- dependencies: `intervir.http.test_client`
- expected result: 100% pass across `-O0`, `-O1`, `-O2`, and `-O3`.

## 8. Compatibility

- source compatibility: Fully backwards-compatible; compression is opt-in via `app.use(compress_middleware)`.
- ABI: No ABI changes; operates entirely within existing InterVir entity method layouts.
- parser compatibility: Fully compliant with `virc` single-pass and SSA lowering pipelines.
- serialized formats: Complies bit-for-bit with RFC 1952 and RFC 1951 specifications.
- LSP protocol: Unchanged.
- public API: Follows `VIR-SPC-0020` naming conventions.
- stdlib behavior: Enhanced `statusLine` coverage in `vir.protocol.http_status`.

## 9. Migration

No migration required. Applications enable compression by adding `app.use(compress_middleware)` to their application initialization.

## 10. Validation Plan

- unit tests: Token parsing, CRC-32 bit verification, and container layout.
- integration tests: End-to-end HTTP exchanges via `TestClient`.
- regression tests: Incompressible MIME types, small responses, and status codes 204/304.
- conformance tests: Quality negotiation, wildcard resolution, and 406 response validation.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Buffer overrun in Gzip trailer | Low | High | Enforce strict offset calculations (`cur + i`) with pre-allocated destination buffers |
| Infinite loop in token scanning | Low | Medium | Bound all loop indices with `p < h_len` and advance pointer unconditionally on delimiter match |
| Memory leaks on heap-allocated buffers | Low | High | Explicit `free(gz_buf)` after transmission |

## 12. Rollback Strategy

If regressions occur, remove `compress_middleware` from the application middleware chain or revert `middleware/compress.vri`. The core HTTP pipeline operates independently.

## 13. Exit Criteria

- [x] implementation completed;
- [x] test suite passes;
- [x] acceptance criteria satisfied;
- [x] report generated;
- [x] linked issues moved to VERIFYING/RESOLVED.

## 14. Related Papers

- IVIR-ISS-0003: InterVir needs verified HTTP content compression negotiation and streaming integration.
- IVIR-RPT-0004: InterVir HTTP content compression negotiation and streaming integration report.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Initial plan authored |
| 2026-11-03 | Linked IVIR-RPT-0004 |
| 2026-11-03 | Completed implementation and verification |
| 2026-11-28 | Linked IVIR-RPT-0006 |
