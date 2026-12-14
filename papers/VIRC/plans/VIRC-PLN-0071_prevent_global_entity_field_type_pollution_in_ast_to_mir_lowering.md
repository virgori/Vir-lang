---
id: "VIRC-PLN-0071"
type: "PLAN"
domain: "VIRC"
title: "Prevent global entity field type pollution in AST to MIR lowering"
status: "COMPLETED"
created: "2026-10-25"
updated: "2026-10-25"
owners:
  - "compiler"
components:
  - "ast-to-mir"
  - "type-infer"
  - "allocator"
  - "runtime"
related:
  issues:
    - "VIRC-ISS-0095"
  plans: []
  reports:
    - "VIRC-RPT-0086"
supersedes: null
superseded_by: null
tags:
  - "type-pollution"
  - "segfault"
  - "heap-alloc"
  - "arm64"
  - "macos-arm64"
---

# VIRC-PLN-0071 — Prevent global entity field type pollution in AST to MIR lowering

## 1. Objective

Isolate entity member field types to entity-scoped registries during AST-to-MIR lowering, preventing field names from polluting the global variable type dictionary `g_program_var_type_hash`. This eliminates spurious type propagation into local variables within standard library runtime internals (such as `_heap_alloc`) and user functions, resolving runtime SIGSEGV / memory corruption defects caused by mistaken string lowering of integer operations.

## 2. Source Issues

- **VIRC-ISS-0095**: Declaring an entity with field `raw: string` pollutes global variable type inference table, causing `_heap_alloc` in `vir/rt/alloc.vri` to lower `rem_block + remainder` into `bl _rt_str_cat`, crashing with `EXC_BAD_ACCESS` (SIGSEGV 139).
- Evidence: Standalone minimal reproduction `repro_iss_0095.vri` compiles to `_rt_str_cat` and segfaults on macOS ARM64; renaming to `rawInput: string` restores native 64-bit integer addition `add x20, x21, x22`.

## 3. Scope

### In Scope

- Audit and eliminate `set_program_var_type(field_name, field_t)` from entity/struct/packed/register field traversal in `compiler/src/lower/ast_to_mir/context.vri`.
- Ensure `g_program_var_type_hash` is exclusively populated with genuine file-level global variables (`AstType.VarDef` / `AstType.ConstDef`).
- Verify entity member field access (`base.field`) remains fully resolved and typed via `get_scoped_field_type` / `get_entity_field_type_by_name`.
- End-to-end regression tests verifying that arbitrary entity field names (`raw`, `data`, `len`, `ptr`, `remainder`) do not corrupt runtime allocator or local variable arithmetic.
- Full fixed-point compiler bootstrap (stages 1–3) and backend convergence gates across `-O0..-O3`.

### Out of Scope

- Changes to language grammar or type system specifications.
- Modification of entity layout calculations (`g_scoped_field_offsets`, `g_scoped_field_sizes`).
- Changes to parser AST node structures.

## 4. Current Architecture

In `compiler/src/lower/ast_to_mir/context.vri`, `set_global_prog_ast` iterates through all top-level AST declarations. When encountering an `AstType.EntityDef`, `AstType.PackedDef`, or `AstType.RegisterDef`, lines 1025–1036 record scoped member information (`Entity.field`) into `g_scoped_field_hash`, `g_scoped_field_names`, `g_scoped_field_indices`, and `g_scoped_field_types`.

However, lines 1038–1041 also execute:
```vir
field_t = ast_node_name2(field)
if field_t != 0 and fat_str_len(field_t) > 0 do
    set_program_var_type(field_name, field_t)
end
```
`set_program_var_type` inserts `(field_name, field_t)` into `g_program_var_type_hash` and `g_program_var_type_names`.

Before lowering each function, `reset_var_type_scope()` in `context.vri:420-430` iterates through `g_program_var_type_names` and copies every entry into `g_var_type_hash`. Consequently, every function's local scope inherits unqualified entity field names as if they were declared local variables.

In `vir/rt/alloc.vri:744-755`:
```vir
let raw = native_read_i64(block, 0)
let block_size = raw bit_and bnot(FLAG_MASK)
let remainder = block_size - needed
let next_block = rem_block + remainder
```
When any entity in the entire compilation unit declares `raw: string`:
1. `raw` is looked up in `g_var_type_hash` and returns `"string"`.
2. Binary bitwise operations propagate `"string"` to `block_size` and `remainder`.
3. In `expr_ops.vri:111`, `+` checks `is_string_type_name(bin_rt)`. Because `remainder` is `"string"`, `+` lowers to `MIR_INTR_BUILTIN` 11 (`_rt_str_cat`).
4. At runtime, integer address offset `remainder` (`0x3fffa0`) is treated as a string pointer. `_rt_str_cat` attempts to load the length header from `0x3fff98`, triggering `EXC_BAD_ACCESS` (SIGSEGV).

## 5. Proposed Architecture

1. **Remove Unqualified Field Pollution**:
   Remove `set_program_var_type(field_name, field_t)` from entity field processing in `context.vri`. Entity field types must only exist in `g_scoped_field_hash` with qualified keys (`EntityName.fieldName`).

2. **Strict Global Scope Discipline**:
   `g_program_var_type_hash` is strictly reserved for module-level globals (`global_name` and `vg_name`).

3. **Field Access Invariance**:
   Verify that all field access mechanisms (`expr.vri`, `field_layout.vri`, `type_infer.vri`) query `get_scoped_field_type` using the base entity type and field name, ensuring no regression in valid member accesses.

## 6. Design Decisions

- **Decision 1: Direct removal over filtered registration**: Rather than maintaining a global blacklist of reserved names or attempting heuristic collision detection, remove the unqualified registration entirely. Member fields are syntactically and semantically distinct from global variables.
- **Decision 2: Preserve scoped registry**: All member type, offset, size, and signedness tracking remains in `g_scoped_field_*` structures indexed by `Entity.field`.
- **Decision 3: Maintain self-hosting bootstrap integrity**: Any changes to `context.vri` must be synced to `compiler/generated/virc.vri` and validated via 3-stage bit-for-bit compiler bootstrap.

## 7. Implementation Plan

- **Phase 1: Compiler Lowering Fix**
  - In `compiler/src/lower/ast_to_mir/context.vri`, remove lines 1038–1041 (`set_program_var_type(field_name, field_t)`).
  - Sync generated single-file compiler via `tools/sync_virc.py`.

- **Phase 2: Compiler Rebuild & Regression Testing**
  - Bootstrap compiler stages 1, 2, and 3; verify bit-for-bit identical hashes.
  - Create dedicated regression test `tests/strict_v2/entity_field_name_collision_e2e.vri` covering field names `raw`, `data`, `len`, `ptr`, `remainder` with type `string`, verifying `heap_alloc` and integer arithmetic function properly.
  - Verify `repro_iss_0095.vri` compiles and runs cleanly across `-O0..-O3`.

- **Phase 3: Verification, Convergence & Paper Closure**
  - Run `run_tests.sh` and `./tests/backend_convergence/test_backend_convergence_gates.sh`.
  - Bump compiler version under `compiler/VERSIONING.md` and `compiler/version.json`.
  - Produce verification report `VIRC-RPT-0086`.
  - Validate all VPS papers with `./paper validate`.

## 8. Compatibility

- **Source Compatibility**: 100% backwards-compatible. User code that defines entities with fields named `raw`, `data`, `len`, etc. will now work correctly instead of silently crashing with memory corruption.
- **Language Semantics**: No change to valid Vir programs. Bare field identifiers without a receiver are not valid syntax outside methods, and inside methods `this.` or explicit parameters are used.

## 9. Migration

- No user code changes required.
- Workarounds previously employed (e.g. renaming `raw: string` to `rawInput: string`) may be kept or reverted at developer discretion.

## 10. Validation Plan

- Verify reproduction `repro_iss_0095.vri` executes with exit code `0` on macOS ARM64 at `-O0`, `-O1`, `-O2`, `-O3`.
- Verify assembly inspection of `vir/rt/alloc.vri` emits `add` instruction instead of `bl _rt_str_cat` for `rem_block + remainder`.
- Run full test suite `./run_tests.sh`.
- Run backend convergence gate `./tests/backend_convergence/test_backend_convergence_gates.sh`.
- 3-stage bootstrap fixed-point verification.

## 11. Risks

- **Risk**: Any internal compiler pass or test that inadvertently relied on global field name lookup for local type inference.
- **Mitigation**: Running the complete test suite and fixed-point compiler self-hosting bootstrap will detect any such regression immediately.

## 12. Rollback Strategy

- Revert the edit in `compiler/src/lower/ast_to_mir/context.vri`.
- Run `python3 tools/sync_virc.py`.
- Rebuild `bin/virc`.

## 13. Exit Criteria

- [ ] `compiler/src/lower/ast_to_mir/context.vri` does not populate `g_program_var_type_hash` with unqualified entity field names.
- [ ] Minimal reproduction probe `repro_iss_0095.vri` compiles and runs with exit code `0` across `-O0..-O3`.
- [ ] Assembly output of `_heap_alloc` emits 64-bit integer addition `add` instruction for pointer arithmetic.
- [ ] New regression test `tests/strict_v2/entity_field_name_collision_e2e.vri` passes across `-O0..-O3`.
- [ ] 3-stage self-hosting bootstrap produces bit-for-bit identical hashes.
- [ ] Verification report `VIRC-RPT-0086` accepted and `./paper validate` passes with 0 errors.

## 14. Related Papers

### Issues
- `VIRC-ISS-0095`: Global entity field type pollution causes heap alloc integer addition to emit string concatenation and segfault.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-25 | Initial plan created targeting resolution of VIRC-ISS-0095. |
| 2026-10-25 | Linked VIRC-RPT-0086 |
