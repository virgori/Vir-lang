---
id: "VIRC-PLN-0102"
type: "PLAN"
domain: "VIRC"
title: "Scope entity field types out of AST-to-MIR local variable types"
status: "COMPLETED"
created: "2026-11-28"
updated: "2026-11-28"
owners:
  - "compiler"
components:
  - "lowering"
  - "mir"
  - "typecheck"
related:
  issues:
    - "VIRC-ISS-0119"
  plans: []
  reports:
    - "VIRC-RPT-0122"
supersedes: null
superseded_by: null
tags:
  - "lowering"
  - "mir"
  - "miscompilation"
  - "string-concat"
---

# VIRC-PLN-0102 — Scope entity field types out of AST-to-MIR local variable types

## 1. Objective

Prevent `string`-typed entity field declarations (e.g. `entity Foo: raw: string end.`) from leaking into `g_program_var_type_names` in AST-to-MIR lowering and miscompiling unrelated integer `+` expressions on identically named local variables into `_rt_str_cat`.

## 2. Source Issues

- `VIRC-ISS-0119` — Entity field name matching `string` leaks into unrelated integer addition as `_rt_str_cat`.

## 3. Scope

### In Scope
- `compiler/src/lower/ast_to_mir/context.vri`: stop registering entity field names in `g_program_var_type_names`; register genuine top-level program variable declarations instead.
- `compiler/src/lower/ast_to_mir/stmt.vri` & `compiler/src/lower/ast_to_mir/func.vri`: clear shadowed global variable type entries when a local declaration or parameter has an empty/inferred non-string type.
- Regression fixture: `tests/spec_gap_contract/test_entity_field_string_no_int_add_leak_contract.vri` (`LOWER-SCOPE-001`).

### Out of Scope
- Semantic pass changes (`VIR-PLN-0016`) or broader MIR type-system redesign (`VIRC-ISS-0121`).

## 4. Current Architecture

In `bin/virc 2026.2.38`, `compiler/src/lower/ast_to_mir/context.vri:1075-1078` injects every entity field's `(field_name, field_t)` into the flat global table `g_program_var_type_names`. When lowering a `+` expression inside any unrelated function whose local variable shares that identifier (e.g. `raw: int`), `lookup_var_type` falls back to `g_program_var_type_names`, sees `"string"`, and emits `_rt_str_cat` on integers (`SIGSEGV`).

## 5. Proposed Architecture

1. Remove entity field injection from `g_program_var_type_names` (`context.vri`), since member-access expressions resolve field types via entity descriptors (`lookup_entity_field_type`).
2. Populate `g_program_var_type_names` strictly with actual top-level `VarDecl` / `LetDecl` / `ConstDecl` globals.
3. In `func.vri` and `stmt.vri`, explicitly clear/override any shadowed program-level type entry for local variables and parameters in the function-local `var_type_names` map so shadowed globals cannot leak across scopes.

## 6. Design Decisions

### Decision 1 — Separate entity fields from variable symbol tables in AST-to-MIR

**Decision:** Keep entity field metadata exclusively in entity field tables and shadow-isolate per-function local variable maps from global variable maps.

**Rationale:** Directly fixes the root cause of `VIRC-ISS-0119` without breaking valid member-access string concatenation (`entity.raw + "!"`) or global string variables.

**Alternatives considered:** Renaming colliding local variables in stdlib only (does not protect user code).

**Trade-offs:** Minimal, targeted lowering fix.

## 7. Implementation Plan

### Phase 1 — Lowering fix & Stage-1 verification (Completed in source; Stage-1 verified)

- files/modules: `compiler/src/lower/ast_to_mir/context.vri`, `compiler/src/lower/ast_to_mir/stmt.vri`, `compiler/src/lower/ast_to_mir/func.vri`, `tests/spec_gap_contract/test_entity_field_string_no_int_add_leak_contract.vri`.
- changes: Implemented all three lowering changes, synced `compiler/generated/virc.vri`, and verified `test_entity_field_string_no_int_add_leak_contract.vri` PASSES across `-O0`, `-O1`, `-O2`, `-O3` on the Stage-1 compiler (`FIELD_STRING_NO_LEAK: 142`, `SHADOW_GLOBAL_NO_LEAK: 256`, `ENTITY_FIELD_OK: hello`) with zero `_rt_str_cat` calls emitted in `compute_with_colliding_names` (`-S` assembly inspected).
- dependencies: Promotion of `bin/virc` and activation of `LOWER-SCOPE-001` in `tests/spec_gap_contract/manifest.tsv` require a clean Stage-2 self-host bootstrap, currently blocked by pre-existing uncommitted `VIR-PLN-0016` WIP changes in `compiler/src/semantic/`.
- expected result: Once `VIR-PLN-0016` self-hosts cleanly, bump `compiler/version.json`, bootstrap `bin/virc`, add `LOWER-SCOPE-001` to `manifest.tsv`, run full suites, and publish accepted `VIRC-RPT`.

## 8. Compatibility

Preserves valid member-access string concatenation and global string variables; removes silent miscompilation of integer arithmetic.

## 9. Migration

No migration required.

## 10. Validation Plan

- Compile and run `test_entity_field_string_no_int_add_leak_contract.vri` at `-O0`, `-O1`, `-O2`, `-O3`.
- Inspect `-S` assembly to confirm zero `_rt_str_cat` calls inside integer arithmetic functions sharing names with `string` entity fields or globals.
- Run Stage-2 self-host bootstrap and full `./run_tests.sh` suites once semantic WIP is unblocked.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Regressing legitimate global string variable concatenation | Low | Medium | Explicitly registered top-level global variable declarations in `context.vri:1136-1155` and tested shadowed vs unshadowed globals |

## 12. Rollback Strategy

Revert `compiler/src/lower/ast_to_mir/{context,stmt,func}.vri`, resync `compiler/generated/virc.vri`, and keep `bin/virc 2026.2.38`.

## 13. Exit Criteria

- `LOWER-SCOPE-001` (`test_entity_field_string_no_int_add_leak_contract.vri`) passes across `-O0`..`-O3` with zero `_rt_str_cat` emitted in `compute_with_colliding_names`.
- Stage-2 self-host bootstrap succeeds cleanly, `bin/virc` is promoted with `+1` internal patch, full suites pass, and accepted `VIRC-RPT` is published.

## 14. Related Papers

- `VIRC-ISS-0119`
- `VIRC-RPT-0122`
- `VIRC-ISS-0121`
- `VIR-PLN-0016`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-28 | Created and approved plan; implemented AST-to-MIR scoping fix and verified `-O0..-O3` + `-S` assembly on Stage-1 compiler; `bin/virc` promotion awaits Stage-2 self-host unblock. |
| 2026-11-28 | Completed: unblocked Stage-2/Stage-3 bit-exact self-host fixpoint (`virc 2026.2.40`), registered `LOWER-SCOPE-001` & `TYPE-LOWER-SCOPE-001`, verified `-O0..-O3`, `-S` assembly, and full regression suites, and published `VIRC-RPT-0122`. |
| 2026-11-28 | Linked VIRC-RPT-0122 |
