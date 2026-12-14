---
id: "VIRC-PLN-0131"
type: "PLAN"
domain: "VIRC"
title: "Five-pillar architecture for sub-600 MiB self-host peak RAM and faster parallel lowering"
status: "COMPLETED"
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
  plans: []
  reports:
    - "VIRC-RPT-0158"
supersedes: null
superseded_by: null
tags:
  - "memory"
  - "arena"
  - "performance"
  - "parallel"
---

# VIRC-PLN-0131 — Five-pillar architecture for sub-600 MiB self-host peak RAM and faster parallel lowering

## 1. Objective

Eliminate all four >200 MiB memory bottlenecks identified by `vmmap` on `virc 2026.2.71` so self-hosting `compiler/src/entry.vri` drops from `1,642 MiB` (`-j 1`) / `1,161 MiB` (`-j 4` parent) to `< 650 MiB` (`-j 1`) and `< 550 MiB` (`-j 4/-j 8` parent) while adhering strictly to `VIR-SPC-0005` native arena semantics, preserving 100% bit-exact determinism, and improving build speed.

## 2. Source Issues

- `VIRC-ISS-0153`

## 3. Scope

### In Scope
1. **Pillar 1 — Inline Packed `SourceSpan` (`source_manager.vri`):** Store single-line spans inline as `(1 shl 62) | fid | s_line | s_col | col_len` directly in `sm_add_span` / `sm_update_span`, computing byte offsets on-demand in `sm_get_span`.
2. **Pillar 2 — OS Page Reclamation (`syscall.vri`, `mmap_core.vri`, `step_frontend.vri`, `semantic.vri`):** Add `sys_madvise` (`MADV_FREE_REUSABLE = 7` on Darwin, `MADV_DONTNEED = 4` on Linux) and `rt_bump_reclaim_os_pages` invoked right after Lex+Parse, Semantic, and monster-function outer `arena:` resets.
3. **Pillar 3 — Zero-Leak Bump-Arena Backend IR & RegAlloc (`mir.vri`, `mir_cfg.vri`, `mir_ssa.vri`, `mir/opt/*`, `lir.vri`, `lir_liveness.vri`, `lir_interference.vri`, `lir_regalloc_color.vri`, `mc.vri`):** In-place `mir_block_insert_before_terminator`, bump-allocated MIR/LIR/RegAlloc/MC structs and vectors inside the per-function `arena:`.
4. **Pillar 4 — Native Bump String Helpers, Semantic Pass 6 Per-Function `arena:` + O(1) Return Cache, Zero-Alloc AST→MIR Lookups (`string_rt.vri`, `sem_types_intern.vri`, `sem_pass6_typecheck.vri`, `typecheck/*`, `ast_to_mir/{context,layout/*}`):** Construct short-lived lookup keys in `arena:` via `fat_str_*_arena` / `hash_table_lookup_qualified`, copying to TLSF only on unique table miss, and convert `g_pass6_fn_ret_cache` to an O(1) open-addressing hash table.
5. **Pillar 5 — Streaming Parallel AST→ARM64 Pipeline (`step_parallel_worklist.vri`, `step_parallel.vri`, `mc_encoder_arm64/{stream,mc_encoder_arm64}.vri`, `step_stream.vri`):** Stream each function's entire `AST → HIR → MIR → SSA → MIR-opt → LIR → RegAlloc → MC → ARM64` inside a worker per-function `arena:` with deterministic chunk string-fragment shm merging and bounded leaf-inline pre-lowering.

### Out of Scope
- Changing persistent AST node layout, Mach-O/ELF binary format, or language semantics.

## 4. Current Architecture

In `virc 2026.2.71`, self-hosting `compiler/src/entry.vri` (`-O2`, 8,509 functions) still peaks at `1,642.3 MiB` (`-j 1`) and `1,161.3 MiB` parent (`-j 4`) due to:
1. ~1.1M individual TLSF `vir_alloc(64)` `SourceSpan` structs (~90 MiB) and ~200+ MiB dead Lexer/Semantic bump pages never returned to the OS via `madvise`.
2. Semantic Pass 6 O(N^2) linear return-cache scans and millions of TLSF lookup string allocations.
3. Upfront sequential materialization of all 8,509 `MirFunc`s and ~600k `HirNode`s before `sys_fork`.
4. TLSF allocations and leaks inside MIR/LIR/RegAlloc/MC (`mir_block_insert_before_terminator`, `opt/target.vri`, `mir_phi_new`, `lir_liveness`, `lir_interference`, `lir_regalloc_color`).

## 5. Proposed Architecture

Strictly enforce `VIR-SPC-0005` lifetime separation across every compiler phase:
- **Persistent AST / `sem_facts` / interned type table:** Explicit TLSF allocations owned for the compilation lifetime.
- **Phase-scoped scratch (Lex+Parse, Semantic):** Outer `arena:` followed immediately by `rt_bump_reclaim_os_pages` to release physical OS pages while keeping hot inner `MIR_MEM_RESET` O(1) (2 instructions).
- **Per-function backend pipeline (Streaming Parallel):** One clean per-function native `arena:` per work item owning `HIR`, `MIR`, `SSA`, `MIR-opt`, `LIR`, `Liveness`, `IG`, `IRC`, `MC`, and relaxation scratch, with zero unsafe nested `arena:` scopes that could clear outer `ABI_ACTIVE_MARK_OFFSET` or grow outer `avec`s inside an inner mark.

## 6. Design Decisions

### Decision 1 — Single Per-Function `arena:` for Streaming AST→ARM64 Lowering
- **Decision:** Run the entire `AST → HIR → MIR → SSA → MIR-opt → LIR → RegAlloc → MC → ARM64` pipeline for each function inside a single per-function `arena:` scope (plus `rt_bump_reclaim_os_pages` for >4 MiB monster functions), removing unsafe nested inner `arena:` blocks in MIR/LIR passes.
- **Rationale:** Matches `VIR-SPC-0005` single-slot active-mark semantics (`x28[32744]`), prevents accidental `MIR_MEM_PROMOTE` into permanent downward memory (`x28[32752]`), and guarantees O(1) zero-leak reclamation of every IR struct and vector per function.
- **Alternatives considered:** Keeping nested `arena:` scopes inside MIR SSA / LIR merge passes. Rejected because inner marks invalidate outer bump-vector growth and trigger dangling pointers.

### Decision 2 — Deterministic Chunk String-Fragment Merging via `MAP_SHARED`
- **Decision:** Serialize per-chunk string fragments into worker `MAP_SHARED` shm buffers (header offsets `80`/`88`) and merge them in deterministic chunk order `0..C-1` in the parent.
- **Rationale:** Guarantees 100% bit-exact equivalence between `-j 1`, `-j 4`, and `-j 8` even when AST→MIR lowering happens asynchronously inside workers.
- **Alternatives considered:** Pre-interning all strings sequentially before fork. Rejected because it would require walking and partially lowering every function body upfront.

## 7. Implementation Plan

- Phase 1: Implement inline packed 64-bit `SourceSpan` (`source_manager.vri`) and OS page reclamation (`syscall.vri`, `mmap_core.vri`, `alloc.vri`, `step_frontend.vri`, `semantic.vri`).
- Phase 2: Add `fat_str_*_arena` (`string_rt.vri`), migrate Semantic type interning, Pass 6 lookup keys, O(1) hashed `g_pass6_fn_ret_cache`, and AST→MIR lookups.
- Phase 3: Migrate MIR, SSA, MIR-opt (including `opt/target.vri` and in-place `mir_block_insert_before_terminator`), LIR, Liveness, IG, IRC, Spill-Rewrite, and MC buffers to native bump arena (`Entity`/`avec_*`); audit and remove unsafe nested `arena:` blocks.
- Phase 4: Extract `step_parallel_worklist.vri`, implement bounded leaf-inline pre-lowering, deterministic shm string-fragment merge, and streaming worker AST→ARM64 lowering (`step_parallel.vri`, `mc_encoder_arm64/stream.vri`, `step_stream.vri`).
- Phase 5: Bump version to `2026.2.72`, sync `compiler/generated/virc.vri`, run 3-stage bit-exact bootstrap, rebuild `vir-lsp` & `viron`, benchmark RAM/time, run all verification suites sequentially, and close papers with `VIRC-RPT-0158`.

## 8. Compatibility

Zero language, CLI, ABI, diagnostic, or binary output changes (100% bit-exact determinism preserved across `-j 1`, `-j 4`, `-j 8`).

## 9. Migration

No user migration required.

## 10. Validation Plan

- `python3 tools/sync_virc.py --check && ./bin/vir-pass-check`
- 3-stage bit-exact bootstrap verifying `Stage 2 (-j 4) == Stage 3 (-j 1, -j 4, -j 8)` raw SHA-256
- `/usr/bin/time -l` before/after comparison at `-j 1`, `-j 4`, `-j 8`
- Full sequential verification suites (`module-resolver-test`, `memory_contract -O2`, `run_tests.sh 30/10/9/22/lsp-completion/viron-web`, `vir-stdlib-check`, `check_noncanonical_vir_syntax.pl`)

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Dangling bump pointer from nested `arena:` growing outer `avec` or unintended `MIR_MEM_PROMOTE` | Medium | High | Audit every inner `arena:` against `VIR-SPC-0005`, remove unsafe nested marks inside per-function backend passes, verify with 3-stage self-host bootstrap and 150/150 `memory_contract -O2`. |
| Non-deterministic string pool ordering across parallel workers | Low | High | Serialize chunk string fragments in shm and merge strictly in chunk index order `0..C-1`; assert bit-exact SHA-256 across `-j 1`, `-j 4`, `-j 8`. |

## 12. Rollback Strategy

Each pillar is cleanly modularized (`source_manager.vri`, `mmap_core.vri`, `sem_pass6_typecheck.vri`, `mir`/`lir` arena switches, `step_parallel_worklist.vri`) and can be reverted via `git revert` without breaking bootstrap compatibility.

## 13. Exit Criteria

- [x] Self-host `-O2` peak memory footprint drops below `650 MiB` (`-j 1`) and `550 MiB` (`-j 4/-j 8` parent) — achieved `524.55 MiB` (`-j 1`) and `524.53 MiB` (`-j 4/-j 8`).
- [x] 3-stage bit-exact bootstrap passes across `-j 1`, `-j 4`, `-j 8`.
- [x] All verification suites pass and closure report `VIRC-RPT-0158` is accepted.

## 14. Related Papers

- `VIRC-ISS-0153`
- `VIRC-RPT-0158`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-14 | Initial approved plan for VIRC-ISS-0153. |
| 2026-12-14 | Expanded to full VPS PLAN schema and marked COMPLETED with closure report `VIRC-RPT-0158` (`virc 2026.2.72`). |
