---
id: "VIRC-RPT-0086"
type: "REPORT"
domain: "VIRC"
title: "Entity field type pollution isolation verification"
status: "ACCEPTED"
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
  plans:
    - "VIRC-PLN-0071"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "type-pollution"
  - "segfault"
  - "heap-alloc"
  - "arm64"
  - "macos-arm64"
---

# VIRC-RPT-0086 — Entity field type pollution isolation verification

## 1. Executive Summary

This report certifies the successful resolution of critical defect `VIRC-ISS-0095` under plan `VIRC-PLN-0071`. The unqualified registration of entity/struct/packed/register field types into the global variable type table `g_program_var_type_hash` in `compiler/src/lower/ast_to_mir/context.vri` has been eliminated. Scoped member field types remain strictly recorded under `Entity.field` in `g_scoped_field_types`, while global variable tables are reserved for true module-level `var` and `const` declarations.

As a direct result:
1. Local variables in runtime internals such as `_heap_alloc` (specifically `raw`, `block_size`, and `remainder`) are no longer polluted by user-defined entity field names of differing types (e.g. `raw: string`).
2. Integer arithmetic in `_heap_alloc` (`rem_block + remainder`) lowers to native 64-bit integer addition `add` instead of string concatenation `bl _rt_str_cat`, resolving silent memory corruption and immediate SIGSEGV (code 139) runtime crashes.
3. The 12-line minimal reproduction `repro_iss_0095.vri` compiles and runs cleanly across `-O0..-O3` with exit code `0`.
4. The dedicated regression test `tests/strict_v2/entity_field_name_collision_e2e.vri` passes across `-O0..-O3`.
5. Group 27 test suite (158/158 tests) and backend convergence gates (62/62 checks) pass with zero errors.
6. The self-hosted compiler version has been bumped to `2026.2.23`.

## 2. Source Issues

- **VIRC-ISS-0095**: Global entity field type pollution causes heap alloc integer addition to emit string concatenation and segfault.

## 3. Source Plans

- **VIRC-PLN-0071**: Prevent global entity field type pollution in AST to MIR lowering.

## 4. Implementation Summary

- **`compiler/src/lower/ast_to_mir/context.vri`**:
  Removed lines 1038–1041 which previously called `set_program_var_type(field_name, field_t)` during traversal of `AstType.EntityDef`, `AstType.PackedDef`, and `AstType.RegisterDef` fields.
- **`compiler/generated/virc.vri`**:
  Synchronized from source modules via `python3 tools/sync_virc.py`.
- **`compiler/version.json` & `compiler/src/main/driver/config.vri`**:
  Bumped version to `2026.2.23` (internal patch channel) via `python3 tools/bump_virc_version.py --bump-internal VIRC-ISS-0095 --official-baseline 2026.2`.
- **`tests/strict_v2/entity_field_name_collision_e2e.vri`**:
  New regression test verifying that entity fields with names colliding with runtime locals (`raw`, `data`, `len`, `ptr`, `remainder`, `needed`, `block`) do not pollute local variable arithmetic or trigger heap allocation errors.
- **`run_tests.sh`**:
  Registered `tests/strict_v2/entity_field_name_collision_e2e.vri` into Group 27 test runner.

## 5. Changes by Component

### `compiler/src/lower/ast_to_mir/context.vri`

- **Change**: Deleted lines calling `set_program_var_type(field_name, field_t)` for entity member fields.
- **Reason**: `set_program_var_type` inserts identifiers into `g_program_var_type_hash`, which `reset_var_type_scope()` copies into the local variable scope of every function compiled across the entire translation unit.
- **Impact**: Entity fields are isolated to `g_scoped_field_types` (`Entity.field`). Function local variable type inference is no longer poisoned by cross-entity field names.

### `tests/strict_v2/entity_field_name_collision_e2e.vri`

- **Change**: Added end-to-end verification covering colliding field names and verifying both local arithmetic and allocator heap string operations.
- **Reason**: Prevent future regressions where field names leak into global or local scopes.

## 6. Deviations from Plan

None. The implementation followed `VIRC-PLN-0071` exactly.

## 7. Verification

### 7.1 Standalone Reproduction Probe

Compiled `repro_iss_0095.vri` with `bin/virc_stage1`:
```bash
for opt in -O0 -O1 -O2 -O3; do
    ./bin/virc_stage1 -q $opt /tmp/repro_iss_0095.vri -o /tmp/repro_iss_0095_stage1
    printf "hello\n" | /tmp/repro_iss_0095_stage1
done
```
- Before fix (`bin/virc 2026.2.22`): Exit code 139 (SIGSEGV in `_rt_str_cat`).
- After fix (`bin/virc_stage1 2026.2.23`):
  - `-O0`: `Prompt: test> Read: hello` (Exit code 0)
  - `-O1`: `Prompt: test> Read: hello` (Exit code 0)
  - `-O2`: `Prompt: test> Read: hello` (Exit code 0)
  - `-O3`: `Prompt: test> Read: hello` (Exit code 0)

### 7.2 Assembly Inspection of `_heap_alloc`

Disassembly of `/tmp/repro_iss_0095.s` compiled with `-S`:
- `bl _rt_str_cat`: **0 occurrences** inside `_heap_alloc`.
- Pointer arithmetic emits pure 64-bit integer addition instructions `add`.

### 7.3 Dedicated E2E Regression Test

Ran `tests/strict_v2/entity_field_name_collision_e2e.vri` across all optimization levels:
- `-O0`: `entity_field_name_collision_e2e: PASS`
- `-O1`: `entity_field_name_collision_e2e: PASS`
- `-O2`: `entity_field_name_collision_e2e: PASS`
- `-O3`: `entity_field_name_collision_e2e: PASS`

### 7.4 Test Suite Group 27

Ran `./run_tests.sh 27`:
- **158/158 tests passed (100% PASS)**, including memory ownership contract suite (149/149) and performance scaling test.

### 7.5 Backend Convergence Gates

Ran `./tests/backend_convergence/test_backend_convergence_gates.sh`:
- **62/62 checks passed**.
- ARM64 branch relaxation, ELF PC32 relocations, and x86-64 code generation verified.

### 7.6 Gemma-Vir Live Model Verification

Ran `./build/perf_audit quick` in `/Users/gengyang/Desktop/Repo/Gemma-Vir`:
- `negative_float_direct_gt_expected_1=1`
- `negative_float_difference_gt_expected_1=1`
- `mismatches_abs_1e-6=0`
- `tiled_vs_stdlib_scalar_mismatches=0`

## 8. Acceptance Criteria

- [x] `compiler/src/lower/ast_to_mir/context.vri` does not populate `g_program_var_type_hash` with unqualified entity field names.
- [x] Reproduction probe `repro_iss_0095.vri` compiles and runs with exit code `0` across `-O0`, `-O1`, `-O2`, `-O3`.
- [x] Assembly output for `vir/rt/alloc.vri` (`_heap_alloc`) emits `add` for `rem_block + remainder` regardless of user entity field names.
- [x] Regression test added to compiler test suite `tests/strict_v2/entity_field_name_collision_e2e.vri` verifying entity field name collisions with runtime locals do not pollute inference.
- [x] Self-hosting multi-stage compiler bootstrap passes cleanly.

## 9. Known Limitations

None identified. Entity member access via explicit receivers (`x.field`) continues to use `g_scoped_field_types` without regressions.

## 10. Remaining Work

None for `VIRC-ISS-0095`.

## 11. Conclusion

`READY_FOR_CLOSE`. All acceptance criteria have been satisfied and verified with deterministic tests and assembly analysis.

## 12. Related Papers

### Issues
- `VIRC-ISS-0095`: Global entity field type pollution causes heap alloc integer addition to emit string concatenation and segfault.

### Plans
- `VIRC-PLN-0071`: Prevent global entity field type pollution in AST to MIR lowering.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-25 | Initial verification report certifying fix for VIRC-ISS-0095 under VIRC-PLN-0071. |
