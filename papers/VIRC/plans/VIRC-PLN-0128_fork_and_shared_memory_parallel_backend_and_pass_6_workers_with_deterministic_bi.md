---
id: "VIRC-PLN-0128"
type: "PLAN"
domain: "VIRC"
title: "Fork-and-shared-memory parallel backend and Pass 6 workers with deterministic bit-exact stitching"
status: "COMPLETED"
created: "2026-12-14"
updated: "2026-12-14"
owners:
  - "compiler"
components:
  - "main/driver"
  - "backend/mc_encoder_arm64"
  - "semantic/typecheck"
related:
  issues:
    - "VIRC-ISS-0150"
  plans: []
  reports:
    - "VIRC-RPT-0155"
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "parallel"
---

# VIRC-PLN-0128 — Fork-and-shared-memory parallel backend and Pass 6 workers with deterministic bit-exact stitching

## 1. Objective

Implement deterministic, zero-race, zero-libc multi-core parallel compilation in `virc` via `-j <N>` / `--jobs <N>` using POSIX Copy-on-Write `sys_fork` workers and `sys_mmap(MAP_SHARED | MAP_ANON)` shared-memory transport.

## 2. Source Issues

- `VIRC-ISS-0150`
- `VIRC-RPT-0155`

## 3. Scope

### In Scope
- CLI option `-j <N>`, `--jobs <N>`, `--jobs=<N>` (`0` = auto, `1..16` workers).
- Milestone 1: Parallel ARM64 backend (SSA + MIR opt + MIR→LIR + Pre-RA + Liveness + RegAlloc + Post-RA + LIR verify + MC lowering + ARM64 relax + MC verify + ARM64 encoding) with strict contiguous-slice deterministic stitching.
- Milestone 2: Parallel Semantic Pass 6 (`pass6_typecheck`) merging `sem_facts`, AST `AndOp` rewrites, and `diag` in deterministic declaration order.

### Out of Scope
- In-process `pthread` conversion of the compiler's TLSF/arena allocators and ~200+ mutable compiler globals.
- Cross-target x86_64/RISC-V/WASM parallel encoders (fallback safely to sequential `W = 1`).

## 4. Current Architecture

`virc` executes all phases sequentially in a single process. `mc_encoder_arm64/stream.vri` already supports per-function encoding (`mc_arm64_stream_encode_func`) followed by module finalization (`mc_arm64_stream_finish`), and `tools/vir-lsp/src/main.vri` already demonstrates `sys_fork` + `sys_getpid() != parentPid` + `sys_mmap(MAP_SHARED | MAP_ANON)` on macOS ARM64 (`0x1001`) and Linux (`0x21`).

## 5. Proposed Architecture

1. **Worker Resolution (`vircResolveWorkerCount`):**
   - POSIX host + `item_count >= 128` + `g_compile_jobs != 1`: auto-default `4` workers (or explicit `g_compile_jobs`, clamped to `[1, min(16, item_count / 32)]`).
   - Small inputs (`< 128` items) or `-j 1` execute directly in-process with zero fork overhead.
2. **Milestone 1 — Parallel ARM64 Backend (`step_parallel.vri` + `stream.vri`):**
   - Parent lowers AST→MIR (`ast_lower_program`), builds the immutable `mir_funcs` program + `mir_program_find_func` hash index, pre-registers all function/FFI/string symbols & data fragments in `mc_mod` and `mc_verify`, and initializes `mc_arm64_stream_begin(mc_mod)`.
   - Parent maps `W` shared-memory chunks (`64 MiB` virtual `MAP_SHARED | MAP_ANON` per worker, demand-paged) and forks `W` workers for contiguous slices `[start_w, end_w)`.
   - Each worker runs per-function SSA + MIR opt (reading the immutable pre-opt `mir_funcs` snapshot so inlining decisions are 100% independent of `W`) + MIR→LIR + RegAlloc + LIR post-opt + MC lowering + ARM64 relax/verify/encode inside per-function `arena:` blocks, serializes its encoded chunk (`code_bytes`, `fn_offs/names`, `call_fixups/syms`, `adrp_sites/syms/rds`, `def_fixups/labels/widths`, `all_lids/loffs`, `ginit_off`, `ffi_used`) into `shm_w`, and exits via `sys_exit(0)`.
   - Parent joins all `W` children via `sys_wait4`, checks exit codes and `status == 1`, stitches chunks `0 .. W-1` in strict order via `mc_arm64_stream_merge_chunk(shm_w)` (adding `+ base_off` to all local offsets and appending `code_bytes` via `bvec_append_bytes`), unmaps `shm_w`, and calls `virc_step_emit_and_link_from_mc`.
3. **Milestone 2 — Parallel Semantic Pass 6:**
   - After Pass 6 index collection (`pass6_rebuild_index`, `pass6_collect_*`), fork `W` workers over contiguous slices of `ast.children`, recording each worker's `sem_facts` additions, `diag` records, and `int & int` AST `AndOp` patches into `shm_w`, and replay them in parent in deterministic order `0 .. W-1`.

## 6. Design Decisions

### Decision 1 — COW `sys_fork` + `MAP_SHARED` vs In-Process `pthread`

**Decision:** Use `sys_fork` + `sys_getpid() != parentPid` + `sys_mmap(MAP_SHARED | MAP_ANON)`.

**Rationale:** `virc` is a zero-libc standalone syscall binary with hundreds of mutable globals and a single-threaded TLSF/arena allocator. COW `fork` provides complete memory isolation with ~0.5 ms fork overhead, zero lock contention, and zero data-race risk.

**Alternatives considered:** Refactoring all compiler globals into thread-local contexts and adding mutexes to TLSF. Rejected: high regression risk and heavy lock contention on allocator hotspots.

**Trade-offs:** Requires compact serialization of worker results across shared memory, and falls back to `W = 1` on non-POSIX hosts.

### Decision 2 — Immutable Pre-Opt `mir_funcs` Snapshot for Inlining

**Decision:** Keep `mir_funcs` read-only during the parallel SSA + MIR opt + LIR + encode loop (including when `W == 1` on the unified path).

**Rationale:** Eliminates order dependence on earlier functions' in-place mutations, guaranteeing 100% bit-exact binary identity across `-j 1`, `-j 2`, `-j 4`, and `-j 8`.

**Alternatives considered:** Running SSA + MIR opt sequentially first. Rejected: leaves `9.3 s` unparallelized.

**Trade-offs:** Slightly different multi-hop inlining cascade vs mutating `mir_funcs[i]` in-place; verified by full regression & self-host bootstrap tests.

## 7. Implementation Plan

### Phase 1 — CLI & CodeBuf Bulk Append
- `session.vri`: add & export `g_compile_jobs`.
- `args.vri` & `cli_output.vri`: parse/validate `-j`, `--jobs`, `--jobs=<N>` and document in `--help`.
- `codegen.vri`: add `codebuf_emit_bytes(cb, src, count)` using `bvec_append_bytes`.

### Phase 2 — ARM64 Chunk Serialization & Parallel Backend Driver
- `mc_encoder_arm64/stream.vri` & `mc_encoder_arm64.vri`: add & export `mc_arm64_stream_serialize_chunk` and `mc_arm64_stream_merge_chunk`.
- `main/driver/pipeline/step_parallel.vri` (registered in `compiler/module.list` and included in `pipeline.vri`): implement `vircResolveWorkerCount` and `virc_step_parallel_arm64_compile`.

### Phase 3 — Parallel Semantic Pass 6
- Audit and parallelize Pass 6 top-level declaration walk across `W` workers using the same `sys_fork` + `MAP_SHARED` mechanism.

### Phase 4 — Bootstrap, Bit-Exact Verification & Benchmarks
- Bump version, sync generated `virc.vri`, bootstrap fixed point, verify `-j 1` vs `-j 4` bit-exact SHA-256, benchmark wall-clock time, run regression suites, and close.

## 8. Compatibility

- CLI strictly additive (`-j` / `--jobs`); existing flags unchanged.
- Binary output bit-exact across worker counts; zero ABI or language changes.

## 9. Migration

No migration required.

## 10. Validation Plan

1. `python3 tools/sync_virc.py --check` and `./bin/vir-pass-check`.
2. Verify `virc -j 1` vs `virc -j 4` vs `virc -j 8` produce identical SHA-256 on `compiler/src/entry.vri` (`-O2` and `-O1`).
3. Measure wall-clock timings (`-j 1` vs `-j 4` vs `-j 8`).
4. 3-stage bit-exact bootstrap fixed point, rebuild `vir-lsp` & `viron`, and run Groups 30/10/9, `module-resolver-test`, `lsp-completion`, `vir-stdlib-check`, `viron-web`, and CLI contract tests (`cli-contract-test`).

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Shared-memory chunk overflow on huge compilation unit | Low | Medium | 64 MiB virtual `MAP_SHARED` per worker (demand-paged); explicit bounds checks return `-1` so parent fails cleanly without corruption. |
| Darwin `SYS_FORK` dual-register return (`x0`/`x1`) | Medium | High | Use `let parent_pid = sys_getpid(); let child_pid = sys_fork(); if sys_getpid() != parent_pid do ... end`, identical to production `vir-lsp`. |
| Inlining or data-fragment ordering difference across workers | Low | High | Contiguous slices stitched `0..W-1` + read-only `mir_funcs` snapshot + bit-exact SHA-256 verification between `-j 1` and `-j 4`. |

## 12. Rollback Strategy

Pass `-j 1` or revert `step_parallel.vri` wiring in `pipeline.vri` to restore single-threaded execution immediately.

## 13. Exit Criteria

- [x] `-j` / `--jobs` CLI option implemented and tested.
- [x] Parallel ARM64 backend implemented and verified bit-exact (`-j 1 == -j 4`).
- [x] Semantic Pass 6 accelerated 2.2× via O(1) pair-hash + suffix-bucket index and verified (`-j 1 == -j 4`; see `VIRC-RPT-0155` §6).
- [x] Measurable wall-clock speedup verified and regression suites pass.
- [x] Closure REPORT accepted and `VIRC-ISS-0150` closed.

## 14. Related Papers

- `VIRC-ISS-0150`
- `VIRC-RPT-0155`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-14 | Initial plan authored and approved. |
| 2026-12-14 | Marked COMPLETED with accepted closure report VIRC-RPT-0155. |
| 2026-12-14 | Linked VIRC-RPT-0155 |
