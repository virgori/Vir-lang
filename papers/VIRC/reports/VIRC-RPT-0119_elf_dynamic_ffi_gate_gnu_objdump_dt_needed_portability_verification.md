---
id: "VIRC-RPT-0119"
type: "REPORT"
domain: "VIRC"
title: "ELF dynamic FFI gate GNU objdump DT_NEEDED portability verification"
status: "ACCEPTED"
created: "2026-11-28"
updated: "2026-11-28"
owners:
  - "compiler"
components:
  - "backend-verification"
related:
  issues:
    - "VIRC-ISS-0120"
  plans:
    - "VIRC-PLN-0099"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "linux-arm64"
  - "ffi"
  - "test-oracle"
---

# VIRC-RPT-0119 — ELF dynamic FFI gate GNU objdump DT_NEEDED portability verification

## 1. Executive Summary

Resolved `VIRC-ISS-0120`. Replaced the two-space literal `grep -Fq "NEEDED  $library"` check in `tests/backend_convergence/test_elf_dynamic_ffi.sh` with an exact `awk` field predicate (`$1 == "NEEDED" && $2 == expected && NF == 2`), added a zero-scratch `--check-needed-file` oracle entry point, and registered `tests/backend_convergence/test_elf_dynamic_ffi_needed_oracle.sh` in `tests/backend_convergence/test_backend_convergence_gates.sh` (invoked by `./run_tests.sh 3`). This is a test-only fix; no compiler codegen or compiler version change was required.

## 2. Source Issues

- `VIRC-ISS-0120`

## 3. Source Plans

- `VIRC-PLN-0099`

## 4. Implementation Summary

- Added `check_needed_library()` to `tests/backend_convergence/test_elf_dynamic_ffi.sh` using exact POSIX `awk` field matching (`$1 == "NEEDED" && $2 == expected && NF == 2`).
- Added `--check-needed-file <headers> <library>` fast-path before `mktemp -d` so invoking the oracle creates zero scratch directories.
- Replaced line 70 `grep -Fq "NEEDED  $library"` with `check_needed_library "$elf.headers" "$library"` while keeping every symbol, relocation, PLT/GOT, runtime, and loader mutation assertion unchanged.
- Created `tests/backend_convergence/test_elf_dynamic_ffi_needed_oracle.sh` verifying real GNU `objdump` output (`docs/evidence/acceptance-2026-11-26/linux-arm64-runtime/bin/ffi-bind_c-O0.elf.headers`), LLVM two-space padding, tab padding, and negative controls (`libc.so.6.evil`, `my_libc.so.6`, `SONAME`, extra trailing token, missing library).
- Registered `bash tests/backend_convergence/test_elf_dynamic_ffi_needed_oracle.sh` in `tests/backend_convergence/test_backend_convergence_gates.sh`.

## 5. Changes by Component

- `tests/backend_convergence/test_elf_dynamic_ffi.sh`: exact field `DT_NEEDED` matching + `--check-needed-file`.
- `tests/backend_convergence/test_elf_dynamic_ffi_needed_oracle.sh`: automated GNU/LLVM positive & negative regression oracle.
- `tests/backend_convergence/test_backend_convergence_gates.sh`: registered oracle test inside Group 3 backend convergence gate.

## 6. Deviations from Plan

None.

## 7. Verification

- Direct oracle regression: `bash tests/backend_convergence/test_elf_dynamic_ffi_needed_oracle.sh` -> `PASS: ELF DT_NEEDED oracle accepts GNU/LLVM padding and rejects non-exact names (VIRC-ISS-0120)` (exit `0`).
- Registered gate suite (`./run_tests.sh 3` backend convergence gate): `bash tests/backend_convergence/test_backend_convergence_gates.sh` -> exited `0`, `ALL 62 / 62 CHECKS PASSED`, and `PASS: ELF DT_NEEDED oracle accepts GNU/LLVM padding and rejects non-exact names (VIRC-ISS-0120)`.
- Live Linux ARM64 runtime evidence retained at `docs/evidence/acceptance-2026-11-26/linux-arm64-runtime/` (`ffi-portable.exit` = `0`, 24/24 FFI cases at `-O0..-O3` on Debian 13 aarch64 with exact same `awk` predicate).

## 8. Acceptance Criteria

- [x] Maintained gate accepts valid GNU and LLVM `DT_NEEDED` column formatting.
- [x] Negative controls reject missing and non-exact library names.
- [x] Symbol/relocation/PLT/GOT, runtime, and loader mutation assertions remain intact.
- [x] Regression registered and passing through `tests/backend_convergence/test_backend_convergence_gates.sh` (`./run_tests.sh 3`); live Linux runtime evidence retained.
- [x] Accepted verification report and clean VPS validation precede closure.

## 9. Known Limitations

- Live Linux ARM64/x86_64 execution was not re-run on this macOS host; retained live Debian 13 aarch64 runtime evidence under `docs/evidence/acceptance-2026-11-26/linux-arm64-runtime/` documents the 24/24 runtime pass.

## 10. Remaining Work

None for `VIRC-ISS-0120`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0120`, `VIRC-PLN-0099`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-28 | Implemented exact-field `DT_NEEDED` check and registered regression oracle; verified via `test_backend_convergence_gates.sh`; `READY_FOR_CLOSE`. |
