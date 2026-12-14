---
id: "VIRC-PLN-0091"
type: "PLAN"
domain: "VIRC"
title: "FreeBSD backend target profile conformance plan"
status: "COMPLETED"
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
  plans: []
  reports:
    - "VIRC-RPT-0111"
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

# VIRC-PLN-0091 — FreeBSD backend target profile conformance plan

## 1. Objective

Deliver canonical FreeBSD target profiles (`freebsd-x86_64` and `freebsd-arm64`) with end-to-end cross-compilation, ELF OSABI identification, SysV ABI runtime provider integration, fail-closed target validation, and physical runner reporting per VPS Standard Criterion 9, fully resolving `VIRC-ISS-0072`.

## 2. Source Issues

- **VIRC-ISS-0072**: FreeBSD backend lacks a canonical target profile and end-to-end conformance.

## 3. Scope

### In Scope
- `compiler/src/ir/mc/mc.vri`: Add `TargetOS.FreeBSD = 6` and `RuntimeProvider.FreeBSDSyscall = 6`.
- `compiler/src/bootstrap/prelude/syscall_prelude.vri` & `compiler/src/rt/syscall.vri`: Define `Platform.FreeBSD_x86_64 = 8` and `Platform.FreeBSD_ARM64 = 9`.
- `compiler/src/target/target_spec.vri`: Implement canonical target factories `make_target_freebsd_x86_64()`, `make_target_freebsd_arm64()`, and `target_spec_is_freebsd()`.
- `compiler/src/backend/elf.vri`: Emit `ELFOSABI_FREEBSD` (9) in ELF header `e_ident[EI_OSABI]`.
- `compiler/src/backend/mc_encoder_x86_64.vri` & `mc_encoder_arm64.vri`: Enable SysV syscall/runtime stubs for `TargetOS.FreeBSD`.
- `papers/VIR/specs/VIR-SPC-0024_vir_multi_platform_backend_architecture.md`: Specify FreeBSD target profiles, calling conventions, and ABI invariants.
- `tests/freebsd_conformance/test_freebsd_conformance_gates.sh`: Comprehensive 5-gate conformance test suite.

### Out of Scope
- FreeBSD 32-bit targets.
- Windows backend (tracked independently under `VIRC-ISS-0071`).

## 4. Current Architecture

Prior to this work, the compiler had no FreeBSD target identity. Specifying `--target freebsd-x86_64` or `--target freebsd-arm64` failed with `unknown target` at CLI validation time. No `TargetOS`, `RuntimeProvider`, or OSABI definitions existed.

## 5. Proposed Architecture

1. **Target Specification & Parsing**:
   - Canonical target names `freebsd-x86_64` and `freebsd-arm64` instantiate `TargetSpec` with `TargetOS.FreeBSD`, `RuntimeProvider.FreeBSDSyscall`, and appropriate architecture flags (x86-64 / ARM64).
   - Invalid target spellings (e.g., `freebsd-invalid`) fail closed immediately with error code `1` and no host fallback.
2. **ELF OSABI Emission**:
   - `compiler/src/backend/elf.vri` defines `ELFOSABI_FREEBSD: 9`.
   - When `os_mc == TargetOS.FreeBSD`, byte 7 of the ELF header (`EI_OSABI`) is explicitly set to `ELFOSABI_FREEBSD`.
3. **Machine Code Codegen**:
   - SysV runtime stubs (write, exit, memory) in `mc_encoder_x86_64.vri` and `mc_encoder_arm64.vri` accept `TargetOS.FreeBSD`.
4. **Physical Runner Gate Accounting**:
   - Following VPS Standard Criterion 9, when tests execute on non-FreeBSD physical hardware (e.g., Darwin host), the physical runner execution gate is verified to report `BLOCKED` with explicit diagnostics, never falsely reporting `PASS`.

## 6. Design Decisions

1. **Strict Fail-Closed Validation**: Target parsing rejects unsupported architectures under `freebsd-*` without guessing or falling back to host defaults.
2. **Standard OSABI Marking**: Setting `ELFOSABI_FREEBSD` ensures proper recognition by the FreeBSD dynamic loader and binary inspection tools (`file`, `readelf`).
3. **Hardware Runner Truthfulness**: Absence of a native FreeBSD test environment is reported strictly as `BLOCKED`.

## 7. Implementation Plan

1. Update `compiler/src/ir/mc/mc.vri` with `TargetOS.FreeBSD` and `RuntimeProvider.FreeBSDSyscall`.
2. Update `syscall_prelude.vri` and `syscall.vri` with platform enum values.
3. Update `target_spec.vri` with factory functions and parser hooks.
4. Update `elf.vri` with `ELFOSABI_FREEBSD`.
5. Update `mc_encoder_x86_64.vri` and `mc_encoder_arm64.vri` for runtime stub emission.
6. Update `VIR-SPC-0024` specification document.
7. Create and run `tests/freebsd_conformance/test_freebsd_conformance_gates.sh`.

## 8. Compatibility

Zero regression to Linux, macOS, Windows, RISC-V, or WebAssembly target profiles.

## 9. Migration

Build scripts and CI workflows can target FreeBSD using `--target freebsd-x86_64` and `--target freebsd-arm64`.

## 10. Validation Plan

Execute `tests/freebsd_conformance/test_freebsd_conformance_gates.sh`:
- Gate 1: Cross-compiles test program to both FreeBSD profiles.
- Gate 2: Validates ELF headers and machine architectures.
- Gate 3: Validates `.text` section existence.
- Gate 4: Validates rejection of `freebsd-invalid` without host fallback.
- Gate 5: Validates non-FreeBSD host reports `BLOCKED` for physical execution.

## 11. Risks

- *Risk*: Kernel syscall numbers differing between FreeBSD and Linux for complex operations.
  *Mitigation*: Core bootstrap stubs (write, exit) use compatible SysV register conventions; external FFI bindings rely on libc.

## 12. Rollback Strategy

All changes are isolated behind target spec checks (`TargetOS.FreeBSD`). Reverting these branches leaves existing Linux/Darwin paths unaffected.

## 13. Exit Criteria

- [x] Canonical profiles defined in `VIR-SPC-0024`.
- [x] Target factories and parser accept `freebsd-x86_64` and `freebsd-arm64`.
- [x] Rejection of invalid target forms without fallback.
- [x] ELF OSABI header emission verified.
- [x] All 5 conformance gates pass.
- [x] Accepted verification report `VIRC-RPT-0111`.

## 14. Related Papers

### Issues
- `VIRC-ISS-0072` — Source issue.

### Reports
- `VIRC-RPT-0111` — Verification report.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-11 | Initial plan for FreeBSD backend target profile conformance. |
| 2026-11-11 | Plan executed and verified via VIRC-RPT-0111. Status OPEN -> COMPLETED. |
