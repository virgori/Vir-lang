---
id: "VIRC-RPT-0157"
type: "REPORT"
domain: "VIRC"
title: "Native Arena Migration and In-Place LIR Compaction Verification (virc 2026.2.71)"
status: "ACCEPTED"
created: "2026-12-14"
updated: "2026-12-14"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "ir/lir"
  - "ir/hir"
  - "backend/opt_backend"
  - "semantic"
  - "lower/ast_to_mir"
related:
  issues:
    - "VIRC-ISS-0152"
  plans:
    - "VIRC-PLN-0130"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "memory"
  - "arena"
  - "performance"
  - "bootstrap"
---

# VIRC-RPT-0157 — Native Arena Migration and In-Place LIR Compaction Verification (virc 2026.2.71)

## 1. Executive Summary

Migrated non-escaping scratch vectors across the MIR optimizer, LIR backend optimizer, semantic passes (Pass 7 CFA & Pass 9 ConstFold), HIR AST map, and AST→MIR lowering to Vir's native `arena: ... end` + `avec_new_*` memory model, combined with zero-allocation in-place compaction for LIR post-RA optimization (`virc 2026.2.71`).

Self-compiling `compiler/src/entry.vri` (`-O2`, 8,509 functions) achieved **100% bit-exact 3-stage determinism** across `-j 1`, `-j 4`, and `-j 8` (SHA-256 `0beda7a92e7705cf1224318ba877b956b80a5220877a753bc1f430ebb93b6a19`) with measurable reductions in both peak RAM and wall time:

| Metric (`compiler/src/entry.vri`, `-O2`) | `virc 2026.2.70` | `virc 2026.2.71` | Delta |
|---|---:|---:|---:|
| `-j 1` max RSS | `1,567.3 MiB` | **`1,356.8 MiB`** | **`-210.5 MiB` (`-13.4%`)** |
| `-j 1` peak memory footprint | `1,738.7 MiB` | **`1,642.3 MiB`** | **`-96.4 MiB` (`-5.5%`)** |
| `-j 4` wall time | `20.18 s` | **`18.00 s`** | **`-2.18 s` (`-10.8%`)** |
| `-j 4` max RSS (parent) | `1,172.9 MiB` | **`1,111.4 MiB`** | **`-61.5 MiB` (`-5.2%`)** |
| `-j 4` peak footprint (parent) | `1,224.3 MiB` | **`1,161.3 MiB`** | **`-63.0 MiB` (`-5.1%`)** |
| `-j 8` wall time | `18.25 s` | **`16.30 s`** | **`-1.95 s` (`-10.7%`)** |
| `-j 8` max RSS (parent) | `1,221.8 MiB` | **`1,165.9 MiB`** | **`-55.9 MiB` (`-4.6%`)** |
| `-j 8` peak footprint (parent) | `1,223.3 MiB` | **`1,162.4 MiB`** | **`-60.9 MiB` (`-5.0%`)** |
| `-j 8` combined RSS (`ps` sum, incl. COW) | `3,048.5 MiB` | **`2,901.4 MiB`** | **`-147.1 MiB` (`-4.8%`)** |

## 2. Source Issues

- `VIRC-ISS-0152`

## 3. Source Plans

- `VIRC-PLN-0130`

## 4. Implementation Summary

All migrations obeyed strict zero-escape lifetime auditing (never allocating escaping `MirBlock`/`MirInstr`/`LirBlock`/`LirInstr`/`ScopeNode` inside inner `arena:` scopes):

1. **MIR Optimizer (`compiler/src/ir/mir/opt/`):**
   - Wrapped pure analysis passes (`mir_affine_tiling_body_legality`, `mir_loop_reductions_ok`, `mirVerifyCfgSsa`) and loop-region legality scratch (`loop1_blocks`, `nest_idxs`) in explicit `arena: ... end` blocks with `avec_new_*`.
   - Switched scratch tables in `inlining.vri` (`arg_vals`, `param_vregs`) and `target.vri` (`pred_vals`, `pred_has_avail`, `hot`) to `avec_new_*`, freed replaced block heads in `mir_opt_try_inline_at`, and removed redundant manual `vec_free_rt` calls on arena vectors across `arc.vri`, `escape.vri`, `sccp.vri`, and `propagate.vri`.
2. **LIR Backend Optimizer & RegAlloc (`compiler/src/backend/`, `compiler/src/ir/lir/`, `compiler/src/lower/`):**
   - Migrated `opt_generic_lir_cfg_prune`, `opt_generic_lir_merge_blocks`, and `opt_post_ra_elim_dead_spills` in `opt_backend_generic.vri` to native `arena: ... end` + `avec_new_*` and zero-leak in-place instruction compaction (`vec_clear_rt`, `vec_truncate_rt`) instead of allocating ~250,000+ replacement TLSF `vec_new_rt()` instruction lists per compile.
   - Switched `opt_post_ra_clean_block` scratch (`alias`, `reg_slot`) to `avec_new_*` and compacted Nops in-place (`vec_truncate_rt`).
   - Eliminated leaked replacement instruction vectors in `opt_backend_run_tco` (`opt_backend.vri`) and `mc_arm64_relax_module` (`relax.vri`), migrated `lir_allocate_registers` (`lir_regalloc.vri`) scratch to `arena:`, and removed redundant `vec_free_rt` on `avec_new_*` in `lir_lower.vri`, `regalloc/rewrite.vri`, and `lir_to_mc/arm64.vri`.
3. **Semantic Passes (`compiler/src/semantic/`):**
   - Wrapped Pass 7 (`pass7_analyze_cfa`) and Pass 9 (`pass9_const_fold`) in dedicated `arena: ... end` scopes with isolated local `ScopeTree` instances (preventing outer `ScopeTree.scopes` bump-growth escape discovered during Stage 2 self-hosting).
   - Added per-function `arena:` scopes for Pass 7 out-param analysis (`sem_pass7_cfa.vri`) and error-flow validation (`cfa/error_flow.vri`), and per-`@precomp` `arena:` scopes in Pass 9 (`constfold/walk.vri`). Verified Pass 8 (`borrow/walk_func.vri`) already isolates each function in `arena:`.
4. **HIR & AST→MIR Scratch (`compiler/src/ir/hir/`, `compiler/src/lower/ast_to_mir/`):**
   - Replaced per-function bump-allocated HIR AST lookup tables (`hir.vri`) with a generation-stamped O(1)-reset reusable table (`g_hir_map_*`), eliminating ~8,509 unscoped bump allocations during parallel lowering.
   - Deferred `scan_arena_escaped_vars` until after `should_enable_loop_auto_arena` succeeds across all 5 loop lowering paths (`loops.vri`, `error.vri`, `pattern.vri`), guarded small `case` jump-table scans (`child_count >= 13`), wrapped `scan_arena_escaped_var` in `arena:`, and removed wasted/leaked scratch allocations in `async_arena.vri` and `jumps.vri`.

## 5. Changes by Component

### `compiler/src/ir/mir/opt/{loop_affine.vri, loop_legality.vri, loops_advanced.vri, snapshot.vri, inlining.vri, target.vri, escape.vri, arc.vri, sccp.vri, propagate.vri}`
- change: Wrapped non-escaping analysis tables in `arena: ... end` + `avec_new_*`, freed replaced block heads in `inlining.vri`, removed redundant `vec_free_rt` on arena vectors.
- reason: Eliminate early-return TLSF leaks and manual scratch frees in MIR optimizer passes.
- impact: Zero TLSF scratch leaks in MIR opt; cleaner code aligned with Vir's native arena model.

### `compiler/src/backend/{opt_backend_generic.vri, opt_backend.vri, mc_encoder_arm64/relax.vri}` & `compiler/src/ir/lir/{lir_regalloc.vri, regalloc/rewrite.vri}` & `compiler/src/lower/{lir_lower.vri, lir_to_mc/arm64.vri}`
- change: Wrapped CFG prune, block merge, dead-spill elimination, and legacy linear scan scratch in `arena: ... end`; replaced allocating LIR block rewrites with in-place `vec_clear_rt`/`vec_truncate_rt` compaction.
- reason: `opt_post_ra_clean_block`, `opt_generic_lir_merge_blocks`, `opt_generic_lir_cfg_prune`, and `opt_post_ra_elim_dead_spills` previously leaked replacement `vec_new_rt()` instruction vectors on every LIR block (~250k+ blocks per self-compile).
- impact: Primary driver of `-210.5 MiB` `-j 1` max RSS reduction and `~2 s` wall-time speedup.

### `compiler/src/semantic/{semantic.vri, sem_pass7_cfa.vri, cfa/error_flow.vri, constfold/walk.vri}`
- change: Wrapped Pass 7 and Pass 9 in `arena:` with isolated pass-local `ScopeTree`s, plus per-function `arena:` in Pass 7 and per-`@precomp` `arena:` in Pass 9.
- reason: Reclaim Pass 7/9 scratch and dummy `ScopeNode` stacks immediately instead of pinning them in `semantic_run`'s outer arena.
- impact: Reduced parent pre-fork RAM footprint (`-63 MiB` at `-j 4`) with zero escape hazards.

### `compiler/src/ir/hir/hir.vri` & `compiler/src/lower/ast_to_mir/stmt_control/{loops.vri, error.vri, pattern.vri, async_arena.vri, arena_scan.vri, jumps.vri}`
- change: Generation-stamped O(1)-reset HIR AST lookup map; lazy loop escape scanning only when loop auto-arena is enabled; guarded `case` jump-table scan; scoped `arena_scan` helper; eliminated leaked `g_arena_mark_stack` temp vector.
- reason: Eliminate unscoped bump/TLSF scratch allocations across 8,509 functions during AST→HIR→MIR lowering.
- impact: Lower pre-fork parent footprint (`-63 MiB`) and faster AST→MIR lowering (`-2 s` total wall time).

## 6. Deviations from Plan

- **ScopeTree Isolation Fix (Discovered in Stage 2):** Initial Pass 7 `arena:` wrapping reused `semantic_run`'s outer `scopes` (`avec`), causing `scope_push`'s vector growth inside Pass 7's inner `arena:` to store an inner-arena pointer into the outer `ScopeTree` (triggering SIGSEGV in Pass 9 `scope_pop`). Resolved by instantiating isolated pass-local `ScopeTree` objects inside Pass 7 and Pass 9's `arena:` blocks, matching Pass 8's existing design.
- **Additional In-Place LIR Compaction & HIR Map Reuse:** Beyond converting scratch vectors to `arena:`, audit revealed ~250k leaked LIR instruction vectors in `opt_backend_generic.vri` and 8,509 unscoped HIR maps in `hir.vri`; fixing these alongside the `arena:` migration delivered the measured `-210.5 MiB` RSS and `-2 s` wall-time gains.
- **`cfg.vri`, `loop_tiling_phase2.vri`, `loop_vectorize.vri`, `recursion_reduce.vri`:** Audited and intentionally left with `vec_new_rt()` on escaping `MirBlock.head` / `MirPhi` vectors because `vircParallelReleaseMirVecs` explicitly frees those persistent IR vectors via `vec_free_rt`.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| `python3 tools/sync_virc.py --check && ./bin/vir-pass-check` | PASS | `0` errors across 5 architecture gates; bundle synchronized |
| 3-Stage Bit-Exact Bootstrap (`-j 1`, `-j 4`, `-j 8`) | PASS | `ALL_STAGES_AND_WORKERS_BIT_EXACT`, SHA-256 `0beda7a92e7705cf1224318ba877b956b80a5220877a753bc1f430ebb93b6a19` |
| Tool Rebuilds (`build_vir_lsp.py`, `build_viron.py`) | PASS | `vir-lsp 1.3.2` & `viron 2.1.0` rebuilt cleanly with `virc 2026.2.71` |
| `./bin/module-resolver-test` | PASS | `20/20` tests passed |
| `./run_tests.sh 30` (Operator Precedence & Edge Contracts) | PASS | `100% PASS` (including `25/25` `-O0` & `25/25` `-O2`) |
| `./run_tests.sh 10` (MIR/LIR Optimizations) | PASS | `100% PASS` |
| `./run_tests.sh 9` (Semantic & Compiler Contracts) | PASS | `100% PASS` (including `28/28` `-O0` & `28/28` `-O2`) |
| `./run_tests.sh 22` (Diagnostics & Error Flow) | PASS | `100% PASS` (including all 6 semantic oracle controls) |
| `./run_tests.sh lsp-completion` | PASS | `ALL LSP SUITES PASSED` |
| `./bin/vir-stdlib-check --validate-inventory --smoke --virc ./bin/virc` | PASS | Inventory & security-tier gates valid + smoke baseline PASS |
| `./run_tests.sh viron-web` | PASS | `-O0` & `-O3`: `56/56` web, `3/3` package, `9/9` local lifecycle, POSIX child & runner PASS |
| `perl tools/check_noncanonical_vir_syntax.pl` | PASS | `2915` files verified canonical |

### Regression

Zero regressions across all compiler, semantic, optimizer, LSP, stdlib, and Viron suites.

### Conformance

All modified files obey Vir canonical syntax (`VIRC-ISS-0048`), architecture boundaries (`./bin/vir-pass-check`), and `VIR-SPC-0005` arena lifetime safety.

## 8. Acceptance Criteria

- [x] Non-escaping scratch vectors in unmigrated `ir/mir/opt/` passes migrated to `arena:` + `avec_new_*` (removing manual scratch `vec_free_rt`).
- [x] Non-escaping scratch vectors in `backend/opt_backend_generic.vri` and `opt_backend.vri` migrated to `arena:` + `avec_new_*`.
- [x] Pass 7 (`cfa`), Pass 9 (`constfold`), and safe per-function scratch in Pass 8 (`borrow/walk_func.vri`) wrapped in `arena:`.
- [x] Unscoped `avec_new_*` / scratch in `lower/ast_to_mir/` wrapped in `arena:` / eliminated.
- [x] Measurable reduction in `-j 1` (`-210.5 MiB` max RSS, `-96.4 MiB` peak footprint) and parent/worker peak RAM (`-63.0 MiB` parent footprint at `-j 4`, `-147.1 MiB` combined RSS at `-j 8`) with 100% bit-exact 3-stage bootstrap (`-j 1 == -j 4 == -j 8`) and zero regressions across all suites.

## 9. Known Limitations

- `ast_lower_program` in parallel mode still retains all 8,509 `MirFunc`s and their `HirNode`s on the global bump heap until `sys_fork` (contributing to the ~1.16 GiB parent baseline), because `MirFunc` and `HirNode` share the same bump allocator during `ast_lower_func`. Separating AST/HIR temporary slabs from persistent MIR slabs would require a dual-arena bump allocator and is out of scope for this issue.
- `-j 4` `ps_sum_all` (which double-counts COW shared pages across 5 processes) varies slightly with OS paging timing (`2,272–2,558 MiB`), whereas parent physical `peak_footprint` (the authoritative macOS metric) dropped consistently from `1,224.3 MiB` to `1,161.3 MiB`.

## 10. Remaining Work

None for `VIRC-ISS-0152`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0152`
- `VIRC-PLN-0130`
- `VIRC-RPT-0156`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-14 | Final closure report with measured RAM, timing, bit-exact bootstrap, and full suite verification for `virc 2026.2.71`. |
