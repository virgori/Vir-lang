---
id: "STLB-PLN-0007"
type: "PLAN"
domain: "STLB"
title: "Remove target-incompatible environment and time FFI paths"
status: "COMPLETED"
created: "2026-10-22"
updated: "2026-10-22"
owners:
  - "stdlib"
  - "VIRC"
components:
  - "env"
  - "time"
  - "rt-syscall"
  - "ffi-lowering"
related:
  issues:
    - "STLB-ISS-0039"
    - "VIRC-ISS-0083"
  plans: []
  reports:
    - "STLB-RPT-0006"
supersedes: null
superseded_by: null
tags:
  - "ffi"
  - "linux"
  - "target"
  - "stdlib"
---

# STLB-PLN-0007 — Remove target-incompatible environment and time FFI paths

## 1. Objective

Remove wrong-target foreign calls from the effective native image while
preserving public environment and time behavior on macOS and Linux.

## 2. Source Issues

- STLB-ISS-0039: public environment and time modules retain foreign imports.
- VIRC-ISS-0083: platform-incompatible calls are marked used before pruning.

## 3. Scope

### In Scope

- Replace Darwin environment discovery in the public `env` module with the
  startup `argv`/`envp` layout already available through the runtime header.
- Repair the `sys_clock_gettime` abstraction and switch public time reads to it.
- Remove or target-specialize the remaining `nanosleep` foreign call.
- Account for FFI imports only after target reachability is established.

### Out of Scope

- Adding general dynamic ELF linking support or changing public API spellings.

## 4. Current Architecture

The runtime header stores argc at +8 and argv at +16 on ARM64 and x86-64
startup paths. The public `env` module used `_NSGetEnviron` on its macOS
branch; AST and MC lowering mark all foreign calls used. `time` calls extern
`clock_gettime` and `nanosleep`. The existing `sys_clock_gettime` helper uses
Linux syscall numbers and a Darwin number whose behavior requires repair.

## 5. Proposed Architecture

The public modules call target-neutral runtime interfaces only. Native
lowering either prunes incompatible branches before foreign-call accounting
or provides an explicitly target-qualified provider. Reachable unsupported
calls fail closed. The compiler's O0 and optimized images agree.

## 6. Design Decisions

### Decision 1 — Environment startup data

**Decision:** Obtain macOS `envp` from the runtime's saved argv pointer and
argc, following dyld's contiguous startup argument layout.

**Rationale:** This removes `_NSGetEnviron` from the public module without
requiring libc or weakening the compiler's FFI diagnostics.

**Alternatives considered:** Keep the Darwin extern and require target-aware
branch pruning first; use `/proc` on macOS (unavailable).

**Trade-offs:** Depends on the native startup header ABI; verify both
architecture emitters and a running macOS binary.

### Decision 2 — Time and remaining foreign calls

**Decision:** Repair `sys_clock_gettime` as a target-neutral helper. It uses
raw syscalls on Linux, Mach ticks/timebase for macOS monotonic time, and
`gettimeofday` for macOS wall time. The public `time` module calls this
helper on both platforms. It retains native `nanosleep` only on macOS;
Linux sleep uses the target's raw syscall number.

**Rationale:** A name-only replacement previously returned 0 on macOS because
the old Darwin syscall number was not `clock_gettime`. Moving the platform
providers into the helper preserves the time API and removes the bad number.

**Alternatives considered:** Busy waiting or treating wall time as monotonic;
both violate the time API contract.

**Trade-offs:** The helper now has macOS-only native imports, so the compiler
must prune them for Linux ELF output. Both Linux architectures require runtime
execution, not just cross-builds.

## 7. Implementation Plan

### Phase 1 — Environment foreign-call removal

- Files: `stdlib/vir/env.vri`, environment consumer fixture, group 3 runner.
- Remove `_NSGetEnviron`, derive envp from saved argc/argv, verify macOS
  execution and Linux cross-builds.

### Phase 2 — Time runtime repair

- Files: `stdlib/vir/rt/syscall.vri`, `stdlib/vir/time/time.vri`, focused tests.
- Establish target-specific monotonic/wall clock and sleep contracts, then
  remove public module externs.

### Phase 3 — Compiler reachability and FFI accounting

- Files: AST/MIR lowering, target-aware reachability, MC import validation.
- Keep reachable unsupported FFI diagnostics; test wrong-target branches at
  O0/O3 and direct/assembly output.

## 8. Compatibility

Public `env` and `time` symbols remain unchanged. Runtime-header offsets are
existing ABI fields; no serialized format or parser change is intended.

## 9. Migration

No caller migration is expected.

## 10. Validation Plan

- Run macOS environment and time consumers; inspect returned values, not just
  compilation.
- Cross-compile both consumers for Linux x86-64 and ARM64 at O0/O3.
- Run a Linux execution runner when available; otherwise mark it blocked.
- Add a negative reachable foreign-call fixture and run group 3, paper, pass,
  and relevant backend gates.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Darwin startup layout differs from assumptions | Low | High | Confirm against dyld source and run a physical macOS binary. |
| Clock helper silently returns zero | Observed | High | Require nonzero monotonic and wall-clock runtime checks before switching. |
| FFI filtering hides reachable calls | Medium | High | Keep negative unsupported-FFI fixtures at O0/O3. |

## 12. Rollback Strategy

Revert only the scoped env/runtime/compiler changes if target behavior fails;
preserve unrelated worktree changes and paper history.

## 13. Exit Criteria

- [x] Environment consumer passes macOS and Linux execution checks.
- [x] Time reads and sleep pass target-specific runtime tests.
- [x] Target-aware FFI reachability passes positive and negative gates.
- [x] Report accepted, registry valid, linked issues eligible for closure.

## 14. Related Papers

- STLB-ISS-0039; VIRC-ISS-0083.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-22 | Initial cross-domain plan grounded in the source and focused reproductions. |
| 2026-10-22 | Linked VIRC-ISS-0083 |
| 2026-10-22 | Linked STLB-RPT-0006 |
| 2026-10-22 | Completed after accepted STLB-RPT-0006 documented full 1388/1388 regression and cross-target runtime verification. |
