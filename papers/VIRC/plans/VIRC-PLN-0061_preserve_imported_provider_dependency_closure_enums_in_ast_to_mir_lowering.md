---
id: "VIRC-PLN-0061"
type: "PLAN"
domain: "VIRC"
title: "Preserve imported provider dependency closure enums in AST-to-MIR lowering"
status: "COMPLETED"
created: "2026-10-17"
updated: "2026-10-17"
owners:
  - "compiler"
components:
  - "module-loader"
  - "ast-to-mir"
  - "enum-lowering"
related:
  issues:
    - "VIRC-ISS-0078"
  plans: []
  reports:
    - "VIRC-RPT-0079"
supersedes: null
superseded_by: null
tags:
  - "selective-import"
  - "dependency-closure"
  - "enum"
  - "lowering"
  - "result"
---

# VIRC-PLN-0061 — Preserve imported provider dependency closure enums in AST-to-MIR lowering

## 1. Objective

Resolve VIRC-ISS-0078 by ensuring that imported provider dependency closures fully expand transitive module dependencies (including enums, constants, and functions required by provider bodies during lowering) and replacing unstructured internal lowering lookup crashes with structured, fail-closed diagnostics.

## 2. Source Issues

- VIRC-ISS-0078 — Imported Result consumers fail lowering on allocator Platform enum

## 3. Scope

### In Scope

- Preprocessor expansion loop in `compiler/src/main/driver/pipeline/step_frontend.vri` to iteratively expand alternating include/import chains until fixed point.
- Structured fail-closed diagnostic with source location at `compiler/src/lower/ast_to_mir/expr.vri` for unresolved symbol or enum field access.
- Verification that selective-import consumer of provider including `vec` (allocator/syscall closure) compiles, links, and executes successfully.
- Verification that include-based controls continue to pass identically.
- Focused negative test verifying private symbols in transitive closures do not leak into consumer scope.
- Synchronization of canonical compiler sources and generated bundle (`python3 tools/sync_virc.py`).
- Single internal compiler version bump to `2026.2.15`.
- Verification of self-hosted stage2 == stage3 fixed point.

### Out of Scope

- Changes to whole-module namespace isolation or single-form dependency rules (VIRC-ISS-0065).
- Windows bootstrap FFI classification (VIRC-ISS-0075 / 0080).
- PE/COFF backend modularization (VIRC-ISS-0076).
- Payload enum UFCS compatibility (VIRC-ISS-0077).
- Indentation vs separator declaration groups (VIRC-ISS-0074).

## 4. Current Architecture

Frontend preprocessing in `compiler/src/main/driver/pipeline/step_frontend.vri` executes a fixed three-step pipeline:
1. `source_fat = expand_includes_text(source_fat)`
2. `source_fat = expand_imports_text(source_fat)`
3. `source_fat = expand_includes_text(source_fat)`

When a consumer selectively imports a provider (e.g. `import foo from provider`), step 2 inlines `provider.vri`. If `provider.vri` contains `include vec`, step 3 expands `include vec` -> `include alloc`. In `alloc.vri`, there is an import statement:
`import sys_mmap, sys_munmap, sys_platform, sys_exit, Platform, PROT_READ, PROT_WRITE, MAP_PRIVATE, MAP_ANONYMOUS from syscall`
Because preprocessing halts after step 3, `syscall.vri` is never loaded or expanded.
Semantic Pass 1 records the imported symbol names from the unexpanded `ImportStmt`, allowing semantic analysis passes 1–10 to succeed.
However, AST-to-MIR lowering in `compiler/src/lower/ast_to_mir/expr.vri` requires enum definitions to be present in the AST to build `g_enum_hash` and evaluate qualified variants such as `Platform.Linux_ARM64`. Because `enum Platform` was never parsed into the AST, `enum_index_from_type_name("Platform")` returns -1, and lowering crashes at `expr.vri:514` with:
```text
virc: error: unresolved symbol or enum: base=Platform field=Linux_ARM64
```
The failure is emitted as raw text to stdout/stderr followed by `sys_exit(1)`.

## 5. Proposed Architecture

1. **Iterative Preprocessing Fixed-Point Loop**:
   Replace the rigid 3-step sequence in `step_frontend.vri` with a bounded convergence loop that alternates `expand_includes_text` and `expand_imports_text` until `fat_str_len(source_fat)` stabilizes (fixed point) or reaches a safety iteration bound (e.g., 16 iterations). This ensures any depth of alternating `include` -> `import` -> `include` -> `import` dependency chain is fully expanded before tokenization.

2. **Structured Lowering Diagnostics**:
   In `compiler/src/lower/ast_to_mir/expr.vri`, replace the raw `print_str(...) ; sys_exit(1)` fallback with a structured diagnostic (`compilerFailure("E2002", ...) ; compilerAbort()`) recording the offending identifier and exact source line/column.

3. **Symbol Isolation Preservation**:
   Transitive modules expanded inside provider scopes remain subject to `import_visibility` boundaries, preventing un-exported private symbols from leaking into the consumer scope.

## 6. Design Decisions

### Decision 1: Fixed-point preprocessing loop vs single monolithic parser-level module loader
**Decision:** Keep text-level include/import expansion in frontend Step 0, using a bounded convergence loop until no further expansion occurs.
**Rationale:** The self-hosted compiler frontend relies heavily on text-level physical splicing (`# @vir_mod_start`, `# @vir_source`, `# @vir_mod_end`) to construct the single-translation-unit AST. Splicing until convergence requires minimal architectural disruption while completely solving the multi-tier dependency closure problem.
**Alternatives considered:** Rewriting module resolution into the parser/AST directly. Rejected as high-risk and disproportionate for internal patch scope.

### Decision 2: Diagnostic code selection
**Decision:** Use `E2002` (Undefined function or symbol) with descriptive text and source location when AST-to-MIR lowering encounters an unresolved base identifier or enum in field access.
**Rationale:** Conforms with standard diagnostic conventions and enables IDE/JSON diagnostic consumers to pinpoint the exact source location.

## 7. Implementation Plan

### Phase 1 — Diagnostic & Convergence Implementation
- Update `compiler/src/lower/ast_to_mir/expr.vri`: replace raw prints with `compilerFailure` and located error message.
- Update `compiler/src/main/driver/pipeline/step_frontend.vri`: replace 3-step preprocessing with bounded iterative fixed-point loop.

### Phase 2 — Testing & Verification
- Test minimal reproduction fixture (`tests/strict_v2/result_import_lowering_platform_enum_repro.vri` or dedicated provider fixture) to confirm successful compilation and execution.
- Create negative test to verify private provider dependency symbols are rejected with appropriate error.
- Run Group 3 module tests, stdlib tests, and `./run_tests.sh min`.

### Phase 3 — Bootstrap & Versioning
- Sync canonical sources: `python3 tools/sync_virc.py`.
- Bootstrap Stage 2 -> Stage 3 -> `cmp` fixed point.
- Bump compiler version to `2026.2.15` via `python3 tools/bump_virc_version.py --bump-internal VIRC-ISS-0078 --official-baseline 2026.2`.
- Complete verification report and close VIRC-ISS-0078.

## 8. Compatibility

- Full backwards compatibility with all existing Vir syntax and module dependencies.
- No ABI changes.
- Preserves single-form dependency enforcement (VIRC-ISS-0065).

## 9. Migration

No migration required.

## 10. Validation Plan

- `./bin/virc tests/strict_v2/result_import_lowering_platform_enum_repro.vri -o /tmp/repro && /tmp/repro` exits 0.
- Minimal transitive provider fixture compiles, links, runs, and exits 0.
- Private symbol leak negative test fails compilation as expected.
- Stage 2 == Stage 3 fixed point binary comparison.
- Full regression `./run_tests.sh min` (target 100% PASS).

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Preprocessing loop non-termination on circular dependencies | Low | Med | Bounded by maximum iteration count (16) and existing `G_PREPROCESS_MAX` recursion guard |
| Unintended exposure of private symbols | Low | High | `import_visibility` filters symbols during semantic passes regardless of text inlining |

## 12. Rollback Strategy

Revert changes to `step_frontend.vri` and `expr.vri` and restore previous compiler binary if regression occurs.

## 13. Exit Criteria

- [x] Implementation completed in canonical compiler sources.
- [x] Minimal reproduction and transitive closures compile, link, and run cleanly.
- [x] Negative private symbol test passes.
- [x] Stage 2 == Stage 3 fixed point verified.
- [x] Full regression suite passes.
- [x] Version bumped to 2026.2.15.
- [x] VIRC-RPT report generated and VIRC-ISS-0078 closed.

## 14. Related Papers

- VIRC-ISS-0078
- VIRC-ISS-0065
- VIR-SPC-0006
- VIR-SPC-0021

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-17 | Initial plan drafted and moved to IMPLEMENTING |
| 2026-10-17 | Linked VIRC-RPT-0079 |
| 2026-10-17 | Implementation complete, all exit criteria verified, status COMPLETED |
