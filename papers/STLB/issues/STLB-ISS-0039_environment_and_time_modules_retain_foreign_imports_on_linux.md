---
id: "STLB-ISS-0039"
type: "ISSUE"
domain: "STLB"
title: "Environment and time modules retain foreign imports on Linux"
status: "CLOSED"
severity: "S1"
priority: "P0"
created: "2026-10-22"
updated: "2026-10-22"
owners:
  - "stdlib"
components:
  - "env"
  - "time"
  - "rt-syscall"
  - "linux"
related:
  issues:
    - "VIRC-ISS-0083"
  plans:
    - "STLB-PLN-0007"
  reports:
    - "STLB-RPT-0006"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "ffi"
  - "linux"
  - "syscall"
---

# STLB-ISS-0039 — Environment and time modules retain foreign imports on Linux

## 1. Summary

The registered `env` and `time` modules retain foreign imports in Linux
consumers: `env` references Darwin `_NSGetEnviron`, while `time` uses libc
`clock_gettime` and `nanosleep` despite a registered raw-syscall clock helper.

## 2. Context

The canonical module registry maps `env` to `stdlib/vir/env.vri` and `time` to
`stdlib/vir/time/time.vri`. `stdlib/vir/rt/syscall.vri` exports
`sys_clock_gettime(clock_id, tp)` for supported native targets.

## 3. Expected Behavior

Linux environment lookup must not call or import Darwin `_NSGetEnviron`.
Clock reads must use `sys_clock_gettime` instead of an extern libc call.
Public behavior and macOS support must remain intact.

## 4. Actual Behavior

The `env` source has a runtime platform guard, but the Linux build still
retains `_NSGetEnviron` through compiler FFI accounting. Both clock functions
call extern `clock_gettime`; the sleep path also calls extern `nanosleep`.

## 5. Reproduction

Run `scratch/vir-0073-abi-stage6-wrapper.sh` on
`tests/strict_v2/env_platform_ffi_target_e2e.vri` and
`tests/strict_v2/time_linux_sysclock_e2e.vri`, each with
`--target linux-x86_64 -q -o /private/tmp/<output>`. Both exit 1 with
`E-FFI-ELF-UNSUPPORTED` on compiler 2026.2.18 before this change.

## 6. Evidence

Before the scoped edit, `stdlib/vir/env.vri:20,144-149` declared and called
`_NSGetEnviron` only under a macOS test. `stdlib/vir/time/time.vri:13-14,36,49,158`
contains the three libc call sites. `stdlib/vir/rt/syscall.vri:649-658` has
the clock helper.

## 7. Scope

### Affected

- Canonical registered `env` and `time` modules and their Linux consumers.

### Not affected / Unknown

- Legacy `env.env` and `rt.env` module behavior, other OS targets, and full
  sleep semantics require independent verification.

## 8. Impact

Linux programs cannot link these public modules with the current static ELF
backend, even for basic environment and time reads.

## 9. Preliminary Analysis

Phân biệt rõ:

- CONFIRMED: the clock helper exists and is exported; `time` did not use it.
- OBSERVED: both consumer builds fail at the ELF FFI gate.
- HYPOTHESIS: replacing clock calls and eliminating incompatible FFI paths
  will unblock time/env consumers without a libc dependency.
- CONFIRMED: replacing `time` clock calls with the existing helper returned
  zero for `time.now()` in a physical macOS ARM64 executable; that trial was
  reverted rather than shipping a regression. XNU's current syscall table
  maps number 416 to `waitid_nocancel`, not `clock_gettime`.
- VERIFIED: Final Linux x86-64/ARM64 environment, clock, and sleep consumers
  execute correctly; macOS ARM64 environment, clock, and sleep consumers pass.
  See STLB-RPT-0006 for focused evidence and the full 1388/1388 regression.

## 10. Acceptance Criteria

- [x] Linux `time` clock reads use `sys_clock_gettime` and no `clock_gettime` extern remains.
- [x] A Linux `env` consumer runs on x86-64 and ARM64 without `_NSGetEnviron` imports;
  the same consumer runs on macOS ARM64.
- [x] Linux `time.now()` consumers run and return monotonic stamps on x86-64 and ARM64.
- [x] Native macOS environment/time behavior remains verified for the focused consumers.

## 11. Related Papers

### Issues

- `VIRC-ISS-0083` owns the shared compiler-side platform-branch FFI defect.

### Plans

- STLB-PLN-0007.

### Reports

- STLB-RPT-0006 (ACCEPTED, READY_FOR_CLOSE).

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-22 | Opened and triaged from Linux env/time consumer reproductions. |
| 2026-10-22 | Removed `_NSGetEnviron` from canonical env via runtime startup argv; macOS execution and Linux cross-builds passed; clock-helper trial exposed a macOS regression and was reverted. |
| 2026-10-22 | Linux clock/sleep now use raw syscalls; macOS monotonic uses Mach ticks/timebase and wall time uses `gettimeofday`. Focused Mac execution and Linux cross-builds pass; Linux execution remains open. |
| 2026-10-22 | Linux x86-64 and ARM64 runtime fixtures now print `ENV_OK`/`TIME_OK`; repaired BSD syscall numbers in the Linux environment reader. Awaiting broad suite. |
| 2026-10-22 | Moved VERIFYING → RESOLVED after repairing the macOS clock provider, removing the invalid Darwin syscall constant, and passing direct clock, env, and time runtime checks on macOS ARM64 and Linux x86-64/ARM64. |
| 2026-10-22 | Moved RESOLVED → CLOSED after full 1388/1388 regression and accepted STLB-RPT-0006 concluded READY_FOR_CLOSE. |

