---
id: "VIRC-PLN-0154"
type: "PLAN"
domain: "VIRC"
title: "Fix untyped ptr index polymorphic TypeId and tensor index element inference"
status: "COMPLETED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "semantic/typecheck"
  - "lower/ast_to_mir"
related:
  issues:
    - "VIRC-ISS-0175"
  plans: []
  reports:
    - "VIRC-RPT-0184"
supersedes: null
superseded_by: null
tags:
  - "float"
  - "f64"
  - "scvtf"
  - "audio"
  - "tensor"
  - "regression"
---

# VIRC-PLN-0154 — Fix untyped ptr index polymorphic TypeId and tensor index element inference

## 1. Objective

Eliminate the `scvtf`/`cvtsi2sd` IEEE-754 bit-corruption on untyped `ptr[index]` float reads (breaking all 20/20 Group 32 audio tests across all 4 targets) and fix `tensor[f32]` / `flux` element type inference for untyped `v = a[0, 0]` bindings (`tests/test_print_c.vri`).

## 2. Source Issues

- `VIRC-ISS-0175` — Typed `ptr` index to `float` emits `scvtf` on IEEE-754 bits breaking all Group 32 audio tests across all targets.
- `VIRC-RPT-0184` — Verification report (`READY_FOR_CLOSE`).

## 3. Scope

### In Scope
- `compiler/src/semantic/typecheck/record_facts.vri`: record `SEM_TID_VOID` (polymorphic untyped 64-bit slot, matching unannotated generic calls) for `AstType.IndexAccess` / `AstType.ExprIndex` when the unwrapped base type is `TypeKind.Pointer` (`ptr`), instead of defaulting to `SEM_TID_INT`.
- `compiler/src/semantic/typecheck/eval.vri`: handle `is_tensor_type_str` (`parse_tensor_elem_type`) and `is_flux_type_str` (`parse_flux_elem_type`) inside `pass6_infer_type` for `AstType.IndexAccess` so implicit assignments (`v = a[0, 0]` on `var a: tensor[f32; 2, 2]`) infer `TypeKind.Float` rather than `TypeKind.Void` -> `SEM_TID_INT`.
- `compiler/src/main/driver/config.vri`: bump version to `2026.2.97`.

### Out of Scope
- `test_map_statement_in_body_e2e.vri` and `mold_packed_e2e.vri` (tracked under `VIRC-ISS-0176`).

## 4. Current Architecture

1. In `compiler/src/semantic/typecheck/record_facts.vri:359-424`, `IndexAccess`/`ExprIndex` checks `sem_type_is_tensor || sem_type_is_flux || sem_type_is_array`. When the base is raw `ptr` (`SEM_TID_PTR`, e.g. `stdlib/vir/audio/math.vri:20` `let val: float = base[index]`), it falls through to line 419 and stamps `tid = SEM_TID_INT`. Lowering (`stmt.vri:125`) then sees `source_is_int & target_is_float` and emits `MIR_INTR_CAST` (`scvtf` / `cvtsi2sd`) on raw IEEE-754 `f64` bits.
2. In `compiler/src/semantic/typecheck/eval.vri:636-664`, `pass6_infer_type` for `AstType.IndexAccess` delegates to `pass6_extract_generic_or_array_elem(base_decl.name2)`, which only extracts `[...]` or `(...)` and fails on `tensor[f32; 2, 2]`. Implicit assignment `v = a[0, 0]` in `pass6WalkAssign` thus leaves `v`'s `sym.type_id == 0`, causing `print v` to default to `SEM_TID_INT`.

## 5. Proposed Architecture

1. In `record_facts.vri:359-369`: when `(nt == AstType.IndexAccess || nt == AstType.ExprIndex) & aux_tid > 0` and `sem_type_kind(u_aux) == TypeKind.Pointer`, record `SEM_TID_VOID` (polymorphic untyped 64-bit word) and return `SEM_TID_VOID`. Typed `array<int>`, `tensor<int>`, and `flux<int>` still record `SEM_TID_INT` and preserve int->float coercion.
2. In `eval.vri:642`: before `pass6_extract_generic_or_array_elem`, check `is_tensor_type_str(base_decl.name2)` -> `out parse_tensor_elem_type(base_decl.name2)` and `is_flux_type_str(base_decl.name2)` -> `out parse_flux_elem_type(base_decl.name2)`.

## 6. Design Decisions

- Keeping raw `ptr[index]` polymorphic (`SEM_TID_VOID`) mirrors the existing documented rule for unannotated generic calls (`record_facts.vri:403-407`), preserving both `let val: float = base[index]` (zero `scvtf`) and `let n: int = base[index]` without weakening typed `array<int>` coercion.

## 7. Implementation Plan

1. Update `compiler/src/semantic/typecheck/record_facts.vri` for `TypeKind.Pointer` indexing.
2. Update `compiler/src/semantic/typecheck/eval.vri` for `tensor`/`flux` element type inference in `pass6_infer_type`.
3. Bump `compiler/src/main/driver/config.vri` to `2026.2.97`.
4. Run 3-stage bit-exact self-host bootstrap and verify Group 32 (`20/20 PASS`), Group 4 (`247/247 PASS`), `tests/test_print_c.vri`, and `benchmarks/suite/vm/vm.vri` (`-O0..-O3`).

## 8. Compatibility

100% backward-compatible with all typed arrays, tensors, fluxes, and raw `ptr` buffers across all targets.

## 9. Migration

None required.

## 10. Validation Plan

- 3-stage bit-exact self-host bootstrap (`cmp -s ./bin/virc_s2 ./bin/virc_s3`).
- `./run_tests.sh 32` (`20/20 PASS` audio/DSP suite).
- `tests/test_print_c.vri` outputs `42.0` and `42.0` at `-O0..-O3`.
- `./run_tests.sh 4` (`247/247 PASS`).
- `benchmarks/suite/vm/vm.vri` outputs `1679159690` across `-O0..-O3`.

## 11. Risks

Low: `SEM_TID_VOID` only applies to raw untyped `ptr` indexing; explicit `as float` casts and typed `array<int>` bindings retain full numeric conversion.

## 12. Rollback Strategy

Revert the single commit for `VIRC-ISS-0175`.

## 13. Exit Criteria

- All 4 acceptance criteria in `VIRC-ISS-0175` verified and checked.
- 3-stage bit-exact bootstrap passes on `virc 2026.2.97`.
- `VIRC-RPT-0184` accepted, `VIRC-ISS-0175` closed, VPS validated, 1 dedicated local commit created.

## 14. Related Papers

- `VIRC-ISS-0175` — Typed `ptr` index to `float` emits `scvtf` on IEEE-754 bits breaking all Group 32 audio tests across all targets.
- `VIRC-RPT-0184` — Verification report (`READY_FOR_CLOSE`).

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Initial plan approved for `VIRC-ISS-0175`. |
| 2026-12-21 | Completed and verified in `VIRC-RPT-0184` (`virc 2026.2.97`, Group 32 `20/20 PASS`). |
| 2026-12-21 | Linked VIRC-RPT-0184 |
