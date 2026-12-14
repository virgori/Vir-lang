---
id: "VIRC-ISS-0123"
type: "ISSUE"
domain: "VIRC"
title: "Compiler self-build suffers severe compile-time bottlenecks, unmanaged RAM leaks, manual scratch frees, and suboptimal arena block algorithms"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-11-29"
updated: "2026-12-07"
owners:
  - "compiler"
components:
  - "runtime"
  - "lowering"
  - "optimizer"
  - "ir"
  - "backend"
  - "driver"
  - "performance"
related:
  issues:
    - "VIRC-ISS-0109"
    - "VIRC-ISS-0122"
  plans:
    - "VIRC-PLN-0105"
    - "VIRC-PLN-0115"
  reports:
    - "VIRC-RPT-0124"
    - "VIRC-RPT-0125"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "memory-leak"
  - "arena"
  - "algorithm"
  - "self-host"
  - "codegen"
---

# VIRC-ISS-0123 — Compiler self-build suffers severe compile-time bottlenecks, unmanaged RAM leaks, manual scratch frees, and suboptimal arena block algorithms

## 1. Summary

Although `VIRC-ISS-0109` eliminated the catastrophic `-O0` register-allocation stall and `VIRC-ISS-0122` migrated compiler internals off untyped raw-offset accesses, full self-hosting compilation of `compiler/generated/virc.vri` (`5.29 MB`, `3,423` functions) on `virc 2026.2.42` (`macos-arm64`) still consumes **`120.38 s` / `3.99 GiB` peak footprint at `-O0`** and **`165.99 s` / `4.508 GiB` peak footprint at `-O1`** (~850× source-to-RAM amplification and ~32 KB/s compile throughput). Direct profiling (`--timings`, macOS `sample`) and source audit expose three compound root causes: (1) quadratic $O(N_{\text{calls}} \times N_{\text{syms}})$ linear symbol verification in `mc_verify` / `mc.vri` burning **89.4%** of the entire codegen phase; (2) compiler scratch containers (`vec_new_rt`, `sb_new`, `bvec_new`) allocating exclusively on global TLSF `vir_alloc` (766 `vec_new*` sites vs. 173 manual `vec_free_rt` calls), bypassing `arena: ... end` and leaking gigabytes across 3,423 functions; and (3) multiple algorithmic defects in Vir's `arena:` block engine ($O(K)$ linear `rt_is_arena_block`, whole-arena `X28` promotion range instead of sub-arena `mark_vreg`, recursive DFS promotion into a never-freed permanent heap, missing `MIR_MEM_RESET` on bare void `out`, single-level `escape.vri` analysis, and broken automatic loop-arena detection).

## 2. Context

- Compiler baseline: `./bin/virc 2026.2.42 (self-hosted)` on `macos-arm64` (Apple Silicon), `compiler/generated/virc.vri` (`5,291,133` bytes, `958,297` tokens, `5,462` top-level AST nodes, `3,423` functions).
- Prior milestone `VIRC-ISS-0109` (`VIRC-RPT-0123`) brought `-O0` down from stalled `>18 min / 9.5 GiB` to `110.82 s / 3.98 GiB`, and `-O1` down from `464.52 s / 5.45 GiB` to `154.25 s / 4.49 GiB`, largely by adding manual `vec_free_rt` calls in select passes while leaving `mc_verify`, `mir/opt/*` passes, `semantic/*` passes, and the `arena:` runtime/lowering engine unoptimized.
- Vir's language memory model (`VIR-SPC-0005`) is explicitly designed around deterministic $O(1)$ lexical/sub-arena reclamation (`arena: ... end`) without manual `free` calls.

## 3. Expected Behavior

1. **Optimized `arena:` block runtime & compiler algorithm:**
   - `rt_is_arena_block` verifies bump-arena provenance in **$O(1)$** time rather than walking every prior allocation from `arena_start`.
   - `MIR_MEM_PROMOTE` scopes promotion strictly to the exiting sub-arena range **`[mark_vreg, bump_curr)`** (not the whole process arena `[X28, bump_curr)`), skips known scalar types (`int`/`float`/`bool`), and traverses reachable object graphs iteratively (Cheney-style BFS, zero recursion stack overflow) with reusable scoped promotion when exiting nested arenas.
   - All exits from an `arena:` block — including bare void `out`, `break`, `skip`, `throw`, and `resume revert` — deterministically emit a single coalesced `MIR_MEM_RESET` to the outermost exited mark.
   - `mir_opt_escape_analysis_and_arena_promotion` tracks nested arena frames via a stack, deduplicates promotions in $O(1)$, and elides dead empty `MIR_MEM_MARK` / `MIR_MEM_RESET` pairs.
2. **Automatic arena-scoped reclamation for compiler temporary structures without manual `free`:**
   - Temporary scratch vectors and string builders inside compiler passes (`mir/opt/*`, `mir_cfg`, `mir_ssa`, `lir_*`, `mc_verify`, `semantic/*`, driver logging) allocate from the active bump arena (`avec_*` / `sb_new_arena` inside `arena: ... end`) and are reclaimed automatically in $O(1)$ at block exit with zero manual `vec_free_rt` / `sb_free` calls.
   - Surviving IR collections use in-place compaction (`vec_truncate_rt`) instead of allocating and leaking replacement vectors per block.
3. **Elimination of quadratic codegen/compiler bottlenecks and severe RAM amplification:**
   - `mc_verify` and `mc_trusted_symbol_ptrs` perform **$O(1)$** hash-table lookups instead of $O(S)$ linear scans.
   - Self-build compile time and peak RAM footprint drop substantially below `virc 2026.2.42` baselines across both `-O0` and `-O1`.

## 4. Actual Behavior

1. **Quadratic `mc_verify` dominates codegen (`89.4%` of codegen CPU):**
   - `compiler/src/ir/mc/mc_verify.vri:24-52` (`mc_verify_is_known_ptr`, `mc_verify_get_known_ptr_len`) and `compiler/src/ir/mc/mc.vri:567-580` (`mc_trusted_symbol_ptr_len`) perform linear scans over `g_mc_verified_ptrs` and `g_mc_trusted_symbol_ptrs` (~25,000 entries on `virc.vri`) on every symbol operand in every function.
   - On `tests/backend_convergence/test_mc_roundtrip.vri` (`1,327` functions), `codegen` takes **`7,251 ms`** out of `12,179 ms` (`59.5%` of `-O0` compile time), and live macOS `sample` shows `3,771 / 4,220` (`89.4%`) of codegen samples inside `mc_verify_get_known_ptr_len` / `mc_verify_is_known_ptr` / `mc_trusted_symbol_ptr_len` -> `vec_get_rt`.
2. **Massive unmanaged RAM leaks from TLSF scratch containers bypassing `arena:`:**
   - Static audit of `compiler/src/` (excluding `bootstrap/` and `rt/`) shows **766** `vec_new*` call sites vs. only **173** `vec_free_rt` calls, **142** `vir_alloc` calls, and only **58** `arena:` blocks.
   - Virtually all MIR optimization passes (`dce.vri`, `sccp.vri`, `gvn.vri`, `propagate.vri`, `constfold.vri`, `cfg.vri`, `sroa.vri`, `loops.vri`, `loops_advanced.vri`, `loop_vectorize.vri`, `loop_tiling_phase2.vri`, `target.vri`, `target_arm64.vri`, `arc.vri`, `slp.vri`) allocate multiple TLSF vectors (`uses`, `def_ins_tab`, `def_phi_tab`, `worklist`, `new_instrs`, `new_phis`) on every pass invocation across all 3,423 functions and never reclaim them.
   - Even inside explicit `arena:` blocks (`step_frontend.vri`, `step_backend.vri`, `cli_ui.vri`), `sb_new()` and `vec_new_rt()` allocate on global TLSF `vir_alloc`, forcing manual `sb_free`/`vec_free_rt` calls and leaking whenever omitted.
3. **Algorithmic defects in the `arena:` block runtime and lowering:**
   - `compiler/src/rt/alloc/mmap_core.vri:149-164` & `compiler/src/bootstrap/prelude/alloc_prelude.vri:195-210`: `rt_is_arena_block` walks linearly $O(K)$ from `arena_start` through every prior bump allocation.
   - `compiler/src/lower/lir_to_mc/arm64.vri:2090-2092`, `x86_64.vri:2466-2474`, `lir_codegen/intrinsics.vri:852-860`: `MIR_MEM_PROMOTE` passes whole-process `arena_base` (`X28`/`R15`) instead of the current `arena:` block's `mark_vreg`, causing `rt_promote_graph` to copy outer-arena objects into the never-freed permanent heap `[X28+32752]`.
   - `compiler/src/rt/alloc/promote.vri:93-103` & `lir_codegen/rt_stubs_base.vri:223-263`: `rt_promote_graph` uses unbounded recursive DFS and promotes into a never-reclaimed permanent heap.
   - `compiler/src/lower/ast_to_mir/stmt_control/jumps.vri:135-145`: bare void `out` inside an `arena:` block skips `MIR_MEM_RESET` completely (because the reset loop is nested inside `if child_count > 0 do`), leaking the entire arena on early void return; nested unwinds also emit $D$ redundant `MIR_MEM_RESET` instructions.
   - `compiler/src/lower/ast_to_mir/expr.vri:1783-1797` & `arena_scan.vri:17-88`: automatic loop-iteration arena mark/reset only recognizes `AstType.ArrayLiteral` and disables itself whenever any scalar loop counter (`i = i + 1`) is assigned.
   - `compiler/src/ir/mir/opt/escape.vri:183-273`: uses a single boolean `in_arena` instead of a nested arena frame stack, performs $O(A \cdot P)$ duplicate scanning, and never elides empty `MARK`/`RESET` pairs.

## 5. Reproduction

```sh
# 1. Full self-build -O0 and -O1 baseline
/usr/bin/time -l ./bin/virc --timings -O0 compiler/generated/virc.vri -o /tmp/virc_o0
/usr/bin/time -l ./bin/virc --timings -O1 compiler/generated/virc.vri -o /tmp/virc_o1

# 2. Codegen hotspot reproduction
/usr/bin/time -l ./bin/virc --timings -O0 tests/backend_convergence/test_mc_roundtrip.vri -o /tmp/mc_o0
```

## 6. Evidence

- `CONFIRMED` (`virc 2026.2.42`, `macos-arm64`, `/usr/bin/time -l`):
  - Full self-build `-O0`: **`120.38 s`** real, **`4,287,679,968 B` (`3.99 GiB`)** peak memory footprint, `4,289,544,192 B` max RSS.
  - Full self-build `-O1` (Stage-2 / Stage-3): **`165.99 s` / `166.07 s`** real, **`4,840,017,760 B` / `4,840,165,216 B` (`4.508 GiB`)** peak memory footprint.
  - `test_mc_roundtrip.vri -O0`: **`12.28 s`** real (`read=0 preprocess=191 lex=154 parse=130 semantic=2013 lower=2309 codegen=7251 link=138 ms`), **`1,040,876,720 B` (`0.97 GiB`)** peak footprint.
  - `test_mc_roundtrip.vri -O1`: **`16.75 s`** real (`semantic=2043 lower=6826 codegen=7168 ms`), **`1,126,679,728 B` (`1.05 GiB`)** peak footprint.
- `CONFIRMED` (macOS `sample` of `./bin/virc -O0 test_mc_roundtrip.vri` during `codegen`, `5,014` samples):
  - `3,771 / 4,220` (`89.4%`) of codegen samples spent in `mc_verify_module -> mc_verify_function -> mc_verify_inst -> mc_verify_opnd_sym -> mc_verify_is_valid_symbol_tagged -> mc_verify_get_known_ptr_len / mc_verify_is_known_ptr / mc_trusted_symbol_ptr_len -> vec_get_rt`.
- `CONFIRMED` (direct static audit of `compiler/src/`):
  - `766` `vec_new*` calls vs. `173` `vec_free_rt` calls; `142` `vir_alloc` calls; `58` `arena:` blocks.
  - Direct source references: `mmap_core.vri:149-164`, `alloc_prelude.vri:195-210`, `promote.vri:16-106`, `lir_to_mc/arm64.vri:2077-2100`, `jumps.vri:135-145`, `expr.vri:1783-1797`, `arena_scan.vri:17-88`, `escape.vri:183-273`, `dce.vri:14-180`, `mc_verify.vri:24-52`, `mc.vri:567-580`.

## 7. Scope

### Affected

- Compiler runtime & allocator: `compiler/src/rt/alloc/{mmap_core,promote,slab}.vri`, `compiler/src/bootstrap/prelude/alloc_prelude.vri`, `compiler/src/rt/{vec_rt,string_rt}.vri`.
- `arena:` lowering & MIR/LIR/MC codegen: `compiler/src/lower/ast_to_mir/{expr,stmt_control/{async_arena,arena_scan,jumps,error,loops,pattern}}.vri`, `compiler/src/ir/mir/opt/escape.vri`, `compiler/src/lower/lir_codegen/{intrinsics,rt_stubs_base}.vri`, `compiler/src/lower/lir_codegen_x86/{intrinsics,rt_stubs_base}.vri`, `compiler/src/lower/lir_to_mc/{arm64,x86_64,riscv64/intrinsics}.vri`.
- Compiler passes & codegen bottlenecks: `compiler/src/ir/mc/{mc,mc_verify}.vri`, `compiler/src/ir/mir/{mir_cfg,mir_ssa}.vri`, `compiler/src/ir/mir/opt/*`, `compiler/src/ir/lir/*`, `compiler/src/lower/lir_lower.vri`, `compiler/src/semantic/*`, `compiler/src/pipeline.vri`, `compiler/src/main/driver/*`.

### Not affected / Unknown

- External Vir language syntax (`arena: ... end` / `arena(capacity: N): ... end`) and public ABI contracts remain backward-compatible.
- `NOT_VERIFIED`: Runtime execution on non-macOS hosts (`linux-*`, `windows-*`); native codegen updates must still maintain cross-target compilation parity where applicable.

## 8. Impact

- **Severity S1 (High) / Priority P1:** Self-hosting compilation burns ~4.5 GiB RAM (nearly triggering macOS memory pressure/swap on 8–16 GiB machines) and ~2.7 minutes per `-O1` stage (~8+ minutes for a 3-stage fixpoint bootstrap), while Vir user programs using `arena:` blocks suffer $O(K)$ provenance checks, silent leaks on bare void `out`, outer-object re-promotion leaks, and disabled automatic loop reclamation.

## 9. Preliminary Analysis

- `CONFIRMED`: Replacing linear symbol lookup in `mc_verify` / `mc.vri` with $O(1)$ open-addressed hash tables eliminates ~89% of `codegen` CPU (`~60-75 s` on `virc.vri`).
- `CONFIRMED`: Making `vec_rt` / `sb_*` arena-aware (`avec_*` / `sb_new_arena` using bump `alloc()` with $O(1)$ arena-range growth detection in `vec_push_rt`) allows compiler scratch passes to run inside `arena: ... end` with $O(1)$ automatic reclamation and zero manual `vec_free_rt` / `sb_free` calls.
- `CONFIRMED`: Fixing `rt_is_arena_block` ($O(1)$), sub-arena `[mark_vreg, bump_curr)` promotion range, iterative Cheney BFS promotion, void-`out` arena reset, coalesced multi-level unwinds, and stack-based `escape.vri` directly resolves every identified `arena:` block algorithmic defect.
- `HYPOTHESIS`: Combining $O(1)$ `mc_verify`, arena-scoped scratch vectors across `mir/opt/*`, `mir_cfg`, `mir_ssa`, `lir_*`, `semantic/*`, and `arena:` engine fixes will reduce self-build `-O0` to `<= 60 s` / `<= 2.50 GiB` and `-O1` to `<= 90 s` / `<= 2.75 GiB` (exact post-fix measurements will be recorded in the verification report).

## 10. Acceptance Criteria

- [x] `arena:` block runtime & lowering algorithms are optimized and verified: $O(1)$ `rt_is_arena_block`, sub-arena `[mark_vreg, bump_curr)` scoped `MIR_MEM_PROMOTE` (skipping known scalars), iterative (non-recursive) graph promotion, deterministic `MIR_MEM_RESET` on bare void `out`, single coalesced reset on nested unwinds (inner-to-outer `MIR_MEM_RESET` preserved for strict MIR Memory Contract Verifier soundness per `VIRC-RPT-0125 §6`), and stack-based `escape.vri` with $O(1)$ deduplication and dead empty `MARK`/`RESET` elision.
- [x] Arena-scoped scratch containers (`avec_*` / `sb_new_arena` with $O(1)$ arena-range growth in `vec_push_rt`) are implemented and adopted inside `arena: ... end` across hot compiler scratch passes (`mir/opt/*`, `mir_cfg`, `mir_ssa`, `lir_*`, `mc_verify`, `semantic/*`, driver logging), eliminating manual `vec_free_rt` / `sb_free` calls in migrated scratch scopes and eliminating per-pass TLSF leaks.
- [x] `mc_verify` and `mc_trusted_symbol_ptrs` use $O(1)$ hash tables instead of linear scans, reducing `test_mc_roundtrip.vri -O0` `codegen` time from `7.25 s` to `<= 1.0 s` (`0.18–0.23 s`) and total `-O0` compile time to `<= 5.0 s` (`4.81–4.88 s`).
- [x] Full self-build of `compiler/generated/virc.vri` meets tightened performance and memory budgets on `macos-arm64`: `-O0 <= 60 s` wall (`41.67 s`) and `<= 2.50 GiB` peak footprint (`2.12 GiB`); `-O1 <= 90 s` wall (`86.59 s` / `89.30 s`) and `<= 2.75 GiB` peak footprint (`2.33 GiB`).
- [x] Automated native regression tests covering the optimized `arena:` algorithms (void-`out` arena reset stress, deep iterative graph promotion, sub-arena scoped promotion, automatic `avec_*` reclamation without manual free, and `codegen` scalability) are registered in `./run_tests.sh` (`tests/perf_contract/test_arena_and_codegen_perf.sh`) and pass.
- [x] Promoted `./bin/virc` (`2026.2.43`) achieves a bit-exact `Stage-2 === Stage-3` Mach-O `__TEXT` fixpoint, passes `./run_tests.sh` Groups `1`, `3`, `4`, `9`, `13`, `15`, and `27` (zero new regressions; `+4` improvement in Group 27), and rebuilt `./bin/vir-lsp` passes `./bin/vir-lsp-test` (`121/121 PASS`).

## 11. Related Papers

### Issues

- `VIRC-ISS-0109`: `-O0` compiler self-build register allocation stalls and excessive memory usage (closed on `virc 2026.2.41`).
- `VIRC-ISS-0122`: Compiler internals migration off raw-offset `native_read_i64` / `native_write_i64` (`virc 2026.2.42`).

### Plans

- `VIRC-PLN-0105`

### Reports

- `VIRC-RPT-0124`
- `VIRC-RPT-0125`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CLOSED at the recorded original regression scope/target; no whole-repository or unexecuted-target certification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (VIRC-ISS-0123). |
| 2026-11-29 | Opened `VIRC-ISS-0123` (`S1`/`P1`) from live `--timings`, macOS `sample`, and static allocator/arena audits on `virc 2026.2.42`; linked approved `VIRC-PLN-0105` and moved to `IMPLEMENTING`. |
| 2026-11-29 | Linked VIRC-RPT-0124 |
| 2026-11-29 | Closed `VIRC-ISS-0123` after promoting `virc 2026.2.43` with bit-exact `Stage-2 === Stage-3` fixpoint and accepted verification report `VIRC-RPT-0125`. |
| 2026-11-29 | Linked VIRC-RPT-0125 |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
