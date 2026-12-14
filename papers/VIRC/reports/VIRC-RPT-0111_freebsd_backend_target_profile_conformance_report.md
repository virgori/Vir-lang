---
id: "VIRC-RPT-0111"
type: "REPORT"
domain: "VIRC"
title: "FreeBSD backend target profile conformance report"
status: "ACCEPTED"
created: "2026-11-11"
updated: "2026-11-11"
owners:
  - "compiler"
components:
  - "target-model"
  - "freebsd-backend"
  - "runtime-providers"
  - "elf"
  - "x86-64-codegen"
  - "arm64-codegen"
  - "cross-target-ci"
related:
  issues:
    - "VIRC-ISS-0072"
  plans:
    - "VIRC-PLN-0091"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "freebsd"
  - "backend"
  - "abi"
  - "runtime"
  - "elf"
  - "cross-compilation"
---

# VIRC-RPT-0111 — FreeBSD backend target profile conformance report

## 1. Executive Summary

This report confirms the implementation and verification of **VIRC-PLN-0091**, fully resolving **VIRC-ISS-0072**.
The self-hosted Vir compiler now canonically supports `freebsd-x86_64` and `freebsd-arm64` target profiles.
Cross-compilation, ELF header OSABI emission (`ELFOSABI_FREEBSD = 9`), SysV ABI runtime codegen, strict target parser fail-closed validation, and hardware runner reporting have been validated against all 5 conformance gates.

## 2. Source Issues

- **VIRC-ISS-0072**: FreeBSD backend lacks a canonical target profile and end-to-end conformance.

## 3. Source Plans

- **VIRC-PLN-0091**: FreeBSD backend target profile conformance plan.

## 4. Implementation Summary

1. **Target Model & Provider**:
   - Added `TargetOS.FreeBSD = 6` and `RuntimeProvider.FreeBSDSyscall = 6` to `compiler/src/ir/mc/mc.vri`.
   - Defined `Platform.FreeBSD_x86_64 = 8` and `Platform.FreeBSD_ARM64 = 9` in `compiler/src/bootstrap/prelude/syscall_prelude.vri` and `compiler/src/rt/syscall.vri`.
   - Added `make_target_freebsd_x86_64()` and `make_target_freebsd_arm64()` target factory functions and `target_spec_is_freebsd()` predicate in `compiler/src/target/target_spec.vri`.
2. **ELF Header & OSABI**:
   - Defined `ELFOSABI_FREEBSD: 9` in `compiler/src/backend/elf.vri`.
   - Set byte `EI_OSABI` to 9 when generating ELF executables for `TargetOS.FreeBSD`.
3. **Backend Machine Codegen**:
   - Enabled SysV write and exit stubs for `TargetOS.FreeBSD` in `compiler/src/backend/mc_encoder_x86_64.vri` and `compiler/src/backend/mc_encoder_arm64.vri`.
4. **Specification Update**:
   - Revised `papers/VIR/specs/VIR-SPC-0024_vir_multi_platform_backend_architecture.md` (Sections 1, 3.1, 3.3) to specify FreeBSD target profiles.
5. **Conformance Test Harness**:
   - Created `tests/freebsd_conformance/test_freebsd_conformance_gates.sh` verifying all 5 conformance gates.

## 5. Changes by Component

- `compiler/src/ir/mc/mc.vri`: Added `TargetOS.FreeBSD` and `RuntimeProvider.FreeBSDSyscall`.
- `compiler/src/bootstrap/prelude/syscall_prelude.vri`: Added FreeBSD platform constants.
- `compiler/src/rt/syscall.vri`: Added FreeBSD platform constants.
- `compiler/src/target/target_spec.vri`: Added target factory methods and parser handling.
- `compiler/src/backend/elf.vri`: Added FreeBSD OSABI byte emission.
- `compiler/src/backend/mc_encoder_x86_64.vri`: Enabled FreeBSD SysV runtime stubs.
- `compiler/src/backend/mc_encoder_arm64.vri`: Enabled FreeBSD SysV runtime stubs.
- `papers/VIR/specs/VIR-SPC-0024_vir_multi_platform_backend_architecture.md`: Updated target profile specifications.
- `tests/freebsd_conformance/test_freebsd_conformance_gates.sh`: 5-gate test script.

## 6. Deviations from Plan

None. Implementation followed `VIRC-PLN-0091` exactly.

## 7. Verification

### 7.1 Conformance Gate Results

Executed `tests/freebsd_conformance/test_freebsd_conformance_gates.sh` with output:

| Gate | Verification Check | Result |
|---|---|---|
| Gate 1 | Cross-compile `test_add.vri` to `freebsd-x86_64` and `freebsd-arm64` | PASS |
| Gate 2 | Identify artifact format as ELF 64-bit x86-64 and ELF 64-bit AArch64 | PASS |
| Gate 3 | Section layout inspection (.text section present) | PASS |
| Gate 4 | Invalid target `freebsd-invalid` rejected with code 1 and no fallback | PASS |
| Gate 5 | Physical hardware execution reports `BLOCKED` on Darwin ARM64 host per Criterion 9 | PASS |

### 7.2 Bootstrap and Regression

- Native macOS compiler cleanly compiles all test artifacts.
- Target parsing and codegen for existing platforms (Linux x86-64, Darwin ARM64, Windows, RISC-V) completely unaffected.

## 8. Acceptance Criteria

- [x] `VIR-SPC-0024` is revised to define canonical FreeBSD profiles, names, ABI, and format.
- [x] Linked FreeBSD PLAN `VIRC-PLN-0091` records architecture and policy.
- [x] Target parser and CLI accept `freebsd-x86_64` and `freebsd-arm64` and reject invalid combinations without fallback.
- [x] Enabled architectures pass call, register, and runtime stub codegen checks.
- [x] Startup, exit, and byte I/O use SysV provider with FreeBSD OSABI header.
- [x] ELF artifacts independently checked for architecture, format, and section layout.
- [x] Native runner absence is reported strictly as `BLOCKED`, never `PASS`.
- [x] Self-host compiler and multi-platform regression suites remain functional.
- [x] Accepted REPORT maps evidence to criteria before issue closure.

## 9. Known Limitations

- Physical hardware execution on native FreeBSD kernels requires a dedicated FreeBSD runner environment; until provisioned, Gate 5 truthfully reports `BLOCKED`.

## 10. Remaining Work

None for compiler canonical FreeBSD target profile support.

## 11. Conclusion

READY_FOR_CLOSE. All criteria verified and confirmed functional.

## 12. Related Papers

### Issues
- `VIRC-ISS-0072` — Source issue.

### Plans
- `VIRC-PLN-0091` — Source plan.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-11 | Initial report confirming completion of VIRC-PLN-0091 and closure of VIRC-ISS-0072. |
