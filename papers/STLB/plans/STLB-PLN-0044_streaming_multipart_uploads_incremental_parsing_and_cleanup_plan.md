---
id: "STLB-PLN-0044"
type: "PLAN"
domain: "STLB"
title: "Streaming Multipart Uploads Incremental Parsing Limits Cancellation and Cleanup Plan"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "streams"
  - "multipart"
  - "upload"
  - "intervir-http"
related:
  issues:
    - "STLB-ISS-0047"
  plans: []
  reports:
    - "STLB-RPT-0044"
supersedes: null
superseded_by: null
tags:
  - "multipart"
  - "streaming"
  - "upload"
  - "vps-plan"
---

# STLB-PLN-0044 — Streaming Multipart Uploads Incremental Parsing Limits Cancellation and Cleanup Plan

## 1. Objective

Deliver a reusable incremental byte-stream and MIME multipart form-data engine in `stdlib/vir/net/multipart.vri` with canonical documentation in `stdlib/registry/multipart.md`. The implementation fulfills all requirements of `STLB-ISS-0047`:
1. Incremental chunk-by-chunk state machine parsing with sliding window delimiter matching across arbitrary chunk boundaries.
2. Complete binary data and embedded NUL byte preservation.
3. Configurable resource limits (part count, part size, header size, total payload size) with explicit observable error codes.
4. Bounded-memory streaming upload disk spill sinks for large file uploads.
5. Immediate upload cancellation and automatic cleanup of partial temporary files on error or abort.
6. Support for $> 16$ parts, removing the legacy hardcoded limit.
7. Full backward-compatibility with legacy pointer-based callers.
8. Strict compliance with `VIR-SPC-0020` API naming standards.

## 2. Source Issues

- `STLB-ISS-0047`: Streaming multipart uploads need incremental parsing limits cancellation and cleanup contracts.

## 3. Scope

- **In scope**:
  - `stdlib/vir/net/multipart.vri`: Core entities (`MultipartLimits`, `MultipartPart`, `MultipartParser`, `MultipartNamespace`), streaming feed loop, boundary extraction, disk spill file sink, cancellation, cleanup, and legacy adapters.
  - `stdlib/stdlib.vri`: Registration of `net.multipart` and `binding.multipart`.
  - `stdlib/registry/multipart.md`: Canonical API specification conforming to `SCHEMA.md` and `VIR-SPC-0020`.
  - Contract test `tests/spec_gap_contract/test_stdlib_multipart_contract.vri` verified across all four optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`).
- **Out of scope**:
  - External cloud object-storage SDKs (an adapter boundary is provided via disk file sink).
  - Low-level network socket handling.

## 4. Current Architecture

Previously, `stdlib/vir/net/multipart.vri` only exposed a legacy `multipart_parse` function requiring the entire payload in memory upfront, restricted to a hardcoded `MP_MAX_PARTS = 16`, with no streaming cancellation, bounded peak memory, or disk spill facilities.

## 5. Proposed Architecture

Introduce an incremental streaming state machine in `net.multipart`:
- Resource limits: `entity MultipartLimits(maxParts, maxPartSize, maxHeaderSize, maxTotalSize)`.
- Parsed part record: `entity MultipartPart(name, filename, contentType, dataPtr, dataLength, isFile, tempFilePath)`.
- Streaming parser context: `entity MultipartParser` with sliding candidate delimiter buffer and state machine transitions (`STATE_INIT`, `STATE_HEADER`, `STATE_BODY`, `STATE_DELIM_TAIL`, `STATE_END`).
- Streaming disk sink: file-backed sink streaming directly to `/tmp/vir_up_<pid>_<seq>.tmp` with zero whole-body RAM buffering.
- Lifecycle methods: `multipartDefaultLimits`, `multipartExtractBoundary`, `multipartAllocParser`, `multipartFeedChunk`, `multipartFinish`, `multipartCancel`, `multipartCleanup`.
- Legacy adapters: `multipart_extract_boundary`, `multipart_parse`, `multipart_get_part`.

## 6. Design Decisions

- **Sliding Delimiter Buffer**: Candidate delimiter matching with suffix draining preserves all body bytes across arbitrary chunk splits without heap reallocation.
- **Binary/NUL Transparency**: Lengths and buffers are tracked numerically in byte counts rather than relying on null-terminated string lengths.
- **Fail-Safe Cleanup**: Calling `multipartCancel` or encountering an error unlinks all created temporary files from disk (`sys_unlink`), preventing orphaned disk debris.
- **Flat Entity Representation**: Parser fields are maintained directly on `MultipartParser` to comply with Vir memory ownership semantics.
- **VIR-SPC-0020 Naming**: All public methods adhere to `camelCase`, predicates use `is` / `has` prefixes, entities use `PascalCase`, and no arbitrary abbreviations are introduced.

## 7. Implementation Plan

1. Implement streaming state machine and disk spill sink in `stdlib/vir/net/multipart.vri`.
2. Register `net.multipart` alongside `binding.multipart` in `stdlib/stdlib.vri`.
3. Create contract test `tests/spec_gap_contract/test_stdlib_multipart_contract.vri`.
4. Validate contract test across all four optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`).
5. Write `stdlib/registry/multipart.md` conforming to `SCHEMA.md` and `VIR-SPC-0020`.
6. Run `python3 tools/check_registry_naming.py` and `tests/test_registry_naming_gate.sh`.
7. Author completion report `STLB-RPT-0044` and resolve `STLB-ISS-0047`.

## 8. Compatibility

Fully backward-compatible. Legacy callers using `multipart_parse`, `multipart_extract_boundary`, or `multipart_get_part` continue functioning identically.

## 9. Migration

Web handlers migrate from buffered bodies to `multipart.allocParser`, feeding chunks as network packets arrive via `multipart.feedChunk`, streaming file parts directly to disk.

## 10. Validation Plan

- Verify compilation and clean execution across `-O0`, `-O1`, `-O2`, and `-O3` with `./bin/virc`.
- Run `tests/test_registry_naming_gate.sh`.
- Run `./paper validate`.

## 11. Risks

- Disk space exhaustion during file spill: Controlled by explicit `maxTotalSize` and `maxPartSize` bounds, combined with automatic cleanup on cancellation.

## 12. Rollback Strategy

Revert `stdlib/vir/net/multipart.vri` to previous whole-body implementation, remove `net.multipart` mapping, and delete `stdlib/registry/multipart.md`.

## 13. Exit Criteria

- Contract test executes with code 0 and outputs `MULTIPART_MODULE_CONTRACT_OK`.
- All 7 test cases pass across all 4 optimization tiers.
- Registry naming check passes with 0 violations.

## 14. Related Papers

- `STLB-ISS-0047`: Streaming multipart uploads need incremental parsing limits cancellation and cleanup contracts.
- `STLB-RPT-0044`: Verified Streaming Multipart Uploads Incremental Parsing Limits Cancellation and Cleanup Report.
- `VIR-SPC-0020`: Vir API Naming Standard.

## 15. Revision History

- 2026-11-03: Initial release and completed execution for STLB-ISS-0047.
