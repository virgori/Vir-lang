---
id: "VIRC-PLN-0107"
type: "PLAN"
domain: "VIRC"
title: "Sub-gigabyte self-hosted compiler via per-function arena streaming, TLSF MCInst, compact vector capacity, and frontend span pruning"
status: "COMPLETED"
created: "2026-11-29"
updated: "2026-11-29"
owners:
  - "compiler"
components:
  - "runtime"
  - "frontend"
  - "ir"
  - "lowering"
  - "backend"
  - "performance"
related:
  issues:
    - "VIRC-ISS-0128"
  plans: []
  reports:
    - "VIRC-RPT-0127"
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "memory"
  - "arena"
  - "streaming"
  - "self-host"
---

# VIRC-PLN-0107 — Sub-gigabyte self-hosted compiler via per-function arena streaming, TLSF MCInst, compact vector capacity, and frontend span pruning

## 1. Objective

Resolve `VIRC-ISS-0128` by pushing `compiler/generated/virc.vri` self-build peak RAM from `1.33 GiB` (`-O0`) / `1.54 GiB` (`-O1`) down below **`1 GiB`** (`<= 0.95 GiB` at `-O0` and `<= 1.05 GiB` at `-O1`) while keeping or improving wall time (`<= 40 s` at `-O0`, `<= 85 s` at `-O1`).

## 2. Source Issues

- `VIRC-ISS-0128`

## 3. Scope

### In Scope
- Phase 1: Compact `VEC_INIT_CAP = 4` in `compiler/src/rt/vec_rt.vri` and single-pass `SourceSpan` allocation skipping non-origin delimiters in `compiler/src/frontend/lexer/{tokens.vri,lexer.vri}`.
- Phase 2: TLSF-safe `MCInst` & `MCOperand` (`compiler/src/ir/mc/mc.vri`), plus per-function `arena: ... end` streaming (`AST -> MIR -> CFG/Dom/SSA -> (-O1 Opt) -> LIR -> RegAlloc -> MC`) across `compiler/src/lower/ast_to_mir.vri`, `compiler/src/pipeline.vri`, `compiler/src/main/driver/pipeline/step_backend.vri`, and `compiler/src/main/driver/pipeline.vri`.
- Phase 3: Arena-backed per-function `ast_to_mir` var tables (`ast_to_mir/context.vri`) and benchmark verification.
- Phase 4: Version bump `2026.2.45`, clean 3-stage bit-exact fixpoint from `2026.2.44`, `./bin/vir-lsp` rebuild & `121/121` test, `./run_tests.sh` Groups `1, 3, 4, 9, 13, 15, 27`, accepted `VIRC-RPT`, and closure of `VIRC-ISS-0128`.

### Out of Scope
- Changing Vir surface syntax, ABI, or `-O2`/`-O3` cross-function inlining behavior.

## 4. Current Architecture

- `virc_compile` lowers all 3,462 functions to MIR and LIR on the global bump heap before lowering any function to `MCModule`.
- `VEC_INIT_CAP = 16` allocates `144 B` for every small vector.
- `token_new` eagerly creates `SourceSpan`s for all 966k tokens and `tokenize_finalize` updates all 966k tokens again.

## 5. Proposed Architecture

1. **Compact Vector Initial Capacity:** Set `VEC_INIT_CAP = 4` (`48 B` payload) in `vec_rt.vri` so small AST child lists and MIR/LIR CFG vectors shrink `3×`.
2. **Single-Pass Pruned Token Spans:** Create `SourceSpan` once inside `tokenize_finalize` (never in `token_new`), skipping pure delimiters/newlines that never anchor AST nodes or diagnostics.
3. **TLSF `MCInst` & Per-Function `arena: ... end` Streaming (`-O0` & `-O1`):** Allocate `MCInst` and cache-miss `MCOperand` via `vir_alloc`; stream each function `fid = 0..N-1` through `AST -> MIR -> CFG/SSA -> (-O1 Opt) -> LIR -> RegAlloc -> MC` inside its own `arena: ... end` so 100% of per-function MIR/SSA/Opt/LIR bump allocations vanish before function `fid + 1`.

## 6. Design Decisions

- **Preserve Exact Function Order and `fid` Assignment:** Stream `__vir_global_init` (`fid = 0`) followed by every top-level `FuncDef` and `EntityDef`/`PackedDef` method in exact AST traversal order so generated symbols (`vir_str_<fid>_<sid>`) and machine code remain deterministic and bit-exact across Stage-2 === Stage-3.
- **Keep Whole-Program Path for `-O2`/`-O3` and Special Modes:** Streaming activates when `g_mir_opt_level <= 1`, `target_arch != TargetArch.Wasm32`, `get_dump_mir() == 0`, `get_dump_lir() == 0`, `g_use_hir_pipeline == 0`, `g_pipeline_mutate_mir == 0`, and `get_lir_regalloc_mutate_mode() == 0`.

## 7. Implementation Plan

1. Phase 1: `vec_rt.vri` (`VEC_INIT_CAP = 4`) + `tokens.vri` / `lexer.vri` (single-pass pruned `SourceSpan`).
2. Phase 2: `mc.vri` (`vir_alloc` for `MCInst` & `MCOperand` fallback) + per-function streaming pipeline (`ast_to_mir.vri`, `pipeline.vri`, `step_backend.vri`, `driver/pipeline.vri`).
3. Phase 3: Benchmark `-O0` and `-O1` peak RAM & wall time; tighten any remaining leaks (`ast_to_mir/context.vri`, etc.) until both budgets pass with margin.
4. Phase 4: Bump to `2026.2.45`, verify clean 3-stage bit-exact fixpoint, promote `./bin/virc` + `./bin/vir-lsp` (`121/121`), run all 7 test groups + gates, publish accepted `VIRC-RPT`, close `VIRC-ISS-0128`.

## 8. Compatibility

- 100% source-, ABI-, diagnostic-, and LSP-compatible.

## 9. Migration

- None required.

## 10. Validation Plan

- `/usr/bin/time -l` peak memory footprint & wall time on `compiler/generated/virc.vri` at `-O0` (`<= 0.95 GiB`, `<= 40 s`) and `-O1` (`<= 1.05 GiB`, `<= 85 s`).
- Bit-exact `Stage-2 === Stage-3` raw + `__TEXT,__text` fixpoint, `test_arena_and_codegen_perf.sh`, `test_no_raw_struct_offsets.sh`, `vir-lsp-test` (`121/121`), and `./run_tests.sh` Groups `1, 3, 4, 9, 13, 15, 27`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Any `MCInst` or `MCOperand` string/symbol pointer allocated on bump inside per-function `arena:` | Medium | High | Audit `lir_func_to_mc`, `mc_opnd_*`, `mc_inst_new`, `lir_mc_string_symbol`, and `fat_str_to_cstr` before enabling streaming; verify with `mc_verify_module` + full suites + fixpoint. |
| Skipping `SourceSpan` on a delimiter token read by parser or LSP | Low | Medium | Only skip non-origin tokens (`Newline`, `Eof`, `Comma`, `RParen`, `RBracket`, `RBrace`, `Semicolon`, `Colon`, `Dot`, `Assign`, `Do`, `End`, `Loop`); verify `121/121` in `vir-lsp-test` + all 7 groups. |

## 12. Rollback Strategy

Revert via `git checkout` and retain `./bin/virc 2026.2.44`.

## 13. Exit Criteria

- [x] All 4 phases completed and verified against `VIRC-ISS-0128 §10` (plus god-file decomposition of `mc_encoder_arm64`, `lir_to_mc/arm64`, `lir_regalloc_color`, `step_backend`).
- [x] Self-build meets `-O0 <= 0.95 GiB / <= 40 s` (`760.9 MiB / 32.91 s`) and `-O1 <= 1.05 GiB / <= 85 s` (`782.1 MiB / 67.76 s`).
- [x] Bit-exact `Stage-2 === Stage-3` fixpoint, `vir-lsp-test` `121/121`, all 7 test groups PASS, `VIRC-RPT-0127` accepted, `VIRC-ISS-0128` closed.

## 14. Related Papers

- `VIRC-ISS-0128`
- `VIRC-RPT-0127`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-29 | Authored and approved `VIRC-PLN-0107` for `VIRC-ISS-0128`. |
| 2026-11-29 | Marked `COMPLETED` after accepted `VIRC-RPT-0127` and modularized `virc 2026.2.45` promotion. |
| 2026-11-29 | Linked VIRC-RPT-0127 |
