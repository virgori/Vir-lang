---
id: "VIRC-RPT-0156"
type: "REPORT"
domain: "VIRC"
title: "Verification of full-pipeline algorithmic optimization and dynamic work-stealing backend in virc 2026.2.70"
status: "ACCEPTED"
created: "2026-12-14"
updated: "2026-12-14"
owners:
  - "compiler"
components:
  - "main/module_resolver"
  - "semantic/names"
  - "semantic/infer"
  - "semantic/typecheck"
  - "semantic/borrow"
  - "lower/ast_to_mir"
  - "main/driver"
related:
  issues:
    - "VIRC-ISS-0151"
  plans:
    - "VIRC-PLN-0129"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "amdahl"
  - "optimization"
  - "verification"
---

# VIRC-RPT-0156 — Verification of full-pipeline algorithmic optimization and dynamic work-stealing backend in virc 2026.2.70

## 1. Executive Summary

Eliminated the major remaining serial Amdahl bottlenecks across Preprocess, Pass 3, Pass 5, Pass 6, Pass 8, and AST→MIR lowering, and upgraded the parallel ARM64 backend to lock-free `atomic_add64` dynamic work-stealing over superlinear-weighted contiguous chunks in `virc 2026.2.70`. On a full `-O2` self-compile of `compiler/src/entry.vri` (8,509 functions, 9.0 MB):
- **Frontend + Semantic (`Compile time`):** `13.30 s` → **`7.83 s`** (**1.70× faster**, breaking the 13.2 s Amdahl floor).
- **AST → MIR (serial):** `4.54 s` → **`1.84 s`** (**2.47× faster**).
- **Total `-j 4` (auto default):** `25.65 s` → **`16.89 s`** (**1.52× faster** than `2026.2.69`, **11.0× faster** than the pre-optimization `~186 s` baseline).
- **Total `-j 8`:** `23.91 s` → **`15.15 s`** (**1.58× faster** than `2026.2.69`, **12.3× faster** than `~186 s`).
- **3-stage & multi-worker determinism:** Stage 2 `-j 1`, Stage 2 `-j 4`, Stage 3 `-j 4`, and Stage 3 `-j 8` produced 100% bit-exact identical binaries (SHA-256 `397168108bd4dbbcf0ec1be42ad1bc2826a2c888c89f79fb9a564a584049f665`).

Recommendation: `READY_FOR_CLOSE`.

## 2. Source Issues

- `VIRC-ISS-0151`

## 3. Source Plans

- `VIRC-PLN-0129`

## 4. Implementation Summary

1. **Preprocess O(1) Caching & Indexed Transitive Closure (`1.87 s → 0.72 s`):**
   - Added [module_resolver_cache.vri](file:///Users/gengyang/Vir-3.0/compiler/src/main/module_resolver_cache.vri) for O(1) project/stdlib registry lookup, precomputed primary alias index (built inside `arena:`), and per-path UTF-8 & module-name metadata caching.
   - Converted `io_cache` (storing `FatStr` directly to avoid repeated `rt_strlen`) and `g_inc_tab` (`g_inc_has`/`g_inc_mark`) in `path_util.vri` from O(N) scans to 1024-bucket hash tables.
   - Indexed `include_module_link` transitive closure with `g_inc_target_idx` + O(1) early exit on duplicate edges (inside `arena:`), and hash-indexed `consumer_dependency_check_and_register`, `import_visibility_register_module_identity`, and `import_visibility_is_public_include` in `names/context.vri`.
2. **Pass 3 & Pass 5 O(1) Suffix Index & Zero-Alloc Qualified Lookup (`3.21 s → 0.53 s`):**
   - Added zero-allocation `include_module_visible_in_prefix` in `names/context.vri` and `pass3_lookup_global_qualified` in `names/lookup.vri`.
   - Wired `pass3_lookup_global` to probe the existing `g_pass3_suffix_heads` index + `include_module_visible_in_prefix` instead of iterating ~200 included modules with `fat_str_concat`.
   - Bumped `PASS5_BUCKETS` from `256` to `4096` with `& 4095` bitmask (`Pass 3`: `1.71 s → 0.41 s`, `Pass 5`: `1.50 s → 0.12 s`).
3. **Pass 6 & Pass 8 Optimizations (`7.05 s → 5.19 s`):**
   - **Pass 6 (`4.94 s → 3.59 s`):** Bumped `TYPECHECK_BUCKETS` / `PASS6_BUCKETS` to `4096`, replaced isolated-module `fat_str_concat` and suffix `fat_str_slice` allocations with zero-alloc `typecheck_hash_qualified` / `include_module_visible_in_prefix`, and skipped function/entity/decl bodies in `pass6_collect_externs_scoped`.
   - **Pass 8 (`2.11 s → 1.60 s`):** Made block NLL liveness (`pass8_expiry_table_new` + `pass8_build_block_liveness`) lazy on `pass8_box_len(bound_borrows) > 0` (`nll_nodes`: `2,417,153 → 0`, `map_probes`: `2.24M → 1.07M`), and pre-sized `g_pass8_func_map` to `16384` buckets via `pass8_map_new_cap`.
4. **AST → MIR O(1) Suffix & Pointer Index (`4.54 s → 1.84 s`):**
   - Added [lookup_index.vri](file:///Users/gengyang/Vir-3.0/compiler/src/lower/ast_to_mir/lookup_index.vri) providing 2048-bucket hash tables, zero-alloc `hash_table_lookup_qualified`, suffix-bucket tables for constants/globals/functions, and a 4096-bucket `AstNode` pointer hash for `find_func_ast_mod_by_node`.
   - Replaced all five remaining 200-module `fat_str_concat` loops (`const_lookup_index`, `global_slot_lookup`, `find_func_ast_mod`, `find_func_ast`, and `field_layout.vri` callee resolver) and skipped empty per-function `hash_table_clear` loops.
5. **Lock-Free `atomic_add64` Dynamic Work-Stealing ARM64 Backend:**
   - Upgraded [step_parallel.vri](file:///Users/gengyang/Vir-3.0/compiler/src/main/driver/pipeline/step_parallel.vri) with superlinear function weights `4 + n_ins + (n_ins * n_ins) / 256`, `C = min(64, max(W * 8, 16))` contiguous chunks in a single demand-paged `MAP_SHARED` pool (`16 MiB` virtual/chunk), lock-free `atomic_add64(ctrl_shm, 1)` chunk claiming across workers, `arena:` scratch allocation for all setup tables/PIDs/wait status, and strict `0..C-1` ascending merge order.

## 5. Changes by Component

### `compiler/src/main/{module_resolver_cache.vri, module_resolver.vri, path_util.vri, include_expander/expand.vri, import_expander/expand.vri}`
- change: Added O(1) registry/metadata cache, hash-indexed `io_cache` storing `FatStr`, hash-indexed `g_inc_tab`, and cached UTF-8/module-name scans.
- reason: Eliminate redundant disk/string scans and linear registry lookups during preprocess.
- impact: Preprocess dropped `1.87 s → 0.72 s` (**2.60×**).

### `compiler/src/semantic/names/{context.vri, lookup.vri}` & `compiler/src/semantic/infer/name_hash.vri`
- change: Indexed `include_module_link` transitive closure + `consumer_dependency_check_and_register` + `import_visibility_*`; added zero-alloc `include_module_visible_in_prefix` & `pass3_lookup_global_qualified`; wired `g_pass3_suffix_heads` into `pass3_lookup_global`; bumped `PASS5_BUCKETS = 4096`.
- reason: Eliminate O(E³) include transitive closure and O(N·M) 200-module `fat_str_concat` loops in Pass 3 and Pass 5.
- impact: Pass 3 dropped `1.71 s → 0.41 s` (**4.17×**); Pass 5 dropped `1.50 s → 0.12 s` (**12.50×**).

### `compiler/src/semantic/typecheck/{context.vri, index.vri, lookup.vri, registry.vri}` & `compiler/src/semantic/borrow/{context.vri, walk_stmts.vri}` & `sem_pass8_borrow.vri`
- change: `PASS6_BUCKETS = 4096`, zero-alloc qualified/prefix lookups, top-level-only `pass6_collect_externs_scoped`; lazy Pass 8 NLL block liveness + 16384-bucket `g_pass8_func_map`.
- reason: Reduce hash collisions, heap allocations, and 2.42M redundant NLL walks on non-borrowing blocks.
- impact: Pass 6 dropped `4.94 s → 3.59 s` (**1.38×**); Pass 8 dropped `2.11 s → 1.60 s` (**1.32×**, `nll_nodes = 0`).

### `compiler/src/lower/ast_to_mir/{lookup_index.vri, context.vri, func.vri, layout/field_layout.vri}`
- change: Added 2048-bucket hash tables, suffix-bucket indices, `AstNode` pointer hash, zero-alloc qualified lookup, and empty-skip for per-function `hash_table_clear`.
- reason: Eliminate 5 remaining 200-module `fat_str_concat` loops and O(N) linear function-node scans during serial AST→MIR lowering.
- impact: AST→MIR dropped `4.54 s → 1.84 s` (**2.47×**).

### `compiler/src/main/driver/pipeline/step_parallel.vri`, `config.vri`, `compiler/module.list`, `compiler/src/entry.vri`, `compiler/generated/virc.vri`
- change: Superlinear-weighted chunking + lock-free `atomic_add64` work-stealing + `arena:` scratch management; bumped to `2026.2.70` and synced generated bundle.
- reason: Eliminate heterogeneous 4P+4E core and giant-function straggler imbalance while preserving bit-exact merge order.
- impact: Backend `-O2` total (including AST→MIR + link) dropped `12.45 s → 9.04 s` (`-j 4`) and `10.61 s → 7.30 s` (`-j 8`).

## 6. Deviations from Plan

- **Phase 5 Work-Queue Mechanism (`atomic_add64` vs POSIX `sys_pipe`):**
  - **Planned (`VIRC-PLN-0129`):** Pre-load chunk IDs into a POSIX `sys_pipe` and have workers `sys_read` 4-byte IDs.
  - **Actual:** Used the compiler's built-in hardware lock-free `atomic_add64(ctrl_shm, 1)` (`LDAXR`/`STLXR`, returning the old value `0..C-1`) on a single `MAP_SHARED | MAP_ANON` control page.
  - **Reason:** macOS Darwin `SYS_PIPE` (`0x200002A`) returns `fd0`/`fd1` in registers `x0`/`x1` rather than writing to the memory pointer argument, whereas `atomic_add64` avoids any kernel ABI divergence, requires zero syscalls per claimed chunk, and works identically on macOS ARM64 and Linux ARM64.
  - **Consequence:** Strictly faster and simpler than a pipe work queue, with identical bit-exact determinism.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| `python3 tools/sync_virc.py --check` | PASS | `virc.vri is already identical to source modules. No changes needed.` |
| `./bin/vir-pass-check` | PASS | `PASS: Architecture verified — 0 errors across 5 gates` |
| 3-stage self-compile & bit-exact `-j 1 == -j 4 == -j 8` | PASS | Stage 2 `-j 1` (`33.53 s`), Stage 2 `-j 4` (`16.89 s`), Stage 3 `-j 4` (`16.93 s`), Stage 3 `-j 8` (`15.15 s`) all produced identical SHA-256 `397168108bd4dbbcf0ec1be42ad1bc2826a2c888c89f79fb9a564a584049f665` (`ALL_STAGES_AND_WORKERS_BIT_EXACT`) |
| `--borrow-stats` on `compiler/src/entry.vri` | PASS | `ast_nodes=660257 nll_nodes=0 map_probes=1067880 release_steps=0` |
| `python3 tools/build_vir_lsp.py && python3 tools/build_viron.py` | PASS | Rebuilt cleanly (`vir-lsp` sem `4.84 s`, sha256 `8ac0b93c...`; `viron` `164.35 ms`, sha256 `1ba18561...`) |
| `./bin/module-resolver-test` | PASS | `20/20 tests passed` (220 driver + 405 bundle_entry DAG closure) |
| `./run_tests.sh 30` (Operator Precedence) | PASS | `54/54 PASS` |
| `./run_tests.sh 10` (Operators) | PASS | `63/63 PASS` |
| `./run_tests.sh 9` (Control Flow) | PASS | `91/91 PASS` |
| `./run_tests.sh 22` (Borrow & Memory) | PASS | `27/27 PASS` |
| `./run_tests.sh lsp-completion` | PASS | `ALL LSP SUITES PASSED` |
| `./bin/vir-stdlib-check --validate-inventory --smoke --virc ./bin/virc` | PASS | `296/296 PASS`, `0` errors |
| `./run_tests.sh viron-web` | PASS | `56/56` web, `3/3` archive, `9/9` lifecycle at `-O0` and `-O3` |
| `perl tools/check_noncanonical_vir_syntax.pl` | PASS | `PASS: maintained Vir sources use canonical VIRC-ISS-0048 spellings (2915 files)` |

### Regression

- All targeted semantic, borrow/NLL (Group 22 `27/27`), precedence (Group 30 `54/54`), operator (Group 10 `63/63`), control-flow (Group 9 `91/91`), module resolver (`20/20`), LSP, stdlib (`296/296`), and Viron end-to-end suites pass 100% with zero regressions.

### Conformance

- 3-stage self-hosting fixed point (`Stage 2 == Stage 3`) and cross-worker determinism (`-j 1 == -j 4 == -j 8`) verified by raw SHA-256 prior to ad-hoc codesigning.

## 8. Acceptance Criteria

- [x] Preprocess file-content/UTF-8/module-name cache and O(1) registry/`g_inc_has` indexing reduce preprocess time substantially (`1.87 s → 0.72 s`) with identical expanded source.
- [x] Pass 3 & Pass 5 use `g_pass3_suffix_heads` + O(1) zero-alloc prefix visibility (`PASS5_BUCKETS = 4096`) (`3.21 s → 0.53 s`).
- [x] Pass 6 uses `4096` buckets, zero-alloc qualified/prefix checks, and skips function/entity bodies in `pass6_collect_externs_scoped` (`4.94 s → 3.59 s`).
- [x] Pass 8 computes block NLL liveness lazily (only when `bound_borrows` is non-empty) and pre-sizes `g_pass8_func_map` to `16384` buckets (`2.11 s → 1.60 s`, `nll_nodes`: `2.42M → 0`).
- [x] AST→MIR replaces all five 200-module `fat_str_concat` loops and O(N) `find_func_ast_mod_by_node` with O(1) suffix/pointer hash indices (`4.54 s → 1.84 s`).
- [x] Parallel ARM64 backend uses superlinear-weighted lock-free `atomic_add64` work-stealing chunks with deterministic `0..C-1` stitching and `arena:` scratch management.
- [x] 3-stage bit-exact fixed point (`-j 1 == -j 4 == -j 8`), measurable wall-clock speedup (`25.65 s → 16.89 s` at `-j 4`, `23.91 s → 15.15 s` at `-j 8`), and all regression suites pass.

## 9. Known Limitations

- Remaining single-threaded serial floor on `entry.vri` is `~9.99 s` (`7.83 s` frontend+semantic + `1.84 s` AST→MIR + `0.32 s` link), dominated by Pass 6 (`3.59 s`), Pass 8 (`1.60 s`), and AST→MIR (`1.84 s`).
- Parallel ARM64 work-stealing backend reserves `16 MiB` virtual per chunk (demand-paged, max 64 chunks = 1 GiB virtual); non-ARM64 targets and `-S` assembly emit fall back cleanly to `W = 1`.

## 10. Remaining Work

None required for `VIRC-ISS-0151` closure. Any further reduction below `~10 s` would involve deeper per-pass MIR/LIR/RegAlloc CPU optimization or parallelizing AST→MIR lowering in a future issue.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0151`
- `VIRC-PLN-0129`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-14 | Initial verification report accepted for closure of VIRC-ISS-0151 and VIRC-PLN-0129. |
