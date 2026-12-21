---
id: "VIRC-ISS-0182"
type: "ISSUE"
domain: "VIRC"
title: "Fix Buffer read-only borrow, module singleton string resolution and enum return inference, ambiguous selective-import UFCS E3052, inline module visibility, v2 test oracles, and virc.vri sync"
status: "CLOSED"
severity: "S1"
priority: "P0"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "semantic/names"
  - "semantic/typecheck"
  - "stdlib/mem"
  - "compiler/generated"
  - "tests"
related:
  issues: []
  plans:
    - "VIRC-PLN-0161"
  reports:
    - "VIRC-RPT-0191"
supersedes: null
superseded_by: null
tags:
  - "semantic"
  - "borrow"
  - "ufcs"
  - "modules"
  - "stdlib"
  - "virc_bundle"
---

# VIRC-ISS-0182 — Fix Buffer read-only borrow, module singleton string resolution and enum return inference, ambiguous selective-import UFCS E3052, inline module visibility, v2 test oracles, and virc.vri sync

## 1. Summary

Resolves the final remaining failures in macOS ARM64 & Linux ARM64/x86_64 full 33-group suites (`G5`, `G11`, `G12`, `G13`):
1. **`G5 param_no_shadow_global_namespace_e2e.vri` (`[E5001]`)**: Read-only `Buffer` functions & `BufferNamespace` methods (`isEmpty`, `get`, `u32`, `slice`, `len`, `cap`) took `b: Buffer` by value (moving `Buffer`) instead of borrowing `b: &Buffer` like `SliceNamespace` / `StringNamespace`.
2. **`G11 generic_receiver_ambiguous_rejected.vri` (missing `E3052`)**: `selective_import_register` in `names/context.vri` overwrote colliding selective imports for the same short name instead of marking them ambiguous (`selective_import_is_ambiguous`), allowing `b.inspect()` to bypass `E3052`.
3. **`G11 ufcs_module_root_collision_e2e.vri` (`[E2002] bar`)**: Single-file inline `module MyMod ... module root` never registered an `include_module_link("root", "MyMod")` visibility edge for the main file's inline non-imported module.
4. **`G12 slice_string_readonly_borrow_e2e.vri` & `string_free_use_after_move_rejected.vri` (`[E3021]`)**: Built-in `SymbolKind.Type("string")` in root scope blocked `pass6_try_resolve_module_singleton` from resolving `include string` -> `string.string` (`StringNamespace`).
5. **`G12 string_utf8_contract_e2e.vri` (`[E3007] expected Result, actual void`)**: `pass6_infer_call_return` & `pass6_infer_interp_type` (`eval.vri:405,:798`) checked `pass6_find_entity_ast` on method return types but omitted `pass6_find_enum_ast` -> `TypeKind.Enum` (and `type_str.vri` omitted module-singleton fallback for `SymbolKind.Type`/`Module`).
6. **`G12 test_rt_strcmp_out_in_loop.vri` & `test_adv_039_streq.vri` (2 copies)**: Legacy v1.x expectations (`string` passed to `int` param without `as int`, and `str_eq` printing `1/0/1` instead of Vir v2.0 `bool` `true/false/true`).
7. **`G13 VLSP-ISS-0003`**: `compiler/generated/virc.vri` out of sync with `compiler/src/`.

## 2. Context

Final closure pass bringing macOS ARM64 `./run_tests.sh full` to 100% green (`2,026/2,026`) and clearing all shared semantic/stdlib failures on Linux ARM64 & Linux x86_64.

## 3. Expected Behavior

- `Group 5`, `Group 11`, `Group 12`, and `Group 13` all reach 100% PASS on macOS ARM64.
- Full `./run_tests.sh full` on macOS ARM64 reaches 100% PASS (`0` FAIL).

## 4. Actual Behavior

- `G5`: 1 FAIL (`param_no_shadow_global_namespace_e2e`).
- `G11`: 2 FAIL (`ufcs_module_root_collision_e2e`, `generic_receiver_ambiguous_rejected`).
- `G12`: 6 FAIL (`string_utf8_contract_e2e`, `test_rt_strcmp_out_in_loop`, `slice_string_readonly_borrow_e2e`, `string_free_use_after_move_rejected`, 2x `test_adv_039_streq`).
- `G13`: 1 FAIL (`VLSP-ISS-0003` `virc.vri` drift).

## 5. Reproduction

```sh
./run_tests.sh 5
./run_tests.sh 11
./run_tests.sh 12
./run_tests.sh 13
```

## 6. Evidence

- `CONFIRMED`: `stdlib/vir/mem/buffer.vri` read-only methods took `b: Buffer` instead of `b: &Buffer`.
- `CONFIRMED`: `names/context.vri:339` overwrote `g_sel_imp_targets` without tracking ambiguity.
- `CONFIRMED`: `eval.vri:403,797` checked `pass6_find_entity_ast` without `pass6_find_enum_ast`.

## 7. Scope

### Affected
- `stdlib/vir/mem/buffer.vri`
- `compiler/src/semantic/names/context.vri` & `compiler/src/semantic/names/walk.vri`
- `compiler/src/semantic/typecheck/walk_method.vri`, `eval.vri`, `type_str.vri`
- `compiler/src/main/driver/config.vri`
- `compiler/generated/virc.vri`
- `tests/test_rt_strcmp_out_in_loop.vri`, `tests/test_adv_039_streq.vri`, `tests/vri/test_adv_039_streq.vri`

### Not affected
- Backend codegen, allocator, and x86-64/ARM64 emitters.

## 8. Impact

Eliminates all remaining macOS ARM64 failures across the entire 33-group full test suite and resolves the identical failures on Linux ARM64, Linux x86_64, and Windows x86_64.

## 9. Preliminary Analysis

All 7 causes were directly verified in semantic/stdlib source code.

## 10. Acceptance Criteria

- [x] 3-stage bit-exact self-host bootstrap succeeds on macOS ARM64 (`virc 2026.2.104`).
- [x] `Group 5`, `Group 11`, `Group 12`, and `Group 13` all pass 100% on macOS ARM64.
- [x] `python3 tools/sync_virc.py --check` passes cleanly.
- [x] `python3 tools/check_pass_architecture.py` and `bash tests/test_no_raw_struct_offsets.sh` pass with 0 errors.

## 11. Related Papers

### Issues
- None.

### Plans
- `VIRC-PLN-0161`

### Reports
- `VIRC-RPT-0191`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Opened `VIRC-ISS-0182`. |
| 2026-12-21 | Linked VIRC-RPT-0191 |
