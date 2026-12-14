---
id: "VIRON-ISS-0006"
type: "ISSUE"
domain: "VIRON"
title: "Legacy process runner uses unnormalized Darwin fork syscall and bounded environment collection"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-11-20"
updated: "2026-12-07"
owners: []
components: []
related:
  issues:
    - "VIRON-ISS-0004"
  plans:
    - "VIRC-PLN-0115"
    - "VIRON-PLN-0003"
  reports:
    - "VIRC-RPT-0133"
    - "VIRON-RPT-0002"
    - "VIRON-RPT-0003"
supersedes: null
superseded_by: null
tags: []
---

# VIRON-ISS-0006 — Legacy process runner uses unnormalized Darwin fork syscall and bounded environment collection

## 1. Summary
CONFIRMED: the legacy Darwin raw fork helper returns a nonzero value in the
child, while callers assume zero. Environment collection also imposes fixed
65536-byte and 510-entry ceilings. The new web runner bypasses these helpers.

## 2. Context
Discovered during real curl process execution. The initial reuse of the legacy
helper produced two CLI error paths instead of executing curl correctly. New
web subprocesses use libc fork/waitpid/execv and complete inherited environment.

## 3. Expected Behavior
The subprocess runner distinguishes parent and child correctly and preserves
valid inherited environment without silent entry/byte truncation.

## 4. Actual Behavior
proc_sys_fork returns syscall0(0x2000002) unchanged on Darwin. The kernel's child
result is not normalized to the libc/POSIX fork result. proc_getenv and
proc_build_envp allocate fixed 64 KiB environment buffers; proc_build_envp
allocates 4096 bytes and stops after 510 entries.

## 5. Reproduction
./bin/virc tests/viron_web/legacyForkEvidence.vri -O0 -o /private/tmp/viron-legacy-fork
/private/tmp/viron-legacy-fork
Expected child branch=0 and exit 0. Observed child branch=18629 in this run,
followed by parent reporting 77 and process exit 77. The PID varies.

## 6. Evidence
Canonical tools/viron/src/process/process.vri, proc_sys_fork/proc_getenv/
proc_build_envp. Checked-in legacyForkEvidence.vri compares actual process IDs
independently of the raw syscall result. Log: /private/tmp/viron-legacy-fork.log.
The web login/upload suite proves real child execution with the replacement
runner; this is not evidence that all legacy callers have been fixed.

## 7. Scope
### Affected
Legacy local compile/run/tool subprocess orchestration and environment lookup.
### Not affected / Unknown
New web runner uses libc and does not reuse bounded environment collection.
Other target behavior and all legacy calling paths remain to be verified.

## 8. Impact
Legacy children may follow the parent path, fail to execute tools, or lose
required environment values. This can invalidate local lifecycle claims.

## 9. Preliminary Analysis
- CONFIRMED: Darwin child result reproduced independently with O0.
- CONFIRMED: fixed byte/entry limits are present in source.
- NOT_VERIFIED: every optimization level, target and environment overflow case.

## 10. Acceptance Criteria
- [x] Use a correct, verified fork/spawn boundary for all legacy callers.
- [x] Collect/forward the complete environment with checked dynamic storage or
  an OS-provided environment API.
- [x] Register native real-child tests for exit/signal results and >64 KiB,
  >510-entry environments; run each affected backend/optimization level.

## 11. Related Papers
- VIRON-ISS-0004; VIRON-PLN-0003; VIRON-RPT-0002; VIRON-RPT-0003.

## 12. Revision History
| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CLOSED at the recorded original regression scope/target; no whole-repository or unexecuted-target certification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (VIRON-ISS-0006). |
| 2026-11-20 | Opened from failed initial transport reuse, independent fork reproduction, and source evidence of environment ceilings. |
| 2026-11-28 | Closed via `VIRON-PLN-0003` and `VIRON-RPT-0003`: POSIX libc fork/waitpid/execv/getenv and unbounded `proc_build_envp` verified with `processRunnerContract` at `-O0` and `-O3` plus Linux ARM64/x86_64 cross-compile. |
| 2026-11-28 | Linked VIRON-PLN-0003 |
| 2026-11-28 | Linked VIRON-RPT-0003 |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
