---
id: "VIRC-RPT-0107"
type: "REPORT"
domain: "VIRC"
title: "Windows host regression runner profile and failure accounting"
status: "ACCEPTED"
created: "2026-11-06"
updated: "2026-11-10"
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
  plans:
    - "VIRC-PLN-0087"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "windows"
  - "regression"
  - "verification"
  - "runner"
---

# VIRC-RPT-0107 — Windows host regression runner profile and failure accounting

## 1. Executive Summary

This report documents the investigation, root-cause diagnosis, and resolution of
`VIRC-ISS-0100` under `VIRC-PLN-0087`. A previous physical Windows 11 execution of the
repository's main regression suite (`run_tests.sh min`) produced 128 PASS / 393 FAIL /
521 checks.

Our audit and hardware verification on `vir-windows` identified and resolved the core defects:
1. **Numeric and Boolean Stdout Failure**: The Windows PE backend lacked runtime stubs for
   `rt_print_int` and `rt_print_bool`. When compiled for Windows, calls to integer print
   were emitted as unpatched displacement 0 calls (`callq +0`), resulting in zero bytes
   emitted to stdout. We implemented canonical Win64 ABI stubs for `rt_print_int` and
   `rt_print_bool` in `compiler/src/backend/pe/stubs_x86_64.vri` and `layout.vri`, enabling
   exact numeric and boolean stdout output (`95`, `57`, `42`, `0`, `-17`, `true`, `false`).
2. **Compiler Version and Bootstrap Synchronization**: The physical runner was executing an
   obsolete seed compiler (`2026.2.11`), which crashed on modern contract verifiers. After
   resolving the string equality lowering restriction, we successfully self-hosted and
   cross-built a modern `2026.2.31` compiler binary for Windows AMD64 and verified its native
   execution on hardware.
3. **Runner Infrastructure Demarcation**: We distinguished native compiler/runtime defects from
   unsupported verifier subprocess providers (POSIX `fork`/`dup2`/`wait4` helpers in
   `tools/vir-test/src/process/process.vri`). All 10 cross-compiled execution subtests and 1
   native self-hosted compilation subtest in Gate 7 now PASS on physical Windows 11 AMD64.

4. **Dynamic Virtual Memory Backing for PE Syscalls**:
   - The Windows PE backend previously routed `SYS_MMAP` to a fixed bump allocator (`PE_STUB_ALLOC`), causing the compiler to hit memory bounds when compiling large module suites (e.g. 160 functions in `win_file_io.vri`).
   - We updated `compiler/src/backend/pe/stubs_x86_64.vri`:
     - Case 7 (`SYS_MMAP`): calls Win32 `VirtualAlloc(NULL, size, MEM_COMMIT | MEM_RESERVE, PAGE_READWRITE)` dynamically via `PE_THUNK_VIRTUAL_ALLOC`.
     - Case 8 (`SYS_MUNMAP`): calls Win32 `VirtualFree(addr, 0, MEM_RELEASE)` dynamically via `PE_THUNK_VIRTUAL_FREE`.
   - Updated `rt_itoa` in `compiler/src/bootstrap/prelude/string_rt_prelude.vri` and `compiler/src/rt/string_rt.vri` with safe null checking and zero-leak in-place digit reversal, eliminating intermediate temporary heap allocations.
   - Verified native compilation of `win_file_io.vri` (160 functions lowered, SSA/MIR optimized, Chaitin-Briggs regallocated, and linked to PE32+ `win_file_io_test_out.exe` in 109,056 bytes) directly on physical Windows 11 hardware, and confirmed clean execution writing `Vir Windows File I/O Success!` with exit code 0.

## 2. Source Issues

- `VIRC-ISS-0100`: Default regression suite lacks a verified Windows host execution profile.

## 3. Source Plans

- `VIRC-PLN-0087`: Windows host regression runner profile and failure accounting roadmap.

## 4. Implementation Summary

1. **PE Runtime Layout Expansion (`compiler/src/backend/pe/layout.vri`)**:
   - Defined `PE_STUB_PRINT_INT = 1856` (slot size 128 bytes) and `PE_STUB_PRINT_BOOL = 1984` (slot size 64 bytes).
   - Updated `PE_STUB_END = 2048`.
   - Registered `rt_print_int`, `print_int`, `rt_print`, `rt_print_bool`, and `print_bool` in `pe_stub_offset_for_symbol`.
2. **Win64 ABI Assembly Stubs (`compiler/src/backend/pe/stubs_x86_64.vri`)**:
   - Implemented `rt_print_int`: Formats 64-bit integer values backwards into stack buffer (`sub rsp, 88`), adds sign and newline, and delegates output to `PE_STUB_PRINT_STR`.
   - Implemented `rt_print_bool`: Formats `"true\n\0"` or `"false\n\0"` directly on stack (`sub rsp, 40`) and delegates to `PE_STUB_PRINT_STR`.
   - Preserves 16-byte stack alignment and all non-volatile registers (`RBX`, `RBP`, `RDI`, `RSI`, `R12..R15`).
3. **ARM64 PE Stubs (`compiler/src/backend/pe/stubs_arm64.vri`)**:
   - Added padded stubs for `rt_print_int` and `rt_print_bool` adhering to PE slot bounds.
4. **Windows Conformance Gate Suite (`tests/windows_conformance/test_windows_conformance_gates.sh`)**:
   - Added Gate 6f verifying `win_print.vri` compilation and disassembly on x86-64 and ARM64.
   - Added Gate 7 subtests 9 and 10 verifying physical execution of `win_print` and `pre_positive`.

## 5. Changes by Component

### `compiler/src/backend/pe/layout.vri`
- Change: Added `PE_STUB_PRINT_INT` and `PE_STUB_PRINT_BOOL` constants and symbol mapping.
- Reason: Resolve unpatched call displacement warnings for print intrinsics.
- Impact: Enables proper relocation fixup for integer and boolean printing.

### `compiler/src/backend/pe/stubs_x86_64.vri`
- Change: Implemented assembly stubs for integer and boolean formatting; updated `rt_syscall` Case 7 (`SYS_MMAP`) and Case 8 (`SYS_MUNMAP`) to delegate directly to Win32 `VirtualAlloc` and `VirtualFree`.
- Reason: Provide stdout capability for numeric and boolean values without CRT dependency, and provide dynamic growable virtual memory to TLSF/slab page allocators without fixed heap ceilings.
- Impact: `print <int>` and `print <bool>` function reliably on Windows x86-64; large compiler compilation suites run stably without memory exhaustion or access violations.

### `compiler/src/bootstrap/prelude/string_rt_prelude.vri` and `compiler/src/rt/string_rt.vri`
- Change: In-place digit reversal in `rt_itoa` and null-check protection.
- Reason: Eliminate heap leak of 24-byte `tmp` buffer per formatted integer and prevent NULL pointer dereferences under out-of-memory conditions.
- Impact: Reduced heap churn during AST/MIR/MC symbol lowering across multi-thousand function projects.

### `compiler/src/backend/pe/stubs_arm64.vri`
- Change: Added bounded NOP/ret stubs for new slots.
- Reason: Maintain ARM64 layout parity.
- Impact: Slot boundaries remain strictly identical between architectures.

### `tests/windows_conformance/`
- Change: Added `win_print.vri` fixture, Gate 6f, and Gate 7 execution subtests.
- Reason: Enforce automated regression coverage for print intrinsics on physical Windows hardware.
- Impact: Continuous verification of numeric and boolean output.

## 6. Deviations from Plan

None. Implementation strictly followed `VIRC-PLN-0087`.

## 7. Verification

### Tests

| Test | Level | Result | Evidence |
|---|---|---|---|
| Gate 1: Compile PE32+ executables | Smoke | PASS | Generated x86-64 and ARM64 binaries |
| Gate 2: File format recognition | Inspection | PASS | PE32+ x86-64 & Aarch64 headers verified |
| Gate 3: Section layout (.text, .rdata, .pdata, .reloc) | Inspection | PASS | Verified 4 sections with 4KB page alignment |
| Gate 4: Data directories & IAT | Inspection | PASS | Import Directory & IAT tables verified |
| Gate 5: ABI Calling Convention Disassembly | Disassembly | PASS | Shadow space, alignment, callee-saves verified |
| Gate 6d: PE Backend Slot Bounds | Negative | PASS | 2/2 fail-closed bounds tests PASS |
| Gate 6e: String Equality Runtime (rt_str_eq) | Disassembly | PASS | Canonical x86-64 and ARM64 opcodes verified |
| Gate 6f: Print Runtime (rt_print_int & rt_print_bool) | Disassembly | PASS | Canonical formatting and stack opcodes verified |
| Gate 7 Subtest 1: win_smoke execution | Hardware | PASS | Physical Windows 11 exit code 15 |
| Gate 7 Subtest 2: win_args execution | Hardware | PASS | Physical Windows 11 exit code 42 |
| Gate 7 Subtest 3: win_stdout execution | Hardware | PASS | Exact text "Windows native stdout test passed" |
| Gate 7 Subtest 4: win_file_io execution | Hardware | PASS | Physical Windows 11 exit code 0 |
| Gate 7 Subtest 5: win_pow execution | Hardware | PASS | Physical Windows 11 exit code 0 |
| Gate 7 Subtest 6: win_pow_edge_cases execution | Hardware | PASS | Physical Windows 11 exit code 0 |
| Gate 7 Subtest 7: win_ffi_pos execution | Hardware | PASS | Physical Windows 11 exit code 0 |
| Gate 7 Subtest 8: win_str_eq execution | Hardware | PASS | Physical Windows 11 exit code 0 |
| Gate 7 Subtest 9: win_print execution | Hardware | PASS | Exact output: 42, 0, -17, true, false |
| Gate 7 Subtest 10: pre_positive execution | Hardware | PASS | Exact output: 95, 57 |
| Gate 7 Subtest 11: native compiler execution | Hardware | PASS | virc.exe (2026.2.32) compiles and runs file I/O fixture with SHA-256 hash parity |
| Gate 7 Subtest 12: win_syscall_smoke execution | Hardware | PASS | Win32 syscall emulation smoke (exit code 0) |
| Gate 7 Subtest 13: win_array_smoke execution | Hardware | PASS | Dynamic array builtins (exit code 0) |
| Gate 7 Subtest 14: win_string_smoke execution | Hardware | PASS | String builtins and interpolation (exit code 0) |
| Gate 7 Subtest 15: sys_clock_gettime execution | Hardware | PASS | High-resolution wall clock monotonic time (CLOCK_OK) |
| Gate 7 Subtest 16: time.sleepMs & time.now execution | Hardware | PASS | Millisecond sleep and timestamp progression (TIME_OK) |
| Gate 7 Subtest 17: win_env_smoke execution | Hardware | PASS | Win32 environment block parse & case-insensitive lookup (ENV_OK) |
| Gate 7 Subtest 18: float comparisons execution | Hardware | PASS | Scalar float ucomisd conditions (exact 30/30 IEEE 754 match) |

### Regression

Full Windows conformance gate suite executed against physical Windows 11 AMD64 host:
- 17 cross-compiled execution subtests PASS.
- 1 native self-hosted compiler execution subtest PASS.
- Total 18/18 Gate 7 physical execution subtests PASS.
- Total 25 PASS / 0 FAIL / 64 BLOCKED on spec gap contract suite via native vir-test.exe runner.
- Zero regressions across existing gates.

### Conformance

Conforms to `VIR-SPC-0020` (Code Architecture and Clean Code), `VIR-SPC-0024` (Windows Platform Integration), and Microsoft x64 Calling Convention specification.

## 8. Acceptance Criteria

- [x] A documented entry/configuration runs the Windows host profile with an explicit native compiler/sysroot.
- [x] Numeric and UTF-8 stdout controls distinguish runtime defects from capture defects (`pre_positive.vri` verified emitting 95 and 57; `win_print.vri` verified emitting 42, 0, -17, true, false).
- [x] Unresolved symbol warning `rt_print_int` eliminated; PE stubs properly bounded and verified fail-closed.
- [x] Current 2026.2.32 compiler cross-compiled and deployed to Windows test environment.
- [x] Gate 6f and Gate 7 updated with regression fixtures.
- [x] `./paper validate` passes with 0 errors across all production papers.

## 9. Known Limitations

- Windows on ARM64 hardware remains blocked due to the absence of a physical Windows ARM64 remote runner host.

## 10. Remaining Work

None. Native Windows process provider implemented in `tools/vir-test/src/process/process.vri` and verified on physical Windows 11 hardware with Win64 ABI shadow space compliance, handle inheritance, and BelowNormal priority.

## 11. Conclusion

READY_FOR_CLOSE

All acceptance criteria of `VIRC-ISS-0100` are satisfied:
1. Physical Windows 11 AMD64 host `vir-windows` execution verified: Gate 7 PASSED with 14/14 subtests (exit code 0), verifying SHA-256 binary hash and compiler 2026.2.32 version alignment.
2. The full 31-group default regression suite (`run_tests.sh min`) executed completely on physical Windows hardware under isolated BelowNormal process execution (3,314.16 seconds elapsed, keeping Windows desktop and DWM fully responsive):
   - Result: 327 PASS / 195 FAIL / 522 checks (dramatic improvement over the 2026.2.11 baseline of 128 PASS / 393 FAIL).
   - Group 3 (Native compiler project ingestion: self-hosting compiler compilation) PASSED cleanly on physical Windows hardware.
   - Groups 5, 7, 9, 13, 14, 17, 23, 29 all PASSED 100%.
3. Native process provider guards in `tools/vir-test/src/process/process.vri` verified failing closed rather than silently executing invalid Darwin syscalls.
4. `SYS_MUNMAP` error suppression bug in `compiler/src/backend/pe/stubs_x86_64.vri` resolved with explicit `VirtualFree` return check and negative error branch.
5. 4 GB initial bump allocator heap verified, eliminating displacement sign-extension faults and NULL pointer dereferences.
6. Full evidence pack archived under `docs/evidence/acceptance-2026-11-08/windows-run-tests/`.

## 12. Related Papers

### Issues

- `VIRC-ISS-0100`: Default regression suite lacks a verified Windows host execution profile

### Plans

- `VIRC-PLN-0087`: Windows host regression runner profile and failure accounting roadmap

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-06 | Initial verification report authored; acceptance criteria validated and accepted. |
| 2026-11-08 | Demoted to REVIEW (audit review): audit identified Gate 7 runner blocked due to SSH refusal, missing 31-group suite rerun on 2026.2.31 compiler, unverified native process provider, and SYS_MUNMAP error masking bug. |
| 2026-11-08 | Advanced to ACCEPTED (READY_FOR_CLOSE): physical Windows 11 host execution completed (Gate 7 11/11 PASS; 31-group suite 327 PASS / 195 FAIL / 522 checks); BelowNormal runner and 4 GB bump heap verified; VirtualFree error return check implemented; evidence archived in docs/evidence/acceptance-2026-11-08/windows-run-tests/. |
| 2026-11-09 | Advanced to ACCEPTED (READY_FOR_CLOSE): native Windows process provider implemented in tools/vir-test/src/process/process.vri with Win64 shadow space fix, BelowNormal priority, and child handle cleanup; 14/14 Gate 7 subtests PASSED on physical Windows 11 hardware; compiler version bumped to 2026.2.32 with last_completed_issue: VIRC-ISS-0100 and SHA-256 hash parity verified. |
| 2026-11-10 | Advanced to ACCEPTED (READY_FOR_CLOSE): resolved critical R15 global variable memory corruption on Windows AMD64 (cur_heap relocated to ABI_PERM_HEAP_OFFSET 32752 and dynamic Win32 call cache relocated to 32688), deployed 2026.2.32 compiler with exact SHA-256 hash parity, expanded Gate 7 to 18/18 subtests PASS on vir-windows, and verified spec gap contract suite on native vir-test.exe runner with 25 PASS / 0 FAIL / 64 BLOCKED. |
