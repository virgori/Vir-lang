---
id: "VIRC-RPT-0118"
type: "REPORT"
domain: "VIRC"
title: "Verified register flow and mutation controls for native FFI ABI oracle"
status: "ACCEPTED"
created: "2026-11-21"
updated: "2026-11-21"
owners: []
components: []
related:
  issues:
    - "VIRC-ISS-0118"
  plans:
    - "VIR-PLN-0016"
  reports: []
supersedes: null
superseded_by: null
tags: []
---

# VIRC-RPT-0118 — Verified register flow and mutation controls for native FFI ABI oracle

## 1. Executive Summary

The native FFI ABI oracle now follows the integer argument's reaching register
definition instead of requiring immediate materialization in x0/rdi. Native
mutation controls pass 29/29; FFI-008 passes at O0-O3; owning group 15 passes
39/39 using baseline compiler 2026.2.38. No compiler implementation changed for
this issue and no compiler calendar-version bump is consumed.

## 2. Source Issues

- VIRC-ISS-0118

## 3. Source Plans

- VIR-PLN-0016

## 4. Implementation Summary

Backward straight-line tracing follows register copies until it proves the
constant 3 at ldexp. Unknown writes, clobbers, calls, branches, wrong values,
shifted immediates and invalid/cross-architecture registers fail closed. The
oracle is scoped to main; floating-point transport and runtime checks remain.

## 5. Changes by Component

- `tools/vir-test/src/oracle/oracle.vri`: allocation-independent argument
  tracing and function-scoped FFI-008 checks.
- `tools/vir-test/src/tests/ffi008_oracle.vri` and module.list: 29 positive and
  negative controls call the production helper and whole oracle directly.
- `tests/test_ffi_oracle.sh`, `run_tests.sh`: rebuild the native unit through
  focused mode `ffi-oracle` and owning group 15. Missing tools, bad output and
  failed compilation return nonzero.

## 6. Deviations from Plan

The independent verifier defect was discovered while checking preservation
of FFI behavior during canonical-identity/import work. VIRC-ISS-0118 was linked
to the existing plan; it is distinct from the intermediate selective-import
collision and does not establish completion of the seven language issues.

## 7. Verification

### Tests

- `./run_tests.sh ffi-oracle`: exit 0, 29 native controls PASS.
- Native rebuilt vir-test, FFI-008, macos-arm64, each of O0/O1/O2/O3: exit 0,
  1/1 PASS per level, exact runtime output plus linux-arm64/linux-x86_64
  assembly checks.
- `VIRC=$PWD/bin/virc BOOTSTRAP_VIRC=$PWD/bin/virc ./run_tests.sh 15`:
  exit 0, 39/39 PASS, including the registered production-oracle unit.
- Evidence and exact source/binary hashes are retained in
  `docs/evidence/acceptance-2026-11-21/ffi-oracle/`.

### Regression

Original baseline and intermediate assembly forward 3 through a temporary
register; the old oracle falsely rejects it. Mutation controls reject wrong
values/argument registers, intermediate clobbers/calls/branches, constants
after the call, shifted MOVZ, foreign opcodes/registers, forged registers and
decoy functions. The expected runtime stdout was not changed.

### Conformance

Native execution is macos-arm64. ARM64/AMD64 assembly is checked structurally;
this report does not claim native AMD64 execution or general assembly proof.

## 8. Acceptance Criteria

- [x] Direct and register-forwarded constants accepted for both architectures.
- [x] Wrong values/registers, clobbers and unproven control flow rejected.
- [x] Focused mode, FFI-008 O0-O3 and owner group 15 pass.
- [x] Source/binary evidence retained, accepted report linked; VPS validation
  required again with the final lifecycle metadata.

## 9. Known Limitations

The trace intentionally proves only supported straight-line MOV/MOVZ/MOVQ
forms in the compiler's emitted AArch64/Intel AMD64 syntax. Unknown data flow
is rejected; this is not a full ISA emulator or a concurrency/FFI completeness
claim. Existing floating ABI checks are retained, not generalized here.

## 10. Remaining Work

None for VIRC-ISS-0118. VIR-ISS-0002 and the other language issues remain open
under their own acceptance criteria and intermediate REPORT VIR-RPT-0016.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- VIRC-ISS-0118, VIR-PLN-0016, VIR-RPT-0016.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-21 | Accepted production-oracle tracing, 29 mutation controls, FFI-008 O0-O3 and group-15 39/39 evidence; test-only change consumes no compiler version bump. |
