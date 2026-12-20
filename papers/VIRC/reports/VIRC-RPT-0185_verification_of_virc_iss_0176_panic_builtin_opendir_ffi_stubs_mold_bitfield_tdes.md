---
id: "VIRC-RPT-0185"
type: "REPORT"
domain: "VIRC"
title: "Verification of VIRC-ISS-0176 panic builtin, opendir FFI stubs, mold bitfield tdesc, MapExpr array TypeId, and ARM64 FP stack args"
status: "ACCEPTED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "lower/ast_to_mir"
  - "bootstrap/ffi_imports"
  - "semantic/typecheck"
  - "lower/lir_to_mc/arm64"
related:
  issues:
    - "VIRC-ISS-0176"
  plans:
    - "VIRC-PLN-0155"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "arm64"
  - "mc_verify"
  - "panic"
  - "ffi"
  - "mold"
  - "map"
  - "fp-regalloc"
---

# VIRC-RPT-0185 — Verification of VIRC-ISS-0176 panic builtin, opendir FFI stubs, mold bitfield tdesc, MapExpr array TypeId, and ARM64 FP stack args

## 1. Executive Summary

`VIRC-ISS-0176` is fixed and verified on `virc 2026.2.98` with a 3-stage bit-exact self-host bootstrap (`8,825,116` bytes). All 12 SQL/SQLite/HTML tests and `allocator_realloc_growth_e2e.vri` now compile and pass cleanly without `mc_verify` errors, `vir-pass-check` passes all 5 architecture gates without `SIGTRAP`, Group 16 hits `35/35 PASS`, Group 20 hits `25/25 PASS`, and Group 33 hits `10/10 PASS`.

## 2. Source Issues

- `VIRC-ISS-0176`

## 3. Source Plans

- `VIRC-PLN-0155`

## 4. Implementation Summary

Fixed all 5 root causes:
1. **Builtin `panic(msg)` lowering (`compiler/src/lower/ast_to_mir/calls.vri`)**: When no user/module `func panic` is in scope, lowers `panic(msg)` directly to `MIR_INTR_PRINT_STR(msg)` + `MIR_INTR_BUILTIN(18, 1)` (`exit(1)`), eliminating unresolved `bl _panic` symbols rejected by `mc_verify`.
2. **`opendir`/`readdir`/`closedir` FFI classification (`compiler/src/bootstrap/ffi_imports.vri`)**: Removed `opendir`, `readdir`, `closedir` from `ffi_is_compiler_intrinsic` and `ffi_is_runtime_service` so they are classified as `FFI_KIND_FOREIGN` and linked via real Mach-O/ELF dynamic stubs instead of `LIR_RT_UNRESOLVED` (`brk #1` / `SIGTRAP`).
3. **`mold` bitfield `tdesc` guard (`compiler/src/lower/ast_to_mir/layout/type_infer.vri`, `compiler/src/semantic/typecheck/type_str.vri`)**: Returned `0` from `get_entity_field_tdesc_by_name` and `"int"` from `pass6_get_receiver_entity_name` for `PackedDef`/`RegisterDef` so bit widths in `field.builtin_id` are never misread as tensor descriptors.
4. **`MapExpr` `array<T>` TypeId (`compiler/src/semantic/typecheck/walk_other.vri`, `compiler/src/semantic/typecheck/record_facts.vri`)**: Recorded `sem_type_intern_array(map_elem_tid)` on `AstType.MapExpr` in `pass6WalkMapExpr` and preserved it in `record_facts.vri`.
5. **ARM64 FP-register stack arguments (`compiler/src/lower/lir_to_mc/arm64.vri`)**: Added `is_fp_reg(s_s2) == 1` (`fmov x9, dN`) handling in the `pending_stack_args` loop so >8-argument calls with `d8..d31` float arguments store their actual IEEE-754 bits instead of `str xzr, [sp, #off]`.

## 5. Changes by Component

### `compiler/src/lower/ast_to_mir/calls.vri`
- change: Lower builtin `panic(msg)` fallback to `MIR_INTR_PRINT_STR` + `exit(1)` when `find_func_ast("panic") == 0`.
- reason: `sql_*`, `sqlite_*`, `html_*`, and `allocator_realloc_growth_e2e` called `panic(...)` without defining a top-level `func panic`, producing unresolved symbol `mc_verify` errors.
- impact: All 12 SQL/SQLite/HTML tests and `allocator_realloc_growth_e2e` compile and pass.

### `compiler/src/bootstrap/ffi_imports.vri`
- change: Removed `opendir`, `readdir`, `closedir` from `ffi_is_compiler_intrinsic` and `ffi_is_runtime_service`.
- reason: Marking them as `FFI_KIND_INTRINSIC` skipped Mach-O/ELF stub emission and sent calls to `LIR_RT_UNRESOLVED` (`brk #1`).
- impact: `vir-pass-check` passes all 5 architecture gates (`0` errors, zero `SIGTRAP`).

### `compiler/src/lower/ast_to_mir/layout/type_infer.vri` & `compiler/src/semantic/typecheck/type_str.vri`
- change: Skip `AstType.PackedDef` and `AstType.RegisterDef` in `get_entity_field_tdesc_by_name` and return `"int"` for their bitfields in `pass6_get_receiver_entity_name`.
- reason: Bitfield widths stored in `field.builtin_id` caused `mixed.low + mixed.mid` to lower as a 0-element tensor allocation.
- impact: Group 16 passes `35/35 (100%)`.

### `compiler/src/semantic/typecheck/walk_other.vri` & `compiler/src/semantic/typecheck/record_facts.vri`
- change: Record and preserve `sem_type_intern_array(map_elem_tid)` on `AstType.MapExpr`.
- reason: `result = map ...: out "$i:$value" end` defaulted to `SEM_TID_INT`, printing raw string pointers.
- impact: Group 20 passes `25/25 (100%)`.

### `compiler/src/lower/lir_to_mc/arm64.vri`
- change: Materialize `is_fp_reg` operands via `ARM64_FMOV_XD` into `x9` before `ARM64_STR_UOFF [sp, #off]` in `pending_stack_args`.
- reason: `resolve_mc_reg` returned `-1` (`xzr`) for `d8..d31` arguments past register arg 7, zeroing GPU bounding boxes in `scaenaDrawLineAa`.
- impact: Group 33 passes `10/10 (100%)` across `-O0..-O3`.

### `compiler/src/main/driver/config.vri`
- change: Bumped version to `2026.2.98`.

## 6. Deviations from Plan

None.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| 3-stage self-host bootstrap (`virc 2026.2.98`) | PASS | `BIT_EXACT_BOOTSTRAP_OK` (`cmp -s virc_s2 virc_s3`, `8,825,116` bytes) |
| `./bin/vir-pass-check` (Group 3) | PASS | `PASS: Architecture verified — 0 errors across 5 gates` |
| `./run_tests.sh 12` (SQL/SQLite/HTML) | PASS | All 12/12 SQL/SQLite/HTML tests PASS (`59/65 PASS` overall) |
| `./run_tests.sh 16` (`mold_packed_e2e`) | PASS | `35/35 PASS (100%)` |
| `./run_tests.sh 20` (`test_map_statement_in_body_e2e`) | PASS | `25/25 PASS (100%)` |
| `./run_tests.sh 27` (`allocator_realloc_growth_e2e`) | PASS | `allocator_realloc_growth_e2e` PASS (`172/173 PASS`) |
| `./run_tests.sh 33` (`testScaenaContract`) | PASS | `10/10 PASS (100%)` including `-O3` GPU/CPU parity |
| `benchmarks/suite/vm/vm.vri` (`-O0..-O3`) | PASS | Exact `1679159690` across all 4 levels |

### Regression

Zero regressions; 3-stage bit-exact bootstrap and `vm.vri` pass identically.

### Conformance

All 5 fixed constructs conform to Vir v2.0 semantics and ARM64 AAPCS64 calling conventions.

## 8. Acceptance Criteria

- [x] `allocator_realloc_growth_e2e.vri` and all 12 SQL/SQLite/HTML tests compile and pass under both `-j 1` and `-j 4` across `-O0..-O3`.
- [x] `pass_architecture_check` runs without `SIGTRAP` in Group 3.
- [x] `mold_packed_e2e.vri` and `test_map_statement_in_body_e2e.vri` match expected stdout.
- [x] 3-stage self-host bootstrap remains bit-exact.

## 9. Known Limitations

- Remaining cross-target issues (`linux-arm64` ASLR and `x86_64` self-host/TCO/sqrtsd) are tracked separately in `VIRC-ISS-0177`, `VIRC-ISS-0178`, and `VIRC-ISS-0179`.

## 10. Remaining Work

None for `VIRC-ISS-0176`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0176` — ARM64 `mc_verify` unresolved symbol in parallel workers on SQL/HTML/allocator tests and `pass_architecture_check` `SIGTRAP`.
- `VIRC-PLN-0155` — Implementation plan (`COMPLETED`).

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Initial verification report accepted (`READY_FOR_CLOSE`). |
