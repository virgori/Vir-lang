---
id: "STLB-PLN-0039"
type: "PLAN"
domain: "STLB"
title: "Define Canonical API Specification for Structured Logging Module"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "logging"
  - "observability"
  - "public-api"
  - "api-registry"
related:
  issues:
    - "STLB-ISS-0028"
  plans: []
  reports:
    - "STLB-RPT-0039"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "logging"
  - "plan"
  - "api-registry"
---

# STLB-PLN-0039 — Define Canonical API Specification for Structured Logging Module

## 1. Objective

Define and publish the canonical standard library API specification document for the structured logging module at `stdlib/registry/log.md`, conforming to `stdlib/registry/SCHEMA.md` and the `VIR-SPC-0020` API naming standard.

## 2. Source Issues

- `STLB-ISS-0028`: The structured logging module lacks a canonical API specification.

## 3. Scope

- Authoring `stdlib/registry/log.md` with full frontmatter, boundary, migration map, API index table, and detailed entries.
- Establishing public `log` module namespace, leveled severity constants (`levelTrace`..`levelFatal`), format discriminators, records, loggers, and spans.
- Mapping existing implementation symbols from `stdlib/vir/log/structured.vri` in the migration map.
- Verifying compliance via `tools/check_registry_naming.py` and existing multi-tier contract tests.

## 4. Current Architecture

`stdlib/stdlib.vri:373` maps `log.structured` to `vir/log/structured.vri`. The source provides leveled logging, contextual fields, string formatters, and span tracking. However, no canonical specification existed in `stdlib/registry/`.

## 5. Proposed Architecture

Introduce `stdlib/registry/log.md` conforming to `SCHEMA.md` as the single source of truth for the `log` module. The public API defines `log.Record`, `log.Logger`, `log.Span`, constructor functions, formatters, and thread-safe emit routines conforming to `VIR-SPC-0020`.

## 6. Design Decisions

- Enforce `camelCase` for functions and constants (`levelTrace`, `levelInfo`, `formatText`, `alloc`, `formatRecord`, `closeSpan`).
- Retain existing implementation names in `stdlib/vir/log/structured.vri` as migration targets mapped in the Migration Map.
- Ensure all detailed entries contain required sub-sections: Parameters, Returns, Errors, and Examples.

## 7. Implementation Plan

1. Create `stdlib/registry/log.md` with complete metadata and documentation.
2. Validate naming rules with `tools/check_registry_naming.py`.
3. Verify existing contract test `tests/spec_gap_contract/test_stdlib_structured_log_contract.vri` across `-O0..-O3`.
4. Update paper registry and resolve `STLB-ISS-0028`.

## 8. Compatibility

Zero breaking changes. Existing code importing `log.structured` continues to function. The migration map provides explicit mapping to canonical names.

## 9. Migration

The migration map documents translations from legacy snake_case exports (`log_record_new`, `log_emit`, `span_new`) to canonical proposed symbols (`log.record`, `log.emit`, `log.span`).

## 10. Validation Plan

- Verify `tools/check_registry_naming.py stdlib/registry/log.md` exits 0.
- Execute multi-tier build and run across `-O0`, `-O1`, `-O2`, and `-O3`.
- Execute `./paper validate`.

## 11. Risks

- Inconsistencies between registry signatures and runtime source. Mitigated by checking types against `stdlib/vir/log/structured.vri`.

## 12. Rollback Strategy

Revert `stdlib/registry/log.md` if syntax or structural regressions occur.

## 13. Exit Criteria

- `stdlib/registry/log.md` created conforming to `SCHEMA.md` and `VIR-SPC-0020`.
- Contract test passes on `-O0..-O3`.
- VPS paper validation succeeds.

## 14. Related Papers

- `STLB-ISS-0028`: The structured logging module lacks a canonical API specification.
- `STLB-RPT-0039`: Structured logging module verification report.
- `VIR-SPC-0020`: VIR API Naming Standard.

## 15. Revision History

- 2026-11-03: Initial release and completion of specification plan.
