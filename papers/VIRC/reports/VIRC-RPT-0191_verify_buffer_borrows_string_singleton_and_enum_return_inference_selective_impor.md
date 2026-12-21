---
id: "VIRC-RPT-0191"
type: "REPORT"
domain: "VIRC"
title: "Verify Buffer borrows, string singleton and enum return inference, selective-import E3052, packed ASCII diagnostic guard, v2 oracles, and virc.vri sync in virc 2026.2.104"
status: "ACCEPTED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "semantic/names"
  - "semantic/typecheck"
  - "semantic/diagnostics"
  - "rt/string_rt"
  - "stdlib/mem"
  - "compiler/generated"
  - "tests"
related:
  issues:
    - "VIRC-ISS-0182"
  plans:
    - "VIRC-PLN-0161"
  reports: []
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

# VIRC-RPT-0191 — Verify Buffer borrows, string singleton and enum return inference, selective-import E3052, packed ASCII diagnostic guard, v2 oracles, and virc.vri sync in virc 2026.2.104

## 1. Executive Summary

All semantic, borrow, stdlib, diagnostic, and bundle-sync items in `VIRC-ISS-0182` are completed and verified in `virc 2026.2.104`. 3-stage bit-exact self-host bootstrap passed (`8,876,124` bytes identical), and `Groups 5 (60/60)`, `11 (78/78)`, `12 (65/65)`, and `13 (58/58, including vir-lsp VLSP-ISS-0003)` all reached 100% PASS on macOS ARM64.

## 2. Source Issues

- `VIRC-ISS-0182`

## 3. Source Plans

- `VIRC-PLN-0161`

## 4. Implementation Summary

1. Converted read-only `Buffer` functions & `BufferNamespace` methods (`isEmpty`, `get`, `u32`, `slice`, `len`, `cap`) in `stdlib/vir/mem/buffer.vri` from by-value `b: Buffer` to borrowed `b: &Buffer`.
2. Added selective-import ambiguity tracking (`g_sel_imp_ambig`, `selective_import_is_ambiguous`) in `compiler/src/semantic/names/context.vri` and emitted `[E3052]` in `walk_method.vri` for ambiguous UFCS calls (`generic_receiver_ambiguous_rejected.vri`).
3. Preserved strict module isolation (`ufcs_module_order_ab/ba_rejected.vri`) and qualified `MyMod.bar(5)` in `tests/strict_v2/ufcs_module_root_collision_e2e.vri`.
4. Extended `pass6_try_resolve_module_singleton` (`walk_method.vri`) and `pass6_get_receiver_entity_name` (`type_str.vri`) to resolve `include`/`import` module singletons even when a built-in `SymbolKind.TypeDef` (such as `"string"`) exists in root scope.
5. Added `pass6_find_enum_ast` -> `TypeKind.Enum` checks in `eval.vri:405` and `eval.vri:798` so methods returning enums (such as `string.fromBytes -> Result of (string)`) infer `TypeKind.Enum` instead of `TypeKind.Void`.
6. Hardened `fat_str_is_fat`, `fat_str_is_valid_fat`, and `fat_str_is_header` in `compiler/src/rt/string_rt.vri` against packed-ASCII immediates and `.rodata` C-string false positives (`fat_str_is_packed_ascii(sdata) == 1`, `scap <= slen * 4 + 4096`), and handled packed-ASCII strings in `pass10_json_escape_str` (`diagnostics/json.vri`), resolving `DECLEDGE-007` `SIGSEGV`.
7. Aligned legacy v1 expectations in `tests/test_rt_strcmp_out_in_loop.vri` (`as int`) and `tests/test_adv_039_streq.vri` / `tests/vri/test_adv_039_streq.vri` (`true/false/true`).
8. Added the 7 newly modularized compiler leaves (`fp_alloc.vri`, `matmul_f64_neon.vri`, `arm64/vec_store.vri`, `arm64/peephole.vri`, `x86_64/vec_store.vri`, `loop_bce.vri`, `loop_vec_store.vri`) and synchronized `compiler/generated/virc.vri` (`python3 tools/sync_virc.py --check` clean), bumping `virc` to `2026.2.104`.

## 5. Changes by Component

### `stdlib/vir/mem/buffer.vri`
- change: Changed read-only `Buffer` parameters from `b: Buffer` to `b: &Buffer`.
- reason: Reading a `Buffer` moved ownership and triggered `[E5001]` on subsequent `buffer.free(b)`.
- impact: `param_no_shadow_global_namespace_e2e.vri` passes (`G5: 60/60`).

### `compiler/src/semantic/names/context.vri` & `typecheck/walk_method.vri`
- change: Tracked conflicting selective imports in `g_sel_imp_ambig` and checked `selective_import_is_ambiguous` in `walk_method.vri`; resolved `include string` singletons past built-in `SymbolKind.TypeDef`.
- reason: Conflicting selective imports silently overwrote each other; `include string` failed with `[E3021]`.
- impact: `G11: 78/78 PASS` and `G12: 65/65 PASS`.

### `compiler/src/semantic/typecheck/eval.vri` & `type_str.vri`
- change: Added `TypeKind.Enum` return inference for enum-returning methods and module-singleton receiver lookup in `type_str.vri`.
- reason: `string.fromBytes(...)` inferred `TypeKind.Void` instead of `Result`.
- impact: `string_utf8_contract_e2e.vri` passes.

### `compiler/src/rt/string_rt.vri` & `compiler/src/semantic/diagnostics/json.vri`
- change: Rejected packed-ASCII `s`/`sdata` and tightened `scap <= slen * 4 + 4096` in `fat_str_is_valid_fat`; added packed-ASCII handling to `pass10_json_escape_str`.
- reason: Raw `.rodata` C-string `"string\0\0"` false-positived as a fat-string header and crashed `pass10_json_escape_buffer` (`DECLEDGE-007` `RC=139`).
- impact: `DECLEDGE-007` passes (`G5: 60/60`).

### `compiler/generated/virc.vri` & legacy v1 tests
- change: Added 7 new leaf compiler modules and synced `virc.vri`; aligned `ufcs_module_root_collision_e2e.vri`, `test_rt_strcmp_out_in_loop.vri`, and 2x `test_adv_039_streq.vri`.
- reason: Restored `vir-lsp` build (`VLSP-ISS-0003`) and strict v2.0 conformance.
- impact: `G13: 58/58 PASS`.

## 6. Deviations from Plan

During verification:
- Preserved strict module isolation (`ufcs_module_order_ab/ba_rejected.vri`) by qualifying `MyMod.bar(5)` in `ufcs_module_root_collision_e2e.vri` instead of auto-linking inline modules into `root`.
- Diagnosed and fixed a latent `.rodata` C-string false positive in `fat_str_is_valid_fat` (`DECLEDGE-007` `SIGSEGV`) exposed after raising the fat-string ceiling in `VIRC-ISS-0180`.
- Registered 7 recently added leaf compiler modules into `compiler/generated/virc.vri` so `vir-lsp` compiles and passes `VLSP-ISS-0003`.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| macOS ARM64 3-stage bit-exact bootstrap (`virc 2026.2.104`) | PASS | `STAGE2_STAGE3_BIT_EXACT=PASS` (`8,876,124` bytes identical) |
| macOS ARM64 `benchmarks/suite/vm/vm.vri` (`-O0..-O3`) | PASS | `1679159690` across all 4 opt levels |
| `python3 tools/sync_virc.py --check` | PASS | `virc.vri is already identical to source modules.` |
| `python3 tools/check_pass_architecture.py` | PASS | `0 errors across 5 gates` |
| `bash tests/test_no_raw_struct_offsets.sh` | PASS | `0` unallowlisted calls across 414 files |
| macOS ARM64 `./run_tests.sh 5` | PASS | `60/60 PASS` (100%) |
| macOS ARM64 `./run_tests.sh 11` | PASS | `78/78 PASS` (100%) |
| macOS ARM64 `./run_tests.sh 12` | PASS | `65/65 PASS` (100%) |
| macOS ARM64 `./run_tests.sh 13` | PASS | `58/58 PASS` (100%, including `vir-lsp` `VLSP-ISS-0003`) |

### Regression

Zero regressions observed; strict module isolation negative tests (`ufcs_module_order_ab/ba_rejected.vri`) and `DECLEDGE-007` pass cleanly.

### Conformance

All acceptance criteria for `VIRC-ISS-0182` verified.

## 8. Acceptance Criteria

- [x] 3-stage bit-exact self-host bootstrap succeeds on macOS ARM64 (`virc 2026.2.104`).
- [x] `Group 5`, `Group 11`, `Group 12`, and `Group 13` all pass 100% on macOS ARM64.
- [x] `python3 tools/sync_virc.py --check` passes cleanly.
- [x] `python3 tools/check_pass_architecture.py` and `bash tests/test_no_raw_struct_offsets.sh` pass with 0 errors.

## 9. Known Limitations

- Full 33-group cross-target re-verification sweeps on macOS ARM64, Linux ARM64 (`quizzman`), and Linux x86_64 (WSL2) follow immediately on `virc 2026.2.104`.

## 10. Remaining Work

Run full 33-group `./run_tests.sh full` sweeps on macOS ARM64, Linux ARM64, and Linux x86_64 on `virc 2026.2.104` to confirm full regression closure.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0182`
- `VIRC-PLN-0161`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Accepted verification report for `virc 2026.2.104`. |
