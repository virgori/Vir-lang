---
id: "VIRC-ISS-0153"
type: "ISSUE"
domain: "VIRC"
title: "Deep peak RAM reduction: packed SourceSpan, madvise bump reclamation, bump regalloc/IR, Pass 6 per-func arena, and streaming parallel lowering"
status: "CLOSED"
severity: "S2"
priority: "P1"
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
  issues: []
  plans:
    - "VIRC-PLN-0131"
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

# VIRC-ISS-0153 — Deep peak RAM reduction: packed SourceSpan, madvise bump reclamation, bump regalloc/IR, Pass 6 per-func arena, and streaming parallel lowering

## 1. Summary

Even after `VIRC-ISS-0152` (`virc 2026.2.71`), self-compiling `compiler/src/entry.vri` (`-O2`, 9.15 MB preprocessed source, 8,509 functions) still peaks at `1,642.3 MiB` physical footprint (`-j 1`) and `1,161.3 MiB` parent footprint (`-j 4`, `2,901.4 MiB` combined RSS at `-j 8`). Phase-by-phase `vmmap` and RSS profiling pinpoints four dominant memory bottlenecks totaling >1.2 GiB.

## 2. Context

Measured phase-by-phase `vmmap` / RSS profile on `virc 2026.2.71` (`-O2 -j 1`, `compiler/src/entry.vri`):
- `after_lex` (1,671,956 tokens): `368.0 MiB` (`468` VM regions) — `sm_add_span` allocates ~1.1M individual `vir_alloc(64)` `SourceSpan` structs (~90 MiB TLSF) + ~200 MiB Lexer bump pages never returned to OS when `step_frontend`'s `arena:` exits.
- `after_parse` (AST): `471.8 MiB` (`569` VM regions, `+101 MiB` TLSF).
- `after_pass6` (Type Checking): `770.4 MiB` (`655` VM regions, `+86 MiB` TLSF, `+212 MiB` Bump, `3.73 s` wall time) — `pass6WalkFuncDef` lacks a per-function `arena:` and `g_pass6_fn_ret_cache_keys` performs O(N^2) linear scans.
- `after_mir` (AST→HIR→MIR): `1,126.4 MiB` (`816` VM regions, `+161 MiB` TLSF, `+170 MiB` Bump) — `step_parallel.vri` materializes all 8,509 `MirFunc`s + ~600k `HirNode`s before `sys_fork`.
- `after_backend` (`-j 1`): `1,638.4 MiB` (`1,136` VM regions, `+320 MiB` TLSF) — `mir_block_insert_before_terminator` leaks 250k+ `vec_new_rt()`s, `mir_phi_new` and cache-miss MIR/LIR operands leak `vir_alloc`, and `lir_liveness` + `lir_interference` fragment TLSF across millions of alloc/free cycles.

## 3. Expected Behavior

Self-hosting `compiler/src/entry.vri` at `-O2` cuts physical memory footprint dramatically (target `< 650 MiB` at `-j 1`, `< 550 MiB` parent at `-j 4/-j 8`) while keeping 100% bit-exact determinism (`-j 1 == -j 4 == -j 8`) and improving compile speed.

## 4. Actual Behavior

Peak physical footprint is `1,642.3 MiB` (`-j 1`) and `1,161.3 MiB` parent (`-j 4/-j 8`).

## 5. Reproduction

Run `/usr/bin/time -l ./bin/virc -O2 -j 1 compiler/src/entry.vri -o /tmp/v_ram` and inspect `peak memory footprint`.

## 6. Evidence

- `CONFIRMED`: `vmmap -summary` captured at 5 phase checkpoints (`368M -> 472M -> 770M -> 1.1G -> 1.6G`, regions `468 -> 569 -> 655 -> 816 -> 1136`).

## 7. Scope

### Affected
- `compiler/src/frontend/source_manager.vri`
- `compiler/src/rt/syscall.vri`, `compiler/src/rt/alloc/mmap_core.vri`
- `compiler/src/semantic/sem_pass6_typecheck.vri`, `compiler/src/semantic/typecheck/{walk_decl.vri, compat_state.vri, eval.vri, type_str.vri, record_facts.vri}`
- `compiler/src/ir/mir/{mir.vri, opt/context.vri}`, `compiler/src/ir/lir/{lir.vri, lir_liveness.vri, lir_interference.vri, lir_regalloc_color.vri}`
- `compiler/src/main/driver/pipeline/{step_frontend.vri, step_semantic.vri, step_parallel.vri, step_stream.vri}`
- `compiler/src/backend/mc_encoder_arm64/stream.vri`, `compiler/src/lower/ast_to_mir.vri`

### Not affected
- Language semantics, diagnostics contract, ABI, and bit-exact code generation.

## 8. Impact

Cuts peak RAM by >50–65% across `-j 1`, `-j 4`, and `-j 8` and eliminates sequential AST→HIR→MIR + Pass 6 O(N^2) bottlenecks.

## 9. Preliminary Analysis

Five independent, zero-escape-safe pillars address every measured bottleneck directly.

## 10. Acceptance Criteria

- [x] `SourceSpan` packed inline at creation time in `source_manager.vri` (eliminating ~90 MiB Lexer TLSF slab).
- [x] `sys_madvise` + `rt_bump_reclaim_os_pages` reclaims dead Lexer and Semantic bump pages back to the OS immediately on outer `arena:` exit.
- [x] Backend IR/regalloc (`mir_block_insert_before_terminator`, `mir_phi_new`, cache-miss operands, `lir_liveness`, `lir_interference`, `lir_regalloc_color`) zero-leak bump-arena migrated (eliminating the `+320 MiB` backend TLSF growth).
- [x] Pass 6 (`pass6WalkFuncDef`) runs with per-function `arena:` and O(1) hashed `g_pass6_fn_ret_cache`.
- [x] Parallel ARM64 pipeline streams AST→HIR→MIR→LIR→MC→ARM64 per function inside worker `arena:` (no 8,509-function MIR retention before fork).
- [x] 3-stage bootstrap is 100% bit-exact (`-j 1 == -j 4 == -j 8`), peak RAM drops sharply across all `-j` modes, and all verification suites pass.

## 11. Related Papers

- `VIRC-ISS-0152`
- `VIRC-PLN-0131`
- `VIRC-RPT-0158`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-14 | Opened and set to IMPLEMENTING after phase-by-phase `vmmap` profiling on `virc 2026.2.71`. |
| 2026-12-14 | Closed as verified by `VIRC-RPT-0158` (`virc 2026.2.72`): self-host `-O2` peak footprint reduced to `524.55 MiB` (`-j 1`, `-69.8%`) / `524.53 MiB` (`-j 4/-j 8`, `-57.2%`), `-j 4` wall time `14.14 s`, 100% bit-exact 3-stage bootstrap and full verification pass. |
