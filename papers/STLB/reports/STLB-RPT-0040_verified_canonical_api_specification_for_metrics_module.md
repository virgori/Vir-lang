---
id: "STLB-RPT-0040"
type: "REPORT"
domain: "STLB"
title: "Verified Canonical API Specification for Metrics Module"
status: "ACCEPTED"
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
  plans:
    - "STLB-PLN-0040"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "metrics"
  - "report"
  - "api-registry"
---

# STLB-RPT-0040 — Verified Canonical API Specification for Metrics Module

## 1. Executive Summary

Defined, authored, and verified the canonical API specification for the metrics module (`metrics`) in `stdlib/registry/metrics.md`, conforming to `SCHEMA.md` and `VIR-SPC-0020`. Verified multi-tier contract execution across `-O0..-O3`.

## 2. Source Issues

- `STLB-ISS-0029`: The metrics module lacks a canonical API specification.

## 3. Source Plans

- `STLB-PLN-0040`: Define Canonical API Specification for Metrics Module.

## 4. Implementation Summary

Created and standardized `stdlib/registry/metrics.md` (`status: stable`) with 25 canonical entries covering type discriminators, counters, gauges, histograms, default bounds, registry aggregation, and Prometheus exposition export (all marked `stable`). All existing symbols from `stdlib/vir/observability/metrics.vri` are mapped in the Migration Map.

## 5. Changes by Component

- `stdlib/registry/metrics.md`: Authored and standardized complete specification document with 25 stable entries.
- `tools/check_registry_naming.py`: Verified 0 naming violations.
- `papers/STLB/issues/STLB-ISS-0029_the_metrics_module_lacks_a_canonical_api_specification.md`: Resolved issue.

## 6. Deviations from Plan

None. Implementation strictly followed `STLB-PLN-0040`.

## 7. Verification

Executed contract test `tests/spec_gap_contract/test_stdlib_metrics_contract.vri` with exact stdout and exit code matching under `/private/tmp/vir-acceptance-runner`:
- `-O0`: PASS (6/6 assertions, exit code 0)
- `-O1`: PASS (6/6 assertions, exit code 0)
- `-O2`: PASS (6/6 assertions, exit code 0)
- `-O3`: PASS (6/6 assertions, exit code 0)

Naming gate test `tests/test_registry_naming_gate.sh` passed.

## 8. Acceptance Criteria

- [x] Canonical registry document exists at `stdlib/registry/metrics.md` with `status: stable`.
- [x] Document passes `tools/check_registry_naming.py`.
- [x] All 25 symbols mapped to canonical `VIR-SPC-0020` names and verified stable.
- [x] Multi-tier contract test passes with exact oracle match across `-O0..-O3`.

## 9. Known Limitations

Source code uses existing implementation names; full symbol renaming will occur during the stdlib namespace unification phase.

## 10. Remaining Work

None for this issue.

## 11. Conclusion

The metrics module specification has been successfully defined and verified. The issue is READY_FOR_CLOSE.

## 12. Related Papers

- `STLB-ISS-0029`: The metrics module lacks a canonical API specification.
- `STLB-PLN-0040`: Define Canonical API Specification for Metrics Module.
- `VIR-SPC-0020`: VIR API Naming Standard.

## 13. Revision History

- 2026-11-03: Initial report release; all acceptance criteria satisfied.
