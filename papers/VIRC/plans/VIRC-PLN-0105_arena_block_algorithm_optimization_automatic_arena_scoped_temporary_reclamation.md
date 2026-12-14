---
id: "VIRC-PLN-0105"
type: "PLAN"
domain: "VIRC"
title: "Arena block algorithm optimization, automatic arena-scoped temporary reclamation without manual free, and O(1) compiler codegen/memory optimization"
status: "COMPLETED"
created: "2026-11-29"
updated: "2026-11-29"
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
    - "VIRC-ISS-0123"
  plans: []
  reports:
    - "VIRC-RPT-0125"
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

# VIRC-PLN-0105 — Arena block algorithm optimization, automatic arena-scoped temporary reclamation without manual free, and O(1) compiler codegen/memory optimization

## 1. Objective

Resolve `VIRC-ISS-0123` by (1) optimizing Vir's `arena:` block runtime, promotion, escape analysis, and lowering algorithms to $O(1)$ provenance/reset and iterative sub-arena-scoped promotion; (2) introducing arena-backed automatic scratch containers (`avec_*`, `sb_new_arena`) so compiler passes reclaim all temporary allocations automatically on `arena: ... end` exit with zero manual `free`; and (3) eliminating the dominant $O(N_{\text{calls}} \times N_{\text{syms}})$ linear-scan bottleneck in `mc_verify`/`mc.vri` and per-pass TLSF leaks across `mir/opt/*`, `mir_cfg`, `mir_ssa`, `lir_*`, `semantic/*`, and driver modules.

## 2. Source Issues

- `VIRC-ISS-0123`

## 3. Scope

### In Scope
- **$O(1)$ Arena Provenance & Iterative Scoped Promotion:** `compiler/src/rt/alloc/{mmap_core,promote}.vri`, `compiler/src/bootstrap/prelude/alloc_prelude.vri`, `compiler/src/lower/lir_codegen/{intrinsics,rt_stubs_base}.vri`, `compiler/src/lower/lir_codegen_x86/{intrinsics,rt_stubs_base}.vri`, `compiler/src/lower/lir_to_mc/{arm64,x86_64,riscv64/intrinsics}.vri`.
- **Arena Lowering & Escape Optimizer:** `compiler/src/lower/ast_to_mir/{expr,stmt_control/{async_arena,arena_scan,jumps,error,loops,pattern}}.vri`, `compiler/src/ir/mir/opt/escape.vri`.
- **Arena-Backed Scratch Containers (Zero Manual Free):** `compiler/src/rt/{vec_rt,string_rt}.vri` (`avec_new_rt`, `avec_new_cap_rt`, `avec_new_zeroed_rt`, `avec_new_filled_rt`, $O(1)$ arena-aware `vec_push_rt` & `vec_free_rt`, `sb_new_arena`).
- **Compiler Pass Memory Reclamation & In-Place Compaction:** `compiler/src/ir/mir/opt/{dce,sccp,gvn,propagate,constfold,cfg,sroa,loops,loops_advanced,loop_vectorize,loop_tiling_phase2,verifier,verifier_common,escape,target,target_arm64,arc,slp}.vri`, `compiler/src/ir/mir/{mir_cfg,mir_ssa}.vri`, `compiler/src/ir/lir/*`, `compiler/src/lower/lir_lower.vri`, `compiler/src/semantic/*`, `compiler/src/main/driver/*`.
- **$O(1)$ MC Symbol Verification Hash Tables:** `compiler/src/ir/mc/{mc,mc_verify}.vri`.
- **Native Regression Gate:** `tests/perf_contract/test_arena_and_codegen_perf.sh` registered in `./run_tests.sh`.

### Out of Scope
- Changing Vir surface syntax (`arena: ... end` remains unchanged).
- Introducing a tracing garbage collector or breaking TLSF `vir_alloc` / `vir_free` public contracts.
- Rewriting non-native WASM runtime memory layout beyond keeping `MIR_MEM_PROMOTE` operand compatibility.

## 4. Current Architecture

- **Bump Arena (`X28` / `R15` / `s11`):** Startup maps a contiguous region (`2 GiB` cap on macOS ARM64), bump pointer at `[base + 0]`, end at `[base + 24]`, downward-growing permanent promotion heap at `[base + 32752]`. Every bump allocation writes a 16-byte header (`hdr[0] = total_size`, `hdr[8] = 1`).
- **`rt_is_arena_block`:** Currently performs an $O(K)$ linear walk from `arena_start` up to `block`.
- **`MIR_MEM_PROMOTE`:** Currently passes `arena_base = X28` (entire process arena) instead of the exiting sub-arena's `mark_vreg`, runs recursive DFS, and fires even on scalar variables.
- **Compiler Containers:** `vec_new_rt` / `sb_new` always call TLSF `vir_alloc`, so `arena: ... end` reclaims none of them; 766 `vec_new*` sites vs. 173 manual `vec_free_rt` calls cause multi-gigabyte leaks across 3,423 functions.
- **`mc_verify`:** Stores verified symbol pointers in flat vectors and linearly scans all ~25,000 entries for every call/ADRP operand (`89.4%` of `codegen` CPU).

## 5. Proposed Architecture

1. **$O(1)$ Arena Provenance (`rt_is_arena_block`):**
   - Validate alignment (`(block & 15) == 0`), range (`arena_start <= block < arena_curr`), header flag (`hdr[8] == 1` or `hdr[8] == -1`), and header size bounds (`BLOCK_HEADER <= sz <= MAX_ALLOC_SIZE + BLOCK_HEADER`, `(sz & 15) == 0`, `block + sz <= arena_curr`), plus validate next-block header continuity when `block + sz < arena_curr` (`next_flag == 1 or next_flag == -1`) — **$O(1)$ constant time** while still rejecting arbitrary interior pointers!
2. **Sub-Arena Scoped Iterative Promotion (`MIR_MEM_PROMOTE` + Cheney BFS `rt_promote_graph`):**
   - `MIR_MEM_PROMOTE` carries `mark_vreg` (the active sub-arena watermark) as its lower bound (`src2` or explicit lower-bound operand / runtime mark slot `[X28 + 32744]`), so `rt_promote_graph(p, sub_mark, bump_curr)` skips all outer-arena objects (`p < sub_mark`) in **$O(1)$**!
   - `rt_promote_graph` uses **Cheney's iterative scan** over the newly promoted contiguous blocks in the promotion region (zero recursion stack, $O(S)$ single linear pass over live promoted graph bytes).
   - Skip emitting `MIR_MEM_PROMOTE` in `lower_stmt_arena`, `jumps.vri`, `error.vri`, `async_arena.vri` for known scalar types (`int`, `i64..i8`, `u64..u8`, `float`, `f64`, `f32`, `bool`).
3. **Deterministic Arena Unwind & Stack-Based Escape Optimization:**
   - `lower_stmt_return` (`jumps.vri`) resets the outermost active arena mark on BOTH value-returning `out expr` AND bare void `out`, coalescing multi-level unwinds into a single `MIR_MEM_RESET`.
   - `lower_stmt_break`, `lower_stmt_continue`, `lower_stmt_throw`, `lower_stmt_resume` similarly emit a single coalesced `MIR_MEM_RESET` to `g_arena_mark_stack[base_depth]`.
   - `mir_opt_escape_analysis_and_arena_promotion` (`escape.vri`) maintains a nested arena frame stack, deduplicates with an $O(1)$ array, and elides provably empty `MIR_MEM_MARK` / `MIR_MEM_RESET` pairs.
   - `arena_scan.vri` & `expr.vri` ignore known-scalar outer assignments (`i = i + 1`) when evaluating automatic loop-iteration arena safety (while remaining strictly conservative on calls/stores to outer containers so no pointer stored externally can ever dangle).
4. **Arena-Backed Scratch Containers (`avec_*`, `sb_new_arena`) — Automatic Reclamation, Zero Manual Free:**
   - Add `avec_new_rt`, `avec_new_cap_rt`, `avec_new_zeroed_rt`, `avec_new_filled_rt` in `rt/vec_rt.vri` using bump `alloc(...)` with identical `[cap][len][data...]` layout.
   - Make `vec_push_rt` check $O(1)$ whether `v` lies in `[arena_start, arena_curr)`: if so, grow via bump `alloc(...)` (no `vir_free`); otherwise preserve existing TLSF growth. Make `vec_free_rt` an $O(1)$ no-op on arena vectors.
   - Add `sb_new_arena()` / arena-aware `sb_append` in `rt/string_rt.vri` so all temporary formatting inside `arena: ... end` needs zero `sb_free()`.
   - Migrate compiler scratch passes (`mir/opt/*`, `mir_cfg`, `mir_ssa`, `lir_liveness`, `lir_interference`, `lir_regalloc_color`, `lir_lower`, `mc_verify`, `semantic/*`, driver logging) to `arena: ... end` + `avec_*` / `sb_new_arena` and in-place block instruction compaction (`vec_truncate_rt`), removing manual `vec_free_rt`/`sb_free` boilerplate inside migrated scratch scopes.
5. **$O(1)$ Open-Addressed Hash Tables in `mc.vri` & `mc_verify.vri`:**
   - Replace linear scans in `mc_trusted_symbol_ptr_len`, `mc_verify_is_known_ptr`, `mc_verify_get_known_ptr_len`, and `mc_verify_is_valid_symbol_tagged` with dynamically resizing open-addressed pointer hash tables (initial 4,096 slots, 2× growth at 70% load factor, Fibonacci/splitmix64 pointer hash).

## 6. Design Decisions

### Decision 1 — Separate Arena Scratch Vectors (`avec_*`) vs. Global Mode Switch on `vec_new_rt`
- **Decision:** Provide `avec_*` constructors backed by bump `alloc()` with transparent $O(1)$ arena detection in `vec_push_rt` / `vec_free_rt`, while keeping `vec_new_rt` TLSF-backed for escaping IR structures (`MirBlock.head`, `LirFunc.blocks`, `MCModule.functions`).
- **Rationale:** Inside a compiler pass, an analysis scratch table (`uses`, `worklist`, `def_tab`) is strictly ephemeral and safe to rewind on `arena:` exit, whereas surviving IR containers (`MirBlock.instrs`) escape into outer phases. A blind global toggle would accidentally allocate surviving IR containers inside an inner scratch `arena:` and cause use-after-reset corruption. `avec_*` makes ownership explicit at construction time, requires zero manual `free`, and works with every existing `vec_get_rt`/`vec_set_rt`/`vec_push_rt`/`vec_len_rt` call unchanged.

### Decision 2 — Keep Surviving `MirInstr`/`LirInstr` Allocations Outside Inner Scratch `arena:` Blocks
- **Decision:** Only wrap pure analysis, in-place mutation, verification, and logging scopes (which do not allocate escaping bump entities) in `arena: ... end`; for passes that both analyze and create new IR instructions, run analysis in `arena: ... end` or compact in-place (`vec_truncate_rt`) without creating replacement vectors.
- **Rationale:** Prevents rewinding past newly emitted `MirInstr` / `LirInstr` / `MCInst` bump entities (`VIRC-RPT-0123 §6`).

### Decision 3 — Track Current Sub-Arena Mark in Runtime Header Slot `[base + 32744]` for Zero-ABI-Break `MIR_MEM_PROMOTE`
- **Decision:** Keep `rt_promote_graph(p, arena_base, arena_top)` signature 100% compatible across all targets (ARM64, x86-64, RISC-V, PE, ELF, Mach-O) while passing the active sub-arena mark `mark_vreg` (or `[X28 + 32744]` fallback) as `arena_base` so `p < mark_vreg` exits in 1 compare!
- **Rationale:** Zero breakage across all backends and pre-existing contract fixtures while completely stopping outer-arena object re-promotion.

## 7. Implementation Plan

### Phase 1 — $O(1)$ `mc_verify` & `mc_trusted_symbol_ptrs` Hash Tables
- **Files:** `compiler/src/ir/mc/mc.vri`, `compiler/src/ir/mc/mc_verify.vri`.
- **Changes:** Replace linear pointer/symbol vectors with dynamically growable open-addressed hash tables (`mc_ptr_map_*`) with splitmix64 hashing and 70% load-factor resizing; convert `x86_labels` duplicate check in `mc_verify_function` from $O(L^2)$ `vec_contains_rt` to an `arena:`-scoped hash/bitset.
- **Expected result:** `test_mc_roundtrip.vri -O0` `codegen` drops from `7.25 s` -> `<= 1.0 s`; self-build drops by `~60-75 s`.

### Phase 2 — Optimize `arena:` Block Runtime, Promotion, Lowering & Escape Pass
- **Files:** `compiler/src/rt/alloc/{mmap_core,promote}.vri`, `compiler/src/bootstrap/prelude/alloc_prelude.vri`, `compiler/src/lower/lir_codegen/{intrinsics,rt_stubs_base}.vri`, `compiler/src/lower/lir_codegen_x86/{intrinsics,rt_stubs_base}.vri`, `compiler/src/lower/lir_to_mc/{arm64,x86_64}.vri`, `compiler/src/lower/ast_to_mir/stmt_control/{async_arena,arena_scan,jumps,error,loops,pattern}.vri`, `compiler/src/lower/ast_to_mir/expr.vri`, `compiler/src/ir/mir/opt/escape.vri`.
- **Changes:** $O(1)$ `rt_is_arena_block`, Cheney iterative BFS `rt_promote_graph`, sub-arena `[mark_vreg, bump_curr)` promotion bound + scalar skip, bare void `out` arena reset + single coalesced unwind reset, stack-based `escape.vri` with $O(1)$ promoted tracking & dead empty `MARK`/`RESET` elision, conservative scalar-aware automatic loop arena detection.
- **Expected result:** All 148+ `MEM-*` memory contracts pass; zero OOM on void-`out` arena loops; zero stack overflow on deep graph promotion; zero outer-arena re-promotion leaks.

### Phase 3 — Arena-Backed Scratch Containers (`avec_*`, `sb_new_arena`) & Zero-Manual-Free Compiler Pass Migration
- **Files:** `compiler/src/rt/{vec_rt,string_rt}.vri`, `compiler/src/ir/mir/opt/*`, `compiler/src/ir/mir/{mir_cfg,mir_ssa}.vri`, `compiler/src/ir/lir/{lir_liveness,lir_interference,lir_regalloc_color,lir_verifier}.vri`, `compiler/src/lower/lir_lower.vri`, `compiler/src/semantic/*`, `compiler/src/main/driver/*`.
- **Changes:** Implement `avec_new_rt`, `avec_new_cap_rt`, `avec_new_zeroed_rt`, `avec_new_filled_rt`, $O(1)$ arena-aware `vec_push_rt` / `vec_free_rt`, and `sb_new_arena`; migrate scratch passes into `arena: ... end` with `avec_*` / `sb_new_arena` and in-place compaction (`vec_truncate_rt`), removing manual `vec_free_rt` / `sb_free` calls inside those scratch scopes.
- **Expected result:** Peak self-build footprint drops from `3.99 GiB` -> `<= 2.50 GiB` (`-O0`) and `4.51 GiB` -> `<= 2.75 GiB` (`-O1`), with faster allocation throughput across all 3,423 functions.

### Phase 4 — Additional Measured Hotspots (Semantic / Lowering Profile-Driven)
- **Files:** Top CPU/RAM hotspots identified from post-Phase-3 `--timings` & `sample` on `virc.vri`.
- **Expected result:** Full self-build cleanly meets `-O0 <= 60 s / <= 2.50 GiB` and `-O1 <= 90 s / <= 2.75 GiB`.

### Phase 5 — Native Regression Gate, 3-Stage Fixpoint Bootstrap, Promotion (`2026.2.43`) & Closure
- **Files:** `tests/perf_contract/test_arena_and_codegen_perf.sh`, `run_tests.sh`, `compiler/version.json`, `compiler/generated/virc.vri`, `bin/virc`, `bin/vir-lsp`, `VIRC-RPT`.
- **Expected result:** Bit-exact `Stage-2 === Stage-3`, all suites + `vir-lsp-test` `121/121 PASS`, accepted report, `VIRC-ISS-0123` closed.

## 8. Compatibility

- 100% source-compatible with existing Vir programs and `arena:` / `arena(capacity: N):` syntax.
- Preserves TLSF `vir_alloc` / `vir_free` / `vec_new_rt` semantics for escaping heap objects.
- Preserves `vir-lsp` shared entity layouts and JSON/LSP protocol.

## 9. Migration

No user migration required; compiler-internal scratch passes adopt `arena: ... end` + `avec_*` / `sb_new_arena` transparently.

## 10. Validation Plan

1. Native memory & arena algorithm regression suite (`tests/perf_contract/test_arena_and_codegen_perf.sh`) registered in `./run_tests.sh` Group 1 & Group 27.
2. `./run_tests.sh 27` (`MEM-*` memory & arena contracts + `perf-scaling-test`) — zero regressions.
3. Full `-O0` and `-O1` Stage-1 → Stage-2 → Stage-3 self-host bootstrap with `/usr/bin/time -l` and `--timings`, verifying bit-exact `Stage-2 === Stage-3` Mach-O `__TEXT` fixpoint and tightened time/memory budgets.
4. Rebuild & codesign `./bin/vir-lsp` and pass `./bin/vir-lsp-test` (`121/121 PASS`).
5. `./run_tests.sh 1`, `3`, `4`, `9`, `13`, `15`, `27`, `tools/sync_virc.py --check`, `tools/bump_virc_version.py --check`, `tests/test_virc_version_policy.py`, `tests/test_no_raw_struct_offsets.sh`, and `./paper validate`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Wrapping a function that emits escaping `MirInstr`/`LirInstr` inside `arena:` causes use-after-reset | Medium | High | Audit every migrated scope to confirm zero escaping bump allocations inside `arena:`, and verify with full 3-stage bootstrap + all test groups. |
| Changing `MIR_MEM_PROMOTE` lower bound breaks a nested-arena or `throw`-unwind promotion edge case | Medium | High | Run all 150 `MEM-*` contracts (including `MEM-DEEP-001`, `arena_escape_try_revert`, `arena_cross_function_nested_escape`, `arena_escape_reuse_clobber`) across `-O0..-O3`. |
| Automatic loop-iteration arena reset rewinds a pointer stored into an outer array/entity | Medium | High | Keep automatic loop arena strictly conservative: skip when loop body mutates non-scalar outer vars, stores into outer fields/indices, or passes newly allocated locals to calls. |

## 12. Rollback Strategy

Revert changes via `git checkout` on affected files, resync `compiler/generated/virc.vri`, and retain `./bin/virc 2026.2.42`.

## 13. Exit Criteria

- [x] All 5 phases implemented and verified against `VIRC-ISS-0123 §10`.
- [x] `test_arena_and_codegen_perf.sh` registered in `./run_tests.sh` and passing.
- [x] Full self-build meets `-O0 <= 60 s / <= 2.50 GiB` and `-O1 <= 90 s / <= 2.75 GiB` with bit-exact `Stage-2 === Stage-3`.
- [x] Promoted `./bin/virc 2026.2.43` and `./bin/vir-lsp` pass all regression and LSP suites.
- [x] Accepted `VIRC-RPT` published (`VIRC-RPT-0125`), `./paper validate` exits `0`, and `VIRC-ISS-0123` closed.

## 14. Related Papers

- `VIRC-ISS-0123`
- `VIRC-RPT-0125`
- `VIRC-ISS-0109`
- `VIRC-ISS-0122`
- `VIR-SPC-0005`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-29 | Authored and approved 5-phase implementation plan `VIRC-PLN-0105` for `VIRC-ISS-0123` based on live `--timings`, `sample`, and static allocator/arena audits. |
| 2026-11-29 | Completed all 5 phases, promoted `virc 2026.2.43`, verified by `VIRC-RPT-0125`, and marked `COMPLETED`. |
| 2026-11-29 | Linked VIRC-RPT-0125 |
