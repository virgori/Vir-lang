---
id: "VIRC-PLN-0094"
type: "PLAN"
domain: "VIRC"
title: "Selective FFI import aliases preserve binding identity, scope isolation, and multiline parameter signatures"
status: "COMPLETED"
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
  plans: []
  reports:
    - "VIRC-RPT-0113"
supersedes: null
superseded_by: null
tags:
  - "alias"
  - "ffi"
  - "bind"
  - "selective-import"
---

# VIRC-PLN-0094 — Selective FFI import aliases preserve binding identity, scope isolation, and multiline parameter signatures

## 1. Objective

Eliminate silent miscompilation (`E0`/wrong-target stubs), consumer symbol
collisions (`[E2004]`), and argument-forwarding drops (`[E3004]`) when
selectively importing or aliasing foreign FFI declarations (`@bind(c)`,
`@bind(wasm)`, `extern func`, `extern from ... func`) across Vir modules.

## 2. Source Issues

- `VIRC-ISS-0110` — Selective FFI import aliases lose binding identity and corrupt scope and parameter forwarding
- `STLB-ISS-0060` — Downstream review provenance

## 3. Scope

### In Scope

- Preserving immediately preceding `@...` attributes (including `@bind(c)`,
  `@bind(wasm)`, `@bind(asm)`, `@expose`) and supporting `extern from <src> func`
  plus multi-line parenthesized signatures in `text_extract_func` (`import_expander.vri`).
- Rewriting aliased foreign declarations cleanly without exposing the unimported
  original Vir identifier in consumer scope, preserving `;`, `,`, and `\n`
  parameter lists verbatim.
- Separating a foreign symbol's Vir-side lookup identifier from its C/foreign
  linker symbol name via compiler-internal `# @vir_ffi_link <vir_name> <link_name>`
  tracking and object/assembly writer boundaries (`ffi_imports.vri`, lexer,
  Mach-O/ELF/Wasm writers, PE stub lookup, and MC assembly printer).
- Registering permanent positive and negative regression coverage executed by
  `./run_tests.sh`.

### Out of Scope

- Changing Vir language syntax specifications (`VIR-SPC-0006`, `VIR-SPC-0017`).
- Modifying `STLB-ISS-0060` math library implementations or `docs/evidence/acceptance-2026-11-18/ffi-alias-review/`.
- Fixing pre-existing `FFI-008` `-O0` ABI failure outside selective-import scope.

## 4. Current Architecture

1. `text_extract_func` (`compiler/src/main/import_expander.vri`) begins slicing at
   `func ` / `extern func `, discarding leading attribute lines such as `@bind(c)`
   and stopping single-line `extern` extraction at the first newline.
2. `text_rename_func_chunk_ex` only delegates chunks starting with `extern` (`cd[0] == 'e'`)
   to `text_build_extern_alias_wrapper` and rejects chunks starting with `@` (`cd[0] != 'f'`),
   leaving `@bind(c) func <old>` un-renamed in consumer scope while leaving `<new>` undefined
   or returning an empty body.
3. `text_build_extern_alias_wrapper` injects bare `extern func <old>(...)` into `module root`
   (causing `[E2004]` duplicate symbol collisions with local consumer definitions and leaking
   `<old>` into consumer scope) and splits forwarding parameters solely on ASCII `44` (`,`),
   truncating semicolon- or newline-delimited signatures and causing `[E3004]`.

## 5. Proposed Architecture

1. Extract leading contiguous `@...` attribute lines along with matched declarations in
   `text_extract_func`, and handle `extern from <src> func <name>` plus balanced
   parentheses across newlines in `extern` headers.
2. In `text_rename_func_chunk_ex`, scan leading attributes to identify bodyless foreign
   bindings (`@bind(c)`, `@bind(wasm)`, `extern ... func`), rename `<old>` to `<new>`
   directly in the declaration header (preserving parameter lists verbatim across `,`, `;`,
   and `\n`), and prepend compiler-internal `# @vir_ffi_link <new> <old>`.
3. Parse `# @vir_ffi_link <vir_name> <link_name>` in `lexer/cursor.vri` into
   `ffi_imports.vri`, storing `vir_name` as the Vir/semantic/MC identifier while exposing
   `ffi_import_link_name` / `ffi_import_link_name_for_cstr` at the external object/assembly
   output boundaries (`macho.vri`, `elf.vri`, `lir_codegen_wasm.vri`, `mc_encoder_*`,
   `mc_printer.vri`).

## 6. Design Decisions

### Decision 1 — Direct declaration renaming + `# @vir_ffi_link` instead of forwarding wrappers

**Decision:** Rename the foreign declaration directly to `<alias>` with `# @vir_ffi_link <alias> <orig>` rather than generating a wrapper `func <alias>(...): out <orig>(...) end.`.

**Rationale:**
- Prevents `<orig>` from entering consumer Vir symbol tables (fixing both `[E2004]` local collision and unimported-symbol leakage).
- Eliminates Mach-O / PE / ELF symbol collision between a consumer's local Vir `func exp` and the dynamic linker import `_exp`.
- Preserves comma, semicolon, and newline parameter lists verbatim without re-parsing argument names.

**Alternatives considered:** Emitting a wrapper calling a hidden mangled extern plus patching `mc_encoder` local-vs-FFI symbol resolution; rejected because keeping separate wrapper overhead and re-synthesizing parameter lists across `,`/`;`/`\n`/modes duplicates parser work and leaves Mach-O function-vs-stub collisions harder to reason about.

**Trade-offs:** Adds a tiny internal comment pragma (`# @vir_ffi_link`) following the existing `# @vir_source` convention; does not alter user-visible Vir syntax.

## 7. Implementation Plan

### Phase 1 — Registry and frontend link-name plumbing
- files/modules: `compiler/src/bootstrap/ffi_imports.vri`, `compiler/src/frontend/lexer/cursor.vri`
- changes: Track `g_ffi_import_link_names` and `ffi_link_alias_*` lookups; parse `# @vir_ffi_link` pragmas in `skip_comment` and reset alias map in `lexer_new`.
- expected result: FFI registrations map `<alias>` to foreign C linker name `<orig>`.

### Phase 2 — Import extraction & renaming fixes
- files/modules: `compiler/src/main/import_expander.vri`
- changes: Rewind extraction start to attached `@...` attribute lines, recognize `extern from ... func` and multi-line `extern` parameter signatures, and rename foreign headers directly with `# @vir_ffi_link`.
- expected result: `@bind(c)`, `@bind(wasm)`, and semicolon/newline `extern` aliases preserve identity and consumer scope isolation.

### Phase 3 — Emitter boundary updates
- files/modules: `compiler/src/backend/macho.vri`, `compiler/src/backend/elf.vri`, `compiler/src/lower/lir_codegen_wasm.vri`, `compiler/src/backend/mc_encoder_arm64.vri`, `compiler/src/backend/mc_encoder_x86_64.vri`, `compiler/src/ir/mc/mc_printer.vri`
- changes: Emit `ffi_import_link_name` / `ffi_import_link_name_for_cstr` at external symbol emission points while keeping internal MC symbol lookups on `ffi_import_name`.
- expected result: Object writers and `-S` assembly emit `_exp`/`exp` cleanly even when local Vir `func exp` exists.

### Phase 4 — Tests, versioning, and governance
- files/modules: `tests/spec_gap_contract/ffi_collision/*`, `tests/spec_gap_contract/manifest.tsv`, `compiler/version.json`, `compiler/generated/virc.vri`, `bin/virc`
- changes: Add `FFI-018`..`FFI-022`, bump version to `2026.2.35`, sync bundle, rebuild `bin/virc`, and validate.

## 8. Compatibility

- Source compatibility: Preserves all existing valid syntax; no SPEC changes.
- ABI: Unchanged C/Mach-O/ELF/PE/Wasm calling conventions; fixes missing external FFI symbol binding.
- LSP/IDE: Existing `g_ideImportOrigins` recording runs before chunk renaming and remains intact.

## 9. Migration

No migration required.

## 10. Validation Plan

- Preserved audit manifest `alias-review-manifest.tsv` across `-O0`, `-O1`, `-O2`, `-O3`.
- Assembly check (`virc -S`) verifying real C `_exp` call on `bindAlias.vri`.
- Contract & repository suites: `./run_tests.sh 15`, `./run_tests.sh 3`, `./run_tests.sh min`, `test_registry_naming_gate.sh`, `test_tensor_negative.sh`, cross-target Linux `x86_64` and `arm64` execution.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| `ffi_import_reset()` clearing alias table before `ast_to_mir` reads it | Medium | High | Keep `ffi_link_alias_reset()` decoupled in `lexer_new` |
| Packed short string read on pragma matching | Low | Medium | Use `fat_str_eq_span` in `lex_try_capture_ffi_link` |
| Breaking existing non-foreign `@bind(asm)` or `@expose` renames | Low | High | Gate `# @vir_ffi_link` strictly on `extern` and `@bind(c|wasm)` |

## 12. Rollback Strategy

Revert the compiler source diffs (`ffi_imports.vri`, `cursor.vri`, `import_expander.vri`, backend emitter boundary one-liners), re-run `tools/sync_virc.py`, and rebuild `bin/virc`.

## 13. Exit Criteria

- [x] implementation completed;
- [x] test suite passes;
- [x] acceptance criteria satisfied;
- [x] report generated;
- [x] linked issues moved to VERIFYING/RESOLVED/CLOSED.

## 14. Related Papers

- `VIRC-ISS-0110`
- `VIRC-RPT-0113`
- `STLB-ISS-0060`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-18 | Initial plan created and completed alongside VIRC-ISS-0110 implementation |
