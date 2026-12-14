---
id: "VIRON-ISS-0005"
type: "ISSUE"
domain: "VIRON"
title: "Legacy package builder silently drops files beyond its fixed tar buffer and truncates archive paths"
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

# VIRON-ISS-0005 — Legacy package builder silently drops files beyond its fixed tar buffer and truncates archive paths

## 1. Summary
CONFIRMED: the legacy TAR builder silently omits files beyond a 2 MiB buffer.
It also truncates USTAR names and constructs paths in unchecked fixed buffers.

## 2. Context
Discovered while auditing archive inputs for configurable registry publication.
The new web upload path accepts a caller-prepared archive and bypasses this
builder. No fix to the legacy generator is claimed by VIRON-ISS-0004.

## 3. Expected Behavior
Every selected source is represented accurately, or packaging fails explicitly
with a justified format/policy diagnostic. Buffer capacity cannot silently
change package contents.

## 4. Actual Behavior
tar_append_entry returns the unchanged offset when an entry would exceed
2097152 bytes. pkg_build_archive still prints success. Names are copied only
up to 100 bytes without checking USTAR prefix support; prefix/path buffers are
128/256 bytes without checked sizing.

## 5. Reproduction
Build the earlier native CLI or current CLI and execute:
node tests/viron_web/legacyPackageEvidence.cjs /absolute/path/to/viron
The fixture creates a 2,500,000-byte registered src/main.vri and inspects the
written TAR, independently of the command's success output.

## 6. Evidence
Observed baseline: sourceBytes=2500000, tarBytes=4096, commandExit=0,
mainPresent=false. Members contained only vir.toml, module.list and LICENSE.
The canonical source is tools/viron/src/package/package.vri, tar_append_entry
and pkg_build_archive. Recorded log: /private/tmp/viron-web-legacy-package.log.

## 7. Scope
### Affected
Legacy local archive generation, entry names, path allocation and completeness.
### Not affected / Unknown
Raw web upload streams all supplied bytes; it does not establish the validity
of an archive produced by another component. Additional package format/security
contracts require investigation before closure.

## 8. Impact
A command can exit successfully while shipping a package without its source.
Long names/paths may also produce corrupted entries or unsafe writes.

## 9. Preliminary Analysis
- CONFIRMED: 2 MiB omission reproduced by the checked-in evidence collector.
- CONFIRMED: fixed name/path bounds are visible in source.
- NOT_VERIFIED: exact behavior for every overlong path and target backend.

## 10. Acceptance Criteria
- [x] Replace fixed archive capacity with checked growable/streamed storage.
- [x] Preserve or explicitly reject names according to USTAR/PAX format limits.
- [x] Eliminate unchecked path copies on the affected path.
- [x] Register automated archive-member/digest checks including >2 MiB inputs
  and long paths, then validate the actual decompressed archive.

## 11. Related Papers
- VIRON-ISS-0004; VIRON-PLN-0003; VIRON-RPT-0002; VIRON-RPT-0003.

## 12. Revision History
| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CLOSED at the recorded original regression scope/target; no whole-repository or unexecuted-target certification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (VIRON-ISS-0005). |
| 2026-11-20 | Opened from source audit and a successful command that omitted a 2.5 MB registered source file. |
| 2026-11-28 | Closed via `VIRON-PLN-0003` and `VIRON-RPT-0003`: streaming USTAR/PAX builder with checked paths and `packageArchiveContract.cjs` passing at `-O0` and `-O3`. |
| 2026-11-28 | Linked VIRON-PLN-0003 |
| 2026-11-28 | Linked VIRON-RPT-0003 |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
