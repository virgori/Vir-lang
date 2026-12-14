---
id: "VIRC-RPT-0158"
type: "REPORT"
domain: "VIRC"
title: "Deep Peak RAM Reduction and Streaming Native-Arena Parallel Lowering Verification (virc 2026.2.72)"
status: "ACCEPTED"
created: "2026-12-14"
updated: "2026-12-14"
owners:
  - "compiler"
components:
  - "frontend/source_manager"
  - "rt/alloc"
  - "semantic/typecheck"
  - "ir/mir"
  - "ir/lir"
  - "main/driver/pipeline"
related:
  issues:
    - "VIRC-ISS-0153"
  plans:
    - "VIRC-PLN-0131"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "memory"
  - "arena"
  - "performance"
  - "parallel"
  - "bootstrap"
---

# VIRC-RPT-0158 — Deep Peak RAM Reduction and Streaming Native-Arena Parallel Lowering Verification (virc 2026.2.72)

## 1. Executive Summary

Implemented the five-pillar peak RAM and parallel-lowering architecture (`VIRC-PLN-0131`) strictly aligned with Vir's native memory management and sub-arena specification (`VIR-SPC-0005`), eliminating all four >200 MiB self-host bottlenecks plus a 418 MiB TLSF leak in `compiler/src/ir/mir/opt/target.vri` (`virc 2026.2.72`).

Self-compiling `compiler/src/entry.vri` (`-O2`, 9.18 MB preprocessed source, 8,526 functions) achieved **100% bit-exact 3-stage determinism** across Stage 2 (`-j 4`) and Stage 3 (`-j 1`, `-j 4`, `-j 8`) — raw SHA-256 `a570c3f280acdd578bb6ef172d0a2233d2ed7a71b2b0b3938241b3d579908b92` — while cutting peak physical memory footprint by **69.8% at `-j 1`** (`1,738.7 MiB → 524.55 MiB`, backend adds only `+0.02 MiB` over the Semantic peak!) and **57.2% at `-j 4/-j 8`**, and cutting `-j 4` self-build wall time from `20.18 s → 14.14 s` (`-29.9%`):

| Metric (`compiler/src/entry.vri`, `-O2`) | `virc 2026.2.70` | `virc 2026.2.71` | `virc 2026.2.72` | Delta vs `.70` | Delta vs `.71` |
|---|---:|---:|---:|---:|---:|
| `-j 1` peak memory footprint | `1,738.7 MiB` | `1,642.3 MiB` | **`524.55 MiB`** | **`-1,214.1 MiB` (`-69.8%`)** | **`-1,117.7 MiB` (`-68.1%`)** |
| `-j 1` max RSS | `1,567.3 MiB` | `1,356.8 MiB` | **`802.2 MiB`** | **`-765.1 MiB` (`-48.8%`)** | **`-554.6 MiB` (`-40.9%`)** |
| `-j 1` wall time | `40.48 s` | `—` | **`29.22 s`** | **`-11.26 s` (`-27.8%`)** | — |
| `-j 4` peak footprint (parent) | `1,224.3 MiB` | `1,161.3 MiB` | **`524.53 MiB`** | **`-699.8 MiB` (`-57.2%`)** | **`-636.8 MiB` (`-54.8%`)** |
| `-j 4` max RSS (parent) | `1,172.9 MiB` | `1,111.4 MiB` | **`773.3 MiB`** | **`-399.6 MiB` (`-34.1%`)** | **`-338.1 MiB` (`-30.4%`)** |
| `-j 4` wall time | `20.18 s` | `18.00 s` | **`14.14 s`** | **`-6.04 s` (`-29.9%`)** | **`-3.86 s` (`-21.4%`)** |
| `-j 8` peak footprint (parent) | `1,223.3 MiB` | `1,162.4 MiB` | **`524.53 MiB`** | **`-698.8 MiB` (`-57.1%`)** | **`-637.9 MiB` (`-54.9%`)** |
| `-j 8` max RSS (parent) | `1,221.8 MiB` | `1,165.9 MiB` | **`722.6 MiB`** | **`-499.2 MiB` (`-41.0%`)** | **`-443.3 MiB` (`-38.0%`)** |
| `-j 8` wall time | `18.25 s` | `16.30 s` | **`13.25 s`** | **`-5.00 s` (`-27.4%`)** | **`-3.05 s` (`-18.7%`)** |

## 2. Source Issues

- `VIRC-ISS-0153`

## 3. Source Plans

- `VIRC-PLN-0131`

## 4. Implementation Summary

All changes were audited against `VIR-SPC-0005` (`Memory Management & Native Arena Specification`) and the active compiler/runtime lowering (`MIR_MEM_MARK` / `MIR_MEM_RESET` / `MIR_MEM_PROMOTE`, bump cursor `x28[0]`, active mark slot `x28[32744]`, permanent downward heap `x28[32752]`):

1. **Pillar 1 — Inline Packed 64-Bit `SourceSpan` (`compiler/src/frontend/source_manager.vri`):**
   - Packed single-line spans inline into 64-bit tagged handles `(1 shl 62) | fid | s_line | s_col | col_len` in `sm_add_span` / `sm_update_span` with on-demand byte offset lookup in `sm_get_span`, eliminating ~1.1M `vir_alloc(64)` TLSF allocations (~90 MiB).
2. **Pillar 2 — OS Physical Page Reclamation (`compiler/src/rt/{syscall.vri, alloc/mmap_core.vri, alloc.vri}`, `step_frontend.vri`, `semantic.vri`):**
   - Added `sys_madvise` (`MADV_FREE_REUSABLE = 7` on Darwin, `MADV_DONTNEED = 4` on Linux), `rt_bump_curr`, and `rt_bump_reclaim_os_pages`.
   - Reclaimed dead OS pages immediately after outer Lex+Parse and Semantic `arena:` resets and after >4 MiB monster-function backend resets, while keeping normal hot `MIR_MEM_RESET` O(1) (2 instructions, zero syscalls).
3. **Pillar 3 — Zero-Leak Native Bump-Arena MIR / SSA / MIR-Opt / LIR / RegAlloc / MC Pipeline:**
   - Migrated `MirBlock` (all 6 vectors), `MirPhi` (struct + `inc_vals`/`inc_blks`), `MirFunc` (`blocks`/`def_uses`/`strings`/`string_buckets`), `MirOperand` & `LirOperand` cache-miss fallbacks, `mir_clone_blocks`, `LiveInterval`, `InterferenceGraph` (struct + `degrees`/`adj_lists`/`bit_matrix`), IRC outputs (`assigned_phys`/`assigned_stack`/`spilled_nodes`), `LirFunc` block/instr vecs, `lir_spill_rewrite`, and `mc_inst_buf_new` / `mc_arm64_relax_module` (under `mc_get_bump_mode() == 1`) to native bump arena (`Entity(...)` / `avec_*`).
   - Made `mir_block_insert_before_terminator` (`opt/context.vri`) insert in-place (zero replacement vector allocations).
   - Fixed a **418 MiB** TLSF leak in `compiler/src/ir/mir/opt/target.vri:410-412` (`vreg_const`, `has_const`, `def_cnt` moved from leaked `vec_new_cap_rt(max_vid)` to `avec_new_zeroed_rt(max_vid)`).
   - Removed unsafe nested inner `arena:` scopes in `mir_cfg.vri`, `mir_ssa.vri`, `lir_interference.vri`, `lir_regalloc_color.vri`, `lir_lower.vri`, and `opt_backend_generic.vri` that either cleared outer `ABI_ACTIVE_MARK_OFFSET`, grew outer `avec`s inside an inner mark, or caused unintended `MIR_MEM_PROMOTE` into permanent downward memory.
4. **Pillar 4 — Native Bump String Helpers, Semantic Pass 6 Per-Func `arena:`, O(1) Return Cache, and Zero-Alloc AST→MIR Lookups:**
   - Added `fat_str_new_arena` and `fat_str_concat_arena` (`compiler/src/rt/string_rt.vri`).
   - Switched `sem_types_intern.vri` (`array`/`ref`/`flux`/`tuple`/`func`) and `typecheck/{compatibility,record_facts,eval,walk_stmt}.vri` to construct lookup keys in `arena:` via `fat_str_*_arena`, persisting to TLSF only on unique type-table miss; removed TLSF `fat_str_slice` leak in `walk_stmt.vri`.
   - Converted `g_pass6_fn_ret_cache` (`sem_pass6_typecheck.vri`) from O(N) linear scan to a 65,536-slot O(1) open-addressing hash table.
   - Replaced millions of TLSF `fat_str_concat`/`fat_str_slice` lookup keys across `layout/{field_layout,enum_names}.vri` and `ast_to_mir/context.vri` with zero-alloc `hash_table_lookup_qualified` and `arena:` + `*_arena`.
5. **Pillar 5 — Streaming Parallel AST→ARM64 Lowering (`step_parallel_worklist.vri`, `step_parallel.vri`, `mc_encoder_arm64/{stream,mc_encoder_arm64}.vri`, `step_stream.vri`):**
   - Added modular `compiler/src/main/driver/pipeline/step_parallel_worklist.vri` (registered in `compiler/module.list`, `compiler/src/entry.vri`, `compiler/src/main/driver/pipeline.vri`, and synced into `compiler/generated/virc.vri`) building a deterministic SoA AST worklist with a sound superset leaf-inline filter (`vircAstMayBeInlineLeaf`), so only tiny straight-line leaf candidates are pre-lowered for `-O2` inlining.
   - Streamed each function's entire `AST → HIR → MIR → SSA → MIR-opt → LIR → RegAlloc → MC → ARM64` pipeline inside one per-function native `arena:` per worker (zero upfront whole-program MIR materialization before `sys_fork`).
   - Added `mc_arm64_stream_add_str_frag` and serialized chunk string-data fragments through `MAP_SHARED` shm header offsets `80`/`88`, merging them in deterministic chunk order `0..C-1`.
   - Guarded `vir_free(mp)` in `step_stream.vri` with `rt_ptr_in_bump_arena(mp) == 0`.

## 5. Changes by Component

### `compiler/src/frontend/source_manager.vri`
- change: Inline 64-bit packed `SourceSpan` handles for single-line spans with on-demand byte offset lookup.
- reason: Eliminate ~1.1M individual TLSF `vir_alloc(64)` `SourceSpan` allocations (~90 MiB) during lexing.
- impact: Cuts frontend TLSF footprint by ~90 MiB with zero behavioral change to diagnostics.

### `compiler/src/rt/{syscall.vri, alloc/mmap_core.vri, alloc.vri, string_rt.vri}`
- change: Added `sys_madvise`, `rt_bump_curr`, `rt_bump_reclaim_os_pages`, `fat_str_new_arena`, and `fat_str_concat_arena`.
- reason: Enable explicit OS physical page reclamation after large phase/monster-function `MIR_MEM_RESET` and zero-TLSF temporary string construction inside `arena:`.
- impact: Returns dead bump pages to macOS/Linux OS immediately and eliminates millions of short-lived TLSF string allocations.

### `compiler/src/semantic/{semantic.vri, sem_types_intern.vri, sem_pass6_typecheck.vri, typecheck/{compatibility,record_facts,eval,walk_stmt}.vri}`
- change: Reclaim OS pages after Semantic `arena:` exit; arena-scoped lookup keys in type interning and Pass 6; 65,536-slot O(1) open-addressing `g_pass6_fn_ret_cache`.
- reason: Eliminate Semantic TLSF lookup-key leaks and Pass 6 O(N^2) linear return-cache scans.
- impact: Faster Pass 6 and lower post-Semantic baseline (`524.53 MiB` peak).

### `compiler/src/lower/ast_to_mir/{builder.vri, context.vri, layout/{field_layout.vri, enum_names.vri}}` & `compiler/src/ir/mir/{mir.vri, mir_cfg.vri, mir_ssa.vri, opt/{context,target,arc,guard_facts,cfg,inlining,escape,loops_advanced,loop_vectorize}.vri}`
- change: Migrated MIR structures/vectors and optimizer scratch to native bump arena (`avec_*` / `Entity(...)`), made `mir_block_insert_before_terminator` in-place, fixed the 418 MiB `target.vri` TLSF leak, switched AST→MIR lookups to zero-alloc qualified lookup / `arena:`, and removed unsafe nested `arena:` scopes in `mir_cfg.vri` and `mir_ssa.vri`.
- reason: Eliminate all per-function TLSF growth and manual frees in MIR lowering and optimization.
- impact: Eliminates >450 MiB of backend TLSF leaks (`-j 1` backend adds only `+0.02 MiB` over Semantic peak!).

### `compiler/src/ir/lir/{lir.vri, lir_liveness.vri, lir_interference.vri, lir_regalloc_color.vri, regalloc/{rewrite.vri, linear_scan.vri}}`, `compiler/src/lower/{lir_lower.vri, lir_to_mc/common.vri}`, `compiler/src/backend/{opt_backend_generic.vri, mc_encoder_arm64/{relax.vri, stream.vri, mc_encoder_arm64.vri}}`, `compiler/src/ir/mc/mc.vri`
- change: Full native bump-arena migration for LIR/Liveness/IG/IRC/Spill-Rewrite/MC buffers and relaxation tables (`mc_get_bump_mode() == 1`); deterministic chunk string-fragment shm merge; removed unsafe inner `arena:` scopes in `lir_interference.vri`, `lir_regalloc_color.vri`, `lir_lower.vri`, and `opt_backend_generic.vri`.
- reason: Achieve zero TLSF growth across LIR lowering, register allocation (`0 MB` TLSF measured across all 8,526 functions), and ARM64 streaming codegen.
- impact: Zero TLSF churn in backend, faster compilation, and 100% deterministic parallel output.

### `compiler/src/main/driver/pipeline/{step_frontend.vri, step_parallel_worklist.vri, step_parallel.vri, step_stream.vri}`, `compiler/module.list`, `compiler/src/entry.vri`, `compiler/src/main/driver/pipeline.vri`, `compiler/generated/virc.vri`
- change: Added `step_parallel_worklist.vri`; moved per-function AST→HIR→MIR lowering inside worker `arena:` scopes with bounded leaf-inline pre-lowering; reclaimed OS pages on frontend reset and >4 MiB monster-function resets; synced monolithic bundle.
- reason: Eliminate holding all 8,526 `MirFunc`s and ~600k `HirNode`s in the parent before `sys_fork`.
- impact: Dropped `-j 4/-j 8` parent peak footprint from `1,161.3 MiB → 524.53 MiB` (`-54.8%`) and wall time from `18.00 s → 14.14 s` (`-j 4`) / `16.30 s → 13.25 s` (`-j 8`).

## 6. Deviations from Plan

- **418 MiB TLSF Leak in `opt/target.vri` (Discovered via 4-Phase `g_heap.used` Probe):** After initial Pillar 1–5 integration dropped `-j 4` to `524.5 MiB`, `-j 1` still showed `867.3 MiB`. A temporary 4-phase heap probe isolated `+418 MiB` in `mir_opt_run_all` (`target.vri:410-412` allocating `vreg_const`/`has_const`/`def_cnt` via `vec_new_cap_rt` without freeing). Converting them to `avec_new_zeroed_rt` brought `-j 1` down to `524.55 MiB` (matching `-j 4/-j 8` within `0.02 MiB`). The temporary probe was cleanly reverted before the final 3-stage bootstrap.
- **Unsafe Nested `arena:` Removal (Aligned with `VIR-SPC-0005`):** Stage 2 self-hosting caught two subtle inner-`arena:` lifetime bugs (`opt_generic_lir_merge_blocks` growing outer `avec` `binstrs`, and `mir_ssa.vri` allocating bump `MirPhi`/`MirOperand` inside inner `arena:` / triggering unintended `MIR_MEM_PROMOTE`). Removing those nested `arena:` scopes kept all allocations cleanly scoped to the single per-function `arena:` with zero escape hazards.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| `python3 tools/sync_virc.py --check && ./bin/vir-pass-check` | PASS | `0` errors across 5 architecture gates; `virc.vri` synchronized |
| 3-Stage Bit-Exact Bootstrap (`Stage 2 -j 4`, `Stage 3 -j 1/-j 4/-j 8`) | PASS | `cmp` exit `0`, SHA-256 `a570c3f280acdd578bb6ef172d0a2233d2ed7a71b2b0b3938241b3d579908b92` |
| Tool Rebuilds (`build_vir_lsp.py`, `build_viron.py`) | PASS | `vir-lsp 1.3.2` (`3921bbb3...`) & `viron 2.1.0` (`1ba18561...`) rebuilt cleanly |
| `./bin/module-resolver-test` | PASS | `20/20` tests passed |
| `./bin/vir-test --manifest tests/memory_contract/manifest.tsv -O2` | PASS | `150/150` PASS (`VIR-SPC-0005` full memory contract at `-O2`) |
| `./run_tests.sh 30` (Operator Precedence & Edge Contracts) | PASS | `54/54` PASS (`25/25` `-O0`, `25/25` `-O3`, + 4 e2e) |
| `./run_tests.sh 10` (Operators & Arithmetic/Bitwise/Logic) | PASS | `63/63` PASS |
| `./run_tests.sh 9` (Control Flow & Contracts) | PASS | `91/91` PASS (`28/28` `-O0`, `28/28` `-O3`, + 35 e2e) |
| `./run_tests.sh 22` (Async & Task Concurrency) | PASS | `27/27` PASS (including all 6 semantic oracle controls & target rejections) |
| `./run_tests.sh lsp-completion` | PASS | `ALL LSP SUITES PASSED` (`handshake` 4/4, `completion_contract` 7/7) |
| `./bin/vir-stdlib-check --validate-inventory --smoke --virc ./bin/virc` | PASS | `296/296` stdlib conformance PASS, inventory `0` errors, baseline PASS |
| `./run_tests.sh viron-web` | PASS | `-O0` & `-O3`: `56/56` web, `3/3` package, `9/9` local lifecycle, POSIX child & runner PASS |
| `perl tools/check_noncanonical_vir_syntax.pl` | PASS | `2916` files verified canonical |

### Regression

Zero regressions across all compiler, memory-contract (`150/150`), semantic, optimizer, async, LSP, stdlib (`296/296`), and Viron suites.

### Conformance

All modified files obey Vir canonical syntax (`VIRC-ISS-0048`), architecture boundaries (`./bin/vir-pass-check`), and `VIR-SPC-0005` native arena lifetime semantics.

## 8. Acceptance Criteria

- [x] `SourceSpan` packed inline at creation time in `source_manager.vri` (eliminating ~90 MiB Lexer TLSF slab).
- [x] `sys_madvise` + `rt_bump_reclaim_os_pages` reclaims dead Lexer, Semantic, and monster-function bump pages back to the OS immediately on `arena:` exit.
- [x] Backend IR/regalloc (`mir_block_insert_before_terminator`, `mir_phi_new`, cache-miss operands, `target.vri`, `lir_liveness`, `lir_interference`, `lir_regalloc_color`, `mc`) zero-leak bump-arena migrated (backend adds only `+0.02 MiB` over post-Semantic peak).
- [x] Pass 6 (`pass6WalkFuncDef` / type interning / `eval` / `walk_stmt`) runs with native bump `arena:` lookup keys and O(1) hashed `g_pass6_fn_ret_cache`.
- [x] Parallel ARM64 pipeline streams AST→HIR→MIR→LIR→MC→ARM64 per function inside worker `arena:` (zero 8,526-function MIR retention before fork).
- [x] 3-stage bootstrap is 100% bit-exact (`-j 1 == -j 4 == -j 8`), peak RAM dropped to `524.55 MiB` (`-j 1`) / `524.53 MiB` (`-j 4/-j 8`, well below the `< 650 MiB` / `< 550 MiB` targets), and all verification suites pass.

## 9. Known Limitations

- The remaining `~524.5 MiB` baseline peak occurs during Frontend/Semantic before backend lowering starts and is dominated by persistent parsed AST nodes (~400k+ TLSF `AstNode`s + child vectors) and persistent `sem_facts` tables. Reducing peak RAM significantly below `~520 MiB` would require compact/SoA AST node storage (out of scope for `VIRC-ISS-0153`).

## 10. Remaining Work

None for `VIRC-ISS-0153`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0153`
- `VIRC-PLN-0131`
- `VIRC-ISS-0152`
- `VIRC-RPT-0157`
- `VIR-SPC-0005`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-14 | Final closure report with `VIR-SPC-0005` alignment audit, measured RAM & wall-time benchmarks (`524.53 MiB` peak, `14.14 s` `-j 4`), bit-exact 3-stage hashes, and full suite verification for `virc 2026.2.72`. |
