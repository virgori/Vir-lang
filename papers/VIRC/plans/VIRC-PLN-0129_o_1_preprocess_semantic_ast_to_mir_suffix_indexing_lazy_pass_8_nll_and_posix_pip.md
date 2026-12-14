---
id: "VIRC-PLN-0129"
type: "PLAN"
domain: "VIRC"
title: "O(1) preprocess/semantic/AST-to-MIR suffix indexing, lazy Pass 8 NLL, and POSIX pipe work-stealing backend"
status: "COMPLETED"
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
  plans: []
  reports:
    - "VIRC-RPT-0156"
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "amdahl"
  - "optimization"
---

# VIRC-PLN-0129 — O(1) preprocess/semantic/AST-to-MIR suffix indexing, lazy Pass 8 NLL, and POSIX pipe work-stealing backend

## 1. Objective

Eliminate every remaining measured O(N·M) serial bottleneck across Preprocess, Pass 3, Pass 5, Pass 6, Pass 8, and AST→MIR, and upgrade the parallel ARM64 backend from static slices to dynamic POSIX `pipe` work-stealing chunks — keeping functions small, files modular, scratch memory inside `arena:` blocks, and output 100% bit-exact across `-j 1`, `-j 4`, and `-j 8`.

## 2. Source Issues

- `VIRC-ISS-0151`
- `VIRC-RPT-0156`

## 3. Scope

### In Scope
- Phase 1: Preprocess O(1) file/UTF-8/module-name cache + O(1) registry & `g_inc_has` hash tables (`module_resolver_cache.vri`).
- Phase 2: Pass 3 & Pass 5 O(1) suffix-index lookup (`g_pass3_suffix_heads` + zero-alloc `include_module_visible_in_prefix`) + `PASS5_BUCKETS = 4096`.
- Phase 3: Pass 6 zero-alloc qualified/prefix lookup, `4096` buckets, top-level-only `pass6_collect_externs_scoped`; Pass 8 lazy block NLL liveness inside `arena:` + pre-sized `g_pass8_func_map(16384)`.
- Phase 4: AST→MIR O(1) suffix-index & pointer-hash module (`lookup_index.vri`) eliminating all 5 remaining 200-module `fat_str_concat` loops and O(N) `find_func_ast_mod_by_node`.
- Phase 5: Parallel ARM64 backend POSIX `sys_pipe` dynamic work-stealing over superlinear-weighted contiguous chunks with strict `0..C-1` deterministic merge order and `arena:` scratch storage.

### Out of Scope
- Speculative parallel parsing or AST-mutating parallel semantic passes.
- Any change to Vir language semantics, diagnostics, or target ABI.

## 4. Current Architecture

`virc 2026.2.69` spends `13.64 s` in serial frontend+semantic, `4.54 s` in serial AST→MIR, and `7.20 s` (`-j 4`) / `5.75 s` (`-j 8`) in static-sliced parallel ARM64 workers (`25.65 s` / `23.91 s` total).

## 5. Proposed Architecture

1. **Preprocess Cache (`module_resolver_cache.vri`):** Hash table keyed by normalized file path caches `(source_fat, utf8_valid, module_name_fat)` so each `.vri` file is read, UTF-8 validated, and module-header-scanned exactly once per compilation. Hash table on `g_reg_names` provides O(1) exact project/stdlib lookup; hash table on `g_inc_tab` makes `g_inc_has` O(1).
2. **Zero-Allocation Prefix Visibility & Qualified Lookup (`names/context.vri`):** Add `include_module_visible_in_prefix(consumer, full_str, prefix_len)` hashing `full_str[0..prefix_len)` directly without `fat_str_slice`, plus zero-alloc qualified-name hashing `(mod, '.', name)` without `fat_str_concat`.
3. **Pass 3/5/6 Wiring:** Wire `pass3_lookup_global` to probe `g_pass3_suffix_heads` + `include_module_visible_in_prefix`, bump `PASS5_BUCKETS`/`TYPECHECK_BUCKETS`/`PASS6_BUCKETS` to `4096`, skip function/entity bodies in `pass6_collect_externs_scoped`, and use zero-alloc prefix visibility in `pass6_lookup_global`/`pass6_find_free_function`.
4. **Pass 8 Lazy NLL (`borrow/walk_stmts.vri`):** Defer `pass8_expiry_table_new` + `pass8_build_block_liveness` until the first statement in a block where `pass8_box_len(bound_borrows) > 0`, allocating the liveness scratch inside `arena:`. Pre-size `g_pass8_func_map` to `16384` buckets.
5. **AST→MIR Suffix Index (`lower/ast_to_mir/lookup_index.vri`):** Maintain suffix-bucket indices for constants, globals, and functions plus a pointer hash map `(fn_node -> idx)` for `find_func_ast_mod_by_node`; replace all 5 `include_module_consumer_bucket` loops with O(1) suffix probes + `include_module_visible_in_prefix`.
6. **Dynamic Pipe Work-Stealing Backend (`step_parallel.vri`):** Partition `func_count` into `C` small contiguous chunks (`C = min(64, max(W * 8, 16))`) using superlinear function weights `w = n_instrs + (n_instrs * n_instrs) / 256`, map one shared memory pool (`C` chunk slots), push chunk IDs `0..C-1` into a POSIX `sys_pipe`, fork `W` workers that atomically `sys_read` 4-byte chunk IDs until EOF, encode & serialize each chunk into its dedicated `shm[cid]` slot, and merge `0..C-1` in strict order in the parent.

## 6. Design Decisions

### Decision 1 — Lazy Block Liveness in Pass 8
- **Decision:** Build `(expiry_table, last_use_map)` lazily on the first statement where `pass8_box_len(bound_borrows) > 0`.
- **Rationale:** Both NLL early release and borrow-across-await checks only iterate `bound_borrows`; when `bound_borrows` is empty, building liveness tables is dead work (2.42M AST node visits with 0 releases on `entry.vri`).
- **Alternatives considered:** Pre-scanning for `&` expressions. Rejected: lazy on `bound_borrows > 0` is both strictly simpler and exact across outer-scope inherited borrows.
- **Trade-offs:** None; semantics are 100% identical.

### Decision 2 — POSIX `sys_pipe` Work Queue vs Shared Atomic Spinlock
- **Decision:** Pre-populate a POSIX `sys_pipe` with `C` 4-byte chunk IDs (`<= 256` bytes) and let forked workers `sys_read(rfd, buf, 4)` atomically until EOF.
- **Rationale:** POSIX guarantees atomic `read`/`write` <= `PIPE_BUF` (4096 bytes), `sys_pipe`/`sys_read`/`sys_write` already exist in `rt/syscall.vri`, requires zero inline assembly or spinlocks, and naturally balances heterogeneous Apple Silicon P-cores and E-cores.
- **Alternatives considered:** Static slices (current; P-cores idle waiting on E-cores) or custom atomic CAS loop in `MAP_SHARED`.
- **Trade-offs:** Needs a small per-chunk shared-memory slot (`C` slots of demand-paged virtual memory; untouched pages consume 0 physical RAM).

## 7. Implementation Plan

- Phase 1: `module_resolver_cache.vri` + `module_resolver.vri` + `path_util.vri` + `include_expander/expand.vri`.
- Phase 2: `names/context.vri` + `names/lookup.vri` + `infer/name_hash.vri`.
- Phase 3: `typecheck/{context,lookup,registry}.vri` + `borrow/{context,walk_stmts}.vri` + `sem_pass8_borrow.vri`.
- Phase 4: `lower/ast_to_mir/lookup_index.vri` + `context.vri` + `layout/field_layout.vri`.
- Phase 5: `step_parallel.vri` dynamic `sys_pipe` work-stealing + `arena:` cleanup.
- Phase 6: Bump to `2026.2.70`, sync `virc.vri`, 3-stage bit-exact bootstrap, benchmark `-j 1`/`-j 4`/`-j 8`, run sequential test suites, write closure REPORT.

## 8. Compatibility

Strictly preserves language semantics, diagnostics, CLI flags, and bit-exact binary determinism.

## 9. Migration

No migration required.

## 10. Validation Plan

1. `python3 tools/sync_virc.py --check` & `./bin/vir-pass-check`.
2. Verify bit-exact 3-stage bootstrap and `-j 1 == -j 4 == -j 8` SHA-256 on `compiler/src/entry.vri` (`-O2`) and `viron` (`-O1`).
3. Measure before/after per-phase timings (`2026.2.69` vs `2026.2.70`).
4. Run Groups 30/10/9, `module-resolver-test`, `lsp-completion`, `vir-stdlib-check`, `viron-web`, `check_noncanonical_vir_syntax.pl`, and `--borrow-stats` verification.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Lazy Pass 8 liveness misses an inherited borrow from an outer scope | Low | High | Trigger lazy build whenever `pass8_box_len(bound_borrows) > 0` before `await` AND after `pass8_walk` — covers both outer-scope and newly-created borrows identically. |
| Per-chunk `MAP_SHARED` overflow if a single chunk has huge code | Low | Medium | 16 MiB virtual per chunk × 64 chunks = 1 GiB virtual (demand-paged, ~10 MB physical RSS); bounds-checked cleanly. |
| File cache returns stale module content across sessions | Low | Low | Reset cache in `g_inc_init()` at the start of every `expand_includes_text()` call. |

## 12. Rollback Strategy

Each phase is isolated in its own small module/helper and can be reverted independently; `-j 1` always executes sequentially in-process.

## 13. Exit Criteria

- [x] All 5 optimization phases implemented cleanly with small functions/files and `arena:` blocks.
- [x] Bit-exact 3-stage fixed point and `-j 1 == -j 4 == -j 8` verified.
- [x] Measurable wall-clock speedup on `compiler/src/entry.vri`.
- [x] All verification suites pass and closure REPORT accepted.

## 14. Related Papers

- `VIRC-ISS-0151`
- `VIRC-RPT-0156`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-14 | Initial plan authored and approved. |
| 2026-12-14 | Marked COMPLETED with accepted closure report VIRC-RPT-0156. |
| 2026-12-14 | Linked VIRC-RPT-0156 |
