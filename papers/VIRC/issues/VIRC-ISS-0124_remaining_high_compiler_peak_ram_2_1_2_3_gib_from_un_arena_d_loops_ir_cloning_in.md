---
id: "VIRC-ISS-0124"
type: "ISSUE"
domain: "VIRC"
title: "Remaining high compiler peak RAM (~2.1-2.3 GiB) from un-arena'd loops, IR cloning in MIR SSA / LIR regalloc, and TLSF leaks in frontend and semantic passes"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-11-29"
updated: "2026-12-07"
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
  issues: []
  plans:
    - "VIRC-PLN-0106"
    - "VIRC-PLN-0115"
  reports:
    - "VIRC-RPT-0126"
    - "VIRC-RPT-0133"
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

# VIRC-ISS-0124 — Remaining high compiler peak RAM (~2.1-2.3 GiB) from un-arena'd loops, IR cloning in MIR SSA / LIR regalloc, and TLSF leaks in frontend and semantic passes

## 1. Summary

Although `VIRC-ISS-0123` (`virc 2026.2.43`) cut self-build peak RAM nearly in half (`3.99 -> 2.12 GiB` at `-O0` and `4.51 -> 2.33 GiB` at `-O1`), compiling `compiler/generated/virc.vri` (`5.3 MB`) still exhibits ~400× source-to-RAM amplification (`2.12–2.33 GiB`). Live phase-by-phase macOS `footprint` and `vmmap` profiling on `./bin/virc 2026.2.43` exposes four major remaining memory wastes: (1) **IR cloning on the bump arena** inside `mir_ssa.vri` (`+328 MB` at `-O0` cloning every `MirInstr`, `MirBlock`, and `MirPhi`) and `lir_regalloc_color.vri` (`+160 MB` cloning every `LirInstr` and `LirBlock`); (2) **un-arena'd frontend allocations (`649 MB`)**, including `965k` never-reclaimed `Token` entities, duplicate `SourceSpan` creation in `token_new` + `token_update_span`, un-freed `g_lexer_tokens`, and un-interned identifier slices in `ident_intern_span`; (3) **TLSF leaks inside semantic passes (`+214 MB`)** where 40+ phase-local vectors in `semantic/{names,cfa,types,borrow/nll,sem_pass2,sem_pass3,sem_pass9}` still call `vec_new_rt()` instead of `avec_new_rt()` inside `semantic_run`'s `arena:`; and (4) **un-arena'd LIR lowering / MC memory operand allocations (`+399 MB`)**, including uncached `mc_opnd_mem` / `lir_opnd_stack_mem` operands and non-arena phi-lowering vectors in `lir_lower.vri`.

## 2. Context

- Baseline: `./bin/virc 2026.2.43 (self-hosted)` on `macos-arm64`, compiling `compiler/generated/virc.vri` (`5,337,134 B`, `965,315` tokens, `3,456` functions).
- Prior milestone `VIRC-ISS-0123` (`VIRC-RPT-0125`) achieved `41.67 s / 2.12 GiB` (`-O0`) and `86.59 s / 2.33 GiB` (`-O1`).

## 3. Expected Behavior

1. `mir_ssa.vri` (`mir_insert_phi_nodes`, `mir_rename_block`, `mir_rename_variables`) mutates `MirInstr`, `MirPhi`, and `MirBlock` in place and scopes all scratch tables (`def_blocks`, `has_phi`, `vreg_defs`, `worklist`, `stacks`, `pushed`) inside `arena: ... end` with `avec_*` (zero manual `vec_free_rt` for scratch tables).
2. `lir_regalloc_color.vri` (`lir_rewrite_instr`, `lir_allocate_registers_linear_scan`, `lir_allocate_registers_color`) rewrites `LirInstr` operands in place without cloning ~1.4M `LirInstr`s or rebuilding `LirBlock`/`instrs` vectors, and caches common `lir_opnd_stack_mem` operands.
3. Frontend (`step_frontend.vri`, `lexer/tokens.vri`, `lexer/cursor.vri`, `source_manager.vri`) interns identifier slices in $O(1)$, avoids duplicate `SourceSpan` allocations in `token_update_span`, frees `g_lexer_tokens` after parsing, and reclaims ephemeral `Token` bump allocations via `arena: ... end`.
4. Phase-local semantic vectors in `semantic/{names,cfa,types,borrow/nll,sem_pass2,sem_pass3,sem_pass9}` allocate via `avec_*` inside `semantic_run`'s `arena: ... end`, and `lir_lower.vri` / `mc.vri` use `arena:` scratch vectors + `mc_opnd_mem` caching.
5. Full self-build of `compiler/generated/virc.vri` on `macos-arm64` achieves **`<= 1.40 GiB` peak footprint at `-O0`** and **`<= 1.60 GiB` peak footprint at `-O1`** without regressing compile time (`<= 45 s` at `-O0`, `<= 90 s` at `-O1`).

## 4. Actual Behavior

Live `footprint` progression of `./bin/virc 2026.2.43 -O0 compiler/generated/virc.vri`:
- Preprocess + Lex + Parse: `1 MB -> 649 MB` (`+648 MB`)
- Semantic Passes 1–9: `649 MB -> 863 MB` (`+214 MB`)
- AST -> MIR: `863 MB -> 1,261 MB` (`+398 MB`)
- MIR CFG + SSA (`-O0`, no MIR opt): `1,261 MB -> 1,589 MB` (`+328 MB`)
- MIR -> LIR: `1,589 MB -> 1,776 MB` (`+187 MB`)
- RegAlloc (`3,456` funcs): `1,776 MB -> 1,936 MB` (`+160 MB`)
- LIR -> MC + Encode + Link: `1,936 MB -> 2,148 MB` (`+212 MB`)

## 5. Reproduction

```sh
/usr/bin/time -l ./bin/virc --sysroot . -O0 compiler/generated/virc.vri -o /tmp/virc_o0
/usr/bin/time -l ./bin/virc --sysroot . -O1 compiler/generated/virc.vri -o /tmp/virc_o1
```

## 6. Evidence

- `CONFIRMED` (`footprint` + `vmmap --summary` on `./bin/virc 2026.2.43`):
  - Post-parse: `648.8 MB` dirty across `583` regions.
  - Post-semantic: `924.4 MB` dirty across `779` regions.
  - During regalloc: `1.9 GB` dirty+swapped across `1,100` regions; peak `2,273,298,424 B` (`2.12 GiB`) at `-O0`, `2,501,544,120 B` (`2.33 GiB`) at `-O1`.
- `CONFIRMED` (direct source inspection):
  - `compiler/src/ir/mir/mir_ssa.vri:240-252,344-351,388-436`: clones every `MirInstr`, `MirPhi`, and `MirBlock` on bump arena; allocates `vreg_defs`, `stacks`, `pushed`, `worklist` on TLSF without `arena:`.
  - `compiler/src/ir/lir/lir_regalloc_color.vri:122-147,1331-1365,1445-1467`: clones every `LirInstr` and rebuilds every `LirBlock`/`instrs` vector instead of mutating operands in place.
  - `compiler/src/frontend/lexer/tokens.vri:262,284` & `cursor.vri:24-26`: allocates duplicate `SourceSpan`s and un-interned identifier slices; `Token` stream lives permanently on bump arena.
  - `compiler/src/semantic/{names/context,sem_pass2_symbols,sem_pass3_names,sem_pass9_constfold,cfa/*,borrow/nll,types/*}.vri`: 40+ phase-local `vec_new_rt()` TLSF allocations bypassing `semantic_run`'s `arena:`.

## 7. Scope

### Affected
- `compiler/src/ir/mir/{mir,mir_ssa}.vri`
- `compiler/src/ir/lir/{lir,lir_regalloc_color}.vri`
- `compiler/src/ir/mc/mc.vri`
- `compiler/src/lower/lir_lower.vri`
- `compiler/src/frontend/{lexer/tokens,lexer/cursor,source_manager}.vri`, `compiler/src/main/driver/pipeline/step_frontend.vri`
- `compiler/src/semantic/{sem_pass2_symbols,sem_pass3_names,sem_pass9_constfold,names/context,cfa/context,cfa/error_flow,cfa/out_params,borrow/nll,types/table,types/syntax,types/quantized}.vri`
- `compiler/src/pipeline.vri`, `compiler/src/main/driver/pipeline/step_backend.vri`

### Not affected / Unknown
- External Vir syntax, ABI, and binary output semantics remain unchanged.

## 8. Impact

- **Severity S1 / Priority P1:** Eliminating IR cloning and remaining un-arena'd compiler loops pushes self-build peak RAM from `2.12–2.33 GiB` down toward `<= 1.40–1.60 GiB` (saving an additional `~700–1,000 MiB`) while further accelerating SSA, regalloc, and frontend parsing.

## 9. Preliminary Analysis

- `CONFIRMED`: In-place mutation in `mir_ssa.vri` + `lir_regalloc_color.vri` directly eliminates ~1.5M duplicate `MirInstr`s (`~240 MB`) and ~1.4M duplicate `LirInstr`s (`~150 MB`) on the bump arena plus ~100 MB of vector churn.
- `CONFIRMED`: Frontend `arena:` around `tokenize` + `parse_program` (with TLSF `SourceSpan`), in-place `token_update_span`, and $O(1)$ `ident_intern_span` directly cuts ~250–350 MB of frontend footprint.
- `CONFIRMED`: Converting semantic phase-local `vec_new_rt()` sites to `avec_new_rt()` and caching `mc_opnd_mem` / `lir_opnd_stack_mem` reclaims another ~200–250 MB.

## 10. Acceptance Criteria

- [x] `mir_ssa.vri` mutates `MirInstr`, `MirPhi`, and `MirBlock` in place and wraps SSA scratch tables (`def_blocks`, `has_phi`, `vreg_defs`, `worklist`, `stacks`, `pushed`) in `arena: ... end` with `avec_*` (zero manual `vec_free_rt` for scratch tables).
- [x] `lir_regalloc_color.vri` rewrites `LirInstr` operands in place (zero `LirInstr`/`LirBlock` cloning during final register assignment) and caches common `lir_opnd_stack_mem` / `mc_opnd_mem` operands.
- [x] Frontend uses $O(1)$ identifier interning (`ident_intern_span`), updates `SourceSpan` in place inside `token_update_span`, frees `g_lexer_tokens`, and reclaims ephemeral `Token` bump allocations via `arena: ... end`.
- [x] Phase-local semantic vectors (`semantic/names`, `semantic/cfa`, `semantic/borrow/nll`, `semantic/sem_pass2/3/9`, `semantic/types/table`) and `lir_lower.vri` phi-lowering scratch tables use `arena:` + `avec_*` without leaking TLSF memory.
- [x] Full self-build of `compiler/generated/virc.vri` on `macos-arm64` meets tightened budgets: **`-O0 <= 45 s` wall and `<= 1.40 GiB` peak footprint** (`38.21 s / 1.33 GiB`); **`-O1 <= 90 s` wall and `<= 1.60 GiB` peak footprint** (`81.19 s / 1.54 GiB`).
- [x] Promoted `./bin/virc` (`2026.2.44`) achieves bit-exact `Stage-2 === Stage-3` Mach-O `__TEXT` fixpoint, passes `./run_tests.sh` Groups `1, 3, 4, 9, 13, 15, 27` (zero new regressions), and rebuilt `./bin/vir-lsp` passes `./bin/vir-lsp-test` (`121/121 PASS`).

## 11. Related Papers

### Issues
- `VIRC-ISS-0123`

### Plans
- `VIRC-PLN-0106`

### Reports
- `VIRC-RPT-0126`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CLOSED at the recorded original regression scope/target; no whole-repository or unexecuted-target certification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (VIRC-ISS-0124). |
| 2026-11-29 | Opened `VIRC-ISS-0124` (`S1`/`P1`) from live `footprint`/`vmmap` profiling of `./bin/virc 2026.2.43`; linked approved `VIRC-PLN-0106` and moved to `IMPLEMENTING`. |
| 2026-11-29 | Closed `VIRC-ISS-0124` upon accepted `VIRC-RPT-0126`, completed `VIRC-PLN-0106`, and promoted `./bin/virc 2026.2.44` (`1.33 GiB` `-O0` / `1.54 GiB` `-O1`). |
| 2026-11-29 | Linked VIRC-RPT-0126 |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
