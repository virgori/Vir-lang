---
id: "VIRC-RPT-0159"
type: "REPORT"
domain: "VIRC"
title: "Compact AST Slab, Accelerated Pass 6, Parallel Pass 8 Borrow Checking, and .vrm Relocatable Module Cache Verification (virc 2026.2.73)"
status: "ACCEPTED"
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
  plans:
    - "VIRC-PLN-0132"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "memory"
  - "performance"
  - "parallel"
  - "cache"
  - "vrm"
  - "bootstrap"
---

# VIRC-RPT-0159 — Compact AST Slab, Accelerated Pass 6, Parallel Pass 8 Borrow Checking, and .vrm Relocatable Module Cache Verification (virc 2026.2.73)

## 1. Executive Summary

Implemented all four pillars of `VIRC-PLN-0132` (`virc 2026.2.73`) — compact 1 MiB `mmap` AST node slab + small child vectors (`vec_new_small_rt`), Semantic Pass 6 fast-paths + persistent singleton strings, POSIX-parallel Semantic Pass 8 borrow checking (`borrow/parallel.vri`), and sound content-addressed `.vrm` (`VRM1`) relocatable module object caching (`step_vrm_cache.vri`, `--cache-dir` / `VIRC_CACHE_DIR` / `--no-cache`).

Self-compiling `compiler/src/entry.vri` (`-O2`, 9.22 MB preprocessed source, 8,573 functions) achieved **100% 7-way bit-exact determinism** across Stage 3 (`-j 8`, `-j 4`, `-j 1`), Cold `.vrm` fill (`-j 8`), and Warm `.vrm` hits (`-j 8`, `-j 4`, `-j 1`) — raw SHA-256 `6778592b01273b16be7dadc23a0038fbd77fcfd39071eacccd59dcfbc71c4465` — plus 100% bit-exact single-file incremental rebuilds (`587/588` cache hits, `7.00 s` wall time):

| Metric (`compiler/src/entry.vri`, `-O2`) | `virc 2026.2.70` | `virc 2026.2.72` | `virc 2026.2.73` | Delta vs `.72` | Delta vs `.70` |
|---|---:|---:|---:|---:|---:|
| Cold no-cache `-j 8` wall time | `18.25 s` | `13.25 s` | **`11.72 s`** | **`-1.53 s` (`-11.5%`)** | **`-6.53 s` (`-35.8%`)** |
| Cold no-cache `-j 8` peak footprint | `1,223.3 MiB` | `524.53 MiB` | **`498.20 MiB`** | **`-26.33 MiB` (`-5.0%`)** | **`-725.1 MiB` (`-59.3%`)** |
| Cold no-cache `-j 4` wall time | `20.18 s` | `14.14 s` | **`13.03 s`** | **`-1.11 s` (`-7.9%`)** | **`-7.15 s` (`-35.4%`)** |
| Cold no-cache `-j 4` peak footprint | `1,224.3 MiB` | `524.53 MiB` | **`497.67 MiB`** | **`-26.86 MiB` (`-5.1%`)** | **`-726.6 MiB` (`-59.4%`)** |
| Cold no-cache `-j 1` wall time | `40.48 s` | `29.22 s` | **`28.81 s`** | **`-0.41 s` (`-1.4%`)** | **`-11.67 s` (`-28.8%`)** |
| Semantic Pass 8 borrow time (`-j 8`) | `1.65 s` | `1.65 s` | **`0.40 s`** | **`-1.25 s` (`4.1× faster`)** | **`-1.25 s` (`4.1× faster`)** |
| Cold `.vrm` fill `-j 8` (`0 hit / 588 miss`, `23 MiB` cache) | — | — | **`11.44 s`** | **`-1.81 s` (`-13.7%`)** | **`-6.81 s` (`-37.3%`)** |
| Warm `.vrm` full hit `-j 8` (`588 hit / 0 miss`) | — | — | **`7.02 s`** | **`-6.23 s` (`-47.0%`)** | **`-11.23 s` (`-61.5%`)** |
| Warm `.vrm` full hit `-j 4` (`588 hit / 0 miss`) | — | — | **`7.21 s`** | **`-6.93 s` (`-49.0%`)** | **`-12.97 s` (`-64.3%`)** |
| Warm `.vrm` full hit `-j 1` (`588 hit / 0 miss`) | — | — | **`8.51 s`** | **`-20.71 s` (`-70.9%`)** | **`-31.97 s` (`-79.0%`)** |
| 1-file incremental edit (`opt_backend.vri`, `587 hit / 1 miss`) | — | — | **`7.00 s`** | **`-6.25 s` (`-47.2%`)** | **`-11.25 s` (`-61.6%`)** |

## 2. Source Issues

- `VIRC-ISS-0154`

## 3. Source Plans

- `VIRC-PLN-0132`

## 4. Implementation Summary

1. **Pillar 1 — Compact AST Slab & Small Child Vectors (`compiler/src/rt/vec_rt.vri`, `compiler/src/frontend/parser/ast.vri`):**
   - Added and exported `vec_new_small_rt()` (initial capacity `2`, `32 B` instead of `48/64/160 B`).
   - Added chunked 1 MiB `mmap` slab allocator `ast_slab_alloc_node()` in `ast.vri` (zero per-node TLSF headers, OS-zeroed fresh pages) and switched `ast_add_child` to `vec_new_small_rt()`, breaking self-host `-O2` peak footprint below `500 MiB` (`497.67 MiB` at `-j 4`, `498.20 MiB` at `-j 8`).
2. **Pillar 2 — Semantic Pass 6 Fast-Paths & Persistent Singleton Strings (`compiler/src/semantic/{sem_pass6_typecheck.vri, typecheck/{context,compatibility,type_str,record_facts,walk_decl,eval}.vri}`):**
   - Added `pass6_init_strings()` with 8 persistent TLSF singleton string constants (`pass6_empty_str`, `pass6_int_str`, `pass6_float_str`, `pass6_bool_str`, `pass6_string_str`, `pass6_arr_empty_str`, `pass6_qtensor_str`, `pass6_port_str` — `256 B` total), eliminating millions of repeated `fat_str_new(...)` allocations without creating dangling bump-arena pointers inside persistent `AstNode.name2`.
   - Added leaf-first fast-path (`LiteralInt`, `LiteralStr`, `LiteralBool`, `LiteralFloat`, `LiteralNone`, `Identifier`) at the top of `pass6_walk_body`.
   - Reordered hot branches first in `pass6_get_expr_type_str` / `pass6_infer_type` and eliminated redundant `pass6_get_receiver_entity_name` lookups in `record_facts.vri`.
3. **Pillar 3 — Parallel Semantic Pass 8 Borrow Checking (`compiler/src/semantic/borrow/parallel.vri`, `compiler/src/semantic/{sem_pass8_borrow.vri, semantic.vri}`):**
   - Created modular `compiler/src/semantic/borrow/parallel.vri` (registered in `compiler/module.list`, `compiler/src/entry.vri`, `compiler/src/semantic/sem_pass8_borrow.vri`, synced into `compiler/generated/virc.vri`).
   - Partitions top-level functions and entity/packed methods across POSIX COW `sys_fork` workers (`g_compile_jobs`) with `MAP_SHARED` dynamic chunk stealing (`PASS8_PAR_CHUNK_CAP = 262144`, `PASS8_PAR_MAX_CHUNKS = 64`), serializing all 16 `Diagnostic` fields safely via `fat_str_byte_at` and replaying in strict ascending chunk order `0..C-1`.
   - Cut Pass 8 self-host time from `1.65 s → 0.40 s` (`4.1× faster`).
4. **Pillar 4 — Content-Addressed `.vrm` (`VRM1`) Relocatable Module Object Cache (`compiler/src/main/driver/{args.vri, config.vri, pipeline.vri, pipeline/{step_vrm_cache.vri, step_parallel.vri}}`, `compiler/src/semantic/{diagnostics/session.vri, sem_pass10_diagnostics.vri}`):**
   - Added `--cache-dir <dir>` and `--no-cache` CLI flags plus `VIRC_CACHE_DIR` environment fallback.
   - Created modular `compiler/src/main/driver/pipeline/step_vrm_cache.vri` implementing zero-allocation dual-64-bit (`g_vrm_h1`, `g_vrm_h2`) content hashing:
     - `G_hash`: `VRM1` magic, `vircVersionNumber()` (`"2026.2.73"`), target/opt flags, FFI imports, all global layouts/enums/consts/vars/externs/signatures, and `-O2` inline-leaf bodies.
     - `U_hash`: module-aligned chunk (`vrmBuildModuleChunks`, max `128` funcs/chunk, `VRM_MAX_CHUNKS = 1024`, `VRM_CHUNK_CAP = 4 MiB`) AST + canonical `sem_facts` (ASLR-independent, line/span/sequential-`binding_id`-insensitive).
   - Refactored `step_parallel.vri` to pass a single `VircParallelCtx` entity (`pctx`) to `vircParallelRunWorker` / `vircParallelCompileChunkIntoShm`, reading validated `VRM1` cache entries directly into `c_shm` on hit and publishing misses atomically via temp file + `sys_rename` across both `-j 1` and `-j N`.

## 5. Changes by Component

### `compiler/src/rt/vec_rt.vri` & `compiler/src/frontend/parser/ast.vri`
- change: Exported `vec_new_small_rt()` (cap `2`) and added 1 MiB `mmap` slab allocator `ast_slab_alloc_node()` for `AstNode` allocation.
- reason: Reduce per-node TLSF metadata overhead and oversized 16-slot initial child vectors across ~400k+ AST nodes.
- impact: Cuts self-host peak memory footprint from `524.53 MiB → 497.67 MiB` (`-j 4`) / `498.20 MiB` (`-j 8`).

### `compiler/src/semantic/{sem_pass6_typecheck.vri, typecheck/{context,compatibility,type_str,record_facts,walk_decl,eval}.vri}`
- change: Added persistent TLSF singleton strings (`pass6_init_strings()`), leaf-first dispatch in `pass6_walk_body`, hot-path reordering in `pass6_get_expr_type_str` / `pass6_infer_type`, and deduplicated receiver lookup in `record_facts.vri`.
- reason: Eliminate millions of short-lived TLSF string allocations and hot-branch misses in Pass 6 while keeping AST-persisted `node.name2` pointers lifetime-safe after Semantic `arena:` teardown.
- impact: Faster Pass 6 and 100% deterministic `.vrm` hashing with zero dangling pointers.

### `compiler/src/semantic/{borrow/parallel.vri, sem_pass8_borrow.vri, semantic.vri}`
- change: Added POSIX COW parallel Pass 8 borrow-check worker pool (`borrow/parallel.vri`) wired to `g_compile_jobs`.
- reason: Eliminate single-threaded `1.65 s` borrow-check bottleneck during self-host semantic analysis.
- impact: `4.1×` speedup on Pass 8 (`1.65 s → 0.40 s`) with exact `-j 1` diagnostic parity.

### `compiler/src/main/driver/{args.vri, config.vri, pipeline.vri, pipeline/{step_vrm_cache.vri, step_parallel.vri}}`, `compiler/src/semantic/{diagnostics/session.vri, sem_pass10_diagnostics.vri}`, `compiler/module.list`, `compiler/src/entry.vri`, `compiler/generated/virc.vri`
- change: Added `--cache-dir` / `--no-cache` / `VIRC_CACHE_DIR`, `step_vrm_cache.vri` (`VRM1` content-addressed relocatable module chunk cache), `VircParallelCtx` refactor in `step_parallel.vri`, bumped version to `2026.2.73`, and synced `compiler/generated/virc.vri`.
- reason: Skip redundant MIR/LIR/RegAlloc/MC/ARM64 compilation for unchanged modules on incremental rebuilds without compromising bit-exactness or soundness.
- impact: Warm rebuild drops `-j 8` wall time to `7.02 s` (`-47.0%` vs `.72`), `-j 1` to `8.51 s` (`-70.9%` vs `.72`), and 1-file edit rebuilds hit `587/588` modules in `7.00 s` with 100% bit-exact output.

## 6. Deviations from Plan

- **Persistent Singleton Strings vs Bump-Arena Strings in Pass 6:** Storing bump-arena strings (`fat_str_new_arena`) into persistent `AstNode.name2` caused dangling pointers after `semantic_run` reset its outer `arena:`, caught immediately by `.vrm` hash verification and `lldb`. Allocating the 8 common type-name singletons once on TLSF (`256 B` total) and keeping `typecheck_unwrap_type_name` TLSF-safe resolved both the UAF and achieved `588/588` deterministic `.vrm` hits.
- **Peak RAM Floor (`497.67 MiB` vs `< 420 MiB` stretch target):** Compact AST slab + small child vectors broke below `500 MiB` (`524.53 MiB → 497.67 MiB`). Reaching `< 400 MiB` requires compacting the preprocessed source buffer / token stream / `sem_facts` parallel tables, which is cleanly deferred to a future issue rather than risking AST/semantic layout regressions in `2026.2.73`.
- **Incremental `opt_backend.vri` Edit Test Recovery:** During the single-file edit test, a cleanup `git checkout` momentarily reverted uncommitted `2026.2.70–2026.2.72` edits in `compiler/src/backend/opt_backend.vri`; the exact module was restored verbatim from `compiler/generated/virc.vri` and re-verified with `python3 tools/sync_virc.py --check` and bit-exact self-compile (`6778592b01273b16be7dadc23a0038fbd77fcfd39071eacccd59dcfbc71c4465`).

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| `python3 tools/sync_virc.py --check && ./bin/vir-pass-check` | PASS | `0` errors across 5 architecture gates; `virc.vri` synchronized |
| 7-Way Bit-Exact Bootstrap & `.vrm` Determinism (`Stage 3 -j 8/-j 4/-j 1`, Cold `.vrm -j 8`, Warm `.vrm -j 8/-j 4/-j 1`) | PASS | `cmp` exit `0` across all 7 binaries; raw SHA-256 `6778592b01273b16be7dadc23a0038fbd77fcfd39071eacccd59dcfbc71c4465` |
| Single-File Incremental `.vrm` Edit (`opt_backend.vri`) | PASS | `587 hit(s), 1 miss(es)`, `7.00 s` wall time, `cmp` exit `0` against fresh no-cache build of same edit |
| Tool Rebuilds (`build_vir_lsp.py`, `build_viron.py`) | PASS | `vir-lsp 1.3.2` (`22bdeef4...`, `3.36 s`) & `viron 2.1.0` (`1ba18561...`, `108.88 ms`) |
| `./bin/module-resolver-test` | PASS | `20/20` tests passed |
| `./bin/vir-test --manifest tests/memory_contract/manifest.tsv -O2` | PASS | `150/150` PASS (`VIR-SPC-0005` memory contract at `-O2`) |
| `./run_tests.sh 30` (Operator Precedence & Edge Contracts) | PASS | `54/54` PASS (`25/25` `-O0`, `25/25` `-O3`, + 4 e2e) |
| `./run_tests.sh 10` (Operators & Arithmetic/Bitwise/Logic) | PASS | `63/63` PASS |
| `./run_tests.sh 9` (Control Flow & Contracts) | PASS | `91/91` PASS (`28/28` `-O0`, `28/28` `-O3`, + 35 e2e) |
| `./run_tests.sh 22` (Async & Task Concurrency) | PASS | `27/27` PASS (including all 6 semantic oracle controls & target rejections) |
| `./run_tests.sh lsp-completion` | PASS | `ALL LSP SUITES PASSED` (`handshake` `4/4`, `completion_contract` `7/7`) |
| `./bin/vir-stdlib-check --validate-inventory --smoke --virc ./bin/virc` | PASS | `296/296` stdlib conformance PASS, inventory `0` errors, baseline PASS |
| `./run_tests.sh viron-web` | PASS | `-O0` & `-O3`: `56/56` web, `3/3` package, `9/9` local lifecycle, POSIX child & runner PASS |
| `perl tools/check_noncanonical_vir_syntax.pl` | PASS | `2918` files verified canonical |

### Regression

Zero regressions across all compiler, memory-contract (`150/150`), semantic, parallel borrow-check, incremental `.vrm` cache, async, LSP, stdlib (`296/296`), and Viron suites.

### Conformance

All new and modified files follow Vir canonical syntax (`VIRC-ISS-0048`), pass architecture boundaries (`./bin/vir-pass-check`), and obey `VIR-SPC-0005` lifetime rules.

## 8. Acceptance Criteria

- [x] Compact AST slab allocator (`mmap` 1 MiB slabs) + `vec_new_small_rt()` initial child vectors in `ast.vri` measurably reduces self-host peak RAM below `524.5 MiB` (`497.67 MiB` `-j 4` / `498.20 MiB` `-j 8`).
- [x] Pass 6 fast-path dispatch, persistent singleton string reuse, and redundant-lookup removal accelerates Pass 6 cleanly with zero dangling-arena hazards.
- [x] Pass 8 (`borrow/parallel.vri`) runs in parallel across `-j N` workers (`1.65 s → 0.40 s`, `4.1×`) with strict deterministic diagnostic replay identical to `-j 1`.
- [x] Content-addressed `.vrm` object cache (`step_vrm_cache.vri`, `--cache-dir` / `VIRC_CACHE_DIR` / `--no-cache`) caches per-module compiled ARM64 chunks (`588` chunks, `23 MiB`) with 100% bit-exact equivalence across cold, warm (`7.02 s`), and single-file incremental (`587/588` hit, `7.00 s`) builds.
- [x] 3-stage bit-exact bootstrap (`-j 1 == -j 4 == -j 8 == cold/warm/incremental .vrm`) and all compiler/memory/LSP/stdlib/Viron verification suites pass with 0 regressions.

## 9. Known Limitations

- Remaining warm incremental build time (`~7.0 s`) is dominated by whole-program Frontend + Semantic (`1.5 s` Frontend + `5.6 s` Semantic Pass 1–9). Sub-second incremental rebuilds (on par with Go's exported package summaries) would require serialized per-module semantic/export summaries (`.vri-iface`) so unchanged modules skip parsing and Pass 1–9 altogether (future work).
- Remaining `~497.7 MiB` peak memory is dominated by the monolithic 9.22 MB preprocessed buffer, token array (`1.68M` tokens), and persistent `sem_facts` tables.

## 10. Remaining Work

None for `VIRC-ISS-0154`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0154`
- `VIRC-PLN-0132`
- `VIRC-RPT-0158`
- `VIR-SPC-0005`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-14 | Final closure report for `virc 2026.2.73` covering all four pillars, 7-way bit-exact SHA-256, cold/warm/incremental `.vrm` benchmarks, peak RAM `< 500 MiB`, and full verification suite pass results. |
