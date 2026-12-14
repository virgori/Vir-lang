---
id: "VIRC-RPT-0126"
type: "REPORT"
domain: "VIRC"
title: "Verification of deep arena block adoption, in-place MIR SSA & LIR regalloc mutation, O(1) frontend interning, and fused MIR-LIR-RegAlloc (virc 2026.2.44)"
status: "ACCEPTED"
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
  plans:
    - "VIRC-PLN-0106"
  reports: []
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

# VIRC-RPT-0126 — Verification of deep arena block adoption, in-place MIR SSA & LIR regalloc mutation, O(1) frontend interning, and fused MIR-LIR-RegAlloc (virc 2026.2.44)

## 1. Executive Summary

`VIRC-ISS-0124` / `VIRC-PLN-0106` are fully implemented, promoted as `./bin/virc 2026.2.44 (self-hosted)` + rebuilt `./bin/vir-lsp`, and verified across all performance, fixpoint, LSP, and regression gates.

Full self-build of `compiler/generated/virc.vri` (`5,340,618 B`, `966,014` tokens, `3,462` functions) on `macos-arm64` dropped from **`2.12 GiB` → `1.33 GiB`** (`-37.4%`) at `-O0` (`41.67 s` → **`38.21 s`**) and from **`2.33 GiB` → `1.54 GiB`** (`-34.1%`) at `-O1` (`86.59 s` → **`81.19 s`**), beating both tightened budgets (`<= 1.40 GiB / <= 45 s` at `-O0` and `<= 1.60 GiB / <= 90 s` at `-O1`). Cumulatively across `VIRC-ISS-0123` + `VIRC-ISS-0124`, self-build peak RAM has dropped **`-66.7%`** at `-O0` (`3.99 GiB` → `1.33 GiB`) and **`-65.9%`** at `-O1` (`4.51 GiB` → `1.54 GiB`).

Clean 3-stage bootstrap starting from `./bin/virc 2026.2.43` achieved a bit-exact `Stage-2 === Stage-3` fixpoint (identical raw binary SHA-256 and Mach-O `__TEXT,__text` SHA-256), `./bin/vir-lsp-test` passed **`121/121`**, and `./run_tests.sh` Groups `1, 3, 4, 9, 13, 15, 27` passed with zero regressions.

## 2. Source Issues

- `VIRC-ISS-0124` (follow-up to `VIRC-ISS-0123`)

## 3. Source Plans

- `VIRC-PLN-0106`

## 4. Implementation Summary

1. **In-Place MIR SSA & `arena:` Scratch Scopes (`mir.vri`, `mir_ssa.vri`):**
   - Added typed setters (`mir_instr_set_src1`, `mir_instr_set_src2`, `mir_phi_set_dst`), moved `mir_phi_new` and `mir_opnd_*` fallbacks to TLSF (`vir_alloc`) so MIR passes can safely run inside `arena:`.
   - Wrapped `mir_insert_phi_nodes` and `mir_rename_variables` in `arena: ... end` using `avec_*` (removing manual `vec_free_rt` cleanup for `vreg_defs`, `blist`, `worklist`, `has_phi`, `def_blocks`, `defined_vregs`, `stacks`, `stk`, `pushed`) and replaced `MirInstr`/`MirPhi`/`MirBlock` cloning with in-place mutation.
2. **In-Place LIR RegAlloc & Operand Interning (`lir.vri`, `lir_regalloc_color.vri`, `mc.vri`):**
   - Rewrote `lir_rewrite_instr` to mutate `ins.dst`/`src1`/`src2` (and redundant self-`Mov` → `Nop`) in place; eliminated `LirInstr`/`LirBlock`/`LirFunc` cloning in both `lir_allocate_registers_linear_scan` and `lir_allocate_registers_color`.
   - Added TLSF caches for `lir_opnd_stack_mem` (`-8..-4088`, 512 slots), `mc_opnd_mem` (`FP`, `SP`, `X28`), `mc_opnd_imm` (`-64..511`), and `mc_opnd_label` (`0..511`).
3. **Frontend `arena:`, In-Place `SourceSpan`, and $O(1)$ Identifier Interning (`source_manager.vri`, `lexer/{tokens,cursor}.vri`, `step_frontend.vri`):**
   - Moved `SourceSpan` allocation in `sm_add_span_ex` to `vir_alloc(64)` (also fixing a latent bug where error spans created inside Pass 8's `arena:` could be overwritten on exit) and added `sm_update_span` so `token_update_span` updates existing spans in place.
   - Upgraded `ident_intern_span` to an $O(1)$ FNV-1a open-addressed hash table comparing source bytes directly with zero allocation on cache hits, freed by `ident_intern_reset()` after parse.
   - Wrapped `tokenize` + `g_virc_parser_tokens = avec_new_cap_rt(tok_count)` + `parse_program` inside `arena: ... end` so all ~966k ephemeral `Token` bump allocations reclaim automatically on parse completion.
4. **Complete Semantic `arena:` / `avec_*` Adoption (`semantic/{sem_pass2,3,7,9,names,symbols,infer,typecheck,cfa,borrow,constfold,types}`):**
   - Eliminated Pass 9's per-function `vec_copy_rt` of the module constant table (`+46.6 MB`) using `vec_truncate_rt` rollback and bump/arena context records.
   - Moved Pass 8's per-function `Pass8KeyVal`, `VarItem`, `BorrowBinding`, `Pass8Binding`, `Pass8ScopeRecord`, `pass8_expiry_table_new`, `pass8_loop_flow_new`, and `pass8_collect_funcs` queue onto Pass 8's per-function `arena:` (`+48.5 MB` saved).
   - Migrated remaining phase-local TLSF `vec_new_rt()` allocations across Pass 2 (`symbols/context.vri`), Pass 3 (`names/context.vri`), Pass 5 (`infer/context.vri`), Pass 6 (`typecheck/{walk_stmt,walk_method,walk_decl,walk_entity,walk_case,entities,type_str,compat_state}.vri`), Pass 7 (`sem_pass7_cfa.vri`, `cfa/*`), and `types/table.vri` to `avec_*` inside `semantic_run`'s `arena:`.
5. **LIR Lowering `arena:`, ARM64 Stack-Arg Reuse & Fused `MIR -> LIR -> RegAlloc` (`lir_lower.vri`, `lir_to_mc/arm64.vri`, `pipeline.vri`):**
   - Extended `arena:` + `avec_*` over all phi-coalescing scratch tables in `lir_lower.vri` and mutated `(pred_lb as LirBlock).instrs` in place instead of cloning `LirBlock`.
   - Replaced per-call `pending_stack_args = vec_new_rt()` in `lir_to_mc/arm64.vri` with `vec_clear_rt(pending_stack_args)`.
   - Fused Step 3 (`MIR -> LIR`) + immediate per-function MIR reclamation + Step 4 (`Pre-RA -> RegAlloc -> Post-RA`) into a single per-function loop in `pipeline.vri` so MIR and LIR never coexist across all 3,462 functions.

## 5. Changes by Component

### `compiler/src/ir/mir/{mir,mir_ssa}.vri`
- change: In-place SSA operand/phi/block mutation + `arena:` + `avec_*` scratch tables + TLSF-safe `mir_phi_new`/`mir_opnd_*` fallbacks.
- reason: Eliminated ~1.5M cloned `MirInstr`s and TLSF scratch vector churn during SSA construction.
- impact: MIR CFG+SSA RSS growth dropped from `+328 MB` to `+131 MB`.

### `compiler/src/ir/lir/{lir,lir_regalloc_color}.vri`, `compiler/src/ir/mc/mc.vri`
- change: In-place `lir_rewrite_instr` (zero `LirInstr`/`LirBlock`/`LirFunc` cloning) + TLSF intern caches for `lir_opnd_stack_mem`, `mc_opnd_mem`, `mc_opnd_imm`, `mc_opnd_label`.
- reason: Eliminated ~1.4M cloned `LirInstr`s and hundreds of thousands of duplicate memory/immediate/label operands.
- impact: RegAlloc RSS growth dropped from `+160 MB` to `~0 MB`; `LIR->MC` reduced by ~35 MB.

### `compiler/src/frontend/{source_manager,lexer/tokens,lexer/cursor}.vri`, `compiler/src/main/driver/pipeline/step_frontend.vri`
- change: TLSF `SourceSpan`, in-place `sm_update_span`, $O(1)$ FNV-1a `ident_intern_span`, `arena:` around `tokenize + parse_program`.
- reason: Reclaimed ~966k `Token` entities and eliminated ~650k duplicate `SourceSpan`s and un-interned identifier slices.
- impact: Post-parse RSS dropped from `649 MB` to `493.6 MB` (`-155 MB`) and freed ~250 MB of bump pages reused by subsequent semantic passes.

### `compiler/src/semantic/*`
- change: Converted remaining phase-local TLSF allocations in Passes 2, 3, 5, 6, 7, 8, 9 to `avec_*` / bump inside `semantic_run` and `pass8_walk_func_def` `arena:` blocks; replaced Pass 9 `vec_copy_rt` with `vec_truncate_rt`.
- reason: Eliminated ~170 MB of TLSF leaks that previously survived all the way into codegen/link.
- impact: Semantic total growth dropped from `+214 MB` (`649 → 863 MB`) to `+88 MB` (`493.6 → 581.9 MB`); Pass 9 dropped from `+46.6 MB` to `+0.9 MB`.

### `compiler/src/lower/{lir_lower,lir_to_mc/arm64}.vri`, `compiler/src/pipeline.vri`
- change: `arena:` + `avec_*` phi-lowering tables + in-place block update; `vec_clear_rt(pending_stack_args)`; fused per-function `MIR -> LIR -> free MIR -> RegAlloc` loop.
- reason: Eliminated simultaneous MIR + LIR residency and per-call `pending_stack_args` leaks.
- impact: Combined `MIR->LIR + RegAlloc` RSS growth dropped from `+347 MB` to **`+39.5 MB`** across all 3,462 functions.

## 6. Deviations from Plan

- Per-function `LIR -> MC` streaming (conditional in `VIRC-PLN-0106 §7 Phase 4` "if needed") was not required because fusing `MIR -> LIR -> RegAlloc` plus closing semantic Pass 6/8/9 TLSF leaks already beat both tightened budgets (`1.33 GiB <= 1.40 GiB` at `-O0` and `1.54 GiB <= 1.60 GiB` at `-O1`) with comfortable margin.

## 7. Verification

### Benchmark & Peak RAM Progression (`macos-arm64`, `compiler/generated/virc.vri`)

| Metric | Pre-0123 (`2026.2.42`) | `VIRC-ISS-0123` (`2026.2.43`) | `VIRC-ISS-0124` (`2026.2.44`) | Budget (`ISS-0124`) | Delta vs `2026.2.43` | Cumulative vs `2026.2.42` |
|---|---:|---:|---:|---:|---:|---:|
| `-O0` Wall Time | `60.20 s` | `41.67 s` | **`38.21 s`** | `<= 45 s` | `-8.3%` | `-36.5%` |
| `-O0` Peak Memory Footprint | `3.99 GiB` | `2.12 GiB` | **`1.33 GiB`** (`1,425,786,248 B`) | `<= 1.40 GiB` | **`-37.4%`** | **`-66.7%`** |
| `-O1` Wall Time | `124.75 s` | `86.59 s` | **`81.19 s`** | `<= 90 s` | `-6.2%` | `-34.9%` |
| `-O1` Peak Memory Footprint | `4.51 GiB` | `2.33 GiB` | **`1.54 GiB`** (`1,649,706,520 B`) | `<= 1.60 GiB` | **`-34.1%`** | **`-65.9%`** |
| `test_mc_roundtrip` `-O0` codegen / total | — | `204 ms` / `5.12 s` | **`180 ms` / `4.54 s`** (`350 MiB` peak) | `<= 1500 ms` / `<= 6000 ms` | `-11.8%` / `-11.3%` | — |

### Phase-by-Phase RSS Waterfall (`-O0` on `compiler/generated/virc.vri`)

| Phase | `2026.2.43` RSS | `2026.2.44` RSS | Delta |
|---|---:|---:|---:|
| Preprocess | `247 MB` | `22.6 MB` | `-224.4 MB` |
| Lex (`966k` tokens) | `497 MB` | `273.0 MB` | `-224.0 MB` |
| Parse (AST) | `649 MB` | `493.6 MB` | `-155.4 MB` |
| Semantic Passes 1–9 | `863 MB` (`+214`) | `581.9 MB` (`+88.3`) | `-281.1 MB` |
| AST → MIR | `1,261 MB` (`+398`) | `891.4 MB` (`+309.5`) | `-369.6 MB` |
| MIR CFG + SSA | `1,589 MB` (`+328`) | `1,022.1 MB` (`+130.7`) | `-566.9 MB` |
| MIR → LIR + RegAlloc (`3,462` funcs) | `1,936 MB` (`+347`) | `1,061.6 MB` (`+39.5`) | **`-874.4 MB`** |
| LIR → MC + Encode + Link | `2,148 MB` (`+212`) | `1,251.9 MB` (`+190.3`) | **`-896.1 MB`** |

### Tests & Gates

| Test | Result | Evidence |
|---|---|---|
| Clean 3-Stage Fixpoint (`2026.2.43` → `S1` → `S2` → `S3`) | **PASS** | Raw SHA-256 `26f7085d0a960a560447a1bf8716bfd4c5632468d4f3a8c06c85bf2182ae975f` (exact match); `__TEXT,__text` SHA-256 `7f22f55b20678c4bceaeff2896b7b15b460346a69b5f65e7d99062266cd13626` (exact match). |
| `./bin/virc --version` & Version Policy | **PASS** | `virc 2026.2.44 (self-hosted)`; `sync_virc.py --check`, `bump_virc_version.py --check`, `test_virc_version_policy.py` all PASS. |
| `tests/test_no_raw_struct_offsets.sh` | **PASS** | `0` unallowlisted `native_read_i64`/`native_write_i64` calls across `332` compiler source files. |
| `tests/perf_contract/test_arena_and_codegen_perf.sh` | **PASS** | `-O0`/`-O1` arena parity `5000 12502500 1`; `test_mc_roundtrip` `codegen=180ms (<=1500ms)`, `total=4541ms (<=6000ms)`. |
| `./bin/vir-lsp` rebuild + `./bin/vir-lsp-test` | **PASS** | Rebuilt (`sha256: 691bd277db9261ce2e913a4a86bf089678ccba26886fbd7a4273f9e5a51d6080`), ad-hoc codesigned, **`121/121 PASS`**. |
| `./run_tests.sh 1` | **PASS** | **`64/64 PASS`** (100%) |
| `./run_tests.sh 3` | **PASS** | **`118/118 PASS`** (100%) |
| `./run_tests.sh 4` | **PASS** | **`244/244 PASS`** (100%) |
| `./run_tests.sh 9` | **PASS** | **`91/91 PASS`** (100%) |
| `./run_tests.sh 13` | **PASS** | **`58/58 PASS`** (100%) |
| `./run_tests.sh 15` | **PASS** | **`39/39 PASS`** (100%) |
| `./run_tests.sh 27` | **PASS** | **`162/168 PASS`** (0 regressions vs `2026.2.43` baseline `162/168`; `[PASS-CONTRACT]` arena & scaling PASS) |

### Regression

Zero regressions across all 7 compiler test groups, LSP suite (`121/121`), raw-offset guard (`0/332`), and arena perf contract.

### Conformance

All edits use idiomatic Vir `arena: ... end` scopes and typed entity accessors with zero raw offset escapes.

## 8. Acceptance Criteria

- [x] `mir_ssa.vri` mutates `MirInstr`, `MirPhi`, and `MirBlock` in place and wraps SSA scratch tables (`def_blocks`, `has_phi`, `vreg_defs`, `worklist`, `stacks`, `pushed`) in `arena: ... end` with `avec_*` (zero manual `vec_free_rt` for scratch tables).
- [x] `lir_regalloc_color.vri` rewrites `LirInstr` operands in place (zero `LirInstr`/`LirBlock` cloning during final register assignment) and caches common `lir_opnd_stack_mem` / `mc_opnd_mem` operands.
- [x] Frontend uses $O(1)$ identifier interning (`ident_intern_span`), updates `SourceSpan` in place inside `token_update_span`, resets `g_lexer_tokens`, and reclaims ephemeral `Token` bump allocations via `arena: ... end`.
- [x] Phase-local semantic vectors (`semantic/names`, `semantic/cfa`, `semantic/borrow`, `semantic/typecheck`, `semantic/constfold`, `semantic/sem_pass2/3/7/9`, `semantic/types/table`) and `lir_lower.vri` phi-lowering scratch tables use `arena:` + `avec_*` without leaking TLSF memory.
- [x] Full self-build of `compiler/generated/virc.vri` on `macos-arm64` meets tightened budgets: **`-O0: 38.21 s (<= 45 s)` and `1.33 GiB (<= 1.40 GiB)`**; **`-O1: 81.19 s (<= 90 s)` and `1.54 GiB (<= 1.60 GiB)`**.
- [x] Promoted `./bin/virc` (`2026.2.44`) achieves bit-exact `Stage-2 === Stage-3` Mach-O `__TEXT` fixpoint, passes `./run_tests.sh` Groups `1, 3, 4, 9, 13, 15, 27` (zero new regressions), and rebuilt `./bin/vir-lsp` passes `./bin/vir-lsp-test` (`121/121 PASS`).

## 9. Known Limitations

- Remaining resident footprint during `virc.vri` self-build (`1.33 GiB` at `-O0` / `1.54 GiB` at `-O1`) is dominated by persistent AST nodes (`~494 MB`), whole-program MIR (`~309 MB` needed for `-O1` cross-function inlining), and whole-module `MCInst` storage (`~190 MB`). Further sub-1 GiB reduction would require streaming AST→MIR→LIR→MC per function or reclaiming the AST after `ast_lower_program`.

## 10. Remaining Work

None within `VIRC-ISS-0124` scope; all acceptance criteria are met with margin.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0124`
- `VIRC-PLN-0106`
- `VIRC-ISS-0123`
- `VIRC-RPT-0125`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-29 | Published accepted verification report `VIRC-RPT-0126` (`READY_FOR_CLOSE`) for `VIRC-ISS-0124` / `VIRC-PLN-0106` (`virc 2026.2.44`). |
