---
id: "VIR-RPT-0008"
type: "REPORT"
domain: "VIR"
title: "Language Syntax Deprecation and Migration Policy Report"
status: "ACCEPTED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "language"
components:
  - "compatibility"
  - "deprecation"
  - "versioning"
  - "migration"
  - "language-governance"
related:
  issues:
    - "VIR-ISS-0013"
  plans:
    - "VIR-PLN-0008"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "deprecation"
  - "migration"
  - "language-governance"
  - "lifecycle"
---

# VIR-RPT-0008 — Language Syntax Deprecation and Migration Policy Report

## 1. Executive Summary

This report verifies the successful definition and codification of the language syntax deprecation and migration policy specified in `VIR-ISS-0013` and `VIR-PLN-0008`. Normative specification `VIR-SPC-0026` was created, establishing four evolutionary states (`Canonical` → `Compatibility Alias` → `Deprecated` → `Retired`) governed by a formal five-phase lifecycle (Proposal/Specification → Dual-Support/Mapping → Deprecation Warning Window → Migration Evidence Verification → Declared Removal Boundary/Retirement), a mandatory seven-attribute metadata schema for all deprecation notices, formal versioning rules linking Language Specification SemVer to compiler calendar release channels, an enforceable governance gate requiring `VIR` specification resolution prior to `VIRC` implementation issues, minimum verification standards for syntax retirement, and concrete demonstrations for both a compatibility alias (`continue` → `skip`) and a library policy form (`port` → `vir.sync.port` / `sync.port`).

## 2. Source Issues

- `VIR-ISS-0013`: Language syntax deprecation and migration policy is not specified.

## 3. Source Plans

- `VIR-PLN-0008`: Language Syntax Deprecation and Migration Policy Plan.

## 4. Implementation Summary

- Formulated normative specification `VIR-SPC-0026` codifying the four evolutionary states and five-phase deprecation and migration lifecycle.
- Established the mandatory seven-attribute deprecation metadata schema: `deprecated_form`, `canonical_replacement`, `since_spec_version`, `since_compiler_version`, `planned_removal_boundary`, `diagnostic_code`, and `fix_applicability`.
- Defined coordination rules between Language SemVer and compiler calendar releases (`YYYY.R.P`), restricting breaking syntax removals exclusively to official release boundaries (`YYYY.R` / tag `vYYYY.R.0` per `compiler/VERSIONING.md`) or major language specification releases, strictly forbidding removals in internal patch channels (`P > 0`).
- Enacted the single-source governance gate prohibiting `VIRC` syntax changes prior to `VIR` specification resolution.
- Defined the five-point minimum evidence standard (repository grep audit, LSP quick-fix, negative regression tests, multi-stage bootstrap, multi-target tests) for syntax removal.
- Demonstrated end-to-end migration workflows on both an alias (`continue` → `skip`) and a library policy form (`port` → `vir.sync.port` / `sync.port`) without using native AI/tensor constructs as examples.

## 5. Changes by Component

- `papers/VIR/specs/VIR-SPC-0026_language_syntax_deprecation_and_migration_policy_specification.md`:
  - Created normative specification defining deprecation lifecycle, metadata schema, release coordination, governance gates, evidence standards, and migration demonstrations.
- `papers/VIR/plans/VIR-PLN-0008_language_syntax_deprecation_and_migration_policy_plan.md`:
  - Created canonical 15-section implementation plan linking `VIR-ISS-0013`.
- `papers/VIR/issues/VIR-ISS-0013_language_syntax_deprecation_and_migration_policy_is_not_specified.md`:
  - Transitioned status to `RESOLVED` and linked `VIR-PLN-0008` and `VIR-RPT-0008`.

## 6. Deviations from Plan

None. Implementation conformed exactly to `VIR-PLN-0008`.

## 7. Verification

Verification was conducted by auditing the requirements of `VIR-ISS-0013` against the provisions of `VIR-SPC-0026`:

1. **Lifecycle & Metadata Verification**:
   - Confirmed that `VIR-SPC-0026` §2 and §3 explicitly define the four evolutionary states, the governing five-phase lifecycle, and the required seven-attribute metadata schema.
2. **Version Mapping Verification**:
   - Confirmed that `VIR-SPC-0026` §4 establishes explicit mapping between Language SemVer and compiler calendar releases, requiring at least one minor cycle / 90 days of warnings and limiting breaking removals to official release boundaries (`YYYY.R` / tag `vYYYY.R.0`) or major language releases.
3. **Governance Gate Verification**:
   - Confirmed that `VIR-SPC-0026` §5 establishes the mandatory gate preventing `VIRC` implementation issues without prior `VIR` approval.
4. **Demonstration Walkthrough Verification**:
   - Confirmed that `VIR-SPC-0026` §7 provides complete migration walkthroughs for `continue` → `skip` (alias) and `port` → `vir.sync.port` / `sync.port` (library policy).
5. **VPS Paper Validation**:
   - Ran `./paper validate` across all domain papers. Result: 0 errors, 100% compliant.

## 8. Acceptance Criteria

- [x] Specified taxonomy for compatibility alias, deprecated, and removed forms in `VIR-SPC-0026`.
- [x] Defined required metadata: replacement, since-version, removal boundary, diagnostic code, and fix applicability.
- [x] Defined rules linking Language SPEC semantic version with compiler calendar releases.
- [x] Defined governance gate: VIR issue/SPEC must be resolved/approved before creating VIRC implementation issues for surface changes.
- [x] Defined minimum evidence standard for source audit, migration, LSP/formatter, stdlib/tests, and bootstrap before removal.
- [x] Demonstrated policy on at least one alias removal (`continue` → `skip`) and one library policy form (`port` → `vir.sync.port` / `sync.port`), strictly avoiding tensor/AI native forms as migration samples.

## 9. Known Limitations

None.

## 10. Remaining Work

None for `VIR-ISS-0013`.

## 11. Conclusion

The deliverables satisfy all requirements and acceptance criteria of `VIR-ISS-0013` and `VIR-PLN-0008`. The paper is READY_FOR_CLOSE.

## 12. Related Papers

- `VIR-ISS-0013`: Language syntax deprecation and migration policy is not specified.
- `VIR-SPC-0026`: Language Syntax Deprecation and Migration Policy Specification.
- `VIR-PLN-0008`: Language Syntax Deprecation and Migration Policy Plan.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Initial acceptance report verifying completion of VIR-ISS-0013 and VIR-PLN-0008 |
