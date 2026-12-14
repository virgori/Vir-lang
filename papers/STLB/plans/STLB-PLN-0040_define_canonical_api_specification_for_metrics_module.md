---
id: "STLB-PLN-0040"
type: "PLAN"
domain: "STLB"
title: "Define Canonical API Specification for Metrics Module"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "observability"
  - "metrics"
  - "public-api"
  - "api-registry"
related:
  issues:
    - "STLB-ISS-0029"
  plans: []
  reports:
    - "STLB-RPT-0040"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "metrics"
  - "plan"
  - "api-registry"
---

# STLB-PLN-0040 — Define Canonical API Specification for Metrics Module

## 1. Objective

Define and publish the canonical standard library API specification document for the metrics module at `stdlib/registry/metrics.md`, conforming to `stdlib/registry/SCHEMA.md` and the `VIR-SPC-0020` API naming standard.

## 2. Source Issues

- `STLB-ISS-0029`: The metrics module lacks a canonical API specification.

## 3. Scope

- Authoring `stdlib/registry/metrics.md` with full frontmatter, boundary, migration map, API index table, and detailed entries.
- Establishing public `metrics` module namespace, metric types (`Counter`, `Gauge`, `Histogram`, `Bucket`, `Registry`), type discriminators, and exposition functions.
- Mapping existing implementation symbols from `stdlib/vir/observability/metrics.vri` in the migration map.
- Verifying compliance via `tools/check_registry_naming.py` and existing multi-tier contract tests.

## 4. Current Architecture

`stdlib/stdlib.vri:376` maps `observability.metrics` to `vir/observability/metrics.vri`. The source provides counter, gauge, and histogram metrics with Prometheus exposition format generation. However, no canonical specification existed in `stdlib/registry/`.

## 5. Proposed Architecture

Introduce `stdlib/registry/metrics.md` conforming to `SCHEMA.md` as the single source of truth for the `metrics` module. The public API defines `metrics.Counter`, `metrics.Gauge`, `metrics.Histogram`, `metrics.Bucket`, `metrics.Registry`, and associated functions conforming to `VIR-SPC-0020`.

## 6. Design Decisions

- Enforce `camelCase` for functions and constants (`typeCounter`, `typeGauge`, `typeHistogram`, `alloc`, `increment`, `observe`, `expose`).
- Retain existing implementation names in `stdlib/vir/observability/metrics.vri` as migration targets mapped in the Migration Map.
- Ensure all detailed entries contain required sub-sections: Parameters, Returns, Errors, and Examples.

## 7. Implementation Plan

1. Create `stdlib/registry/metrics.md` with complete metadata and documentation.
2. Validate naming rules with `tools/check_registry_naming.py`.
3. Verify existing contract test `tests/spec_gap_contract/test_stdlib_metrics_contract.vri` across `-O0..-O3`.
4. Update paper registry and resolve `STLB-ISS-0029`.

## 8. Compatibility

Zero breaking changes. Existing code importing `observability.metrics` continues to function. The migration map provides explicit mapping to canonical names.

## 9. Migration

The migration map documents translations from legacy snake_case exports (`counter_new`, `counter_inc`, `gauge_set`, `histogram_observe`, `registry_expose`) to canonical proposed symbols (`metrics.counter`, `metrics.increment`, `metrics.setGauge`, `metrics.observe`, `metrics.expose`).

## 10. Validation Plan

- Verify `tools/check_registry_naming.py stdlib/registry/metrics.md` exits 0.
- Execute multi-tier build and run across `-O0`, `-O1`, `-O2`, and `-O3`.
- Execute `./paper validate`.

## 11. Risks

- Inconsistencies between registry signatures and runtime source. Mitigated by checking types against `stdlib/vir/observability/metrics.vri`.

## 12. Rollback Strategy

Revert `stdlib/registry/metrics.md` if syntax or structural regressions occur.

## 13. Exit Criteria

- `stdlib/registry/metrics.md` created conforming to `SCHEMA.md` and `VIR-SPC-0020`.
- Contract test passes on `-O0..-O3`.
- VPS paper validation succeeds.

## 14. Related Papers

- `STLB-ISS-0029`: The metrics module lacks a canonical API specification.
- `STLB-RPT-0040`: Metrics module verification report.
- `VIR-SPC-0020`: VIR API Naming Standard.

## 15. Revision History

- 2026-11-03: Initial release and completion of specification plan.
