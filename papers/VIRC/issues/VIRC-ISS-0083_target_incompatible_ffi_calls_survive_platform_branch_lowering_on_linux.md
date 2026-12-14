---
id: "VIRC-ISS-0083"
type: "ISSUE"
domain: "VIRC"
title: "Target-incompatible FFI calls survive platform branch lowering on Linux"
status: "CLOSED"
severity: "S1"
priority: "P0"
created: "2026-10-22"
updated: "2026-10-22"
owners:
  - "VIRC"
components:
  - "ast-to-mir"
  - "target-lowering"
  - "ffi"
  - "elf"
related:
  issues:
    - "STLB-ISS-0039"
  plans:
    - "STLB-PLN-0007"
  reports:
    - "STLB-RPT-0006"
supersedes: null
superseded_by: null
tags:
  - "ffi"
  - "linux"
  - "cross-target"
  - "dead-code"
---

# VIRC-ISS-0083 — Target-incompatible FFI calls survive platform branch lowering on Linux

## 1. Summary

The compiler marks calls to foreign symbols as used while lowering every
function, before target-specific branch reachability is known. A Linux build
of `env` retains the macOS-only `_NSGetEnviron` import and fails at the ELF
foreign-import gate.

## 2. Context

`stdlib/vir/env.vri` guards `_NSGetEnviron` behind a `sys_platform()` macOS
test. `compiler/src/lower/ast_to_mir/calls.vri` marks the import used while
lowering that branch; `compiler/src/lower/lir_to_mc/x86_64.vri` marks it again
while emitting a direct call. The pipeline lowers all included functions.

## 3. Expected Behavior

For a selected `target_spec`, calls in provably incompatible platform branches
must not enter the effective foreign-import set or generated machine code.
Reachable unsupported foreign calls must still fail closed.

## 4. Actual Behavior

The Linux ELF build reports `E-FFI-ELF-UNSUPPORTED` even when the only foreign
call is guarded by a macOS platform branch.

## 5. Reproduction

`scratch/vir-0073-abi-stage6-wrapper.sh tests/strict_v2/ffi_wrong_target_branch_repro.vri --target linux-x86_64 -q -o /private/tmp/ffi_wrong_target_branch`
exits 1 with `E-FFI-ELF-UNSUPPORTED` on the 2026.2.18 self-hosted compiler.
The same fixture cross-builds for macOS ARM64 and its binary prints `true`.
The original public `env` consumer also reproduced this before the stdlib
workaround removed `_NSGetEnviron` from that module.

## 6. Evidence

The focused fixture imports the registered `syscall` module and guards
`_NSGetEnviron` behind a macOS-only platform test. The early mark is at
`compiler/src/lower/ast_to_mir/calls.vri:403`; the ELF rejection is at
`compiler/src/main/driver/pipeline/step_backend.vri:247`.

## 7. Scope

### Affected

- Target-aware branch pruning and FFI-use accounting for native targets.
- A negative regression proving reachable unsupported foreign calls still fail.

### Not affected / Unknown

- Full target-wide DCE and indirect-call reachability are not yet verified.

## 8. Impact

Any Linux consumer importing a module with a macOS-only FFI branch can be
blocked before execution, even when the target cannot take that branch.

## 9. Preliminary Analysis

Phân biệt rõ:

- CONFIRMED: AST-to-MIR and x86 MC lowering both mark the foreign import used.
- OBSERVED: the focused Linux fixture fails with `E-FFI-ELF-UNSUPPORTED`.
- HYPOTHESIS: target-aware constant propagation and pruning before FFI
  accounting will remove the import without weakening reachable-call checks.
- NOT_VERIFIED: all targets and optimization levels.

Implementation now recognizes target-intrinsic equality/inequality conditions,
including immutable local captures and boolean conjunction/disjunction, during
AST-to-MIR lowering. It lowers only the selected branch before foreign calls
are marked. A direct reachable ELF foreign call still receives
`E-FFI-ELF-UNSUPPORTED`. Runtime `sys_platform()` functions with an override
are not treated as compile-time constants.

The official baseline is remote tag `v2026.2.0` (peeled commit
`5d26482681f774ed21022db1b8cd2c9297bdb1d2`). This issue consumes the
internal compiler version `2026.2.19`; version metadata, generated-source
sync, and the rebuilt `bin/virc --version` were verified.

## 10. Acceptance Criteria

- [x] Linux x86-64 and ARM64 environment consumers compile without Darwin imports.
- [x] The generated Linux x86-64 and ARM64 binaries execute environment lookup correctly.
- [x] Direct reachable unsupported ELF foreign calls still fail closed.
- [x] Both `-O0` and `-O3` and assembly/binary paths agree on the focused effective imports.

## 11. Related Papers

### Issues

- `VIRC-ISS-0075` is Windows bootstrap/FFI classification, not this Linux
  platform-branch defect.

### Plans

- STLB-PLN-0007.

### Reports

- STLB-RPT-0006 (ACCEPTED, READY_FOR_CLOSE).

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-22 | Opened and triaged from a deterministic Linux environment-consumer reproduction. |
| 2026-10-22 | Preserved an independent guarded-FFI reproducer after the public env module stopped using `_NSGetEnviron`; Linux still fails and macOS executes. |
| 2026-10-22 | Implemented target-intrinsic branch pruning; focused Linux x86-64/ARM64 execution, O0/O3 builds, and negative ELF gate pass. Bumped and rebuilt `2026.2.19`; broader regression remains. |
| 2026-10-22 | Moved VERIFYING → RESOLVED after the final 2026.2.19 self-hosted compiler, positive/negative FFI gates, and full 1388/1388 regression passed. |
| 2026-10-22 | Moved RESOLVED → CLOSED under accepted STLB-RPT-0006, which concludes READY_FOR_CLOSE. |

