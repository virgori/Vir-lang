---
id: "VIRC-RPT-0141"
type: "REPORT"
domain: "VIRC"
title: "Uniform module scope isolation, duplicate-bypass removal, and stdlib/InterVir migration"
status: "ACCEPTED"
created: "2026-12-10"
updated: "2026-12-10"
owners:
  - "compiler"
  - "frontend"
components:
  - "source-preprocessing"
  - "module-resolution"
  - "symbol-resolution"
  - "namespace-alias"
  - "import"
  - "typecheck"
  - "lowering"
  - "stdlib"
related:
  issues:
    - "VIRC-ISS-0065"
  plans:
    - "VIRC-PLN-0046"
  reports:
    - "VIRC-RPT-0063"
supersedes: null
superseded_by: null
tags:
  - "include"
  - "import"
  - "module-isolation"
  - "duplicate-check"
  - "transitive-leakage"
  - "modularization"
  - "stdlib"
  - "intervir"
---

# VIRC-RPT-0141 — Uniform module scope isolation, duplicate-bypass removal, and stdlib/InterVir migration

## 1. Executive Summary

Completed the 2026-12-10 reaudit remediation for `VIRC-ISS-0065` on `virc 2026.2.57` with bit-exact 3-stage self-hosting fixed point (`SHA-256: fa3acbdeb974881568c383cdfc4318ae316b8d65309fce46eea92d43bbe91815`, 3,742 functions, `6,735,644` bytes code) and full regression coverage:

1. **Uniform module scope isolation**: eliminated the `vir.*` exemption across Passes 2–6 and AST->MIR lowering; every logical module (user or `vir.*`) isolates its declarations under `<module>.<symbol>` without leaking into consumer `scope 0`.
2. **Duplicate-declaration bypass removed**: deleted `is_system_module` and its silent duplicate-swallowing branch in `pass2_register`; order-independent `E2004` is now enforced uniformly across all modules.
3. **Transitive dependency leakage blocked**: `include_module_link` tracks direct/transitive `include` composition edges only (never crossing `import` boundaries); removed blind suffix scans; fixed Pass 4/5 `ModuleStmt` tracking and `SymbolKind.Module` protection; added whole-module singleton namespace facade dispatch (`pass6_try_resolve_module_singleton`) so `import sql`, `import env`, `import http.status`, and `import intervir` work cleanly without unqualified leakage.
4. **Expander modularization**: split `include_expander.vri` (1,604 -> 18 lines + 4 submodules, max 491L) and `import_expander.vri` (1,986 -> 20 lines + 5 submodules, max 474L) under `compiler/src/main/{include,import}_expander/`.
5. **Regression & runtime binding verification**: registered `tests/test_module_scope_isolation.sh` (10/10 checks) in `run_tests.sh` Group 3, verifying execution-time symbol binding across `include`/`import` order permutations at `-O0` and `-O2`, transitive/private `E2002` rejection, and `vir.*` duplicate `E2004` rejection.
6. **Stdlib & InterVir migration**: migrated `stdlib/vir/{env.vri,rt/alloc.vri,core/types.vri,http/http.vri,test/protocol_status_smoke.vri}` (`296/296 PASS`) and InterVir (`/Users/gengyang/Desktop/Repo/intervir`) from `include env`/`include http.status` to canonical `import` semantics.

## 2. Source Issues

- [VIRC-ISS-0065](../issues/VIRC-ISS-0065_include_text_splicing_does_not_provide_uniform_collision_free_dot_style_module_n.md)

## 3. Source Plans

- [VIRC-PLN-0046](../plans/VIRC-PLN-0046_enforce_whole_module_import_namespaces_and_include_composition_boundaries.md)

## 4. Implementation Summary

All 6 user-specified remediation pillars plus expander modularization and secondary Group 3 soundness fixes discovered under strict uniform isolation were implemented, synchronized into `compiler/generated/virc.vri`, bootstrapped through Stage 1 -> Stage 2 -> Stage 3 to bit-exact equality, and verified across compiler, stdlib, LSP, typed HIR, and InterVir suites.

## 5. Changes by Component

### Semantic Passes 2–6 (`compiler/src/semantic/`)

- `symbols/{context,walk,walk_types}.vri`: replaced `is_user_module` with uniform `pass2_is_isolated_module`; removed `is_system_module` duplicate suppression; isolated extern prototypes, entities, enums, variants, vars, consts, and functions uniformly.
- `names/{context,lookup,register}.vri`: added `is_isolated_module`, `normalize_module_scope`, `selective_import_register`/`resolve`, `include_module_link`; removed blind suffix fallback in `pass3_lookup_global`; isolated scope-0 registrations.
- `types/walk.vri`, `sem_pass4_types.vri`, `infer/{context,walk}.vri`, `sem_pass5_infer.vri`: added `ModuleStmt` tracking in Pass 4 and Pass 5; guarded `SymbolKind.Module` entries against `VarDecl` overwrite; isolated Pass 5 scope-0 registrations.
- `typecheck/{registry,lookup,walk_method,compat_state,walk_stmt,walk_decl,walk_case,eval,record_facts}.vri`: unified module isolation and barrel re-export resolution; added `pass6_try_resolve_module_singleton` and `is_module_namespace` Priority 3 UFCS guard; inferred generic `Option`/`Result` case binder types and `Entity`/`Enum` kinds; fixed `AndOp`/`OrOp` bool and `UnaryNot`/`Compare` return type inference; switched `g_pass6_cur_module` inside `pass6_infer_unannotated_fn_return`; replaced raw `native_write_i64` in `sem_facts.vri` with `str_from_cstr`.

### Preprocessor, Resolver & Modularization (`compiler/src/main/`)

- Split `compiler/src/main/include_expander.vri` (18L) into `include_expander/{cycle_and_wrap.vri (277L), parse.vri (382L), source_markers.vri (464L), expand.vri (491L)}`.
- Split `compiler/src/main/import_expander.vri` (20L) into `import_expander/{exports.vri (419L), extract.vri (323L), rewrite.vri (474L), body.vri (322L), expand.vri (453L)}`.
- Registered all 9 new submodules in `compiler/module.list` and `compiler/src/entry.vri`.
- Fixed `import_expander` recursion clobber, removed redundant O(N²) `inc_extract_module_name` scan, stopped module-header extraction at `# @vir_mod_start`, aligned `g_active_module_cstr` updates to `inc_scan_markers_forward`, and canonicalized project registry aliases in `module_resolver.vri`.

### Lowering, Backend & Tools (`compiler/src/lower/`, `compiler/src/backend/`, `compiler/src/ir/`, `tools/`)

- `lower/ast_to_mir/{context,func,calls,expr,expr/access,layout/enum_names}.vri`, `lower/ast_to_mir.vri`, `main/driver/pipeline/step_stream.vri`: isolated globals/consts, resolved barrel re-exports, preserved `origin_module` (`g_func_ast_mods`) for monomorphized generic specializations, fixed `q80Gemv` `--no-simd` dispatch for module-qualified callees, stripped module prefixes in `enum_variant_index`, and deduplicated re-expanded `Entity.method` labels for `-S` assembly mode.
- `lower/lir_codegen_wasm.vri`, `backend/pe/{layout,rdata,stubs_x86_*}.vri`, `backend/mc_encoder.vri`, `backend/mc_encoder_arm64/inst.vri`, `ir/mc/mc_printer/stubs_arm64.vri`: fixed module boundaries for `entry.vri` compilation, removed stray `module` header from `mc_encoder_arm64/inst.vri`, exported `mc_encoder_codebuf_new`/`emit_u32`, and added `_rt_promote_graph` and `_rt_atomic_*64` Darwin ARM64 assembly stubs.
- `tools/vir-lsp/src/main.vri`: renamed 3 private identifiers (`is_alpha`, `is_digit`, `g_scope_stack`) that collided with `virc.vri` once duplicate suppression was removed.

### Stdlib & InterVir Migration

- `stdlib/vir/env.vri`, `stdlib/vir/rt/alloc.vri` (removed redundant nested `extern func sys_exit` and synced Cheney-BFS `rt_promote_graph` using dedicated offsets `32744`/`32752`), `stdlib/vir/core/types.vri`, `stdlib/vir/http/http.vri`, `stdlib/vir/test/protocol_status_smoke.vri`.
- InterVir (`/Users/gengyang/Desktop/Repo/intervir`): migrated `include env` and `include http.status` across `http/`, `middleware/`, `transport/`, `db/`, `examples/iching_ingress.vri`, and `tests/unit/` to canonical `import` statements.

## 6. Deviations from Plan

No material deviations from `VIRC-PLN-0046`. Additional scope-isolation remediation items from the 2026-12-10 InterVir audit (removing `vir.*` exemption, deleting `is_system_module` bypass, splitting expander files `< 500` LOC, and migrating stdlib/InterVir) were executed directly under `VIRC-ISS-0065` without changing the normative contract of `VIR-SPC-0021`.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| 3-stage bootstrap (`virc 2026.2.57`) | PASS | `bin/virc_s2.raw == bin/virc_s3.raw`, SHA-256 `fa3acbdeb974881568c383cdfc4318ae316b8d65309fce46eea92d43bbe91815` (`3,742` funcs, `6,735,644` bytes code) |
| `./run_tests.sh 3` | PASS | **119/119 PASS, 0 FAIL** (`100% PASS`, including `test_module_scope_isolation.sh`, `native compiler project ingestion`, `test_backend_convergence_gates.sh`, `test_security_tls_backend_contract.sh`, `stdlib_contract` 11/11, `test_no_raw_struct_offsets.sh`) |
| `tests/test_module_scope_isolation.sh` | PASS | **10/10 checks** (order-permutation execution & 11-line runtime binding oracle at `-O0` & `-O2`, 3 transitive/private `E2002`, 3 `vir.*` duplicate `E2004`) |
| `./bin/vir-stdlib-check --validate-inventory --smoke --virc ./bin/virc` | PASS | **296/296 PASS, 0 FAIL, 0 BLOCKED, 0 NOT_EXERCISED** (`stdlib.vri=296`, `modules.tsv=296`, `errors=0`) |
| `vir-lsp-test` (`./bin/vir-lsp 1.3.2`) | PASS | **125/125 checks PASS** (including full `import_alias` whole-module completion & provider provenance suite) |
| `tests/typed_hir_contract/verify_typed_hir_contract.sh ./bin/virc` | PASS | 4/4 PASS at `-O0`, `-O1`, `-O2`, `-O3` + 4/4 fail-closed mutation gates + 0 legacy symbols |
| `./bin/vir-pass-check` | PASS | 0 errors across all 5 gates (`sync_virc.py --check` clean) |
| InterVir verification (`/Users/gengyang/Desktop/Repo/intervir`) | PASS | `examples/iching_ingress.vri --check` (`0` errors), `tests/unit/test_facade_imports.vri` (exec PASS), `tests/unit/test_protocol_http_status.vri` (exec PASS), live order-permutation reproducer PASS in both orders |

### Regression

- **Issue ID:** `VIRC-ISS-0065`
- **Regression test & fixtures:** `tests/test_module_scope_isolation.sh` and `tests/modules/scope_isolation/{module.list, transitive_dep.vri, vir_sys_provider.vri, user_provider.vri, consumer_frag.vri, dup_frag_a.vri, dup_frag_b.vri, order_inc_before_imp.vri, order_imp_before_inc.vri, neg_transitive_leak_inc_first.vri, neg_transitive_leak_imp_first.vri, neg_private_vir_leak.vri, neg_vir_dup_ab.vri, neg_vir_dup_ba.vri, neg_vir_self_dup.vri}`
- **Registration path & group:** `run_tests.sh:1280` (Group 3 — Module System)
- **Exact command executed:** `./run_tests.sh 3` (119/119 PASS) and `tests/test_module_scope_isolation.sh` (10/10 PASS)

### Conformance

- `VIR-SPC-0021` §§2.2, 2.4, 2.5, 2.6, 2.7, 2.8 verified end-to-end across compiler, stdlib (296/296), native LSP (125/125), and external framework (InterVir).

## 8. Acceptance Criteria

- [x] `VIR-SPC-0021` ACTIVE and parent specs consistent (carried from `VIRC-RPT-0063`).
- [x] `include M` composes into unqualified same-module scope with provenance and no namespace binding (`run_tests.sh 3`).
- [x] Included declarations are public only when explicitly exported (`run_tests.sh 3`).
- [x] `include M as A` rejected with stable syntax diagnostic (`run_tests.sh 3`).
- [x] Duplicate declarations across composed fragments/consumer always fail with `E2004` independent of include/import order and with no `is_system_module` suppression (`tests/test_module_scope_isolation.sh`, `neg_vir_dup_ab.vri`, `neg_vir_dup_ba.vri`, `neg_vir_self_dup.vri`, `test_include_duplicate_decl_rejected.vri`).
- [x] `import M` and `import M as A` bind namespaces without unqualified injection (`run_tests.sh 3`, `tests/test_module_scope_isolation.sh`).
- [x] Module-qualified lookup supports all exported declaration kinds and rejects private/missing members with `E2113` (`run_tests.sh 3`, `neg_private_vir_leak.vri`).
- [x] Multiple providers exporting the same short name — including `vir.*` stdlib modules and transitive dependencies inside selective/whole-module imported providers — coexist cleanly without leaking or colliding in global `scope 0` (`order_inc_before_imp.vri`, `order_imp_before_inc.vri`, `neg_transitive_leak_inc_first.vri`, `neg_transitive_leak_imp_first.vri`, 296/296 stdlib, InterVir live reproducer).
- [x] Resolver distinguishes module namespace from runtime UFCS via symbol kind (`test_whole_module_shadowing_e2e.vri`, `protocol_status_smoke.vri`, `sql_import_e2e.vri`).
- [x] Mixed `include` + `import` (whole-module or selective) rejected with `E2115` (`test_module_single_form_dependency.sh`).
- [x] Repeated/diamond imports converge on canonical Module ID (`run_tests.sh 3`).
- [x] IDE facts/completion/navigation distinguish composed vs imported members and preserve provider provenance (`vir-lsp-test` 125/125 PASS).
- [x] `./run_tests.sh 3` (119/119 PASS), stdlib sweep (296/296 PASS), typed HIR contract (PASS), and bit-exact Stage 2 == Stage 3 fixed point (`fa3acbde...be91815`) recorded in this accepted REPORT.

## 9. Known Limitations

- Linux x86-64 / Linux ARM64 runtime execution parity inside `test_backend_convergence_gates.sh` remains host-gated (`BLOCKED` on macOS ARM64 host, structural checks PASS), unchanged from prior baseline.
- `compiler/src/entry.vri` standalone compilation takes ~95s on macOS ARM64 because `lir_codegen_wasm.vri` (`module vir.compiler.lir_codegen_wasm`) includes non-module fragments (`lir_codegen`, `sem_pass10_diagnostics`) that expand inside its isolated scope; self-hosting via `compiler/generated/virc.vri` remains ~7s.

## 10. Remaining Work

None for `VIRC-ISS-0065`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- [VIRC-ISS-0065](../issues/VIRC-ISS-0065_include_text_splicing_does_not_provide_uniform_collision_free_dot_style_module_n.md)
- [VIRC-PLN-0046](../plans/VIRC-PLN-0046_enforce_whole_module_import_namespaces_and_include_composition_boundaries.md)
- [VIRC-RPT-0063](VIRC-RPT-0063_whole_module_import_namespaces_and_include_composition_boundaries_report.md)

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-10 | Created and accepted final closure report for `VIRC-ISS-0065` 2026-12-10 reaudit remediation (`virc 2026.2.57`, 3-stage bit-exact fixed point, 119/119 Group 3, 296/296 stdlib, 125/125 LSP, InterVir migration). |
