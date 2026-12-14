---
id: "STLB-PLN-0041"
type: "PLAN"
domain: "STLB"
title: "Define Canonical API Specification for FFI Module"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "ffi"
  - "native-boundary"
  - "ownership"
  - "public-api"
  - "api-registry"
related:
  issues:
    - "STLB-ISS-0030"
  plans: []
  reports:
    - "STLB-RPT-0041"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "ffi"
  - "plan"
  - "api-registry"
---

# STLB-PLN-0041 — Define Canonical API Specification for FFI Module

## 1. Objective

Define and publish the canonical standard library API specification document for the Foreign Function Interface module at `stdlib/registry/ffi.md`, conforming to `stdlib/registry/SCHEMA.md` and the `VIR-SPC-0020` API naming standard.

## 2. Source Issues

- `STLB-ISS-0030`: The FFI module lacks a canonical API specification.

## 3. Scope

- Authoring `stdlib/registry/ffi.md` with full frontmatter, boundary, migration map, API index table, and detailed entries.
- Establishing public `ffi` module namespace, entities (`Library`, `Type`, `FunctionType`, `Value`), dynamic library lifecycle functions, and C string conversion helpers.
- Mapping existing implementation symbols from `stdlib/vir/ffi/ffi.vri` in the migration map.
- Verifying compliance via `tools/check_registry_naming.py` and existing multi-tier contract tests.

## 4. Current Architecture

`stdlib/stdlib.vri:76` maps `ffi` to `vir/ffi/ffi.vri`. The source provides dynamic library loading (`dlopen`, `dlsym`, `dlclose`), type-erased C ABI calling conventions, and C string memory helpers. However, no canonical specification existed in `stdlib/registry/`.

## 5. Proposed Architecture

Introduce `stdlib/registry/ffi.md` conforming to `SCHEMA.md` as the single source of truth for the `ffi` module. The public API defines `ffi.Library`, `ffi.Type`, `ffi.FunctionType`, `ffi.Value`, and associated invocation and string helpers conforming to `VIR-SPC-0020`.

## 6. Design Decisions

- Enforce `camelCase` for functions (`open`, `close`, `symbol`, `functionType`, `valueInteger`, `call`, `cStringLength`, `stringToCString`).
- Eliminate abbreviations (`cstr` -> `cString`, `len` -> `length`, `cval` -> `value`).
- Retain existing implementation names in `stdlib/vir/ffi/ffi.vri` as migration targets mapped in the Migration Map.
- Ensure all detailed entries contain required sub-sections: Parameters, Returns, Errors, and Examples.

## 7. Implementation Plan

1. Create `stdlib/registry/ffi.md` with complete metadata and documentation.
2. Validate naming rules with `tools/check_registry_naming.py`.
3. Verify existing contract test `tests/spec_gap_contract/test_stdlib_ffi_contract.vri` across `-O0..-O3`.
4. Update paper registry and resolve `STLB-ISS-0030`.

## 8. Compatibility

Zero breaking changes. Existing code importing `ffi` continues to function. The migration map provides explicit mapping to canonical names.

## 9. Migration

The migration map documents translations from legacy snake_case exports (`lib_open`, `lib_symbol`, `cfunc_type`, `ffi_call`, `cstr_to_string`) to canonical proposed symbols (`ffi.open`, `ffi.symbol`, `ffi.functionType`, `ffi.call`, `ffi.cStringToString`).

## 10. Validation Plan

- Verify `tools/check_registry_naming.py stdlib/registry/ffi.md` exits 0.
- Execute multi-tier build and run across `-O0`, `-O1`, `-O2`, and `-O3`.
- Execute `./paper validate`.

## 11. Risks

- Memory leaks from unmanaged C strings. Explicit documentation mandates caller deallocation via `alloc.free`.

## 12. Rollback Strategy

Revert `stdlib/registry/ffi.md` if syntax or structural regressions occur.

## 13. Exit Criteria

- `stdlib/registry/ffi.md` created conforming to `SCHEMA.md` and `VIR-SPC-0020`.
- Contract test passes on `-O0..-O3`.
- VPS paper validation succeeds.

## 14. Related Papers

- `STLB-ISS-0030`: The FFI module lacks a canonical API specification.
- `STLB-RPT-0041`: FFI module verification report.
- `VIR-SPC-0020`: VIR API Naming Standard.

## 15. Revision History

- 2026-11-03: Initial release and completion of specification plan.
