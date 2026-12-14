---
id: "VIRC-RPT-0113"
type: "REPORT"
domain: "VIRC"
title: "Verification of selective FFI import alias binding, scope isolation, and parameter signature preservation"
status: "ACCEPTED"
created: "2026-11-18"
updated: "2026-11-18"
owners:
  - "compiler"
components:
  - "source-preprocessing"
  - "selective-import"
  - "import-alias"
  - "ffi"
  - "declaration-extraction"
related:
  issues:
    - "VIRC-ISS-0110"
  plans:
    - "VIRC-PLN-0094"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "alias"
  - "ffi"
  - "bind"
  - "verification"
---

# VIRC-RPT-0113 — Verification of selective FFI import alias binding, scope isolation, and parameter signature preservation

## 1. Executive Summary

`VIRC-ISS-0110` is fixed and verified on compiler version `2026.2.35` (`bin/virc`,
SHA-256 `116e5bbe31b081e05893f959d3c8b3bb3eb24a942da3123cbd02b991b6adf0fe`).
All six preserved cases in `docs/evidence/acceptance-2026-11-18/ffi-alias-review/alias-review-manifest.tsv`
now pass (`6/6 PASS`) across `-O0`, `-O1`, `-O2`, and `-O3` on `macos-arm64`,
`-S` assembly confirms real external `bl _exp` emission on `bindAlias.vri`,
five permanent regression cases (`FFI-018` through `FFI-022`) are registered in
`tests/spec_gap_contract/manifest.tsv` and exercised by `./run_tests.sh 15` and
`./run_tests.sh min`, and cross-target Linux `x86_64` and Linux `arm64` execution
of selective alias + local-shadow + semicolon-parameter + `@bind(c)` binaries
passed cleanly.

## 2. Source Issues

- `VIRC-ISS-0110`
- `STLB-ISS-0060`

## 3. Source Plans

- `VIRC-PLN-0094`

## 4. Implementation Summary

- Preserved contiguous leading `@...` attribute lines during selective extraction
  (`text_rewind_leading_attrs` in `compiler/src/main/import_expander.vri`), added
  `extern from <src> func <name>` header matching (`text_match_extern_func_header`),
  and tracked balanced parentheses across newlines for multi-line `extern` signatures
  (`text_find_single_decl_end`).
- Replaced wrapper generation in `text_rename_func_chunk_ex` with direct in-place
  declaration renaming plus compiler-internal `# @vir_ffi_link <new_name> <old_name>`
  emission for `extern`, `@bind(c)`, and `@bind(wasm)` declarations while preserving
  `@bind(asm)` / `@expose` attributes and full comma/semicolon/newline parameter lists.
- Added `# @vir_ffi_link` capture in `compiler/src/frontend/lexer/cursor.vri` and
  separated Vir lookup names from external linker names in
  `compiler/src/bootstrap/ffi_imports.vri`, updating emission boundaries in
  `macho.vri`, `elf.vri`, `lir_codegen_wasm.vri`, `mc_encoder_arm64.vri`,
  `mc_encoder_x86_64.vri`, and `mc_printer.vri`.
- Synchronized `compiler/generated/virc.vri`, bumped version to `2026.2.35` via
  `tools/bump_virc_version.py`, and rebuilt `bin/virc`.

## 5. Changes by Component

### `compiler/src/main/import_expander.vri`
- change: Updated `text_extract_func` and `text_rename_func_chunk_ex` with `text_rewind_leading_attrs`, `text_match_extern_func_header`, `text_find_single_decl_end`, `text_attr_is_foreign_bind`, `text_scan_chunk_attrs`, and direct `# @vir_ffi_link` emission (superseding `text_build_extern_alias_wrapper`).
- reason: Preserve `@bind(c)`/`@bind(wasm)` attributes, prevent bare `<old_name>` scope pollution (`[E2004]`), and avoid parameter-splitting loss (`[E3004]`).
- impact: Selective imports and aliases keep exact foreign ABI identity, local scope isolation, and all `,`/`;`/`\n` parameter signatures.

### `compiler/src/bootstrap/ffi_imports.vri` & `compiler/src/frontend/lexer/cursor.vri`
- change: Added `ffi_link_alias_*`, `ffi_import_link_name`, `ffi_import_link_name_for_cstr`, and `# @vir_ffi_link` parsing in `skip_comment` with reset in `lexer_new`.
- reason: Separate Vir AST/MIR/MC call names from external object/linker symbols.
- impact: Aliased FFI symbols do not collide with same-named consumer functions in Vir scope or Mach-O/ELF encoders.

### `compiler/src/backend/{macho,elf,mc_encoder_arm64,mc_encoder_x86_64}.vri`, `compiler/src/lower/lir_codegen_wasm.vri`, `compiler/src/ir/mc/mc_printer.vri`
- change: Emit external C/host symbol strings via `ffi_import_link_name` / `ffi_import_link_name_for_cstr`.
- reason: Ensure Mach-O dyld binds, ELF `.dynsym`, Wasm imports, PE thunks, and `-S` assembly emit original foreign symbols.
- impact: Object formats and assembly output link real foreign symbols.

## 6. Deviations from Plan

No material deviations from the approved plan.

## 7. Verification

### Tests & Audits

| Test / Gate | Command | Result | Evidence |
|---|---|---|---|
| Preserved audit manifest (`O0-O3`) | `for opt in -O0 -O1 -O2 -O3; do ./bin/vir-test --manifest docs/evidence/acceptance-2026-11-18/ffi-alias-review/alias-review-manifest.tsv --fixtures docs/evidence/acceptance-2026-11-18/ffi-alias-review --virc ./bin/virc --target macos-arm64 --opt-level "$opt"; done` | PASS | `6/6 PASS` (`0 FAIL`, `0 BLOCKED`) at every tier `-O0`, `-O1`, `-O2`, `-O3` |
| Assembly check (`bindAlias.vri`) | `./bin/virc docs/evidence/acceptance-2026-11-18/ffi-alias-review/bindAlias.vri -S -o ...` | PASS | Emits direct `bl _exp` call in `_main` |
| Group 15 FFI suite (`run_tests.sh`) | `./run_tests.sh 15` | PASS | `29/29 PASS` (7 direct + 22 manifest rows `FFI-001`..`FFI-022`) |
| `spec_gap_contract` FFI tiers (`O0-O3`) | `./bin/vir-test --manifest tests/spec_gap_contract/manifest.tsv --fixtures tests/spec_gap_contract --virc ./bin/virc --target macos-arm64 --filter '\| FFI $- @0!3 \|' --opt-level ...` | PASS on `O1-O3`; `21/22` on `O0` | `FFI-013`..`FFI-022` `10/10 PASS` at `-O0..-O3`; pre-existing `FFI-008` fails at `-O0` only (passes `-O1..-O3`) |
| Group 3 module suite | `./run_tests.sh 3` | PASS | `102/102 PASS` |
| Core repository suite (`min`) | `./run_tests.sh min` | PASS | `1090/1090 PASS` across 31 groups (exit 0) |
| Cross-target Linux `x86_64` & `arm64` runtime | `./bin/virc ... --target linux-x86_64 -O2` via `tools/vir_linux_x86_runner.sh` and `--target linux-arm64 -O2` via `ssh quizzman` | PASS | Both executed cleanly with stdout `8\n2\n1001\n42` (exit 0) |
| Architecture, naming, tensor negative, syntax, version gates | `./bin/vir-pass-check compiler/generated/virc.vri`, `bash tests/test_registry_naming_gate.sh`, `bash tests/test_tensor_negative.sh`, `perl tools/check_noncanonical_vir_syntax.pl ...`, `python3 tools/sync_virc.py --check`, `python3 tests/test_virc_version_policy.py` | PASS | All passed (5/5 arch gates, 62 registry files, 6/6 tensor negative, 15 canonical syntax files, `virc 2026.2.35`) |

### Regression Registration (`VIRC-ISS-0110`)

- Issue: `VIRC-ISS-0110`
- Registration manifest: `tests/spec_gap_contract/manifest.tsv` (invoked by `./run_tests.sh 15`, `./run_tests.sh min`, `./run_tests.sh full`)
- Registered cases:
  - `FFI-018` (`tests/spec_gap_contract/ffi_collision/ffi_bind_alias_e2e.vri`) — `run` `2\n3`: PASS
  - `FFI-019` (`tests/spec_gap_contract/ffi_collision/ffi_alias_shadow_e2e.vri`) — `run` `2\n1001`: PASS
  - `FFI-020` (`tests/spec_gap_contract/ffi_collision/ffi_alias_semicolon_e2e.vri`) — `run` `8\n16`: PASS
  - `FFI-021` (`tests/spec_gap_contract/ffi_collision/ffi_alias_unimported_negative.vri`) — `compile_fail` (`E2002`): PASS
  - `FFI-022` (`tests/spec_gap_contract/ffi_collision/ffi_bind_shadow_e2e.vri`) — `run` `2\n1001`: PASS

## 8. Acceptance Criteria

- [x] **AC1 — Binding identity:** `@bind(c)` selective imports and `as` aliases keep external binding identity (`ALIAS-BIND-RUNTIME` prints `2`, `virc -S` emits `bl _exp`, `FFI-018` & `FFI-022` PASS).
- [x] **AC2 — Local scope:** `ALIAS-ORIGINAL-COLLISION` prints `2\n1001`; `FFI-019` & `FFI-022` PASS; unimported original symbol check `FFI-021` fails with `[E2002]`.
- [x] **AC3 — Parameters:** `ALIAS-SEMICOLON-PARAMETERS` prints `8`, and `FFI-020` covers `;` and newline multi-line signatures (`8\n16`).
- [x] **AC4 — Controls and optimization:** All 6 preserved cases in `alias-review-manifest.tsv` pass at `-O0`, `-O1`, `-O2`, `-O3` on `macos-arm64`; Linux `x86_64` and Linux `arm64` cross-target probe also passes.
- [x] **AC5 — Permanent registration:** `FFI-018`..`FFI-022` registered in `tests/spec_gap_contract/manifest.tsv` and passing via `./run_tests.sh 15` and `./run_tests.sh min`.
- [x] **AC6 — Regression boundaries:** `FFI-013`..`FFI-017`, namespace/direct controls, `./run_tests.sh 3`, `test_registry_naming_gate.sh`, and `test_tensor_negative.sh` all pass; pre-existing `FFI-008` `-O0` failure recorded separately.
- [x] **AC7 — Compiler completion:** Version bumped to `2026.2.35`, generated bundle synchronized, `bin/virc` rebuilt (`bin/virc --version` verified), and VPS validation passes cleanly.

## 9. Known Limitations

- Pre-existing `FFI-008` failure at `-O0` remains outside `VIRC-ISS-0110` scope (passes at `-O1`, `-O2`, `-O3`).
- Windows ABI rejects `@bind(c)` with `[E3104]` per `FFI-012`.
- Shipped `bin/virc.exe` was not cross-rebuilt in this session; host macOS `bin/virc` (`2026.2.35`) is updated and verified.

## 10. Remaining Work

None for `VIRC-ISS-0110`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0110`
- `VIRC-PLN-0094`
- `STLB-ISS-0060`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-18 | Initial verification report; all ACs satisfied and verified on virc 2026.2.35 |
