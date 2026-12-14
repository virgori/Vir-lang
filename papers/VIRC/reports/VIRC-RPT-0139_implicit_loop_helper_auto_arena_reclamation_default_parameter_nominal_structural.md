---
id: "VIRC-RPT-0139"
type: "REPORT"
domain: "VIRC"
title: "Implicit loop helper auto-arena reclamation, default-parameter nominal/structural typing, and selector conformance verification"
status: "ACCEPTED"
created: "2026-12-10"
updated: "2026-12-10"
owners:
  - "compiler"
components: []
related:
  issues:
    - "VIRC-ISS-0133"
  plans:
    - "VIRC-PLN-0113"
  reports: []
supersedes: null
superseded_by: null
tags: []
---

# VIRC-RPT-0139 — Implicit loop helper auto-arena reclamation, default-parameter nominal/structural typing, and selector conformance verification

## 1. Executive Summary

Delivered and verified the lexical loop/helper auto-arena reclamation, default-parameter nominal/structural type checking, and selector callable-field conformance phase of `VIRC-ISS-0133` (`VIRC-PLN-0113`) in **`virc 2026.2.55`**.

- **Bit-Exact 3-Stage Self-Host Fixed Point (`virc 2026.2.55`)**:
  - `RAW_S2 == RAW_S3 == b834102694521dfab938cf93dc1090829aac05ff80f76d9217098cb06080349e` (`6,284,812` bytes machine code, 0 errors across 10 semantic passes).
  - Promoted `./bin/virc` signed SHA-256: `e020042b8d273e2bf9540220783f314813432bab9c5f5fca4a3806b92912d805`.
  - Rebuilt `./bin/vir-lsp` (`1.3.2`, SHA-256 `8d246930245358afcfdd60dcd305c1b728bb79be919d5c0d30ed21c40849cd8e`) and `./bin/viron` (`2.1.0`, SHA-256 `579517661768e753595f18db628ab479f12c703ea571f9049f87952d3e5f302e`).
- **Contract & Regression Verification**:
  - `tests/language_closure/` (all 6 manifests × `-O0`, `-O1`, `-O2`, `-O3`): **252/252 PASS** (`defaults 18/18`, `generics 10/10`, `memory 3/3`, `saga 6/6`, `selectors 12/12`, `typeIdentity 14/14` at every optimization level).
  - `tests/memory_contract/manifest.tsv`: **150/150 PASS**.
  - `./run_tests.sh 5`: **60/60 PASS**; `./run_tests.sh 14`: **120/120 PASS**; `./run_tests.sh 22`: **27/27 PASS**; `./run_tests.sh 23`: **16/16 PASS**; `./run_tests.sh 31`: **16/16 PASS**.
  - `tests/spec_gap_contract/manifest.tsv`: **120/120 executable PASS** (`2 BLOCKED` external hardware targets); `tests/async_contract/manifest.tsv`: **32/32 PASS**.
  - `./bin/vir-stdlib-check`: **0 errors** (`stdlib.vri=296`, `modules.tsv=296`, `registry_docs=62`).
  - `./bin/vir-pass-check`: **0 errors across 5 gates**.
  - `./bin/perf-scaling-test`: **ALL PERFORMANCE CONTRACTS PASSED** (isolated run).
  - `bash tests/test_lsp_saga_completion.sh`: **11/11 PASS** (`handshake 4/4`, `completion_contract 7/7`).
- **Honest Closure Verdict**: **REQUIRES_FOLLOWUP** (`VIRC-ISS-0133` transitions to `IMPLEMENTING`, not `CLOSED`) because canonical semantic-to-lowering Typed HIR (`VIRC-ISS-0121`) and cross-target promotion/hardware gates remain open as distinct follow-up epics.

## 2. Source Issues

- `VIRC-ISS-0133`
- `VIR-ISS-0022` (normative memory-management reference via `VIR-SPC-0005` §3.5)
- `VIRC-ISS-0121` (remaining open dependency for canonical Typed HIR streaming)

## 3. Source Plans

- `VIRC-PLN-0113`

## 4. Implementation Summary

1. **Transitive Implicit Loop & Helper Auto-Arena Reclamation (`VIR-SPC-0005 §3.5`, `VIRC-ISS-0133` AC #9)**:
   - Replaced the `ArrayLiteral`-only scanner in `compiler/src/lower/ast_to_mir/expr.vri` with `scan_has_local_arena_alloc_depth(node, 6)` covering `ArrayLiteral`, `EntityLiteral`, `DictLiteral`, `TupleExpr`, `EnumConstruct`, `InterpExpr`, `MapExpr`, `BundleExpr`, string `+`/concat operations, positional entity constructors, `flux`/`flux_splat`, and transitive Vir helper calls (direct and module-qualified).
   - Replaced the flawed `esc_cnt == 0 or scan_loop_has_indirect_escape == 0` short-circuit with unified `should_enable_loop_auto_arena(body)` in `compiler/src/lower/ast_to_mir/stmt_control/arena_scan.vri` across all 6 loop forms (`when`, `while`, `loop`, `for i in a..b`, `for x in arr`, `for k, v in dict`).
   - Added transitive helper safety verification (`scan_func_has_indirect_escape_depth`) rejecting `ref`/`out` parameter mutations, async functions, raw/FFI/extern/unknown calls, indirect local callables, global non-scalar writes, dict mutations, non-scalar container stores, and nested-loop early returns while permitting scalar stores into scalar arrays/fields.
   - Zero manual `free(...)` calls introduced; memory reclamation relies exclusively on compiler-managed `MIR_MEM_MARK`, selective deep-graph `MIR_MEM_PROMOTE`, and `MIR_MEM_RESET`.
2. **Default-Parameter Nominal & Structural Type Enforcement (`VIRC-ISS-0133` AC #7)**:
   - Extended `compiler/src/semantic/typecheck/walk_decl.vri` default-parameter checking beyond scalar `TypeKind` equality to enforce `pass6_type_strings_compatible` for nominal enums, entities, callable types, and structural array element types (while preserving empty-array `[]`, `none`, and same-kind scalar array element compatibility).
   - Wrong nominal enum defaults (`Color = Shape.Circle`) and wrong array element defaults (`[int] = ["bad"]`) now fail closed with `E3007` and emit no artifact.
3. **Conformance Tests & Stdlib Inventory Sync**:
   - Added `tests/language_closure/loopHelperReclamation.vri` (`LIFETIME-HELPER-001`), `defaultNominalRejected.vri` (`DEFAULT-NEG-008`), `defaultArrayElementRejected.vri` (`DEFAULT-NEG-009`), and `selectorCallableField.vri` (`SELECTOR-POS-006`), registered in `memory.tsv`, `defaults.tsv`, `selectors.tsv`, and `tests/language_closure/module.list`.
   - Synchronized `stdlib/conformance/modules.tsv` and `stdlib/conformance/unmapped.tsv` for `hw.simd`, `async.executor`, and `async.worker`.
   - Updated `papers/VIR/specs/VIR-SPC-0005_memory_management.md` §3.5 implementation status note to reflect `virc 2026.2.55` accurately.

## 5. Changes by Component

### `compiler/src/lower/ast_to_mir/expr.vri`

- change: Added `scan_resolve_module_method_callee`, `scan_func_body_has_arena_alloc`, and `scan_has_local_arena_alloc_depth(node, 6)`.
- reason: `scan_has_local_arena_alloc` previously matched only `AstType.ArrayLiteral`, missing entities, tuples, dicts, enums, interpolated strings, and allocating Vir helper calls.
- impact: All compiler-managed allocating expressions and pure Vir helpers now trigger implicit per-iteration loop auto-arena reclamation.

### `compiler/src/lower/ast_to_mir/stmt_control/arena_scan.vri`, `error.vri`, `loops.vri`, `pattern.vri`

- change: Added `is_arena_known_scalar_array_type`, `is_arena_known_scalar_expr`, `is_arena_safe_builtin`, `scan_func_has_indirect_escape_depth`, `scan_node_has_indirect_escape_depth`, `scan_has_return_stmt`, and `should_enable_loop_auto_arena`; wired all 6 loop lowering forms (`when`, `while`, `loop`, `for` range, `for x in arr`, `for k, v in dict`).
- reason: Eliminated the `esc_cnt == 0` indirect-escape bypass, guarded coroutine frames and nested-loop early returns, and preserved soundness for raw-memory/FFI/container-mutating loops.
- impact: Sound per-iteration scratch reclamation with selective promotion of escaped graphs across normal, `skip`, `break`, and `out` exits, with zero regressions in self-hosted `virc`.

### `compiler/src/semantic/typecheck/walk_decl.vri`

- change: Added nominal/structural compatibility checks (`pass6_type_strings_compatible`) for default-parameter expressions on enums, entities, arrays, and callables.
- reason: `TypeKind`-only comparison previously accepted wrong nominal enums (`Color = Shape.Circle`) and wrong array element defaults (`[int] = ["bad"]`).
- impact: Both invalid forms fail closed with `E3007` and no output artifact.

### `tests/language_closure/{loopHelperReclamation,defaultNominalRejected,defaultArrayElementRejected,selectorCallableField}.vri` & manifests

- change: Added 4 executable/negative conformance fixtures and registered them in `memory.tsv`, `defaults.tsv`, `selectors.tsv`, and `module.list`.
- reason: Provide measured bump-cursor memory oracles (`ending - beginning <= 4096`) and close default/selector conformance gaps under `VIRC-ISS-0133`.
- impact: `tests/language_closure/` expanded from 59 to 63 tests (`252/252` across `-O0`..`-O3`).

### `stdlib/conformance/{modules.tsv,unmapped.tsv}` & `papers/VIR/specs/VIR-SPC-0005_memory_management.md`

- change: Registered `hw.simd`, `async.executor`, and `async.worker` in stdlib conformance inventory and updated `VIR-SPC-0005` §3.5 implementation note.
- reason: Restore 0-error `./bin/vir-stdlib-check` and keep spec implementation note truthful to `virc 2026.2.55`.
- impact: Clean inventory validation and synchronized documentation.

## 6. Deviations from Plan

This report covers the residual auto-arena reclamation, default-parameter typing, and selector conformance slice of `VIRC-PLN-0113` while leaving canonical semantic-to-lowering Typed HIR (`VIRC-ISS-0121`) as its dedicated next epic so each compiler subsystem is verified independently with bit-exact self-host fixed-point proof.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| 3-stage self-host fixed point (`virc 2026.2.55`) | PASS | `RAW_S2 == RAW_S3 == b834102694521dfab938cf93dc1090829aac05ff80f76d9217098cb06080349e` (`6,284,812` bytes); promoted signed SHA-256 `e020042b8d273e2bf9540220783f314813432bab9c5f5fca4a3806b92912d805` |
| `tests/language_closure/*.tsv` (`-O0`, `-O1`, `-O2`, `-O3`) | PASS | `252/252 PASS` (`defaults 18/18`, `generics 10/10`, `memory 3/3`, `saga 6/6`, `selectors 12/12`, `typeIdentity 14/14` × 4 opt levels) |
| `tests/memory_contract/manifest.tsv` | PASS | `150/150 PASS` (0 fail, 0 blocked) |
| `./run_tests.sh 5` (Vars, Consts, Scoping) | PASS | `60/60 PASS` |
| `./run_tests.sh 14` (Params & Defaults) | PASS | `120/120 PASS` |
| `./run_tests.sh 22` / `23` / `31` | PASS | Group 22 `27/27`, Group 23 `16/16`, Group 31 `16/16` |
| `tests/spec_gap_contract/manifest.tsv` & `async_contract/manifest.tsv` | PASS | `spec_gap_contract`: `120/120` executable PASS (`2 BLOCKED` external HW); `async_contract`: `32/32 PASS` |
| `./bin/perf-scaling-test` (isolated) | PASS | Borrow NLL O(N), Include 128-module O(N), Arena throughput & reset RSS (`1712-1840 KB`) PASS across `-O0`, `-O2`, `-O3` |
| `./bin/vir-stdlib-check` & `./bin/vir-pass-check` | PASS | `stdlib.vri=296 modules.tsv=296 errors=0`; `vir-pass-check`: `0 errors across 5 gates` |
| `bash tests/test_lsp_saga_completion.sh` | PASS | `11/11 PASS` (`handshake 4/4`, `completion_contract 7/7`) on `vir-lsp 1.3.2` |

### Regression

All existing self-hosted compiler passes, memory contracts, async/port contracts, default/selector/generic/saga/typeIdentity closure suites, LSP daemon contracts, and performance scaling contracts passed with zero regressions after promoting `virc 2026.2.55`.

### Conformance

- `VIR-SPC-0005 §3.5`: Verified measured active bump-cursor reclamation (`ending - beginning <= 4096` over 4,096 iterations) across helper-only loops, entity/tuple loops, helper replacement, nested owned-graph promotion, scalar array stores, and `skip`/`break`/`out` exits without manual `arena:` wrapping or manual `free`.
- `VIRC-ISS-0133` AC #7 & #8: Verified fail-closed `E3007` rejection for wrong nominal enum defaults and wrong array element defaults, plus positive callable-field selector resolution.

## 8. Acceptance Criteria

Mapping 1:1 with `VIRC-ISS-0133`:

- [ ] AC #1: Mandatory canonical Typed HIR streaming — deferred to Epic 5 (`VIRC-ISS-0121`).
- [ ] AC #2: Complete historical checkbox-to-owner matrix closure — tracks remaining `VIRC-ISS-0121` & cross-target gates.
- [ ] AC #3: Generic angle-syntax rejection/migration closure — `generics.tsv 10/10` passes; migration audit/rollback tooling remains tracked.
- [ ] AC #4: `VIRC-ISS-0121` canonical binding/type identity & Typed MIR/mutation/complexity gates — deferred to Epic 5 (`VIRC-ISS-0121`).
- [ ] AC #5: Saga migration/formatter/LSP full compatibility — `saga.tsv 6/6` and LSP `11/11` pass; full migration-tool closure remains tracked.
- [x] AC #6: Boundary / async / port qualification — completed & closed under `VIRC-ISS-0105` (`virc 2026.2.54`, `VIRC-RPT-0138`).
- [x] AC #7: Defaults full nominal/structural typing (`Color = Shape.Circle`, `[int] = ["bad"]` rejected with `E3007`) — verified (`defaults.tsv 18/18` × `-O0..-O3`, Group 14 `120/120`).
- [x] AC #8: Selectors conformance including callable field (`SELECTOR-POS-006`) — verified (`selectors.tsv 12/12` × `-O0..-O3`).
- [x] AC #9: Lexical loop & helper reclamation with selective graph promotion and measured memory oracles (`LIFETIME-HELPER-001`, `LIFETIME-REPLACEMENT-001`, `memory_contract 150/150`) — verified across `-O0..-O3`.
- [ ] AC #10: Native `macos-arm64` `-O0..-O3`, generated sync, Stage 2/3 bit-exact fixed point, and version ledger verified for `2026.2.55`; non-native cross-target hardware matrix remains open.
- [ ] AC #11: Registered regressions pass for delivered phases; final implementation closure awaits `VIRC-ISS-0121` and remaining cross-target gates.

## 9. Known Limitations

- Loops performing raw pointer/memory mutations, FFI/extern/unknown calls, `ref`/`out` parameter mutations, indirect local callable invocations, global non-scalar writes, dict mutations, or non-scalar container element/field stores conservatively suppress automatic per-iteration reset to preserve memory soundness; explicit `arena:` blocks remain available for those low-level paths.
- Wasm (`MIR_MEM_PROMOTE` rejects with `E-WASM-UNSUPPORTED`) and RISC-V promotion paths remain outside native macOS ARM64 qualification.
- Canonical semantic-to-lowering Typed HIR (`VIRC-ISS-0121`) has not yet landed.

## 10. Remaining Work

- **Epic 5 (`VIRC-ISS-0121`)**: Canonical structural `TypeId` side-table and normalized per-function Typed HIR streaming before MIR.
- **Cross-target & migration tooling closure**: Complete Wasm/RISC-V promotion parity and remaining generic/Saga migration rollback tooling under `VIRC-ISS-0133`.

## 11. Conclusion

REQUIRES_FOLLOWUP

## 12. Related Papers

- `VIRC-ISS-0133`
- `VIRC-PLN-0113`
- `VIR-SPC-0005`
- `VIR-ISS-0022`
- `VIRC-ISS-0121`
- `VIRC-RPT-0138`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-10 | ACCEPTED (REQUIRES_FOLLOWUP): Verified `virc 2026.2.55` bit-exact self-host fixed point, transitive loop/helper auto-arena reclamation (`VIR-SPC-0005 §3.5`), default nominal/structural typing (`E3007`), and selector callable-field conformance across `-O0..-O3`, `memory_contract` (150/150), LSP (11/11), and `perf-scaling-test`. |
