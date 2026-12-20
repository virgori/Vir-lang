---
id: "VIRC-PLN-0155"
type: "PLAN"
domain: "VIRC"
title: "Fix panic builtin lowering, opendir/readdir/closedir FFI stubs, mold bitfield tdesc, MapExpr array TypeId, and Scaena -O1 FP stack args"
status: "COMPLETED"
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
  plans: []
  reports:
    - "VIRC-RPT-0185"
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

# VIRC-PLN-0155 — Fix panic builtin lowering, opendir/readdir/closedir FFI stubs, mold bitfield tdesc, MapExpr array TypeId, and Scaena -O1 FP stack args

## 1. Objective

Resolve all 5 verified root causes behind `VIRC-ISS-0176` so SQL/SQLite/HTML/allocator tests compile cleanly without `mc_verify` failures, `vir-pass-check` runs without `SIGTRAP`, `mold_packed_e2e` and `test_map_statement_in_body_e2e` produce exact expected output, and Group 33 `testScaenaContract` passes across `-O0..-O3`.

## 2. Source Issues

- `VIRC-ISS-0176` — ARM64 `mc_verify` unresolved symbol in parallel workers on SQL/HTML/allocator tests, `pass_architecture_check` `SIGTRAP`, and `mold_packed`/`map`/Scaena mismatches.

## 3. Scope

### In Scope
- `compiler/src/lower/ast_to_mir/calls.vri`: lower unqualified `panic(msg)` when no user/module `func panic` is defined directly to `MIR_INTR_PRINT_STR(msg)` + `MIR_INTR_BUILTIN(18, 1)` (`exit(1)`), fixing all 13 `mc_verify` compile failures (`sql_*`, `sqlite_*`, `html_*`, `allocator_realloc_growth_e2e`).
- `compiler/src/bootstrap/ffi_imports.vri`: remove `opendir`, `readdir`, `closedir` from `ffi_is_compiler_intrinsic` and `ffi_is_runtime_service` so `ffi_import_register` classifies them as `FFI_KIND_FOREIGN` and Mach-O/ELF linkers emit dynamic stubs instead of branching to `LIR_RT_UNRESOLVED` (`brk #1` / `SIGTRAP`).
- `compiler/src/lower/ast_to_mir/layout/type_infer.vri` & `compiler/src/semantic/typecheck/type_str.vri`: return `0` from `get_entity_field_tdesc_by_name` and `"int"` from `pass6_get_receiver_entity_name` for `AstType.PackedDef`/`AstType.RegisterDef` bitfields so bit widths stored in `field.builtin_id` are never misread as tensor descriptors (`mold_packed_e2e.vri`).
- `compiler/src/semantic/typecheck/walk_other.vri` & `compiler/src/semantic/typecheck/record_facts.vri`: record `sem_type_intern_array(map_elem_tid)` on `AstType.MapExpr` in `pass6WalkMapExpr` and preserve it in `record_facts.vri` (`test_map_statement_in_body_e2e.vri`).
- `compiler/src/lower/lir_to_mc/arm64.vri`: handle `is_fp_reg(s_s2) == 1` (`fmov x9, dN`) when storing `pending_stack_args` (`arg >= 8`) onto `[sp, #off]`, preventing `str xzr, [sp, #off]` from zeroing FP stack arguments in >8-argument calls (`testScaenaContract.vri`).
- `compiler/src/main/driver/config.vri`: bump version to `2026.2.98`.

### Out of Scope
- Linux ARM64 ASLR allocator bug (`VIRC-ISS-0177`) and x86-64 issues (`VIRC-ISS-0178`, `VIRC-ISS-0179`).

## 4. Current Architecture

1. `panic("...")` without an in-scope `func panic` emitted an unresolved `MirOp.Call("panic")`, rejected by `mc_verify`.
2. `opendir`/`readdir`/`closedir` were classified as `FFI_KIND_INTRINSIC`, suppressing Mach-O/ELF FFI stub generation and falling through to `LIR_RT_UNRESOLVED` (`brk #1`).
3. `get_entity_field_tdesc_by_name` returned `f_child.builtin_id` (bit width `4`) on `PackedDef` fields, triggering `lower_tensor_elemwise` with `numel == 0`.
4. `pass6WalkMapExpr` discarded `g_pass6_current_map_out_type` without recording `array<T>` on `MapExpr`.
5. `arm64.vri` `pending_stack_args` loop passed `resolve_mc_reg` (`-1` -> `xzr`) for FP-allocated `d8..d31` arguments.

## 5. Proposed Architecture

Fix each of the 5 defects directly at its canonical boundary without adding workarounds or loosening `mc_verify` safety checks.

## 6. Design Decisions

- Keeping `find_func_ast("panic") == 0` guard preserves compiler/stdlib custom `func panic` implementations while making built-in `panic(msg)` work across all targets.
- Classifying `opendir`/`readdir`/`closedir` as `FFI_KIND_FOREIGN` reuses the existing Mach-O `libSystem.B.dylib` and ELF `libc` dynamic stub pipeline.

## 7. Implementation Plan

1. Apply all 5 surgical compiler fixes and bump `config.vri` to `2026.2.98`.
2. Run 3-stage bit-exact self-host bootstrap.
3. Verify `allocator_realloc_growth_e2e`, all 12 SQL/SQLite/HTML tests (Group 12), Group 3 (`vir-pass-check`), Group 16 (`mold_packed_e2e`), Group 20 (`test_map_statement_in_body_e2e`), Group 27, Group 33 (`10/10 PASS`), and `vm.vri` (`-O0..-O3`).

## 8. Compatibility

100% backward-compatible across all targets and existing tests.

## 9. Migration

Rebuild cached `./bin/vir-pass-check` using `virc 2026.2.98` (or remove stale `./bin/vir-pass-check` so `run_tests.sh 3` rebuilds it automatically).

## 10. Validation Plan

- 3-stage bit-exact bootstrap (`cmp -s ./bin/virc_s2 ./bin/virc_s3`).
- `./run_tests.sh 12`, `./run_tests.sh 16`, `./run_tests.sh 20`, `./run_tests.sh 27`, `./run_tests.sh 33`, and `vir-pass-check` in Group 3.
- `benchmarks/suite/vm/vm.vri` (`-O0..-O3` -> `1679159690`).

## 11. Risks

Low: every change fixes an objectively miscompiled or unresolved edge case.

## 12. Rollback Strategy

Revert the single commit for `VIRC-ISS-0176`.

## 13. Exit Criteria

- All 4 acceptance criteria in `VIRC-ISS-0176` verified and checked, plus Group 33 `10/10 PASS`.
- 3-stage bit-exact bootstrap passes on `virc 2026.2.98`.
- `VIRC-RPT-0185` accepted, `VIRC-ISS-0176` closed, VPS validated, 1 dedicated local commit created.

## 14. Related Papers

- `VIRC-ISS-0176` — ARM64 `mc_verify` unresolved symbol in parallel workers on SQL/HTML/allocator tests and `pass_architecture_check` `SIGTRAP`.
- `VIRC-RPT-0185` — Verification report (`READY_FOR_CLOSE`).

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Initial plan approved for `VIRC-ISS-0176`. |
| 2026-12-21 | Completed and verified in `VIRC-RPT-0185` (`virc 2026.2.98`). |
| 2026-12-21 | Linked VIRC-RPT-0185 |
