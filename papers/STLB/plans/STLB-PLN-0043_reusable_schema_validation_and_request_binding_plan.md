---
id: "STLB-PLN-0043"
type: "PLAN"
domain: "STLB"
title: "Reusable Schema Validation and InterVir Request Binding Plan"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "validation"
  - "public-api"
  - "intervir-binding"
related:
  issues:
    - "STLB-ISS-0045"
  plans: []
  reports:
    - "STLB-RPT-0043"
supersedes: null
superseded_by: null
tags:
  - "validation"
  - "request-binding"
  - "vps-plan"
---

# STLB-PLN-0043 — Reusable Schema Validation and InterVir Request Binding Plan

## 1. Objective

Deliver a reusable, standardized validation subsystem in `stdlib/vir/data/validator.vri` with canonical registry documentation in `stdlib/registry/validator.md`. The implementation addresses all requirements of `STLB-ISS-0045`:
1. Structured validation failures with deterministic nested field and collection index paths (`user.profile.email`, `orders[0].price`).
2. Configurable error budgeting with observable limit reporting (`isLimitReached`) and growable error storage supporting $> 16$ errors.
3. Common primitive validation rules (presence, string byte length, integer range, email syntax).
4. Explicit scalar type coercion for integers and booleans with deterministic fallbacks.
5. URL-decoded request binding for query strings and form-encoded bodies without coupling stdlib to HTTP or socket transports.
6. Full compliance with the `VIR-SPC-0020` API naming standard and `SCHEMA.md`.

## 2. Source Issues

- `STLB-ISS-0045`: Reusable schema validation and InterVir request binding need a canonical contract.

## 3. Scope

- **In scope**:
  - `stdlib/vir/data/validator.vri`: Core entities (`ValidationError`, `ValidationContext`, `FormField`, `ValidatorNamespace`), path builders, rules, coercion helpers, and query/form parser.
  - `stdlib/stdlib.vri`: Registration of `data.validator` module mapping.
  - `stdlib/registry/validator.md`: Canonical API specification conforming to `SCHEMA.md` and `VIR-SPC-0020`.
  - Multi-tier contract test `tests/spec_gap_contract/test_stdlib_validator_contract.vri` verifying all contract rules across `-O0`, `-O1`, `-O2`, and `-O3`.
- **Out of scope**:
  - Direct modification of external InterVir repositories (simulated via contract test).
  - Socket or HTTP protocol wire-handling (validator is protocol-agnostic).

## 4. Current Architecture

Previously, request validation logic was duplicated across consumer projects or limited to ad-hoc functions in InterVir. Callers lacked deterministic field path formatting for nested structures, lacked observable error budget limits, and lacked decoupled request binding primitives in stdlib.

## 5. Proposed Architecture

Provide `data.validator` as a zero-dependency stdlib module:
- Structured error representation: `entity ValidationError(path: string, code: string, message: string)`.
- Bounded context: `entity ValidationContext(errors: [ValidationError], maxErrors: int, totalFound: int)`.
- Path helpers: `validatorBuildFieldPath` and `validatorBuildIndexPath`.
- Validation checks: `validatorCheckRequired`, `validatorCheckLength`, `validatorCheckIntegerRange`, `validatorCheckEmail`.
- Safe coercion: `validatorCoerceInteger`, `validatorCoerceBoolean`.
- Form & Query binding: `validatorParseQueryString`, `validatorParseFormData`.
- Canonical namespace facade: `entity ValidatorNamespace` and `var validator: ValidatorNamespace`.

## 6. Design Decisions

- **Protocol Decoupling**: Parsing operates on raw query and form-encoded strings, avoiding HTTP headers or network dependencies in stdlib.
- **Budgeted vs Growable**: Passing `maxErrors = 0` provides an unbounded growable vector; passing `maxErrors > 0` limits retained memory while tracking total error count via `totalFound`.
- **Direct Digit Writing**: Path builders format collection index subscripts directly into allocated buffers without relying on legacy string formatting helpers.
- **VIR-SPC-0020 Naming**: All public methods and functions follow `camelCase`, predicates use the `is` prefix (`isValid`, `isLimitReached`), entities use `PascalCase`, and no arbitrary abbreviations are permitted.

## 7. Implementation Plan

1. Implement core entities, path formatting, validation rules, coercion, and binding in `stdlib/vir/data/validator.vri`.
2. Register `data.validator = data/validator.vri` in `stdlib/stdlib.vri`.
3. Construct contract test `tests/spec_gap_contract/test_stdlib_validator_contract.vri`.
4. Validate test passes across all four optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`).
5. Write `stdlib/registry/validator.md` conforming to `SCHEMA.md` and `VIR-SPC-0020`.
6. Verify naming via `python3 tools/check_registry_naming.py`.
7. Author completion report `STLB-RPT-0043` and resolve `STLB-ISS-0045`.

## 8. Compatibility

Backward compatible. Existing external code can adopt `data.validator` without breaking changes.

## 9. Migration

Callers replace ad-hoc validation with `validatorAlloc`, invoke standard check functions accumulating into `ValidationContext`, and retrieve structured errors for API serialization.

## 10. Validation Plan

- Verify compilation and clean execution across `-O0`, `-O1`, `-O2`, and `-O3` with `./bin/virc`.
- Run `tests/test_registry_naming_gate.sh`.
- Run `./paper validate`.

## 11. Risks

- Heap allocation overhead during extensive validation loops: Mitigated by configurable error budget (`maxErrors`), preventing runaway allocations under malicious payload injection.

## 12. Rollback Strategy

Remove `stdlib/vir/data/validator.vri`, unregister from `stdlib/stdlib.vri`, and delete `stdlib/registry/validator.md`.

## 13. Exit Criteria

- Contract test executes cleanly with code 0 and outputs `VALIDATOR_MODULE_CONTRACT_OK`.
- All assertions pass across all 4 optimization tiers.
- Registry naming check passes with 0 violations.

## 14. Related Papers

- `STLB-ISS-0045`: Reusable schema validation and InterVir request binding need a canonical contract.
- `STLB-RPT-0043`: Verified Reusable Schema Validation and InterVir Request Binding Report.
- `VIR-SPC-0020`: Vir API Naming Standard.

## 15. Revision History

- 2026-11-03: Initial release and completed execution for STLB-ISS-0045.
