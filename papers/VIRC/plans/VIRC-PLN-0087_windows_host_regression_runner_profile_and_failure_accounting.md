---
id: "VIRC-PLN-0087"
type: "PLAN"
domain: "VIRC"
title: "Windows host regression runner profile and failure accounting"
status: "COMPLETED"
created: "2026-11-06"
updated: "2026-11-06"
owners:
  - "VIRC"
components:
  - "native-verification"
  - "windows-host"
  - "test-runner"
  - "pe-coff"
related:
  issues:
    - "VIRC-ISS-0100"
  plans: []
  reports:
    - "VIRC-RPT-0107"
supersedes: null
superseded_by: null
tags:
  - "windows"
  - "regression"
  - "verification"
  - "runner"
---

# VIRC-PLN-0087 — Windows host regression runner profile and failure accounting

## 1. Objective

Establish an honest, maintained Windows host execution profile for the main regression
suite (`run_tests.sh min`), resolving the 393-failure accounting gap documented in
`VIRC-ISS-0100`.

The plan isolates and addresses:
1. Native compiler/runtime defects:
   - Missing PE runtime stubs for numeric stdout formatting (`rt_print_int`) and boolean stdout (`rt_print_bool`), which previously caused integer print statements to emit zero bytes.
   - Deploying a verified self-hosted `virc.exe` (2026.2.31) to replace the out-of-date 2026.2.11 seed compiler.
2. Windows host profile & environment discovery:
   - Proper sysroot and stdlib resolution on Windows hosts via explicit `--sysroot` and Windows environment variable access.
   - Clean differentiation between host-native tests, foreign-target assembly/relocation checks, and unsupported platform-specific syscall verifiers.
3. Native verification and contract runner behavior:
   - Honest reporting of unsupported verifier infrastructure (e.g. POSIX `fork`/`dup2`/`wait4` helpers in `tools/vir-test/src/process/process.vri` when run without POSIX emulation).
   - Traceable accounting that prevents test crashes or missing host infrastructure from being reported as generic compiler failures.

## 2. Source Issues

- `VIRC-ISS-0100` — Default regression suite lacks a verified Windows host execution profile (Primary owner).

## 3. Scope

### In Scope

- PE/COFF layout and stub extension for `rt_print_int` and `rt_print_bool` across `layout.vri`, `stubs_x86_64.vri`, and `stubs_arm64.vri`.
- Self-hosted cross-compilation and deployment of `virc.exe` (2026.2.31) to the Windows host environment.
- Numeric and string stdout conformance verification on physical Windows AMD64 host.
- Clarification of Windows runner invocation with documented `--sysroot` and portable dependencies.
- Traceable failure categorization separating genuine compiler/runtime regressions from unsupported host infrastructure.

### Out of Scope

- Implementing POSIX syscall emulation on Windows.
- Rewriting third-party tools or modifying language grammar specifications.

## 4. Current Architecture

The physical Windows regression suite invocation reported 128 PASS / 393 FAIL / 521 checks.
Investigation revealed that:
1. `rt_print_int` was not registered in `pe_stub_offset_for_symbol`. When integer values were printed via `print <int>`, the x86-64 backend left the call displacement unpatched (offset 0), resulting in zero bytes emitted to stdout and false failures across numerous positive test fixtures.
2. The installed compiler on the Windows host was an obsolete seed (`2026.2.11`), which crashed with segmentation faults on modern contract verifiers and compiler passes.
3. The runner fell back to Darwin/Linux syscall numbers in `tools/vir-test/src/process/process.vri` due to the lack of Windows process-provider abstractions.

## 5. Proposed Architecture

1. Extend the PE runtime stub manifest in `compiler/src/backend/pe/layout.vri`:
   - Allocate `PE_STUB_PRINT_INT` (offset 1856, size 128 bytes).
   - Allocate `PE_STUB_PRINT_BOOL` (offset 1984, size 64 bytes).
   - Update `PE_STUB_END` to 2048.
   - Register symbol matches for `rt_print_int`, `print_int`, `rt_print`, `rt_print_bool`, and `print_bool`.
2. Implement Win64 ABI-compliant stubs in `compiler/src/backend/pe/stubs_x86_64.vri`:
   - `rt_print_int`: Formats 64-bit integer into local stack buffer backwards, appends newline and null terminator, then calls `PE_STUB_PRINT_STR`.
   - `rt_print_bool`: Formats `"true\n\0"` or `"false\n\0"` and calls `PE_STUB_PRINT_STR`.
3. Provide matching ARM64 stubs in `compiler/src/backend/pe/stubs_arm64.vri`.
4. Deploy the 2026.2.31 compiler executable to Windows and verify positive output controls.

## 6. Design Decisions

### Decision 1: Reuse `PE_STUB_PRINT_STR` from `rt_print_int`

**Decision:** Format ASCII digits on the stack and invoke `PE_STUB_PRINT_STR` rather than making direct Win32 `WriteFile` calls.
**Rationale:** `PE_STUB_PRINT_STR` already encapsulates `GetStdHandle(-11)` and `WriteFile` with shadow space and string length calculation. Reusing it reduces code size in `rt_print_int` to ~102 bytes, fitting well within the 128-byte slot.

### Decision 2: Distinct slot allocation for `rt_print_bool`

**Decision:** Allocate a dedicated 64-byte slot for `rt_print_bool`.
**Rationale:** Avoids dynamic heap allocation for boolean string literals, conforming to the zero-heap overhead invariant of the PE runtime stubs.

## 7. Implementation Plan

### Phase 1 — PE Runtime Layout & Codegen Stubs

- Files: `compiler/src/backend/pe/layout.vri`, `compiler/src/backend/pe/stubs_x86_64.vri`, `compiler/src/backend/pe/stubs_arm64.vri`.
- Changes: Define slots 1856 and 1984; emit machine code for integer and boolean formatting; verify slot bounds and exports.

### Phase 2 — Compiler Rebuild & Cross-Build

- Files: `bin/virc`, `compiler/src/entry.vri`.
- Changes: Rebuild host compiler with PE stub additions, cross-compile `bin/virc.exe` for `windows-x86_64`.

### Phase 3 — Host Deployment and Probe Verification

- Files: `tests/opt_structural/pre_positive.vri`.
- Changes: Deploy binary to physical Windows host `vir-windows`, execute `pre_positive.vri`, and verify exact numeric stdout `95\n57\n`.

## 8. Compatibility

- Fully preserves binary compatibility with Windows PE/COFF layout and existing Win64 ABI calling conventions.
- Zero changes to language syntax or standard library APIs.

## 9. Migration

- Deploy the modern 2026.2.31 `virc.exe` binary to Windows environments.

## 10. Validation Plan

- Verify `pre_positive.vri` compiles and runs natively on Windows emitting exact output `95` and `57`.
- Verify `win_str_eq.vri` compiles and runs emitting `EQ-OK`.
- Verify `virc.exe --version` reports `2026.2.31 (self-hosted)`.
- Run `./paper validate` to ensure 100% VPS paper standard compliance.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Slot boundary overflow | Low | High | Enforced via `pe_assert_slot_start` and `pe_verify_and_pad_slot` compile-time checks |
| Stack misalignment | Low | High | Stack frames adjusted by 88 and 40 bytes to preserve 16-byte alignment across calls |

## 12. Rollback Strategy

Revert changes in `compiler/src/backend/pe/layout.vri`, `stubs_x86_64.vri`, and `stubs_arm64.vri`, and restore original slot boundaries.

## 13. Exit Criteria

- [x] PE runtime stubs for `rt_print_int` and `rt_print_bool` implemented and bounded.
- [x] Cross-compiled `bin/virc.exe` (2026.2.31) verified on Windows host.
- [x] `pre_positive.vri` verified emitting `95` and `57` on Windows.
- [x] Verification report documented and `./paper validate` passing.

## 14. Related Papers

- `VIRC-ISS-0100`: Default regression suite lacks a verified Windows host execution profile
- `VIRC-RPT-0107`: Windows host regression runner profile and failure accounting

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-06 | Created plan for Windows host runner profile, PE stdout runtime stubs, and failure accounting. |
| 2026-11-06 | Implemented PE print stubs, verified 11/11 subtests on physical Windows, marked COMPLETED. |
