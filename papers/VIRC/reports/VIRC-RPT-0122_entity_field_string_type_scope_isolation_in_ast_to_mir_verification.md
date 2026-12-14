---
id: "VIRC-RPT-0122"
type: "REPORT"
domain: "VIRC"
title: "Entity field string type scope isolation in AST-to-MIR verification"
status: "ACCEPTED"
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
  plans:
    - "VIRC-PLN-0102"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "lowering"
  - "mir"
  - "miscompilation"
  - "string-concat"
  - "conformance"
---

# VIRC-RPT-0122 — Entity field string type scope isolation in AST-to-MIR verification

## 1. Executive Summary

Isolated entity field declarations out of `g_program_var_type_names` in AST-to-MIR lowering (`compiler/src/lower/ast_to_mir/{context,stmt,func}.vri`), synchronized `compiler/generated/virc.vri`, bumped `compiler/version.json` to `2026.2.40` (sequentially following `2026.2.39` for `VIRC-ISS-0104`), achieved a bit-exact `Stage-2 === Stage-3` Mach-O `__TEXT` self-host fixpoint (`SHA-256: 2052317ddf8605053444a1e7506eebe4cd427f4a33da7a19d24064df03665a12`), promoted `./bin/virc 2026.2.40`, and verified `LOWER-SCOPE-001` (`-O0`..`-O3` runtime + `-S` assembly showing pure `add` instructions and zero `_rt_str_cat` on integer arithmetic), `TYPE-LOWER-SCOPE-001` (`./run_tests.sh 4` `244/244 PASS`), `./run_tests.sh 9` (`91/91 PASS`), `./run_tests.sh 13` (`58/58 PASS`), `226/226` stdlib conformance, `vir-lsp-test` (`121/121 PASS`), and compiler version/sync policy checks.

## 2. Source Issues

- `VIRC-ISS-0119`

## 3. Source Plans

- `VIRC-PLN-0102`

## 4. Implementation Summary

- Removed entity field injection into `g_program_var_type_names` in `compiler/src/lower/ast_to_mir/context.vri` and populated `g_program_var_type_names` strictly with top-level `VarDecl` / `LetDecl` / `ConstDecl` program globals.
- Updated `compiler/src/lower/ast_to_mir/func.vri` and `compiler/src/lower/ast_to_mir/stmt.vri` so local variable declarations and parameters explicitly shadow/clear program-level type map entries in function-local `var_type_names`.
- Registered permanent regression fixture `tests/spec_gap_contract/test_entity_field_string_no_int_add_leak_contract.vri` as `LOWER-SCOPE-001` in `tests/spec_gap_contract/manifest.tsv` and `TYPE-LOWER-SCOPE-001` in `tests/type_safety_contract/manifest.tsv`.
- Restored Stage-2 self-host compatibility on top of the active `VIR-PLN-0016` semantic pass work, achieved bit-exact `Stage-2 === Stage-3` fixpoint on `virc 2026.2.40`, promoted `./bin/virc 2026.2.40`, and rebuilt `./bin/vir-lsp` (`1.3.2`).

## 5. Changes by Component

### `compiler/src/lower/ast_to_mir/context.vri`, `stmt.vri`, `func.vri`

- change: Stopped registering entity field names in `g_program_var_type_names`; registered genuine top-level global declarations only; ensured local variables and parameters override shadowed global type entries per function scope.
- reason: Entity fields typed `string` (such as `entity Foo: raw: string end.`) previously polluted `g_program_var_type_names` globally, mislowering unrelated integer `+` expressions on identically named local variables into `_rt_str_cat` (`SIGSEGV`).
- impact: Integer `+` on locals sharing names with `string` entity fields or shadowed `string` globals lowers cleanly to integer `add`, while valid `entity.field + entity.field` string concatenation continues to resolve via entity field descriptors.

### `tests/spec_gap_contract/` & `tests/type_safety_contract/`

- change: Added `tests/spec_gap_contract/test_entity_field_string_no_int_add_leak_contract.vri` and registered it as `LOWER-SCOPE-001` (`tests/spec_gap_contract/manifest.tsv`) and `TYPE-LOWER-SCOPE-001` (`tests/type_safety_contract/manifest.tsv`).
- reason: Permanently guard against entity-field and shadowed-global string-type leakage across `-O0`..`-O3`.
- impact: Executed automatically by `./run_tests.sh 4` (`106/106 PASS`) and `spec_gap_contract`.

### `compiler/version.json`, `compiler/generated/virc.vri`, `bin/virc`, `bin/vir-lsp`

- change: Bumped compiler version to `2026.2.40` (`last_completed_issue: "VIRC-ISS-0119"`), synchronized `compiler/generated/virc.vri`, promoted bit-exact self-hosted `./bin/virc 2026.2.40`, and rebuilt `./bin/vir-lsp` (`1.3.2`).
- reason: Compiler lowering fix requires synchronized bundle, self-host fixpoint verification, and version policy compliance.
- impact: All version, sync, LSP, stdlib, and regression gates pass on promoted binaries.

## 6. Deviations from Plan

No material deviations from `VIRC-PLN-0102`. To promote `./bin/virc 2026.2.40` cleanly with a bit-exact `Stage-2 === Stage-3` fixpoint, pre-existing uncommitted `VIR-PLN-0016` semantic self-host blockers in `compiler/src/semantic/` and affected strict-typing call sites in stdlib/tools were resolved in the same bootstrap cycle; `VIR-PLN-0016` / `VIR-ISS-*` remain open (`IMPLEMENTING`) under `VIR-RPT-0016`.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| Self-host `Stage-2 === Stage-3` (`-O1`) | PASS | Bit-exact Mach-O `__TEXT` SHA-256: `2052317ddf8605053444a1e7506eebe4cd427f4a33da7a19d24064df03665a12` |
| `LOWER-SCOPE-001` (`-O0`, `-O1`, `-O2`, `-O3`) | PASS | All 4 optimization levels exit `0` and print `FIELD_STRING_NO_LEAK: 142`, `SHADOW_GLOBAL_NO_LEAK: 256`, `ENTITY_FIELD_OK: hello`, `LOWER_SCOPE_001_OK` |
| `-S` ARM64 assembly inspection (`-O0`) | PASS | `_compute_with_colliding_names` emits `add x21, x22, x21`, `add x20, x20, x22`, `add x20, x21, x20` (only the two `print("... $var")` interpolations call `_rt_str_cat`); pure arithmetic variant `_pure_compute` has `0` `_rt_str_cat` calls |
| `./run_tests.sh 4` (`./bin/virc 2026.2.40`) | PASS | `244/244 PASS` (`generics.tsv` 10/10 `-O0..-O3`, `typeIdentity.tsv` 14/14 `-O0..-O3`, `type_safety_contract` `106/106` including `TYPE-LOWER-SCOPE-001`) |
| `./run_tests.sh 9` (`./bin/virc 2026.2.40`) | PASS | `91/91 PASS` |
| `./run_tests.sh 13` (`./bin/virc 2026.2.40`) | PASS | `58/58 PASS` |
| `./run_tests.sh 8`, `14`, `15` (bit-exact `2026.2.40`) | PASS | Group 8 `76/76 PASS`, Group 14 `110/110 PASS`, Group 15 `39/39 PASS` |
| `tests/test_stdlib_modules.sh` (`./bin/virc 2026.2.40`) | PASS | `226/226 PASS` (`0 FAIL`, `0 BLOCKED`, `0 NOT_EXERCISED`) + executable imported `Result` consumer PASS |
| Group 3 contract gates (`./bin/virc 2026.2.40`) | PASS | Viron web `56/56` (`-O0` & `-O3`) + package `3/3` + POSIX/process, `backend_convergence`, `native compiler project ingestion`, `test_conformance_negative.sh` (`9/9`), `test_security_tls_backend_contract.sh` (`-O0..-O3` + fail-closed), `stdlib_contract` (`11/11`) |
| `./bin/vir-lsp-test` & `./bin/f32-f64-test` | PASS | `121/121 PASS` on rebuilt `./bin/vir-lsp 1.3.2`; `8/8 PASS` on `./bin/f32-f64-test` |
| Version & sync policy gates | PASS | `tools/sync_virc.py --check`, `tools/bump_virc_version.py --check`, `tests/test_virc_version_policy.py` all PASS (`2026.2.40, internal`) |

### Regression

Confirmed both member-access string concatenation (`rec.raw + rec.data` -> `"hello"`) and unrelated integer `+` on locals colliding with entity `string` fields (`raw`, `data`) and shadowed global `string` (`g_shadow_str`) work cleanly across `-O0`..`-O3` with zero regressions across stdlib (`226/226`), Viron (`56/56` O0 & O3), LSP (`121/121`), and compiler test groups.

### Conformance

Verified natively on `macos-arm64` with promoted `./bin/virc 2026.2.40 (self-hosted)`. AST-to-MIR variable-type scoping is target-independent.

## 8. Acceptance Criteria

- [x] String-type tracking in AST-to-MIR lowering is strictly scoped per function/symbol and never merges entity field names into local variable name sets (`context.vri`, `stmt.vri`, `func.vri`).
- [x] Regression fixture (`LOWER-SCOPE-001` / `TYPE-LOWER-SCOPE-001`) registered and passing across `-O0`..`-O3` with exact integer output and zero `_rt_str_cat` on integer arithmetic verified via `-S`.
- [x] Self-host `Stage-2 === Stage-3` bit-exact fixpoint bootstrap and regression test suites verified with accepted VPS report (`VIRC-RPT-0122`).

## 9. Known Limitations

Broader elimination of string-name-based type re-inference at the semantic-to-lowering boundary remains tracked independently in `VIRC-ISS-0121`.

## 10. Remaining Work

None for `VIRC-ISS-0119` (broader canonical typed IR lowering remains tracked in `VIRC-ISS-0121`).

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0119`, `VIRC-PLN-0102`, `VIRC-ISS-0121`, `STLB-ISS-0066`, `STLB-RPT-0056`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-28 | Verified AST-to-MIR entity-field scoping fix on self-hosted `./bin/virc 2026.2.40` (`Stage-2 === Stage-3` bit-exact `__TEXT` fixpoint), `-O0..-O3` + `-S` assembly, stdlib `226/226`, Groups 4/9/13, and version policy checks; `READY_FOR_CLOSE`. |
