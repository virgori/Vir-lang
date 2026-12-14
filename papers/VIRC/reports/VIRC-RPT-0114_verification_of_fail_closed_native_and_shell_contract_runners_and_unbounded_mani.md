---
id: "VIRC-RPT-0114"
type: "REPORT"
domain: "VIRC"
title: "Verification of fail-closed native and shell contract runners and unbounded manifest storage"
status: "ACCEPTED"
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
  plans:
    - "VIRC-PLN-0095"
  reports: []
supersedes: null
superseded_by: null
tags: []
---

# VIRC-RPT-0114 — Verification of fail-closed native and shell contract runners and unbounded manifest storage

## 1. Executive Summary

CONFIRMED: the repaired native runner rejects explicit-empty stdout violations,
zero selections and abnormal compile-fail exits; row 513 executes. Matching
FAIL/BLOCKED baselines remain unsuccessful. Both shell rejection helpers now
require diagnostic exit 1 and enforce a compile timeout. Adjacent fixed storage
ceilings were removed and covered by long-output and large-baseline controls.
The registered integrity regression passes, with group 31 at 16/16 PASS.
Historical language failures remain visible under VIRC-ISS-0112/0113.

## 2. Source Issues

- VIRC-ISS-0111

## 3. Source Plans

- VIRC-PLN-0095

## 4. Implementation Summary

Separated oracle presence from expected length, added fail-closed verdict
checks, sized storage from actual inputs, and expanded the registered runner
integrity test. No compiler semantics, specification, ABI or version changed.
Evidence is `docs/evidence/acceptance-2026-11-19/runner-0111-fix/`; the initial
audit under `boundary-suite-audit/` remains a pre-fix snapshot.

## 5. Changes by Component

### `tools/vir-test/src/oracle/oracle.vri`

- Explicit `stdout=` requires zero output, including rejecting whitespace-only
  output. Absent oracles retain intentional smoke-test behavior. Ordinary
  nonempty text comparison keeps its existing trimming semantics.

### `tools/vir-test/src/main.vri`

- Zero selected tests return exit 2 with a zero summary and explicit error.
- `compile_fail` requires exit 1 after artifact/success/timeout checks;
  matching diagnostics cannot legitimize signals, crashes or exec failures.
- A baseline comparison can return success only with no FAIL/BLOCKED outcomes.

### `tools/vir-test/src/manifest/manifest.vri` and `reporter/reporter.vri`

- Manifest pointer storage uses input line count rather than a 512-row ceiling.
- EXPECT_START extraction uses fixture input length rather than 4096 bytes.
- Baseline serialization computes actual output length rather than 65536
  bytes; baseline parsing sizes records by line count rather than 4096 records.

### `run_tests.sh` and `tests/boundary_contract/`

- Both rejection helpers require exit 1 and share an executable compile
  watchdog (`VIR_TEST_COMPILE_TIMEOUT`, default 60 seconds). The manifest
  adapter rejects an empty summary even if the delegated process exits 0.
- Expanded the existing group-31 integrity gate with genuine positive controls,
  stdout-empty/absent distinction, abnormal status/signal/timeout probes,
  baseline verdict controls, row-513 execution, 5000-byte fixture expectation,
  and 4101-record baseline roundtrip exceeding 64 KiB.
- Added focused fixture mappings to the existing test-project `module.list`.

## 6. Deviations from Plan

The original issue reproduction used literal `GROWTH-513` as a VPS filter.
VPS requires `$-` for a literal hyphen; the old growth probe therefore also
selected zero tests independently of the inspected parser ceiling. The repaired
test uses `| GROWTH $- 513 |` and requires exactly one executed PASS/TOTAL row.
This correction strengthens the reproduction; it does not erase the confirmed
512-row source defect or the old evidence. The historical audit README is
annotated rather than rewriting its logs.

## 7. Verification

### Tests

Commands run from the repository root; logs are relative to the evidence
directory above. Compiler: `virc 2026.2.35`, macOS ARM64. `identity.txt` records
HEAD, dirty-tree source hashes and executable SHA-256; HEAD alone does not
identify this working tree.

- `./bin/virc tools/vir-test/src/main.vri -o /private/tmp/vir-test-0111`:
  exit 0 (`candidate-build.log`). Temporary candidate integrity: exit 0
  (`candidate-integrity.log`).
- `bash tests/boundary_contract/test_runner_integrity.sh`: exit 0, all 20
  final controls PASS (`integrity-final.log`). The timeout compiler prints a
  matching diagnostic and would exit 1 after sleeping; the watchdog must
  interrupt it. FAIL-baseline and BLOCKED-growth probes additionally prove
  that the baseline comparison actually matches.
- `bash run_tests.sh 31`: exit 0, 16 PASS, 0 FAIL (`group31.log`). This is the
  mandatory registered owner gate, not just an ad-hoc direct runner call.
- `bash run_tests.sh <group>` for 5/6/15/16/29: exit 0, respectively
  58/58, 42/42, 35/35, 35/35 and 9/9 PASS (`group*.log`).
- Groups 7/12: exit 1, respectively 62/64 and 60/61 PASS. The only failures
  are PACKEDGE-003/004 and INTERPEDGE-004, tracked independently.
- Boundary manifest at each O0/O1/O2/O3: exit 1, 34 PASS, 3 FAIL, 0 BLOCKED,
  TOTAL 37 (`boundary-O*.log`). All compile-fail controls pass normally.
- Selected AI-004/005/038/039/040 at each O0/O1/O2/O3: exit 0, 5 PASS,
  0 FAIL/BLOCKED (`empty-stdout-AI-O*.log`). Their explicit empty-output
  expectations remain unchanged and are now enforced.
- `bash tests/test_vir_test_machine_outcomes.sh`: exit 0; mutations still
  fail with their expected categories (`machine-outcomes.log`).
- `bash tests/test_vir_test_filter_regression.sh`: exit 0; selected counts
  28/3/43/8/43 and malformed/missing patterns fail closed
  (`filter-regressions.log`).

### Regression

VIRC-ISS-0111 → `tests/boundary_contract/test_runner_integrity.sh` →
`run_tests.sh:run_group_31` invokes the real native positive control through
`run_contract_suite_in_group` (which rebuilds stale `bin/vir-test`), then runs
the integrity script and counts failure in the group total. Both calls are
outside the min/full branch, so individual, min and full modes register it.
Executed mode for closure: individual group 31, 16/16 PASS.

### Conformance

No language or public API contract was changed. Canonical syntax checking of
the four touched runner modules and three new Vir fixtures passes (7 files).
`bash -n` passes for the shell runner and integrity script; scoped whitespace
checks pass (`static-checks.log`). Registry parity and full VPS validation
pass (617 production papers and 3 examples); closure-stage validation is
recorded in `paper-validation.log`.

## 8. Acceptance Criteria

- [x] Four integrity probes: empty-output violation, zero selection and crash
  are rejected; row 513 actually runs with one PASS/TOTAL. Final integrity log.
- [x] Storage grows beyond 512: selected GROWTH-513 runs, and 4101 baseline
  rows roundtrip above the former record/byte ceilings without omission.
- [x] Native and both shell helpers reject crash/signal/timeout: real positive
  rejection controls pass; matching diagnostics cannot mask abnormal exits.
- [x] Explicit empty versus absent stdout: empty-output positive, unexpected
  and whitespace output negatives, absent-oracle positive, plus AI revalidation.
- [x] Registered owning group: `bash run_tests.sh 31`, 16/16 PASS.
- [x] Historical gates revalidated and prior context preserved: boundary O0–O3,
  groups 5/6/7/12/15/16/29, AI empty oracles and runner mutation/filter checks.

## 9. Known Limitations

Runtime verification is on macOS ARM64. Group 31's existing Wasm executions
and cross-target assembly checks are reflected only in that group's log;
Windows/Linux/RVV native runtime execution was not performed here. Full
`min`/`full` repository sweeps and all historical release evidence were not
re-certified. The 4101-row baseline check exercises capacity correctness, not
large-baseline performance (comparison still has existing quadratic scans).

## 10. Remaining Work

No remaining work within VIRC-ISS-0111's acceptance criteria. VIRC-ISS-0112
(signed packed i64) and VIRC-ISS-0113 (escaped quotes inside interpolation)
remain OPEN; their active failing expectations and issue records are preserved.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- VIRC-ISS-0111, VIRC-PLN-0095.
- VIRC-ISS-0112/0113 — independent language defects, outside this repair.
- `compiler/VERSIONING.md` — verification-only changes require no compiler bump.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-19 | Drafted implementation and verification evidence for VIRC-ISS-0111, preserving the original audit and recording the VPS growth-filter correction. |
| 2026-11-19 | DRAFT → REVIEW → ACCEPTED after final 20-control integrity run, registered group 31 at 16/16 PASS, affected-gate revalidation and clean static/VPS checks. Conclusion READY_FOR_CLOSE; independent VIRC-ISS-0112/0113 remain OPEN. |
