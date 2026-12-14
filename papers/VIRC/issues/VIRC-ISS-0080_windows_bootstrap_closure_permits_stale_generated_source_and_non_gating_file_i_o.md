---
id: "VIRC-ISS-0080"
type: "ISSUE"
domain: "VIRC"
title: "Windows bootstrap closure permits stale generated source and non-gating file I/O"
status: "REJECTED"
severity: "S2"
priority: "P1"
created: "2026-10-16"
updated: "2026-10-16"
owners:
  - "compiler"
components:
  - "generated-source"
  - "version-policy"
  - "windows-conformance"
  - "release-verification"
related:
  issues:
    - "VIRC-ISS-0075"
  plans: []
  reports:
    - "VIRC-RPT-0076"
supersedes: null
superseded_by: null
tags:
  - "generated-source"
  - "windows"
  - "verification"
  - "false-pass"
---

# VIRC-ISS-0080 — Windows bootstrap closure permits stale generated source and non-gating file I/O

## 1. Summary

Rejected as a duplicate of `VIRC-ISS-0075`. The generated-source mismatch and
non-aggregate Windows Gate 7 behavior were discovered while auditing 0075's
closure evidence and remain within that issue's bootstrap, Windows conformance,
distribution, and release-verification scope. The evidence below is retained
only as allocation history; all corrective work is owned by reopened 0075.

## 2. Context

`VIRC-RPT-0076` declares generated-source synchronization, version policy,
Windows Gate 7, and all closure criteria PASS. `VIRC-ISS-0075` therefore moved
through RESOLVED to CLOSED. An independent audit on 2026-10-16 reproduced the
cross-builds and regression suites but found that the source-integrity gates
fail on the same worktree and that the physical-runner script can summarize an
incomplete x86-64 result as PASS.

## 3. Expected Behavior

- `compiler/generated/virc.vri` is synchronized with every canonical compiler
  module before version validation, fixed-point verification, and paper closure.
- `tools/sync_virc.py --check`, `tools/bump_virc_version.py --check`, and
  `tests/test_virc_version_policy.py` all pass on the exact final tree cited by
  an accepted report.
- Gate 7 marks x86-64 PASS only after every required physical Windows check has
  succeeded, including file I/O.
- A failed required subtest exits nonzero and cannot be represented as an
  architecture-level PASS.

## 4. Actual Behavior

- `compiler/src/target/target_spec.vri` contains explicit
  `Platform.Windows_x86_64` and `Platform.Windows_ARM64` branches in
  `get_host_target_spec()`; the generated bundle omits both branches.
- Each of the three mandated sync/version commands exits `1` and names
  `compiler/src/target/target_spec.vri` as the differing module.
- `RUNNER_X64_PASSED` is set immediately after the smoke executable returns 15.
  The later file-I/O failure only prints `KNOWN_BLOCKER`; it does not exit and
  does not clear the x86-64 pass flag.
- The final summary can therefore print `x64: PASS` even when file I/O failed,
  contradicting the 7/7 evidence required by `VIRC-RPT-0076`.

## 5. Reproduction

From the repository root:

```sh
python3 tools/sync_virc.py --check
python3 tools/bump_virc_version.py --check
python3 tests/test_virc_version_policy.py
```

All three commands fail with:

```text
virc.vri differs from source modules: compiler/src/target/target_spec.vri
```

Inspect the Gate 7 state transition:

```sh
sed -n '451,567p' tests/windows_conformance/test_windows_conformance_gates.sh
```

The x86-64 flag is set at the smoke check, while the file-I/O failure branch
only emits a message and continues.

## 6. Evidence

- **CONFIRMED:** `python3 tools/sync_virc.py --check` exits `1` for
  `compiler/src/target/target_spec.vri`.
- **CONFIRMED:** `python3 tools/bump_virc_version.py --check` and
  `python3 tests/test_virc_version_policy.py` fail through the same sync gate.
- **CONFIRMED:** canonical lines 162–165 contain the two Windows host branches;
  the generated `get_host_target_spec()` at lines 65553–65564 falls directly
  from Linux cases to macOS.
- **CONFIRMED:** filesystem timestamps place the generated bundle and version
  metadata at 06:07, the canonical target change at 06:22, the final compiler
  at 07:40, and the accepted report/closed issue at 07:47–07:49. The stale
  bundle therefore predates closure rather than arising after it.
- **CONFIRMED:** fresh x86-64 and ARM64 compiler cross-builds still succeed and
  match the reported SHA-256 artifacts bit-for-bit. This issue concerns closure
  integrity and generated-source consumers, not a failure to emit either PE.
- **CONFIRMED:** `./run_tests.sh min` passes 886/886 and the independently run
  local Windows structural gates 1–6d pass. Those suites do not repair or waive
  the failing generated-source contract.
- **NOT_VERIFIED:** the audit could not rerun physical Windows execution because
  transferring and executing repository artifacts on `vir-windows` was not
  authorized in the audit environment.

## 7. Scope

### Affected

- compiler generated-source integrity and any workflow consuming the bundle;
- compiler version-policy enforcement;
- closure evidence and traceability for `VIRC-ISS-0075` / `VIRC-RPT-0076`;
- Windows x86-64 Gate 7 summary correctness when file I/O regresses.

### Not affected / Unknown

- Fresh modular-source cross-builds for Windows x86-64 and ARM64 are confirmed
  bit-for-bit identical to the reported artifacts.
- The 886-test minimum suite is confirmed PASS.
- Current physical Windows behavior is unknown until an authorized runner
  executes the complete sequence and preserves raw evidence.
- Windows ARM64 physical execution remains explicitly BLOCKED.

## 8. Impact

The repository can accept a compiler release and close its owning issue while a
mandatory source-integrity gate is failing. Separately, a regression in native
Windows file I/O can be hidden behind an x86-64 PASS summary. This undermines
the release and VPS evidence chain and can ship a generated compiler that does
not implement the canonical Windows host-target behavior. Severity is `S2`
because the audit confirms an invalid closure and a false-pass path, while the
current PE artifacts themselves still build reproducibly.

## 9. Preliminary Analysis

- **CONFIRMED:** the canonical target module was changed without regenerating
  the compiler bundle before report acceptance.
- **CONFIRMED:** fixed-point identity among prebuilt binaries does not prove the
  canonical modules and generated source are synchronized.
- **CONFIRMED:** Gate 7 models x86-64 success as a single flag set by the first
  smoke test instead of an aggregate of all seven required subtests.
- **HYPOTHESIS:** making generated-source/version checks mandatory in the final
  closure command and aggregating every Gate 7 subtest fail-closed will prevent
  recurrence.
- **NOT_VERIFIED:** whether additional accepted reports rely on the same
  non-aggregate Gate 7 status.

## 10. Acceptance Criteria

- [x] Duplicate scope reviewed against `VIRC-ISS-0075`.
- [x] Evidence and remaining acceptance work transferred to reopened
  `VIRC-ISS-0075`.
- [x] This paper is rejected without an implementation PLAN or independent
  corrective scope.

## 11. Related Papers

### Issues

- `VIRC-ISS-0075` — closure whose generated-source and Gate 7 evidence exposed
  this verification defect.

### Plans

- None yet.

### Reports

- `VIRC-RPT-0076` — accepted report requiring evidence correction or
  re-verification.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-16 | Opened from an independent closure audit with three reproducible source-integrity failures and a confirmed Gate 7 false-pass path. |
| 2026-10-16 | Linked VIRC-RPT-0076 |
| 2026-10-16 | Rejected as a duplicate of VIRC-ISS-0075; transferred all findings and corrective ownership to the reopened source issue. |
