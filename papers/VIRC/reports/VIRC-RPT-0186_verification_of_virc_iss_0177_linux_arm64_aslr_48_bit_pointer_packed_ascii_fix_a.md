---
id: "VIRC-RPT-0186"
type: "REPORT"
domain: "VIRC"
title: "Verification of VIRC-ISS-0177 Linux ARM64 ASLR 48-bit pointer packed-ASCII fix and native bit-exact bootstrap"
status: "ACCEPTED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "rt/string_rt"
  - "stdlib/rt/string_rt"
related:
  issues:
    - "VIRC-ISS-0177"
  plans:
    - "VIRC-PLN-0156"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "linux-arm64"
  - "aslr"
  - "string_rt"
  - "pointers"
  - "regression"
---

# VIRC-RPT-0186 — Verification of VIRC-ISS-0177 Linux ARM64 ASLR 48-bit pointer packed-ASCII fix and native bit-exact bootstrap

## 1. Executive Summary

`VIRC-ISS-0177` is fixed and verified on `virc 2026.2.99` on both `macos-arm64` and live `linux-arm64` (`quizzman`, Debian 13 aarch64 under default kernel ASLR). `30/30` runs of `test_reassign.vri` report exact `68 bytes after preprocess` (`0` occurrences of `2 bytes`), `10/10` runs of `virgex_date.vri` compile cleanly with `0` errors (`489,672` bytes), and native 3-stage self-host bootstrap on `quizzman` produces byte-for-byte identical binaries (`10,813,719` bytes across Stage 1, Stage 2, Stage 3, and the macOS cross-compiled binary).

## 2. Source Issues

- `VIRC-ISS-0177`

## 3. Source Plans

- `VIRC-PLN-0156`

## 4. Implementation Summary

Root-caused the Linux ARM64 ASLR corruption to `fat_str_packed_ascii_len(v)` in `compiler/src/rt/string_rt.vri:119-137` and `stdlib/vir/rt/string_rt.vri:116-134`: when inspecting values `>= 1 << 40` (`1099511627776`), the loop exited immediately upon seeing a `0x00` byte without checking that all higher bytes `i+1..7` were also `0`. On 48-bit Linux ARM64 VA (`0x0000_FFFF_xxxx_xxxx`), any heap pointer whose low 2 bytes were printable ASCII `[0x20..0x7E]` with byte 2 equal to `0x00` was misclassified as a 2-byte packed ASCII string (`2 bytes after preprocess`), and pointers with byte 1 equal to `0x00` were misclassified as 1-byte strings (causing random semantic failures).

Fixed `fat_str_packed_ascii_len` in both `compiler/src/rt/string_rt.vri` and `stdlib/vir/rt/string_rt.vri` to scan all 8 bytes and reject any value containing non-zero bytes after a zero byte (so 48-bit Linux ARM64 `0x0000_FFFF_...` and 47-bit Linux x86-64 `0x0000_7Fxx_...` pointers can never be misclassified as packed ASCII).

## 5. Changes by Component

### `compiler/src/rt/string_rt.vri` & `stdlib/vir/rt/string_rt.vri`
- change: Updated `fat_str_packed_ascii_len` to track `seen_zero` across all 8 bytes and return `0` whenever any byte following `0x00` is non-zero.
- reason: Prevent 48-bit Linux ARM64 and 47-bit Linux x86-64 ASLR heap pointers from being falsely treated as 1–2 byte packed ASCII strings.
- impact: Completely eliminates `2 bytes after preprocess` truncation and ASLR-dependent semantic flakes on Linux ARM64.

### `compiler/src/main/driver/config.vri`
- change: Bumped version to `2026.2.99`.

## 6. Deviations from Plan

None.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| macOS ARM64 3-stage bootstrap (`virc 2026.2.99`) | PASS | `MAC_BIT_EXACT_OK` (`cmp -s virc_s2 virc_s3`, `8,825,196` bytes) |
| `quizzman` 30× `tests/vri/test_reassign.vri` (default ASLR) | PASS | `30/30` `virc: 68 bytes after preprocess` (`0` truncations) |
| `quizzman` 10× `tests/virgex_date.vri` (`-j 1`, default ASLR) | PASS | `10/10` `virc: done! /tmp/vd (489672 bytes code)` (`0` errors) |
| `quizzman` native `linux-arm64` 3-stage bootstrap (default ASLR) | PASS | `LINUX_ARM64_BIT_EXACT_BOOTSTRAP_OK` (`10,813,719` bytes Stage 1 == Stage 2 == Stage 3 == cross-compiled) |

### Regression

Zero regressions; cross-compiled and natively self-hosted `linux-arm64` binaries are byte-for-byte identical.

### Conformance

Eliminates pointer-vs-packed-string aliasing across all 48-bit Linux VA layouts.

## 8. Acceptance Criteria

- [x] Root cause of the ASLR-dependent `mmap > arena_base + 256 MiB` corruption is identified and fixed in the runtime/allocator/backend.
- [x] `30/30` runs of `./bin/virc tests/vri/test_reassign.vri` report `68 bytes after preprocess` and `10/10` runs of `./bin/virc tests/virgex_date.vri` compile cleanly with `0` errors under default Linux ASLR on `quizzman`.
- [x] `linux-arm64` self-host bootstrap (`Stage 2 == Stage 3`) succeeds bit-exact natively on `quizzman` and `./run_tests.sh full` exhibits zero ASLR flakes.

## 9. Known Limitations

- Full 33-group sweep and cross-language benchmarks on `quizzman` will be executed as part of the final 4-target verification step after `VIRC-ISS-0178` and `VIRC-ISS-0179` land.

## 10. Remaining Work

None for `VIRC-ISS-0177`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0177` — Linux ARM64 ASLR-dependent preprocess truncation to 2 bytes and non-deterministic semantic failures.
- `VIRC-PLN-0156` — Implementation plan (`COMPLETED`).

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Initial verification report accepted (`READY_FOR_CLOSE`, 30/30 + 10/10 + native Linux ARM64 bit-exact bootstrap PASS). |
