---
id: "VIRC-PLN-0161"
type: "PLAN"
domain: "VIRC"
title: "Implement Buffer &Buffer borrows, string singleton and enum return inference, selective-import ambiguity E3052, inline module linking, v2 test alignment, and virc.vri bundle sync"
status: "COMPLETED"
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
  issues:
    - "VIRC-ISS-0182"
  plans: []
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

# VIRC-PLN-0161 — Implement Buffer &Buffer borrows, string singleton and enum return inference, selective-import ambiguity E3052, inline module linking, v2 test alignment, and virc.vri bundle sync

## 1. Objective

Resolve all 7 items tracked in `VIRC-ISS-0182` in `virc 2026.2.104`.

## 2. Source Issues

- `VIRC-ISS-0182`

## 3. Scope

### In Scope
- `stdlib/vir/mem/buffer.vri`: Change read-only `Buffer` functions & `BufferNamespace` methods to borrow `b: &Buffer`.
- `compiler/src/semantic/names/context.vri` & `walk.vri`: Track selective-import ambiguity (`g_sel_imp_ambig`, `selective_import_is_ambiguous`) and link main-file inline non-imported modules (`module_link_inline_if_root`).
- `compiler/src/semantic/typecheck/walk_method.vri`: Support `include`d module singletons and `SymbolKind.Type` shadowing in `pass6_try_resolve_module_singleton`; emit `E3052` when `selective_import_is_ambiguous` is set.
- `compiler/src/semantic/typecheck/eval.vri` & `type_str.vri`: Return `TypeKind.Enum` for enum-returning methods and resolve module-singleton receivers in `pass6_get_receiver_entity_name`.
- `tests/test_rt_strcmp_out_in_loop.vri`, `tests/test_adv_039_streq.vri`, `tests/vri/test_adv_039_streq.vri`: Align legacy v1 expectations to strict v2.0 types & `bool` printing.
- `compiler/src/main/driver/config.vri` & `compiler/generated/virc.vri`: Bump version to `2026.2.104` and synchronize `virc.vri` bundle.

### Out of Scope
- Windows-specific FFI/NUL-string investigations (tracked after Linux & macOS reach green).

## 4. Current Architecture

See `VIRC-ISS-0182` §§1–6.

## 5. Proposed Architecture

Surgical fixes inside Pass 3 (`names/`), Pass 6 (`typecheck/`), and `stdlib/vir/mem/buffer.vri`, preserving strict `import` isolation while supporting inline single-file modules and `include string` namespace singletons.

## 6. Design Decisions

### Decision 1 — Track selective-import ambiguity explicitly rather than rejecting at import time
**Decision:** Mark conflicting `selective_import_register` entries as ambiguous (`g_sel_imp_ambig[row] = 1`) and report `E3052` on UFCS call sites in `walk_method.vri`.
**Rationale:** Matches `generic_receiver_ambiguous_rejected.vri` contract (`EXPECT_DIAGNOSTIC: E3052`, `EXPECT_DIAGNOSTIC_LINE: 15`) without breaking idempotent re-imports of the same canonical target.

## 7. Implementation Plan

### Phase 1 — Apply all edits, sync `virc.vri`, bootstrap `2026.2.104`, and verify `G5`/`G11`/`G12`/`G13`
- expected result: 100% PASS on `G5`, `G11`, `G12`, `G13`, and 3-stage bit-exact self-host bootstrap.

## 8. Compatibility

Fully backward-compatible with Vir v2.0 specification.

## 9. Migration

None.

## 10. Validation Plan

- 3-stage bit-exact self-host bootstrap (`virc 2026.2.104`).
- `vm.vri` `-O0..-O3` -> `1679159690`.
- `python3 tools/check_pass_architecture.py` & `bash tests/test_no_raw_struct_offsets.sh`.
- `./run_tests.sh 5`, `./run_tests.sh 11`, `./run_tests.sh 12`, `./run_tests.sh 13` -> all 100% PASS!

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| `module_link_inline_if_root` accidentally leaking imported module | Low | Medium | Gate strictly on `module_is_imported == 0`, `is_module_namespace == 0`, and `file_id == 0` non-restricted span. |

## 12. Rollback Strategy

Revert the dedicated commit for `VIRC-ISS-0182`.

## 13. Exit Criteria

- [x] 3-stage bit-exact bootstrap passes on macOS ARM64 (`2026.2.104`);
- [x] `G5`, `G11`, `G12`, `G13` all pass 100% on macOS ARM64;
- [x] `VIRC-RPT-0191` accepted and `VIRC-ISS-0182` closed in 1 dedicated commit.

## 14. Related Papers

- `VIRC-ISS-0182`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Approved plan for `VIRC-ISS-0182`. |
| 2026-12-21 | Linked VIRC-RPT-0191 |
