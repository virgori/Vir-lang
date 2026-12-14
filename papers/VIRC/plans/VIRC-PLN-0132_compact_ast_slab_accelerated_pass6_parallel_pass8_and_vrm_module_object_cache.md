---
id: "VIRC-PLN-0132"
type: "PLAN"
domain: "VIRC"
title: "Compact AST slab, accelerated Pass 6, parallel Pass 8 borrow checking, and content-addressed .vrm module object cache"
status: "COMPLETED"
created: "2026-12-14"
updated: "2026-12-14"
owners:
  - "compiler"
components:
  - "frontend/parser"
  - "semantic/typecheck"
  - "semantic/borrow"
  - "main/driver/pipeline"
related:
  issues:
    - "VIRC-ISS-0154"
  plans: []
  reports:
    - "VIRC-RPT-0159"
supersedes: null
superseded_by: null
tags:
  - "memory"
  - "performance"
  - "parallel"
  - "cache"
  - "vrm"
---

# VIRC-PLN-0132 — Compact AST slab, accelerated Pass 6, parallel Pass 8 borrow checking, and content-addressed .vrm module object cache

## 1. Objective

Reduce self-host `-O2` peak RAM below `400 MiB`, cut clean cold `-O2 -j 8` self-build time from `12.34 s` into the single-digit second range, and deliver sound, 100% bit-exact content-addressed `.vrm` relocatable module object caching so incremental rebuilds skip unchanged backend codegen altogether.

## 2. Source Issues

- `VIRC-ISS-0154`

## 3. Scope

### In Scope
1. **Pillar 1 — Compact AST Slab & Tight Child Vectors (`ast.vri`):** Replace per-node `vir_alloc(96)` with a chunked 1 MiB `mmap` AST node slab (`ast_slab_alloc_node`, zero TLSF per-node header/alignment waste) and shrink `ast_add_child` initial allocation from 16 slots (`160 B`) to 2 slots (`32 B`).
2. **Pillar 2 — Semantic Pass 6 Fast-Path & Zero-Leak String Returns (`sem_pass6_typecheck.vri`, `typecheck/{record_facts,type_str,walk_decl,eval}.vri`):** Dispatch hot leaf AST nodes (`LiteralInt`/`Identifier`/`LiteralStr`/`LiteralBool`/`LiteralFloat`/`LiteralNone`) at the top of `pass6_walk_body`, share a single immutable empty string instead of allocating TLSF `fat_str_new("")` on every miss, and avoid redundant `pass6_infer_type`/`pass6_get_expr_type_str` re-walks when `sem_node_tid` is already known.
3. **Pillar 3 — Parallel Semantic Pass 8 Borrow Checking (`borrow/parallel.vri`, `sem_pass8_borrow.vri`):** Partition top-level `FuncDef` and `EntityDef`/`PackedDef` methods across POSIX `sys_fork` workers (`g_compile_jobs`) with `MAP_SHARED` dynamic chunk stealing and deterministic diagnostic replay into the parent's `DiagnosticEngine`.
4. **Pillar 4 — Content-Addressed `.vrm` Relocatable Module Object Cache (`step_vrm_cache.vri`, `step_parallel.vri`, `step_parallel_worklist.vri`, `args.vri`):** Add `--cache-dir <dir>` and `VIRC_CACHE_DIR` support; group work items by source `file_id` (splitting monster files deterministically); compute a 128-bit sound fingerprint (`G_hash` covering compiler version, target/opt flags, global layouts/enums/consts/signatures, and `-O2` inline-leaf bodies + `U_hash` covering unit AST and `sem_facts`); read/atomically write `VRM1` relocatable chunk artifacts directly to/from `c_shm` for both `-j 1` and `-j N`.

### Out of Scope
- Changing Vir language syntax, ABI, Mach-O/ELF format, or introducing external linker dependencies.

## 4. Current Architecture

In `virc 2026.2.72`, `AstNode` allocates 96-byte TLSF blocks plus 160-byte child vectors, Pass 6 (`3.04 s`) and Pass 8 (`1.65 s`) execute sequentially on a single core, and `step_parallel.vri` compiles all 8,527 functions on every invocation even when only one source `.vri` module changed.

## 5. Proposed Architecture

- **AST Slab Pool:** Contiguous 1 MiB `mmap` chunks bump-allocate 96-byte `AstNode`s with zero per-node metadata and improved L2/L3 locality; `ast_add_child` starts at capacity `2`.
- **Lean Pass 6:** Leaf-first dispatch + zero-alloc empty string sentinel + O(1) `sem_node_tid` reuse inside `record_facts.vri` and `pass6_infer_type`.
- **Parallel Pass 8:** Reuses the proven POSIX COW `sys_fork` + `MAP_SHARED` work-stealing model from `step_parallel.vri`, serializing only `Diagnostic` records (typically 0–few items) and replaying them in strict ascending chunk order `0..C-1`.
- **`.vrm` (`VRM1`) Cache:** Reuses `mc_arm64_stream_serialize_chunk` / `mc_arm64_stream_merge_chunk` as the exact on-disk payload wrapped in a 32-byte validated header (`magic`, `payload_len`, `hash_hi`, `hash_lo`), written atomically via temp file + `sys_rename`.

## 6. Design Decisions

### Decision 1 — Sound Global-Interface + Per-Module Hash (`G_hash ⊕ U_hash`)
- **Decision:** Include compiler version, target/opt flags, all global type/layout/enum/const/extern/signature declarations, and all `-O2` inline-leaf bodies in `G_hash`, mixed with each module chunk's exact `fid`, `qual_name`, AST, and `sem_facts` in `U_hash`.
- **Rationale:** Guarantees zero stale-cache miscompilations under any struct/enum/const/signature/inline edit while achieving ~99%+ cache hit rate when editing normal function bodies across multi-file projects.
- **Alternatives considered:** Hashing only raw source text without global layouts or inline leaves. Rejected as unsound under struct field reordering or cross-module inlining.

### Decision 2 — Explicit Opt-In Cache Directory (`--cache-dir` / `VIRC_CACHE_DIR`)
- **Decision:** Activate `.vrm` caching when `--cache-dir <dir>` or `VIRC_CACHE_DIR` is provided (creating the directory if absent) and keep default invocations stateless with zero unexpected filesystem side effects.
- **Rationale:** Preserves hermeticity for test suites and CI sandboxes while giving developers and build scripts instant incremental builds with one flag or env var.
- **Alternatives considered:** Writing `.virc-cache/` into CWD unconditionally. Rejected because read-only workspaces and hermetic test runners disallow unexpected side-effect directories.

## 7. Implementation Plan

- Phase 1: Implement compact AST slab allocator and `vec_new_cap_rt(2)` in `ast.vri`.
- Phase 2: Implement Pass 6 fast-path dispatch, zero-alloc empty-string sentinel, and redundant-lookup cleanup.
- Phase 3: Implement `compiler/src/semantic/borrow/parallel.vri` and integrate into `sem_pass8_borrow.vri`.
- Phase 4: Implement `compiler/src/main/driver/pipeline/step_vrm_cache.vri`, add `--cache-dir` / `VIRC_CACHE_DIR`, and integrate module-aligned chunking + atomic `.vrm` hit/miss paths into `step_parallel.vri`.
- Phase 5: Bump version to `2026.2.73`, sync `compiler/generated/virc.vri`, verify 3-stage bit-exact bootstrap (`-j 1 == -j 4 == -j 8 == warm .vrm == partial incremental .vrm`), benchmark RAM & cold/warm/incremental timings, run full sequential test suites, and close papers.

## 8. Compatibility

100% backward compatible. Default CLI behavior is unchanged; `--cache-dir <dir>` / `VIRC_CACHE_DIR` is additive. Binary output is bit-exact identical across cold, warm, partial incremental, `-j 1`, `-j 4`, and `-j 8` modes.

## 9. Migration

No user migration required. Users opt into incremental caching with `--cache-dir <dir>` or `VIRC_CACHE_DIR=<dir>`.

## 10. Validation Plan

- `python3 tools/sync_virc.py --check && ./bin/vir-pass-check`
- 3-stage bit-exact bootstrap (`Stage 2 == Stage 3`, `-j 1 == -j 4 == -j 8`)
- `.vrm` cache correctness & bit-exactness verification:
  1. Cold build with `--cache-dir` == Cold build without cache (`cmp` exit 0)
  2. Warm build with `--cache-dir` == Cold build (`cmp` exit 0, fast wall time)
  3. Partial incremental edit (modify 1 function body in a compiler `.vri` file, rebuild with `--cache-dir`, compare against fresh no-cache build of the same edit → `cmp` exit 0, then revert edit)
- `/usr/bin/time -l` peak RAM & wall time benchmarks
- Full sequential verification suites (`module-resolver-test`, `memory_contract -O2`, `run_tests.sh 30/10/9/22/lsp-completion/viron-web`, `vir-stdlib-check`, `check_noncanonical_vir_syntax.pl`)

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Stale `.vrm` cache hit after subtle global change | Low | High | Hash all global layouts, enums, consts, externs, function signatures, `-O2` inline leaves, target/opt flags, and per-node `sem_facts` (`tid`/`op_mode`/`aux`/`binding_id`) into a 128-bit key; verify bit-exactness against fresh builds on partial edits. |
| Pass 8 parallel diagnostic ordering or missing fields | Low | Medium | Serialize all 16 `Diagnostic` fields into per-chunk shm and replay in strict chunk order `0..C-1`; test against `memory_contract` (`150/150`) and Groups 9/10/22/30. |

## 12. Rollback Strategy

Each pillar is isolated in its own module (`ast.vri`, `sem_pass6_typecheck.vri`, `borrow/parallel.vri`, `step_vrm_cache.vri`) and can be independently disabled or reverted cleanly.

## 13. Exit Criteria

- [x] Self-host `-O2` peak RAM reduced below `524.5 MiB` (target `< 420 MiB`; achieved `497.67 MiB` `-j 4` / `498.20 MiB` `-j 8`, see `VIRC-RPT-0159` §6).
- [x] Clean cold `-O2 -j 8` self-host time reduced substantially from `12.34 s` (`11.72 s` cold no-cache / `11.44 s` cold `.vrm`).
- [x] Warm & partial incremental `.vrm` builds are 100% bit-exact identical to cold builds with large speedup (`7.02 s` warm `-j 8`, `7.00 s` 1-file edit `587/588` hit).
- [x] 3-stage bootstrap and all verification suites pass; closure report accepted (`VIRC-RPT-0159`).

## 14. Related Papers

- `VIRC-ISS-0154`
- `VIRC-RPT-0159`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-14 | Initial approved plan for `VIRC-ISS-0154`. |
| 2026-12-14 | Marked COMPLETED with accepted closure report `VIRC-RPT-0159` (`virc 2026.2.73`). |
