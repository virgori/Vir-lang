---
id: "VIRC-ISS-0111"
type: "ISSUE"
domain: "VIRC"
title: "Native contract runner can report false passes for empty output empty selection compiler crashes and truncated manifests"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-11-19"
updated: "2026-11-19"
owners:
  - "compiler"
components:
  - "native-test-runner"
  - "manifest"
  - "test-integrity"
related:
  issues: []
  plans:
    - "VIRC-PLN-0095"
  reports:
    - "VIRC-RPT-0114"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-ISS-0111 — Native contract runner can report false passes for empty output empty selection compiler crashes and truncated manifests

## 1. Summary

CONFIRMED: native `vir-test` reports PASS/success for four invalid verification
conditions: explicit empty stdout with nonempty output, an empty selection,
a simulated compiler crash with a matching diagnostic, and a selected manifest
row beyond its silent 512-row ceiling.

## 2. Context

Verification gates must fail closed. `run_tests.sh` delegates manifest tests to
`tools/vir-test/src/main.vri`. A positive control is required before each
negative integrity probe; these probes test the runner rather than a compiler
language feature. No intentional deception is alleged.

## 3. Expected Behavior

Explicit `stdout=` means empty output. Zero selected cases cannot certify a
suite. Compiler crashes are failures, not semantic rejections. Valid manifests
must grow past allocation capacity without omitted rows.

## 4. Actual Behavior

Historical pre-fix observation: the original probes were accepted by the native
runner, and the initial integrity gate returned 1. Source inspection confirmed
the parser's 512-row ceiling. The original growth probe additionally used an
unescaped literal hyphen in its VPS filter, so that probe alone did not isolate
truncation from empty selection. The repaired regression uses canonical VPS
`| GROWTH $- 513 |` and requires one executed PASS/TOTAL row.

Current repair and revalidation are recorded separately in VIRC-RPT-0114 and
`docs/evidence/acceptance-2026-11-19/runner-0111-fix/`; the original evidence
directory remains a historical snapshot.

## 5. Reproduction

Run `bash run_tests.sh 31` (registered owner gate) or
`bash tests/boundary_contract/test_runner_integrity.sh`. Its positive
control prints `UNEXPECTED-STDOUT` with the matching oracle, then its negative
controls change only the oracle, selection, or compiler behavior. A 513-row
manifest selects only GROWTH-513 and requires exactly one PASS/TOTAL row.

## 6. Evidence

Stable evidence: `docs/evidence/acceptance-2026-11-19/boundary-suite-audit/`.
See `runner-integrity.log`, `identity.txt`, and README. Compiler: internal
2026.2.35. Native runner source has an unconditional success return for empty
expected stdout (`oracle/oracle.vri:oracle_check_stdout`), no zero-selection
failure, no abnormal-compiler-exit rejection before diagnostic matching, and
`manifest/manifest.vri:manifest_parse` stops at max_rows = 512.

## 7. Scope

### Affected

Native contract oracle, selection, manifest growth, and compile-fail handling.
The shell runner also accepts arbitrary nonzero compiler exits for rejection
fixtures when optional diagnostics match.

### Not affected / Unknown

Passing language fixtures with internal exit assertions are not automatically
invalid. Intent, all historical release results, and all external runners are
NOT_VERIFIED by these probes.

## 8. Impact

CI can accept compiler failures or silently omit required cases, and can ignore
unexpected output despite an explicit oracle. This undermines closure evidence.

## 9. Preliminary Analysis

- CONFIRMED: four deterministic probes and their positive control.
- CONFIRMED: the 512-row constant is an implementation ceiling, not a language,
  hardware, ABI, or manifest-format limit.
- OBSERVED: AI-004/005/038/039/040 use explicit empty stdout oracles.
- NOT_VERIFIED: whether each historical empty oracle concealed a runtime defect.
- The audit also removed duplicate IRC executions and a local-enum assertion
  falsely described as compiler AST proof; see the evidence README.

## 10. Acceptance Criteria

- [x] All four integrity probes pass by rejecting the broken conditions.
- [x] Manifest storage grows beyond 512; selected row 513 actually executes.
- [x] Shell and native negative tests reject timeout/signal/crash outcomes.
- [x] Explicit empty output is distinguished from an absent output oracle.
- [x] Owning group 31 runs the registered integrity regression and fails closed.
- [x] Revalidate affected historical gates; preserve prior evidence context.

All criteria are directly mapped in ACCEPTED VIRC-RPT-0114. Final registered
group 31 is 16/16 PASS; all 20 integrity controls pass. Matching FAIL/BLOCKED
baselines and adjacent fixed-buffer capacity hazards were repaired in the
same verification path. Independent VIRC-ISS-0112/0113 remain OPEN and their
three boundary failures remain active; no stdout or rejection expectation was
weakened to obtain closure.

## 11. Related Papers

### Issues

No duplicate issue found during registry audit.

### Plans

- VIRC-PLN-0095 — fail-closed runner implementation and verification plan.

### Reports

- VIRC-RPT-0114 — current implementation and acceptance evidence.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-19 | Opened from four positive-controlled runner integrity failures; registered under run_tests.sh group 31. |
| 2026-11-19 | Linked VIRC-PLN-0095 |
| 2026-11-19 | OPEN → TRIAGED → PLANNED → IMPLEMENTING under the user's fix request; repaired native/shell verdicts and input-sized storage. |
| 2026-11-19 | VERIFYING: 20 integrity controls and registered group 31 pass (16/16); historical gate revalidation underway. Corrected growth probe to canonical VPS and preserved original evidence context. |
| 2026-11-19 | VERIFYING → RESOLVED after final registered regression, affected gates and O0–O3 AI/boundary revalidation; ACCEPTED VIRC-RPT-0114 concludes READY_FOR_CLOSE. |
| 2026-11-19 | RESOLVED → CLOSED after registry parity and complete VPS validation passed; all acceptance criteria have direct evidence and no in-scope work remains. |
| 2026-11-19 | Linked VIRC-RPT-0114 |
