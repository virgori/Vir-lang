---
id: "VIRC-PLN-0156"
type: "PLAN"
domain: "VIRC"
title: "Fix fat_str_packed_ascii_len 8-byte validation for 48-bit Linux ARM64 ASLR pointers"
status: "COMPLETED"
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
  plans: []
  reports:
    - "VIRC-RPT-0186"
supersedes: null
superseded_by: null
tags:
  - "linux-arm64"
  - "aslr"
  - "string_rt"
  - "pointers"
  - "regression"
---

# VIRC-PLN-0156 — Fix fat_str_packed_ascii_len 8-byte validation for 48-bit Linux ARM64 ASLR pointers

## 1. Objective

Eliminate the Linux ARM64 48-bit ASLR pointer misclassification bug in `fat_str_packed_ascii_len` that caused ~20% of `virc` runs on `quizzman` to report `2 bytes after preprocess` and non-deterministic semantic errors.

## 2. Source Issues

- `VIRC-ISS-0177` — Linux ARM64 ASLR-dependent preprocess truncation to 2 bytes and non-deterministic semantic failures.
- `VIRC-RPT-0186` — Verification report (`READY_FOR_CLOSE`).

## 3. Scope

### In Scope
- `compiler/src/rt/string_rt.vri` (`fat_str_packed_ascii_len`): validate all 8 bytes of `v`; once a zero byte is encountered (`seen_zero = 1`), any subsequent non-zero high byte (such as `0xFF` in a 48-bit Linux ARM64 pointer `0x0000_FFFF_xx00_yyzz` or `0x7F` in a 47-bit Linux x86-64 pointer) must immediately return `0`.
- `stdlib/vir/rt/string_rt.vri` (`fat_str_packed_ascii_len`): apply the identical 8-byte validation fix so compiled user/stdlib binaries on Linux ARM64/x86-64 are equally immune.
- `compiler/src/main/driver/config.vri`: bump version to `2026.2.99`.

### Out of Scope
- `x86_64` self-host cross-compilation and TCO/sqrtsd fixes (`VIRC-ISS-0178`, `VIRC-ISS-0179`).

## 4. Current Architecture

In `compiler/src/rt/string_rt.vri:119-137` (and `stdlib/vir/rt/string_rt.vri:116-134`), `fat_str_packed_ascii_len(v)` checked `if v < 1099511627776 do out 0 end` (`1 << 40`) and then looped `i = 0..7`: when it hit `b == 0` (e.g., byte 2 = `0x00` in a 48-bit Linux ARM64 heap pointer `0x0000_FFFF_xx00_2030`), it broke out early via `i = 8` without verifying that bytes `i+1..7` were also `0`. Consequently, every 48-bit Linux ARM64 fat-string pointer whose low 2 bytes fell in printable ASCII `[0x20..0x7E]` and whose 3rd byte was `0x00` was misclassified by `fat_str_len(source_fat)` as a 2-byte packed ASCII string (`2 bytes after preprocess`), and any fat-string pointer with `b0 in [32..126], b1 == 0` was misclassified as a 1-byte string (`virgex_date.vri` non-deterministic semantic errors).

## 5. Proposed Architecture

Track `seen_zero = 0` across all 8 bytes `i = 0..7`:
- If `seen_zero == 1`: if `b != 0`, immediately `out 0`.
- Else if `b == 0`: set `seen_zero = 1`.
- Else if `b >= 32 & b <= 126`: increment `n`.
- Else: `out 0`.

Since every 48-bit Linux ARM64 `mmap` pointer (`0x0000_FFFF_xxxx_xxxx`) and 47-bit Linux x86-64 `mmap` pointer (`0x0000_7Fxx_xxxx_xxxx`) has byte 5 `>= 0x7F > 126`, no Linux heap pointer can ever pass `fat_str_packed_ascii_len`.

## 6. Design Decisions

- Preserves exact packed-ASCII semantics for legitimate zero-padded 6..8-byte ASCII immediates while making false positives on 48-bit Linux ARM64 / 47-bit Linux x86-64 pointers mathematically impossible.

## 7. Implementation Plan

1. Update `fat_str_packed_ascii_len` in `compiler/src/rt/string_rt.vri` and `stdlib/vir/rt/string_rt.vri`.
2. Bump `compiler/src/main/driver/config.vri` to `2026.2.99`.
3. Run 3-stage bit-exact self-host bootstrap on macOS ARM64.
4. Cross-compile `linux-arm64`, rsync repo + deploy `virc 2026.2.99` to `quizzman`, verify `30/30` `test_reassign.vri` (`68 bytes`) and `10/10` `virgex_date.vri` (`0 error(s)`) under default ASLR, and run native 3-stage bit-exact self-host bootstrap on `quizzman`.

## 8. Compatibility

100% backward-compatible on all architectures and operating systems.

## 9. Migration

None required.

## 10. Validation Plan

- 3-stage bit-exact bootstrap on `macos-arm64` (`cmp -s virc_s2 virc_s3`).
- `30/30` runs of `./bin/virc tests/vri/test_reassign.vri` on `quizzman` under default ASLR report `68 bytes after preprocess`.
- `10/10` runs of `./bin/virc -j 1 tests/virgex_date.vri` on `quizzman` under default ASLR report `0 error(s)`.
- Native `linux-arm64` 3-stage bit-exact self-host bootstrap on `quizzman` (`cmp -s virc_s2 virc_s3`).

## 11. Risks

None: strictly tightens packed-ASCII validation against impossible non-zero trailing bytes.

## 12. Rollback Strategy

Revert the single commit for `VIRC-ISS-0177`.

## 13. Exit Criteria

- All 3 acceptance criteria in `VIRC-ISS-0177` verified and checked on `quizzman` under default Linux ASLR.
- `VIRC-RPT-0186` accepted, `VIRC-ISS-0177` closed, VPS validated, 1 dedicated local commit created.

## 14. Related Papers

- `VIRC-ISS-0177` — Linux ARM64 ASLR-dependent preprocess truncation to 2 bytes and non-deterministic semantic failures.
- `VIRC-RPT-0186` — Verification report (`READY_FOR_CLOSE`).

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Initial plan approved for `VIRC-ISS-0177`. |
| 2026-12-21 | Completed and verified in `VIRC-RPT-0186` (`virc 2026.2.99`, native Linux ARM64 bit-exact bootstrap PASS). |
| 2026-12-21 | Linked VIRC-RPT-0186 |
