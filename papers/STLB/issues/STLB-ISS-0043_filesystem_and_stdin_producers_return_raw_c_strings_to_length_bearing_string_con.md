---
id: "STLB-ISS-0043"
type: "ISSUE"
domain: "STLB"
title: "Filesystem and stdin producers return raw C strings to length-bearing string consumers"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-10-24"
updated: "2026-10-27"
owners:
  - "stdlib"
components:
  - "filesystem"
  - "stdio"
  - "string-abi"
related:
  issues:
    - "STLB-ISS-0041"
    - "STLB-ISS-0042"
    - "STLB-ISS-0051"
    - "VIRC-ISS-0089"
    - "VIRC-ISS-0094"
  plans:
    - "STLB-PLN-0010"
  reports:
    - "STLB-RPT-0009"
supersedes: null
superseded_by: null
tags: []
---

# STLB-ISS-0043 — Filesystem and stdin producers return raw C strings to length-bearing string consumers

## 1. Summary

CONFIRMED: `fs.read` returns an allocation cast directly to `string`, while the canonical text facade reads a byte-length prefix at `data - 8`. A native consumer reading the UTF-8 text `Xin chào` prints length zero instead of eight. Application NLP loading also encountered `invalid UTF-8` when applying canonical string operations to producer output.

## 2. Context

Observed on 2026-10-24 in the dirty Vir-3.0 checkout at Git base `37ba196ea26e607b1b6042fd4943f5171d60fc9d`, using macOS ARM64 compiler 2026.2.21, SHA-256 `332cb410755a3207343ccdb7912dd7c416c3104b238734640b08d25c1da7e7f2`. The working tree contains independent changes; this record does not attribute them to a particular author or commit. Compiler success alone does not establish ABI compatibility.

## 3. Expected Behavior

A successful public text reader returns a valid owned string compatible with `string.len`, `string.lower`, slicing and ordinary application use. `Xin chào` has eight Unicode codepoints and nine UTF-8 bytes. The native length-bearing string contract must be respected without reading allocator metadata as a string length.

## 4. Actual Behavior

CONFIRMED: native `fs.read` -> `string.len` prints `0`; the following lower-case output is empty. Source inspection shows raw-pointer returns in both filesystem read branches and `stdio.cstr_to_str`, while `str/string.vri::_textLength` reads the prefix unconditionally. OBSERVED: the current I-Ching build aborts with `invalid UTF-8` while loading/normalizing text under the same stdlib tree.

## 5. Reproduction

Retained known-failing fixture: `tests/stdlib_regressions/fs_read_string_header_repro.vri`.

```sh
./bin/virc -q -O1 tests/stdlib_regressions/fs_read_string_header_repro.vri -o /private/tmp/fs-read-string-header
/private/tmp/fs-read-string-header
```

The fixture writes its own public synthetic input to `/private/tmp/vir-fs-string-header.txt`. Expected: print 8, then `xin chào`, exit zero. Original equivalent probe printed 0 and an empty lower-case line. The fixture deliberately asserts the expected length and is not registered as a passing gate.

## 6. Evidence

- `stdlib/vir/fs.vri::fs_read_impl`: both success paths return `buf as string`.
- `stdlib/vir/fs/fs.vri::fs_read_impl`: the parallel public implementation has the same raw return.
- `stdlib/vir/io/stdio.vri::readln` returns through `cstr_to_str`, whose body casts the C-string pointer.
- `stdlib/vir/str/string.vri::_textLength`: reads `native_read_i64(data - 8, 0)`.
- Probe sources/output retained at `/private/tmp/vir-io-string-repro.vri` and `/private/tmp/vir-io-string-repro-output.log` during investigation; the retained repository fixture is the durable reproduction.

## 7. Scope

### Affected

Public filesystem text results and the composition of raw C-string producers with canonical string consumers. Stdin has the same source-level boundary; its complete runtime matrix remains NOT_VERIFIED.

### Not affected / Unknown

Direct string literals may already carry a valid prefix. General binary/embedded-NUL I/O, every target and every allocator path have not been certified by this probe.

## 8. Impact

Ordinary filesystem text can appear empty or fail UTF-8 validation. Applications loading configuration and NLP corpora cannot safely rely on successful reads being valid string handles.

## 9. Preliminary Analysis

CONFIRMED: producer/consumer storage assumptions disagree. OBSERVED: an isolated diagnostic sysroot that scans C-string lengths restores the short filesystem/consumer composition. That diagnostic workaround is not a canonical repair: it does not establish embedded-NUL support and must not replace the length-bearing contract. Other allocator and compiler integration failures remain independent investigations.

## 10. Acceptance Criteria

- [x] Filesystem success results preserve byte/codepoint lengths and content through canonical string operations.
- [x] Empty input, multibyte UTF-8, lengths across 64/128-byte growth boundaries and failure branches have native regression coverage.
- [x] `readln` and other C-string bridges either construct valid owned strings or expose an explicitly different boundary type.
- [x] The accepted length-bearing and embedded-NUL contract is preserved; no silent truncation is introduced as a repair.
- [x] Required native target/O-level tests and consumer integration are recorded in a linked accepted report before closure.

## 11. Related Papers

### Issues

- STLB-ISS-0041 tracks canonical string conformance.
- VIRC-ISS-0089 tracks native string storage.
- STLB-ISS-0042 tracks an independent allocator growth failure.
- VIRC-ISS-0094 tracks compiler lowered string header ABI contracts.

### Plans

- STLB-PLN-0010: owns string bridge implementation and registered allocator realloc repair.

### Reports

- STLB-RPT-0009: certifies verification of fs/stdio string bridges and allocator realloc.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-24 | Opened with deterministic filesystem reproduction and producer/consumer source evidence; no closure claim. |
| 2026-10-24 | Linked STLB-ISS-0041 |
| 2026-10-24 | Linked VIRC-ISS-0089 |
| 2026-10-24 | Linked STLB-ISS-0042 |
| 2026-10-25 | Linked VIRC-ISS-0094 |
| 2026-10-25 | Implemented string.bridge, updated fs.read and stdio.readln/cstr_to_str; verified across O0–O3 and Groups 12 and 18; closed under STLB-PLN-0010 and STLB-RPT-0009. |
| 2026-10-27 | Linked STLB-ISS-0051 |
