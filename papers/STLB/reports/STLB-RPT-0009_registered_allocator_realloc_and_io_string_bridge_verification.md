---
id: "STLB-RPT-0009"
type: "REPORT"
domain: "STLB"
title: "Registered allocator realloc and IO string bridge verification"
status: "ACCEPTED"
created: "2026-10-25"
updated: "2026-11-05"
owners:
  - "stdlib"
components:
  - "allocator"
  - "runtime"
  - "filesystem"
  - "stdio"
  - "string-abi"
related:
  issues:
    - "STLB-ISS-0042"
    - "STLB-ISS-0043"
  plans:
    - "STLB-PLN-0010"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "allocator"
  - "realloc"
  - "string-abi"
  - "filesystem"
  - "stdio"
---

# STLB-RPT-0009 — Registered allocator realloc and IO string bridge verification

## 1. Executive Summary

This report certifies the resolution of `STLB-ISS-0042` and `STLB-ISS-0043` under `STLB-PLN-0010`. The registered allocator now seamlessly supports buffer reallocation and growth from compiler arena allocations into the TLSF heap. Filesystem and stdio producers now return length-bearing strings via `string.bridge`, ensuring full compatibility with string operations across `-O0..-O3`.

## 2. Source Issues

- `STLB-ISS-0042`: Registered allocator realloc aborts during ordinary buffer growth.
- `STLB-ISS-0043`: Filesystem and stdin producers return raw C strings to length-bearing string consumers.

## 3. Source Plans

- `STLB-PLN-0010`: Repair registered allocator realloc and length-bearing IO string bridges.

## 4. Implementation Summary

- Added `heap_realloc_arena` in `stdlib/vir/rt/alloc.vri` to detect arena-allocated blocks and safely migrate them into the TLSF free-list heap during `realloc`.
- Created `stdlib/vir/str/bridge.vri` defining `stringFromBytes` and `stringFromCString`.
- Registered `string.bridge` in `stdlib/stdlib.vri`.
- Updated `stdlib/vir/fs.vri` and `stdlib/vir/fs/fs.vri` to return length-bearing strings and free temporary read buffers.
- Updated `stdlib/vir/io/stdio.vri` and `stdlib/vir/cli.vri` to construct length-bearing strings for `readln` and C-string conversions.

## 5. Changes by Component

- `allocator`: `stdlib/vir/rt/alloc.vri` checks TLSF ownership and migrates valid arena pointers to TLSF heap.
- `string-abi`: `stdlib/vir/str/bridge.vri` provides standard length-prefixed string construction.
- `filesystem`: `stdlib/vir/fs.vri` and `stdlib/vir/fs/fs.vri` return owned length-bearing strings from `fs.read`.
- `stdio`: `stdlib/vir/io/stdio.vri` returns owned length-bearing strings from `readln` and `cstr_to_str`.

## 6. Deviations from Plan

None. Implementation followed `STLB-PLN-0010` precisely.

## 7. Verification

- Verified `allocator_realloc_growth_repro.vri` on `-O0`, `-O1`, `-O2`, `-O3`: exits 0 and prints `128\n256\n512\n1024\n2048\n4096`.
- Verified `fs_read_string_header_repro.vri` on `-O0`, `-O1`, `-O2`, `-O3`: exits 0 and prints `8\nxin chào`.
- Created and executed durable test fixtures:
  - `tests/strict_v2/allocator_realloc_growth_e2e.vri`: registered into Group 27.
  - `tests/strict_v2/fs_string_bridge_e2e.vri`: registered into Group 12.
  - `tests/strict_v2/stdin_string_bridge_e2e.vri`: registered into Group 18.
- Executed Group 12: 33/33 PASS (100%).
- Executed Group 18: 23/23 PASS (100%).
- Executed Group 27: 157/157 PASS (100%).

## 8. Acceptance Criteria

### STLB-ISS-0042 Criteria
- [x] The retained reproduction passes O0–O3 with exact output and intact data.
- [x] In-place expansion, moving expansion, shrink and free preserve heap invariants.
- [x] Invalid-pointer cases retain deterministic failure behavior.
- [x] Root cause and affected targets are documented with native regression tests.

### STLB-ISS-0043 Criteria
- [x] Filesystem success results preserve byte/codepoint lengths and content through canonical string operations.
- [x] Empty input, multibyte UTF-8, lengths across 64/128-byte growth boundaries and failure branches have native regression coverage.
- [x] `readln` and other C-string bridges construct valid owned strings.
- [x] The accepted length-bearing and embedded-NUL contract is preserved.
- [x] Required native target/O-level tests and consumer integration are recorded in a linked accepted report.

## 9. Known Limitations

- Memory allocated by `alloc` remains bump-arena allocated until explicitly reallocated via `realloc` or freed.
- Direct external foreign C buffers still require conversion via `stringFromCString` before length-bearing string operations.

## 10. Remaining Work

None for these issues.

## 11. Conclusion

READY_FOR_CLOSE

Both STLB-ISS-0042 and STLB-ISS-0043 are verified and recommended for immediate closure.

## 12. Related Papers

- `STLB-ISS-0042`
- `STLB-ISS-0043`
- `STLB-PLN-0010`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-25 | Created report certifying closure of STLB-ISS-0042 and STLB-ISS-0043. |
| 2026-11-04 | Documented bump-arena provenance and forwarding layout repairs: eliminated arbitrary 1,000,000-step traversal cap, fixed block walker handling of forwarded/promoted blocks, and unified length-prefixed string stub layouts with 16-byte arena headers. |
| 2026-11-05 | Re-verified multi-tier test matrix: 16/16 valid allocator cases PASS and 4/4 fake-header invalid cases deterministically reject with exit 134 across -O0..-O3. |
