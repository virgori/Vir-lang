---
id: "STLB-RPT-0006"
type: "REPORT"
domain: "STLB"
title: "Environment FFI removal and time syscall verification"
status: "ACCEPTED"
created: "2026-10-22"
updated: "2026-10-22"
owners: ["stdlib", "VIRC"]
components: ["env", "time", "ffi-lowering", "verification"]
related:
  issues:
    - "STLB-ISS-0039"
    - "VIRC-ISS-0083"
  plans:
    - "STLB-PLN-0007"
  reports: []
supersedes: null
superseded_by: null
tags: ["ffi", "linux", "verification"]
---

# STLB-RPT-0006 — Environment FFI removal and time syscall verification

## 1. Executive Summary

The public `env` module no longer imports Darwin `_NSGetEnviron`; its macOS
path reads `envp` from saved argc/argv. The `sys_clock_gettime` helper uses
Linux raw syscalls and macOS Mach/`gettimeofday` providers; public `time`
reads through that helper on both targets. Target branch pruning prevents
wrong-target foreign calls from entering ELF output. Focused cross-builds and
execution pass on macOS ARM64 and Linux x86-64/ARM64. Final self-host,
group-3 regression, and the complete 31-group suite passed.

## 2. Source Issues

- STLB-ISS-0039; VIRC-ISS-0083.

## 3. Source Plans

- STLB-PLN-0007

## 4. Implementation Summary

Removed the Darwin extern from `stdlib/vir/env.vri`, added environment and
time consumers to group 3, and implemented target-intrinsic branch pruning
in AST-to-MIR lowering. Added positive guarded-FFI and negative reachable-FFI
compiler fixtures.

## 5. Changes by Component

### `stdlib/vir/env.vri`

- Replaced `_NSGetEnviron()` with `native_runtime_header()` and the existing
  argc/argv header fields at offsets 8/16; `envp` follows `argv[argc]`.
- This removes the wrong-target foreign symbol from the public module while
  keeping the macOS environment snapshot and Linux `/proc` branch.
- Replaced BSD open/read/close syscall numbers in the Linux `/proc` reader
  with x86-64 and ARM64/RISCV64 numbers, including ARM64 `openat`.

### `tests/strict_v2` and `run_tests.sh`

- Added environment, clock, wall-clock/sleep and guarded Darwin-FFI consumers
  to both group-3 fixture lists.
- Added a direct reachable ELF foreign-call negative fixture.

### `stdlib/vir/time/time.vri` and compiler lowering

- Public clock reads call `sys_clock_gettime` on every supported native target;
  Linux uses raw target syscalls, macOS uses Mach ticks/timebase for monotonic
  and `gettimeofday` for wall time. The wrong Darwin syscall constant and
  `clock_gettime` extern were removed.
- Linux sleep calls raw target syscalls; macOS sleep retains its compatible
  native import.
- AST-to-MIR lowering prunes provably incompatible branches for the target
  intrinsic, including immutable local captures and boolean conditions.

## 6. Deviations from Plan

The original `sys_clock_gettime` Darwin syscall number is not a clock syscall
in current XNU. The helper was repaired to use Mach and `gettimeofday` on
macOS, so the public module can use the same interface everywhere. Linux
execution was run in network-isolated, read-only Docker containers.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| Environment, macOS ARM64 compile/run | PASS | Current-tree fixture printed `ENV_OK`. |
| Environment, Linux x86-64 and ARM64 execution | PASS | Static ELF fixtures printed `ENV_OK` in Docker. Initial `ENV_FAIL` exposed and led to repair of BSD syscall numbers in the Linux reader. |
| Guarded Darwin FFI, Linux x86-64 O0/O3 and ARM64 O0 | PASS | Direct and immutable-local/OR fixtures cross-built without foreign import. Linux x86-64 assembly has no `_NSGetEnviron`. |
| Guarded Darwin FFI, macOS ARM64 | PASS | Local/OR fixture executable printed `true`. |
| Guarded Darwin FFI, Linux x86-64 and ARM64 execution | PASS | Both architectures printed `LINUX_OK` from the selected branch. |
| Reachable Darwin FFI, Linux x86-64 O0/O3 | PASS (negative) | Compiler still emits `E-FFI-ELF-UNSUPPORTED`. |
| Time consumers, Linux x86-64 O0/O3 and ARM64 O0 | PASS | Monotonic and wall/sleep fixtures produce ELF; x86-64 and ARM64 executions printed `TIME_OK`. |
| Time consumers, macOS ARM64 | PASS | Monotonic and elapsed sleep/Unix wall-clock fixtures printed `TIME_OK`. |
| Direct clock helper, macOS ARM64 and Linux x86-64/ARM64 | PASS | Clock IDs 0, 1, and 6 return valid timespecs; invalid ID is rejected. macOS and Linux x86-64 pass at O0/O3. |
| Group 3 | PASS | Final full run passed 96/96, including env/time, guarded-FFI, and direct clock-helper consumers. |

### Regression

The final fixed-source run of `VIRC=./bin/virc VIR_SYSROOT=/Users/gengyang/Vir-3.0
./run_tests.sh full` exited 0: 1388/1388 PASS across 31 groups, with group 3
at 96/96. The backend convergence gate and native compiler project ingestion
both passed. The immediately preceding attempt reached 31 passing groups but
its shell process read a mid-run edit to `run_tests.sh` and exited on a parse
error at summary generation; that attempt is not counted. The accepted run
started after the script was fixed and used the final self-hosted `2026.2.19`
binary throughout. Generated-source sync, version metadata/policy, and
`paper validate` also passed.

### Conformance

The `env` change preserves public symbols and uses the target runtime header.
Compiler pruning currently recognizes a deliberately limited target-intrinsic
condition set; it is not full arbitrary branch reachability analysis.

## 8. Acceptance Criteria

Mapping 1:1 với ISSUE:

- [x] Linux `time` uses `sys_clock_gettime` without a `clock_gettime` extern.
- [x] Linux `env` consumer cross-builds without `_NSGetEnviron`.
- [x] Linux `env` consumer executes on x86-64 and ARM64.
- [x] Linux `time.now()` consumer compiles and executes on x86-64 and ARM64.
- [x] macOS ARM64 `env` consumer runs and returns an environment value.
- [x] Focused compiler guarded FFI branches are removed at O0/O3.

## 9. Known Limitations

The macOS-only `nanosleep` foreign call is pruned before Linux ELF emission.
An existing W4001 warning on `env_require` was resolved by adding an explicit
fallback return after the exhaustive-looking `case`; macOS env compilation is
now warning-free.
Existing Linux `print(bool)` emits no output, so runtime fixtures use
string sentinels to avoid false positives.

## 10. Remaining Work

None within the acceptance scope of STLB-ISS-0039 and VIRC-ISS-0083.
General arbitrary-branch DCE and the legacy `env.env` module are outside that
scope and are not claimed fixed by this report.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- STLB-ISS-0039; VIRC-ISS-0083; STLB-PLN-0007.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-22 | Recorded the env implementation, focused results, reverted clock trial, and open compiler/time defects. |
| 2026-10-22 | Linked VIRC-ISS-0083 |
| 2026-10-22 | Added target-aware compiler pruning and target-specific time providers; focused positive/negative gates pass, Linux runtime remains open. |
| 2026-10-22 | Ran x86-64 and ARM64 ELF consumers in Docker; repaired Linux environment syscall numbers and verified `ENV_OK`, `TIME_OK`, and `LINUX_OK`. |
| 2026-10-22 | Verified remote official tag `v2026.2.0`, bumped compiler to `2026.2.19`, rebuilt `bin/virc`, passed version and generated-source checks, and reran Linux x86-64 runtime fixtures with it. |
| 2026-10-22 | Self-hosting and standalone stdlib passed; backend convergence passed independently; group-3 runner attempts remained incomplete and were not counted. |
| 2026-10-22 | Repaired the macOS `sys_clock_gettime` provider, moved public time reads to the helper, removed the incorrect Darwin syscall constant, and passed direct clock fixtures on macOS ARM64 and Linux x86-64/ARM64. Final self-host passed; full regression is running. |
| 2026-10-22 | Removed the existing `env_require` W4001 warning with an explicit fallback return; the final compiler builds the macOS environment fixture warning-free. |
| 2026-10-22 | Accepted after the fixed-source full suite passed 1388/1388 (group 3: 96/96), the final self-hosted compiler and cross-target runtime checks passed, and all linked issue criteria were evaluated. |
