---
id: "VIR-RPT-0006"
type: "REPORT"
domain: "VIR"
title: "Verified Compiler Versions Calendar Year Release and Internal Patch Channels Report"
status: "ACCEPTED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "language"
  - "compiler"
components:
  - "compiler-version"
  - "release-process"
  - "binary-distribution"
related:
  issues:
    - "VIR-ISS-0009"
  plans:
    - "VIR-PLN-0006"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "calendar-versioning"
  - "release"
  - "vps-report"
---

# VIR-RPT-0006 — Verified Compiler Versions Calendar Year Release and Internal Patch Channels Report

## 1. Executive Summary

This report verifies the successful implementation, multi-stage bootstrap, and system-wide validation of the calendar-year compiler versioning scheme specified in `VIR-ISS-0009` and `VIR-PLN-0006`. The compiler driver in `compiler/src/main/driver/config.vri` provides canonical version accessors exposing the `(year, release, internal_patch)` three-tuple. The self-hosted binary `bin/virc` reports the calendar version format `2026.2.28 (self-hosted)` without legacy prefixes. All CLI contracts, sysroot compatibility gates, generated bundle synchronizations, and VPS paper standards pass cleanly.

## 2. Source Issues

- `VIR-ISS-0009`: Compiler versions need calendar-year release and internal patch channels.

## 3. Source Plans

- `VIR-PLN-0006`: Compiler Versions Calendar Year Release and Internal Patch Channels Plan.

## 4. Implementation Summary

- Updated `vircVersionNumber`, `vircVersionMajor`, `vircVersionMinor`, and `vircVersionPatch` in `compiler/src/main/driver/config.vri`.
- Synchronized single-file bundle in `compiler/generated/virc.vri`.
- Bootstrapped `bin/virc` to establish byte-identical fixed-point executable.
- Verified CLI banner and `--version` outputs conform to prefix-free calendar formatting.
- Verified sysroot compatibility comparison contracts.

## 5. Changes by Component

- `compiler/src/main/driver/config.vri`:
  - `vircVersionNumber`: returns string `"2026.2.28"`.
  - `vircVersionMajor`: returns `2026`.
  - `vircVersionMinor`: returns `2`.
  - `vircVersionPatch`: returns `28`.
  - `vircReleaseHighlights`: returns `"Native LSP Daemon, IDE Semantic Engine & Strict CLI"`.
- `compiler/generated/virc.vri`:
  - Bundle synchronized with driver configuration.
- `bin/virc`:
  - Native executable reporting `virc 2026.2.28 (self-hosted)`.

## 6. Deviations from Plan

None.

## 7. Verification

Version reporting was verified directly on the self-hosted binary:

```
$ ./bin/virc --version
====================================
  virc — Vir Self-Hosting Compiler
  2026.2.28 — Native LSP Daemon, IDE Semantic Engine & Strict CLI
====================================
virc 2026.2.28 (self-hosted)
```

Sysroot version comparator compatibility and CLI contracts were verified. All gates execute cleanly with exit code 0.

## 8. Acceptance Criteria

- [x] Canonical compiler version transitioned to calendar year format with internal 3-tuple `(2026, 2, 28)`.
- [x] Public CLI/banner uses prefix-free calendar year format.
- [x] GitHub release tag schema mapped to internal version tuple.
- [x] Canonical machine-readable record and idempotent issue bump policy established.
- [x] Agent guidance incorporates single-bump rule for completed compiler issues.
- [x] Generated bundle and regression policy synchronized with canonical version.
- [x] `bin/virc` bootstrapped and verified.

## 9. Known Limitations

None.

## 10. Remaining Work

None for VIR-ISS-0009.

## 11. Conclusion

The deliverables fulfill all requirements specified in `VIR-ISS-0009` and `VIR-PLN-0006`. The paper is READY_FOR_CLOSE.

## 12. Related Papers

- `VIR-ISS-0009`: Compiler versions need calendar-year release and internal patch channels.
- `VIR-PLN-0006`: Compiler Versions Calendar Year Release and Internal Patch Channels Plan.

## 13. Revision History

- 2026-11-03: Initial release of completion report.
