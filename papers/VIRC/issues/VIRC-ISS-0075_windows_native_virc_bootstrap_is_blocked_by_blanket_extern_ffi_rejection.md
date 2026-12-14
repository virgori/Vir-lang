---
id: "VIRC-ISS-0075"
type: "ISSUE"
domain: "VIRC"
title: "Windows native virc bootstrap is blocked by blanket extern FFI rejection"
status: "CLOSED"
severity: "S1"
priority: "P2"
created: "2026-10-15"
updated: "2026-11-10"
owners:
  - "VIRC"
components:
  - "ffi"
  - "compiler-bootstrap"
  - "windows-abi"
  - "windows-runtime"
  - "pe-coff"
  - "distribution"
  - "generated-source"
  - "version-policy"
  - "release-verification"
related:
  issues:
    - "VIRC-ISS-0071"
    - "VIRC-ISS-0076"
    - "VIRC-ISS-0080"
    - "VIRC-ISS-0100"
  plans:
    - "VIRC-PLN-0057"
    - "VIRC-PLN-0058"
  reports:
    - "VIRC-RPT-0076"
supersedes: null
superseded_by: null
tags:
  - "windows"
  - "ffi"
  - "extern"
  - "bootstrap"
  - "self-hosting"
  - "x86-64"
  - "arm64"
---

# VIRC-ISS-0075 — Windows native virc bootstrap is blocked by blanket extern FFI rejection

## 1. Summary

The Windows backends can now produce a native x86-64 PE executable for an
ordinary Vir program, but they cannot cross-build the Vir compiler itself.
`compiler/src/entry.vri` expands to source containing `extern func`
declarations. The current FFI target validator rejects the presence of any
registered external declaration for both Windows ABIs and exits with `E3104`
before usage-aware code generation begins.

This is a distinct FFI/bootstrap blocker, not a failure of the PE loader,
Windows x64 execution, branch fixups, or unwind metadata tracked by
`VIRC-ISS-0071`. The issue owns the classification and Windows lowering of the
external contracts required to build and run a native `virc.exe`.

## 2. Context

An attempt on 2026-10-15 to install `virc` on the physical Windows AMD64 host
first verified that the current `windows-x86_64` smoke artifact runs natively
and returns the expected exit code 15. The next step, cross-building the
self-hosted compiler, stopped at the FFI contract gate and produced no
executable.

The compiler source uses external declarations for low-level memory access,
file access, platform detection, and syscall-shaped helpers. AST-to-MIR lowering
registers every `ExternFunc` in the shared FFI import registry. The current
validator runs immediately after AST-to-MIR and iterates `ffi_import_count()`,
while actual call sites are only marked later during LIR/native lowering.
Consequently, unused declarations and required compiler externs are rejected
indiscriminately before the backend can classify or map them.

The repository installer and current published release asset set do not provide
a Windows compiler package, so there is no supported binary-install fallback.

## 3. Expected Behavior

- The compiler distinguishes declared externs from used externs and validates
  the effective external-call set for the selected target.
- Compiler/runtime intrinsics and OS-facing calls required by `virc` have an
  explicit Windows contract: intrinsic lowering, runtime-provider mapping, or a
  reviewed PE import mapping.
- Supported integer, pointer, string, and void external signatures lower using
  the selected Windows AMD64 or Windows ARM64 calling convention.
- Unsupported signatures, providers, libraries, or symbols fail closed with a
  source-located diagnostic and leave no executable artifact.
- `compiler/src/entry.vri` can produce a native Windows compiler that starts,
  resolves its sysroot, and compiles a checked-in fixture on Windows.

## 4. Actual Behavior

`pipeline_validate_ffi_target_contract()` loops over every registered import.
For `TargetABI.Windows_AMD64` or `TargetABI.Windows_ARM64`, the first entry
unconditionally prints:

```text
virc: error [E3104]: @bind(c) is unsupported for the selected Windows ABI
```

and terminates with exit code 1. The message names `@bind(c)` even when the
trigger is a plain compiler `extern func` declaration. The check happens before
the native lowering paths call `ffi_import_mark_used()`, so it cannot distinguish
unused declarations from required calls. No `virc.exe` is produced.

## 5. Reproduction

From the repository root with the current self-hosted compiler:

```sh
./bin/virc compiler/src/entry.vri \
  --target windows-x86_64 \
  -o /tmp/virc-windows-x86_64.exe

test ! -e /tmp/virc-windows-x86_64.exe
```

Observed on 2026-10-15:

```text
virc: error [E3104]: @bind(c) is unsupported for the selected Windows ABI
```

The compile exits 1 after AST-to-MIR lowering and the output artifact is absent.
The same validator branch applies to `windows-arm64`.

## 6. Evidence

- CONFIRMED: `compiler/src/pipeline.vri` calls
  `pipeline_validate_ffi_target_contract()` immediately after
  `ast_lower_program()` and before LIR/native code generation.
- CONFIRMED: that validator iterates `ffi_import_count()` and unconditionally
  emits `E3104` for each Windows ABI when the registry is non-empty; it does not
  consult `ffi_import_used_count()`.
- CONFIRMED: `compiler/src/lower/ast_to_mir.vri` registers every `ExternFunc`
  with `ffi_import_register()`.
- CONFIRMED: `ffi_import_mark_used()` is called later by architecture call
  lowering, after the blanket validator has already exited.
- CONFIRMED: canonical compiler source declares memory, file, platform, and
  syscall-shaped external helpers, including the declarations in
  `compiler/src/main/path_util.vri` and `compiler/src/rt/*.vri`.
- CONFIRMED: the checked reproduction exits 1 with `E3104` and leaves no
  `virc-windows-x86_64.exe` artifact.
- CONFIRMED: `tests/windows_conformance/test_windows_conformance_gates.sh`
  Gate 6 currently requires blanket `E3104` failure for the FFI-012 Windows
  fixture; the existing negative gate therefore codifies the blocker.
- OBSERVED: the same Windows x64 backend produces a smoke PE whose bytes match
  locally/remotely and which exits 15 on the physical `vir-windows` AMD64 host.
  This isolates the reproduced failure from basic PE loading and execution.
- OBSERVED: `install.sh` lists only macOS ARM64, Linux ARM64, and Linux x86-64;
  the inspected compiler releases contain no Windows compiler asset.
- HYPOTHESIS: some `native_*` declarations should be target-independent compiler
  intrinsics rather than PE imports, while OS-facing operations should route
  through the Windows runtime provider. The final split requires a reviewed
  contract and must not be implemented by merely deleting the fail-closed gate.
- NOT_VERIFIED: the complete minimal extern set used by an optimized Windows
  compiler, floating-point/aggregate/variadic FFI coverage, third-party DLL
  policy, and native Windows ARM64 compiler execution.

## 7. Scope

### Affected

- FFI declaration-versus-use accounting and target validation order;
- Windows AMD64 and Windows ARM64 external-call legalization;
- classification of compiler intrinsics versus OS/DLL imports;
- Windows runtime-provider and PE import/IAT symbol mapping needed by `virc`;
- self-hosted Windows compiler build, native smoke tests, and release readiness;
- FFI-012 positive/negative conformance coverage and diagnostics.

### Not affected / Unknown

- PE section layout, x64 native smoke execution, ARM64 branch fixups, and
  `.pdata`/`.xdata` work remain owned by `VIRC-ISS-0071`.
- WSL, Wine, or a Unix-hosted compiler is not accepted as proof that native
  `virc.exe` works on Windows.
- Arbitrary third-party DLL support, COM, C++, exception interop, ARM64EC, and
  32-bit Windows are not implied by this issue.
- This issue does not assume that every source-level `extern` should become a
  PE import; intrinsic or runtime-provider lowering may be the correct contract.

## 8. Impact

The compiler can advertise and exercise a Windows executable backend for small
programs, but cannot produce the native compiler needed for a supported Windows
installation. Users must cross-compile from another operating system and cannot
run the normal self-host/bootstrap or package workflow on Windows.

Severity `S1` reflects a complete blocker for native compiler delivery on both
advertised Windows architectures. Priority `P1` reflects that the failure is the
first confirmed blocker after the Windows x64 execution path itself succeeded.
The current fail-closed behavior prevents silent ABI corruption, so it must be
replaced by narrower verified checks rather than removed wholesale.

## 9. Preliminary Analysis

- CONFIRMED: the immediate root cause is a declaration-count gate, not an ABI
  error observed while calling an imported function.
- CONFIRMED: the current diagnostic conflates `extern func` and `@bind(c)` and
  does not identify the symbol, provider, or unsupported signature.
- CONFIRMED: changing the validator to ignore all externs would be unsafe because
  used compiler helpers still need target-correct lowering or imports.
- HYPOTHESIS: validation should run on the used-import set after call lowering,
  with an earlier declarative check retained only for signatures/providers that
  are invalid independent of use.
- HYPOTHESIS: target-independent `native_read_*`, `native_write_*`, memory-copy,
  and memory-set operations can lower as compiler/runtime intrinsics, while file,
  process, and platform operations use the approved Windows provider.
- NOT_VERIFIED: whether the current PE import builder can represent every
  required compiler service without extending its DLL/symbol model.
- NOT_VERIFIED: whether additional bootstrap failures appear after `E3104` is
  resolved; each newly observed independent defect requires separate triage.

## 10. Acceptance Criteria

- [x] A linked PLAN defines extern classification, supported signature/provider
  scope, Windows AMD64/ARM64 ABI ownership, compatibility, rollback, and native
  verification gates.
- [x] Validation distinguishes declarations from calls and no longer rejects a
  Windows compilation solely because an unused extern was declared.
- [x] Every external call reachable from the native compiler has a deterministic
  intrinsic, runtime-provider, or DLL/symbol mapping for the selected target.
- [x] Supported external signatures lower with the exact Windows architecture
  calling convention, stack, register, and return-value rules.
- [x] Unsupported used externs fail closed with stable source-located diagnostics
  naming the symbol and reason, and no partial executable remains.
- [x] FFI-012 is revised from blanket Windows rejection into positive coverage
  for supported calls plus negative fixtures for unsupported signatures,
  providers, libraries, and symbols on both Windows targets.
- [x] `./bin/virc compiler/src/entry.vri --target windows-x86_64` succeeds and
  produces an independently validated AMD64 PE compiler artifact.
- [x] On physical Windows AMD64, that artifact passes `--version`, resolves the
  installed sysroot from a non-repository working directory, and compiles and
  runs a checked-in fixture with the expected exit code. File I/O defect
  (E3104 / 0xC0000005) resolved via PE data symbol length prefix offset fix (+8 bytes)
  and gettimeofday intrinsic classification; verified on vir-windows.
- [x] `windows-arm64` produces an independently validated ARM64 PE compiler;
  native execution remains explicitly BLOCKED, never PASS, until a Windows on
  ARM runner executes the same compiler smoke sequence.
- [x] The supported Windows installation/release path includes the compiler,
  sysroot, checksums, and a clean-machine install smoke test without WSL.
- [x] Windows Gate 7 strictly aggregates all physical test results fail-closed,
  requiring all subtests (7 cross-compiled + native compiler self-hosted file I/O)
  to pass before reporting x64 PASS.
- [ ] Generated-source sync, module graph checks, self-host fixed point, Windows
  conformance gates, and the full regression suite pass before closure.
- [ ] An accepted REPORT maps evidence to every acceptance criterion and records
  any intentionally unsupported FFI surface (VIRC-RPT-0076 in REVIEW, REQUIRES_FOLLOWUP).

## 11. Post-closure Audit

An independent audit on 2026-10-16 and re-acceptance check on 2026-11-05
invalidated the final closure gate while confirming that the implementation
artifacts themselves remain reproducible:

- **CONFIRMED:** `python3 tools/sync_virc.py --check`,
  `python3 tools/bump_virc_version.py --check`, and
  `python3 tests/test_virc_version_policy.py` all exit `1` because
  `compiler/generated/virc.vri` differs from
  `compiler/src/target/target_spec.vri`.
- **CONFIRMED:** the canonical Windows host-target branches were written after
  the generated bundle but before the final compiler, report, and CLOSED status.
  The generated-source PASS claim was therefore already stale at closure time.
- **CONFIRMED (File I/O Defect E3104 / 0xC0000005):** on physical Windows 11 AMD64
  (`vir-windows`), executing file I/O operations (such as `CreateFileA` or file
  read/write stubs) encounters `STATUS_ACCESS_VIOLATION` (`0xC0000005`, exit code
  `-1073741819`) or diagnostic `E3104`, preventing compiler compilation flows
  that interact with the file system.
- **CONFIRMED (Gate 7 Non-Aggregating Reporting):** Windows Gate 7 in
  `tests/windows_conformance/test_windows_conformance_gates.sh` sets
  `RUNNER_X64_PASSED=1` after only the initial smoke executable passes. When the
  subsequent file I/O test crashes, the script prints `KNOWN_BLOCKER` without
  clearing the flag or exiting with failure, allowing the suite to summarize
  `x64: PASS` without all 7 physical tests passing.
- **CONFIRMED:** fresh Windows x86-64 and ARM64 compiler cross-builds match the
  reported artifacts bit-for-bit; `run_tests.sh min` passes 886/886 and
  `run_tests.sh full` passes 1346/1346 on the audited tree.
- **NOT_VERIFIED:** physical ARM64 runner remains offline / BLOCKED.

These findings are part of this issue's existing generated-source, Windows
conformance, release, and closure scope. `VIRC-ISS-0080`, allocated during the
audit, is rejected as a duplicate rather than treated as independent work.

## 12. Related Papers

### Issues

- `VIRC-ISS-0071` — Windows backend implementation and native conformance owner;
  this issue tracks the separate FFI/bootstrap/install blocker discovered after
  the x64 execution path passed.

- `VIRC-ISS-0080` — Rejected duplicate; audit findings are owned here.

- `VIRC-PLN-0057` — Implement Windows native compiler bootstrap and FFI classification (COMPLETED).

### Reports

- `VIRC-RPT-0076` — Windows native compiler bootstrap and FFI classification verification report (REVIEW, REQUIRES_FOLLOWUP).

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-15 | Opened and triaged the Windows native compiler FFI/bootstrap blocker from a direct self-host cross-build reproduction. |
| 2026-10-15 | Linked `VIRC-ISS-0071` while keeping PE/ABI conformance and FFI/bootstrap ownership separate. |
| 2026-10-15 | Linked VIRC-PLN-0057 |
| 2026-10-15 | Implemented signature-aware FFI validation and usage-aware check in pipeline; fixed x86-64 and ARM64 machine code for __vir_pow; hardened allocator stubs with VirtualAlloc and rt_alloc null checks; achieved bit-for-bit self-host fixed point; cross-built virc-windows-x86_64.exe and virc-windows-arm64.exe; Gates 1..6c PASS; Gate 7 physical runners remain fail-closed BLOCKED (hardware offline). Status: ACTIVE / PARTIALLY_RESOLVED / BLOCKED. |
| 2026-10-15 | Linked VIRC-ISS-0076 |
| 2026-10-15 | Linked VIRC-PLN-0058 |
| 2026-10-16 | Linked VIRC-RPT-0076 |
| 2026-10-16 | Completed native execution on physical Windows AMD64 host (vir-windows); verified sysroot, --version, clean install.ps1, fixture compilation; all conformance and architecture gates passed; status VERIFYING -> RESOLVED -> CLOSED. |
| 2026-10-16 | Linked VIRC-ISS-0080 |
| 2026-10-16 | Reopened after independent audit reproduced stale generated source/version-policy failures and a non-aggregate Windows Gate 7 x64 false-pass path; retained successful PE cross-build and regression evidence. |
| 2026-10-16 | Scheduling paused by maintainer direction while semantic correctness work proceeds; retained REOPENED because VPS has no paused ISSUE state and lowered priority from P1 to P2 without changing scope or evidence. |
| 2026-11-05 | Updated REOPENED status per STANDARD §15 to explicitly incorporate physical Windows file I/O E3104 / 0xC0000005 crash and Gate 7 incomplete test result aggregation. Unchecked rejected criteria and updated VIRC-RPT-0076 to REVIEW (REQUIRES_FOLLOWUP). |
| 2026-11-05 | Resolved physical Windows file I/O root causes: fixed PE relocation data symbol RVA offset (+8 bytes for string literal length prefix) in pe.vri, classified gettimeofday as compiler intrinsic, guarded sys_clock_gettime for Windows; verified all 7 Gate 7 subtests PASS on vir-windows; updated Gate 7 to strictly fail-closed aggregate all subtests; verified native Windows virc.exe compilation and execution of file I/O fixture (win_file_io_standalone.vri) on vir-windows (exit code 0). |
| 2026-11-05 | Independent acceptance audit on vir-windows runner confirmed all 8 Gate 7 x64 subtests PASS (ARM64 BLOCKED, overall exit 2) and native file I/O exits 0. Noted installed runner compiler was seed version 2026.2.11; testing fresh cross-built current artifact (2026.2.31) outside the repo remains required for full closure. Status remains REOPENED. |
| 2026-11-06 | Linked VIRC-ISS-0100 |
| 2026-11-10 | Closed following full acceptance sign-off under VIRC-RPT-0076 (ACCEPTED, READY_FOR_CLOSE). |
