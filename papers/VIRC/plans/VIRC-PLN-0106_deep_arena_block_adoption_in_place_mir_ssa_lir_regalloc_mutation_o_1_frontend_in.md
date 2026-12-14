---
id: "VIRC-PLN-0106"
type: "PLAN"
domain: "VIRC"
title: "Deep arena block adoption, in-place MIR SSA & LIR regalloc mutation, O(1) frontend interning, and sub-1.5 GiB self-build memory architecture"
status: "COMPLETED"
created: "2026-11-29"
updated: "2026-11-29"
owners:
  - "compiler"
components:
  - "frontend"
  - "semantic"
  - "ir"
  - "lowering"
  - "backend"
  - "performance"
related:
  issues:
    - "VIRC-ISS-0124"
  plans: []
  reports:
    - "VIRC-RPT-0126"
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "memory-leak"
  - "arena"
  - "self-host"
  - "ssa"
  - "regalloc"
---

# VIRC-PLN-0106 — Deep arena block adoption, in-place MIR SSA & LIR regalloc mutation, O(1) frontend interning, and sub-1.5 GiB self-build memory architecture

## 1. Objective

Resolve `VIRC-ISS-0124` by cutting self-build peak RAM from `2.12 GiB` (`-O0`) / `2.33 GiB` (`-O1`) down to `<= 1.40 GiB` (`-O0`) / `<= 1.60 GiB` (`-O1`) via four surgical phases: (1) in-place MIR SSA & LIR RegAlloc mutation + `arena:` scratch scopes; (2) frontend `arena:` token reclamation, in-place `SourceSpan` updates, and $O(1)$ identifier interning; (3) migrating remaining semantic TLSF scratch vectors into `semantic_run`'s `arena:`; and (4) `lir_lower.vri` `arena:` scratch adoption, `mc_opnd_mem` / `lir_opnd_stack_mem` caching, and per-function LIR/MC memory reclamation if needed to beat the `1.40 / 1.60 GiB` budgets.

## 2. Source Issues

- `VIRC-ISS-0124`

## 3. Scope

### In Scope
- Phase 1: `compiler/src/ir/mir/{mir,mir_ssa}.vri`, `compiler/src/ir/lir/{lir,lir_regalloc_color}.vri`.
- Phase 2: `compiler/src/frontend/{lexer/tokens,lexer/cursor,source_manager}.vri`, `compiler/src/main/driver/pipeline/step_frontend.vri`.
- Phase 3: `compiler/src/semantic/{sem_pass2_symbols,sem_pass3_names,sem_pass9_constfold,names/context,cfa/context,cfa/error_flow,cfa/out_params,borrow/nll,types/table,types/syntax,types/quantized}.vri`.
- Phase 4: `compiler/src/lower/lir_lower.vri`, `compiler/src/ir/mc/mc.vri`, `compiler/src/pipeline.vri`, `compiler/src/main/driver/pipeline/step_backend.vri`.
- Phase 5: Version bump `2026.2.44`, 3-stage bit-exact fixpoint, `./bin/vir-lsp` rebuild & `121/121` test, Groups `1, 3, 4, 9, 13, 15, 27`, accepted `VIRC-RPT`.

### Out of Scope
- Changing Vir surface syntax or external binary/LSP ABI.

## 4. Current Architecture

- `mir_rename_block` and `mir_insert_phi_nodes` clone `MirInstr`, `MirPhi`, and `MirBlock` onto the bump arena (`+328 MB`).
- `lir_rewrite_instr` clones `LirInstr` and rebuilds `LirBlock`/`instrs` (`+160 MB`).
- Frontend leaves `965k` `Token`s on the bump arena, allocates duplicate `SourceSpan`s in `token_new` + `token_update_span`, and allocates un-interned identifier slices (`+648 MB`).
- 40+ phase-local vectors in `semantic/*` allocate on TLSF instead of `avec_*` (`+214 MB`).

## 5. Proposed Architecture

1. **In-Place SSA & RegAlloc Mutation:** Add/use typed setters (`mir_instr_set_dst/src1/src2`, `mir_phi_set_dst`, `mir_block_replace_phis`, `lir_instr_rewrite_inplace`) so SSA renaming and post-regalloc rewriting mutate existing instructions/blocks in place, with all temporary maps/stacks (`vreg_defs`, `def_blocks`, `has_phi`, `worklist`, `stacks`, `pushed`) inside `arena: ... end` using `avec_*`.
2. **Frontend `arena:` + $O(1)$ Identifier Interner:** Allocate `SourceSpan`/`SourceFile`/`SourceMapSegment`/`ExpansionFrame` via `vir_alloc` (TLSF), update `SourceSpan` in place in `token_update_span`, add a FNV-1a open-addressed intern table in `ident_intern_span`, and wrap `tokenize` + `parse_program` in `arena: ... end` so all `965k` `Token`s reclaim automatically at parse completion.
3. **Complete Semantic `avec_*` Adoption:** Convert all strictly phase-local `vec_new_rt()` calls inside `semantic_run`'s `arena:` to `avec_new_rt()` (retaining TLSF only for cross-phase survivors `g_bindingDeclarations`, `g_td_elem`, `g_td_shape`, `diag.diagnostics`).
4. **LIR Lowering & Memory Operand Caching:** Cache common `lir_opnd_stack_mem` (`-8..-2048`) and `mc_opnd_mem` (`FP/SP/X28`), move `lir_lower.vri` phi-lowering scratch tables into `arena:` + `avec_*`, and apply per-function LIR->MC streaming if any gap remains to the `1.40 / 1.60 GiB` budgets.

## 6. Design Decisions

- **Preserve `AstNode` / `SourceManager` TLSF lifetime across frontend `arena:`:** Because `AstNode` already uses `vir_alloc(96)` and `Token` uses entity literal (bump), moving `SourceSpan` to `vir_alloc` makes wrapping `tokenize + parse_program` in `arena: ... end` 100% sound with zero dangling pointers.
- **In-place IR mutation preserves deterministic codegen:** Mutating `MirInstr`/`LirInstr` fields in place preserves identical IR instruction sequences and deterministic Mach-O `__TEXT` fixpoint.

## 7. Implementation Plan

1. **Phase 1:** In-place `mir_ssa.vri` (`arena:` + `avec_*`) and in-place `lir_regalloc_color.vri` + `lir_opnd_stack_mem` cache.
2. **Phase 2:** Frontend `ident_intern_span` $O(1)$ hash table, in-place `token_update_span`, TLSF `SourceSpan`, and `arena:` around `tokenize` + `parse_program`.
3. **Phase 3:** Semantic `avec_*` migration across `names`, `cfa`, `borrow/nll`, `sem_pass2/3/9`, `types/table`.
4. **Phase 4:** `lir_lower.vri` `arena:` scratch migration + `mc_opnd_mem` cache + benchmark check (plus per-function LIR->MC streaming if needed).
5. **Phase 5:** Version bump `2026.2.44`, 3-stage bit-exact fixpoint, promote `./bin/virc` + `./bin/vir-lsp`, full test suites, publish `VIRC-RPT`, close `VIRC-ISS-0124`.

## 8. Compatibility

- 100% source-, ABI-, and LSP-compatible.

## 9. Migration

- None required.

## 10. Validation Plan

- Benchmark `virc.vri -O0` (`<= 45 s`, `<= 1.40 GiB`) and `-O1` (`<= 90 s`, `<= 1.60 GiB`).
- Verify bit-exact `Stage-2 === Stage-3` fixpoint, `test_arena_and_codegen_perf.sh`, `test_no_raw_struct_offsets.sh`, `vir-lsp-test` (`121/121`), and `./run_tests.sh` Groups `1, 3, 4, 9, 13, 15, 27`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Frontend `arena:` reclaims a string or parser error struct referenced after `parse_program` | Medium | High | Audit all `AstNode` string/span fields and `g_parserErrors` before wrapping `tokenize+parse` in `arena:`. |
| In-place `lir_rewrite_instr` mutates a shared `LirInstr` if any block shares instruction pointers | Low | High | Verified each block constructs fresh `LirInstr`s in `lir_lower.vri`; confirm with `lir_verify_func` + full suites + fixpoint. |

## 12. Rollback Strategy

Revert via `git checkout` and retain `./bin/virc 2026.2.43`.

## 13. Exit Criteria

- [x] All 5 phases completed and verified against `VIRC-ISS-0124 §10`.
- [x] Self-build meets `-O0 <= 45 s / <= 1.40 GiB` (`38.21 s / 1.33 GiB`) and `-O1 <= 90 s / <= 1.60 GiB` (`81.19 s / 1.54 GiB`).
- [x] Bit-exact `Stage-2 === Stage-3` fixpoint, `vir-lsp-test` `121/121`, all 7 test groups PASS, `VIRC-RPT-0126` accepted, `VIRC-ISS-0124` closed.

## 14. Related Papers

- `VIRC-ISS-0124`
- `VIRC-ISS-0123`
- `VIRC-PLN-0105`
- `VIRC-RPT-0126`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-29 | Authored and approved `VIRC-PLN-0106` for `VIRC-ISS-0124`. |
| 2026-11-29 | Marked `COMPLETED` after accepted `VIRC-RPT-0126` and `virc 2026.2.44` promotion. |
| 2026-11-29 | Linked VIRC-RPT-0126 |
