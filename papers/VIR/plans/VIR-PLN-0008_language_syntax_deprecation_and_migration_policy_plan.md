---
id: "VIR-PLN-0008"
type: "PLAN"
domain: "VIR"
title: "Language Syntax Deprecation and Migration Policy Plan"
status: "COMPLETED"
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
  plans: []
  reports:
    - "VIR-RPT-0008"
supersedes: null
superseded_by: null
tags:
  - "deprecation"
  - "migration"
  - "language-governance"
  - "lifecycle"
---

# VIR-PLN-0008 — Language Syntax Deprecation and Migration Policy Plan

## 1. Objective

Establish an authoritative, normative language syntax deprecation and migration policy for Vir. Defines the formal lifecycle states of language constructs, required deprecation metadata schema, versioning coordination between Language SPEC SemVer and compiler calendar release channels, enforceable governance gates, minimum evidence standards for syntax retirement, and concrete migration demonstrations for both a compatibility alias and a library policy form.

## 2. Source Issues

- `VIR-ISS-0013`: Language syntax deprecation and migration policy is not specified.

## 3. Scope

### In Scope

- Specification of the four evolutionary syntax states (`Canonical` → `Compatibility Alias` → `Deprecated` → `Retired`) and the governing five-phase migration lifecycle.
- Definition of the mandatory seven-attribute deprecation metadata schema.
- Formulation of version coordination rules mapping Language SPEC SemVer to compiler calendar release channels (`YYYY.R.P`).
- Language governance gate mandating approved `VIR` specifications before opening any `VIRC` implementation or syntax removal issues.
- Minimum verification evidence standards required prior to physical syntax removal.
- Demonstration of the deprecation and migration policy on an alias (`continue` → `skip`) and a library policy form (`port` → `vir.sync.port` / `sync.port`).
- Authoring normative specification `VIR-SPC-0026`.

### Out of Scope

- Performing immediate breaking removals in the active compiler codebase (which would violate the newly established 90-day/one-cycle warning window).
- Deprecating or altering native AI/tensor computational primitives (permanently protected under `VIR-SPC-0025`).

## 4. Current Architecture

Previously, syntax deprecations and migrations across Vir evolution (such as `of` generic migration, saga/resume transfers, and C/Rust alias cleanups) operated with localized, ad-hoc criteria. No unified specification defined the transition states, required warning metadata, compiler diagnostic codes, minimum warning windows, or release boundary rules. This created risks of abrupt source breakage or indefinite alias retention.

## 5. Proposed Architecture

1. **Four Evolutionary States & Five-Phase Lifecycle**: Codified in `VIR-SPC-0026`, ensuring every syntax form has a well-defined progression path and verified evidence gates.
2. **Mandatory 7-Point Metadata Schema**:
   - `deprecated_form`, `canonical_replacement`, `since_spec_version`, `since_compiler_version`, `planned_removal_boundary`, `diagnostic_code`, `fix_applicability`.
3. **Calendar Release Coordination**:
   - Compiler warnings emit across at least one minor compiler cycle (or minimum 90 calendar days).
   - Fatal syntax removals restricted exclusively to official release boundaries (`YYYY.R` / tag `vYYYY.R.0` per `compiler/VERSIONING.md` or designated language milestones). Removals in internal patch channels (`YYYY.R.P` where `P > 0`) are prohibited.
4. **Governance Gate**: `VIR` specification resolution is a strict prerequisite before `VIRC` implementation issues can be opened.
5. **Tooling & Evidence Standard**: Mandates repository-wide grep audit, automated LSP quick-fix capability, regression test suites, and multi-stage self-hosting bootstrap prior to removal.

## 6. Design Decisions

### Decision 1: Strict Ban on Breaking Removals in Patch Channels

- **Decision**: Breaking syntax removals may only occur at official release boundaries (`YYYY.R`), never in patch builds (`YYYY.R.P`).
- **Rationale**: Internal patch builds must remain strictly additive and bugfix-focused to ensure zero-risk compiler updates for downstream consumers.
- **Alternatives considered**: Permitting syntax removals at any minor release. Rejected to provide reliable stability windows.

### Decision 2: Mandatory LSP Quick-Fix Applicability

- **Decision**: Every deprecation must specify an automated machine-applicable transformation rule.
- **Rationale**: Minimizes developer friction by allowing automated codebase upgrades through the language server daemon (`vlsp`).
- **Alternatives considered**: Relying purely on compiler warning text. Rejected as modern developer tooling demands automated quick-fixes.

### Decision 3: Exemption of Native Computational Primitives

- **Decision**: Native Domain Primitives (`tensor`, `**`, `><`, `infer`, `train`, `quantize`) cannot be targeted by syntax deprecation workflows.
- **Rationale**: Re-affirms the core language invariant established in `VIR-SPC-0025`.

## 7. Implementation Plan

### Phase 1 — Specification Authoring

- Author normative specification `VIR-SPC-0026` codifying lifecycle states, metadata schema, version mapping, governance gates, evidence standards, and migration demonstrations.

### Phase 2 — Policy Verification and Demonstration Walkthrough

- Validate the policy against concrete scenarios:
  - Alias migration: `continue` → `skip`.
  - Library policy migration: `port` → `vir.sync.port` / `sync.port`.

### Phase 3 — Paper Registry Integration and Reporting

- Link `VIR-SPC-0026`, `VIR-PLN-0008`, and `VIR-RPT-0008` to `VIR-ISS-0013`.
- Update registry and validate via `./paper validate`.

## 8. Compatibility

- **Source compatibility**: 100% backward compatible. No syntax is removed by this plan; it establishes the governance rules for future removals.
- **Tooling compatibility**: Directly compatible with existing compiler diagnostic pipelines and the VPS paper standard.

## 9. Migration

No immediate code migration required. Downstream projects will receive structured deprecation warnings once specific deprecation issues are scheduled under this policy.

## 10. Validation Plan

- Verify that all seven acceptance criteria of `VIR-ISS-0013` are fulfilled by `VIR-SPC-0026`.
- Run `./paper validate` to ensure complete paper graph integrity.
- Verify compiler bootstrap and test suites.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Overly rigid migration policy slowing evolution | Low | Medium | Standard provides clear 90-day/one-cycle boundary, balancing speed with stability |
| Tooling gap for automated quick-fixes | Low | Low | LSP architecture in Vir already supports text-edit code actions |

## 12. Rollback Strategy

Revert `VIR-SPC-0026` and re-run `./paper registry --write && ./paper validate`.

## 13. Exit Criteria

- [x] Four-phase syntax evolution lifecycle normative in `VIR-SPC-0026`.
- [x] Mandatory 7-point deprecation metadata schema defined.
- [x] Rules linking Language SPEC SemVer to compiler calendar releases established.
- [x] Language governance gate established.
- [x] Minimum verification evidence standard defined.
- [x] Concrete demonstrations on alias and library policy form documented.
- [x] Completion report `VIR-RPT-0008` authored and `VIR-ISS-0013` resolved.

## 14. Related Papers

- `VIR-ISS-0013`: Language syntax deprecation and migration policy is not specified.
- `VIR-SPC-0026`: Language Syntax Deprecation and Migration Policy Specification.
- `VIR-RPT-0008`: Language Syntax Deprecation and Migration Policy Report.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Initial plan and completed execution for VIR-ISS-0013 |
| 2026-11-03 | Linked VIR-RPT-0008 |
