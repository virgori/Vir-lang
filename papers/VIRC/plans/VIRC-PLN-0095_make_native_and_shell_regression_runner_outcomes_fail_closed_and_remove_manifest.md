---
id: "VIRC-PLN-0095"
type: "PLAN"
domain: "VIRC"
title: "Make native and shell regression runner outcomes fail closed and remove manifest capacity truncation"
status: "COMPLETED"
created: "2026-11-19"
updated: "2026-11-19"
owners:
  - "compiler"
components:
  - "native-test-runner"
  - "test-integrity"
related:
  issues:
    - "VIRC-ISS-0111"
  plans: []
  reports:
    - "VIRC-RPT-0114"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-PLN-0095 — Make native and shell regression runner outcomes fail closed and remove manifest capacity truncation

## 1. Objective

Repair the verified false-success paths in VIRC-ISS-0111 and make regression
gates certify executed, successful tests. Keep explicit empty stdout distinct
from an absent stdout oracle; preserve historical failure evidence.

## 2. Source Issues

- VIRC-ISS-0111

The issue's deterministic reproduction and inspected runner sources establish
the scope; this is verification tooling work, not a language specification change.

## 3. Scope

### In Scope

- Native stdout oracle, empty selection, compiler rejection exit classification,
  manifest storage and baseline verdict/storage.
- Both shell negative-compile helpers and the shell manifest summary adapter.
- Positive-controlled integrity regressions registered in group 31, with
  revalidation of affected historical language and AI gates.

### Out of Scope

- Compiler language semantics, GPU/UI implementation, and repairs for the
  independent packed-field/interpolation defects VIRC-ISS-0112/0113.
- A claim that every historical release or external platform has been verified.

## 4. Current Architecture

`tools/vir-test/src/main.vri` delegates TSV parsing, stdout checking and
baseline reporting to `manifest`, `oracle` and `reporter`. Inspected code
collapses empty and missing expectations, accepts any nonzero compile-fail
status except timeout, allows empty selection and lets a matching baseline
override failures. Manifest parsing stops at 512 rows; adjacent fixture/baseline
buffers have fixed 4096-byte, 65536-byte and 4096-record capacities.
`run_tests.sh` has two independent rejection helpers accepting arbitrary
nonzero compiler exits and a manifest adapter without a nonempty-run check.

## 5. Proposed Architecture

Track oracle presence separately from expected length. Require normal compiler
diagnostic exit 1 for compile-fail tests, reject zero selections, and require
both a matching baseline and successful test outcomes. Size manifest and
baseline arrays from input line counts and output buffers from actual content.
Use a bounded compile watchdog in both shell rejection helpers. Keep existing
manifest/baseline formats and intentional smoke-test semantics.

## 6. Design Decisions

### Decision 1 — Fail closed at the verdict boundary

**Decision:** Only diagnostic exit 1 can establish expected compile rejection;
empty selection and FAIL/BLOCKED outcomes cannot establish suite success.

**Rationale:** A matching error string or baseline does not establish that the
compiler finished normally or the suite passed.

**Alternatives considered:** Accepting arbitrary nonzero exits, treating
zero selected cases as a successful no-op, or using baseline equality alone.

**Trade-offs:** Callers relying on those false-success behaviors will now fail.
This is the intended correction. Absent stdout oracles remain smoke checks.

### Decision 2 — Allocate from input rather than raising ceilings

**Decision:** Derive capacities from input line counts and serialized lengths.

**Rationale:** Raising 512 or 4096 only postpones silent omission or overflow.

**Alternatives considered:** Fixed larger limits or a new vector abstraction.

**Trade-offs:** A linear sizing pass is added without changing serialized formats.

## 7. Implementation Plan

### Phase 1 — Verdict and storage correction

- files/modules: `tools/vir-test/src/{main,manifest/manifest,oracle/oracle,reporter/reporter}.vri`,
  `run_tests.sh`.
- changes: explicit oracle presence, normal rejection status, empty-selection
  guard, outcome-aware baseline verdict, input-sized storage and shell watchdog.
- dependencies: current native compiler and existing module registry.
- expected result: invalid verification conditions return controlled failure.

### Phase 2 — Registered regression and verification

- files/modules: `tests/boundary_contract/test_runner_integrity.sh`, focused
  fixture/manifest files and their `module.list`; group 31 registration.
- changes: positive and negative controls, row-513 execution, long expected
  output and baseline growth/roundtrip controls.
- dependencies: Phase 1 candidate build, then owner-group rebuild.
- expected result: integrity controls and group 31 pass, while unrelated known
  compiler failures remain visible. Preserve evidence in a new dated directory.

## 8. Compatibility

No language, ABI, stdlib or LSP changes. TSV schemas and ordinary nonempty
stdout comparison remain compatible. Explicit `stdout=` now enforces no
output. Compile-fail fixtures require exit 1, empty selections fail, and a
matching FAIL/BLOCKED baseline no longer returns success. Verification-only
changes do not require a compiler version bump under `compiler/VERSIONING.md`.

## 9. Migration

No migration required.

## 10. Validation Plan

- Build the canonical native runner to a temporary artifact and run integrity.
- Run owning `bash run_tests.sh 31` to rebuild and execute the registered gate.
- Revalidate relevant declaration/parameter/packed/interpolation/FFI/register
  groups and diagnostic rejection, retaining independent known failures.
- Run boundary contracts and AI-004/005/038/039/040 at O0 through O3.
- Run machine-outcome mutations and VPS filter regressions.
- Check syntax, whitespace, VPS registry and paper validation.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Hidden dependency on false success | Medium | Gate turns red | Keep real positive controls and record exact failures |
| Adjacent storage ceiling | Medium | Memory corruption or omitted data | Test long fixture output and baseline roundtrip beyond former capacities |
| Platform-specific process status | Medium | Incorrect rejection classification | Exercise host crash, signal and timeout; document untested runtimes |

## 12. Rollback Strategy

Revert only the scoped verification-tool edits if a regression is established;
retain the integrity tests and historical evidence. Rebuild `vir-test` through
the owning group. Do not weaken fixture oracles to restore green results.

## 13. Exit Criteria

- [x] Implementation completed and integrity regression passes.
- [x] Owning group 31 executes the regression and passes.
- [x] Every VIRC-ISS-0111 acceptance criterion has direct evidence.
- [x] Linked verification report records scope, deviations and remaining issues.
- [x] Linked issue reaches VERIFYING/RESOLVED after verification.

## 14. Related Papers

- VIRC-ISS-0111 — source defect.
- VIRC-RPT-0114 — actual implementation and verification evidence.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-19 | DRAFT → REVIEW → APPROVED → ACTIVE under the user's instruction to fix VIRC-ISS-0111; recorded inspected architecture and intended verification scope. |
| 2026-11-19 | ACTIVE → COMPLETED after accepted VIRC-RPT-0114; 20 integrity controls, owner group 31 and affected-gate revalidation completed. Actual results and the VPS filter correction are recorded in the report. |
| 2026-11-19 | Linked VIRC-RPT-0114 |
