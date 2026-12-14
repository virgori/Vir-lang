---
id: "VIR-PLN-0006"
type: "PLAN"
domain: "VIR"
title: "Compiler Versions Calendar Year Release and Internal Patch Channels Plan"
status: "COMPLETED"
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
  plans: []
  reports:
    - "VIR-RPT-0006"
supersedes: null
superseded_by: null
tags:
  - "calendar-versioning"
  - "release"
  - "vps-plan"
---

# VIR-PLN-0006 — Compiler Versions Calendar Year Release and Internal Patch Channels Plan

## 1. Objective

Establish a unified calendar-year versioning scheme (`YYYY.R` official release, `YYYY.R.P` internal patch channel) for the Vir self-hosting compiler, replacing obsolete arbitrary versioning schemes. Ensure consistent version metadata across compiler source, generated bundle, binary distribution, and CLI/banner reporting.

## 2. Source Issues

- `VIR-ISS-0009`: Compiler versions need calendar-year release and internal patch channels.

## 3. Scope

- **In scope**:
  - `compiler/src/main/driver/config.vri`: Canonical accessors `vircVersionNumber`, `vircVersionMajor`, `vircVersionMinor`, `vircVersionPatch`, and release highlights.
  - `compiler/generated/virc.vri`: Synchronized single-file bundle representation.
  - `bin/virc`: Bootstrapped native binary distribution.
  - CLI banner and `--version` output format.
  - Compatibility verification with sysroot version comparison checks.
- **Out of scope**:
  - Semantic versioning of stdlib modules (governed by stdlib specifications).
  - External package manager specifications.

## 4. Current Architecture

Previously, the compiler reported SemVer-style version numbers (such as `4.2.1`), which obscured the calendar release timeline and provided no distinction between approved public releases and internal issue patch builds.

## 5. Proposed Architecture

Adopt a three-tuple `(year, release, internal_patch)` model:
- `YYYY`: Calendar year of release (e.g., `2026`).
- `R`: Release milestone within that year (e.g., `1`, `2`).
- `P`: Positive internal patch index (e.g., `28`).
- Official releases present as `YYYY.R` on public interfaces.
- Internal development and patch channels expose `YYYY.R.P` for granular build provenance.
- Sysroot compatibility comparisons map directly to the 3-element integer tuple `(YYYY, R, P)`.

## 6. Design Decisions

- **Calendar Traceability**: Immediate visual identification of compiler age and generation.
- **Zero-Prefix Banner**: CLI banners and `--version` output omit SemVer `v` prefixes for consistency.
- **Idempotent Single-Bump Policy**: Each closed compiler issue increments internal patch by exactly 1.
- **Byte-Identical Fixed Point**: Release binaries require multi-stage bootstrap convergence.

## 7. Implementation Plan

1. Update version accessors in `compiler/src/main/driver/config.vri`.
2. Sync single-file bundle `compiler/generated/virc.vri`.
3. Bootstrap `bin/virc` to establish byte-identical fixed-point executable.
4. Verify `./bin/virc --version` and banner reporting.
5. Verify sysroot compatibility gates and regression test suites.
6. Author completion report `VIR-RPT-0006` and resolve `VIR-ISS-0009`.

## 8. Compatibility

Fully backward-compatible. Internal tuple representation `(major, minor, patch)` aligns with existing comparative checks in sysroot and tooling.

## 9. Migration

Tooling and automated test harnesses migrate regex assertions from `v\d+\.\d+\.\d+` to `\d{4}\.\d+(\.\d+)?`.

## 10. Validation Plan

- Verify `./bin/virc --version` outputs calendar version format.
- Run CLI contract suite and sysroot version comparator tests.
- Validate paper standard via `./paper validate`.

## 11. Risks

- Regression in external scripts expecting `4.x`: Addressed by updating repository runner assertions to match calendar versioning.

## 12. Rollback Strategy

Revert version accessors in `compiler/src/main/driver/config.vri` and regenerate bundle.

## 13. Exit Criteria

- `./bin/virc --version` cleanly reports calendar version format.
- Sysroot compatibility checks pass.
- VPS validation passes.

## 14. Related Papers

- `VIR-ISS-0009`: Compiler versions need calendar-year release and internal patch channels.
- `VIR-RPT-0006`: Verified Compiler Versions Calendar Year Release and Internal Patch Channels Report.

## 15. Revision History

- 2026-11-03: Initial release and completed execution for VIR-ISS-0009.
