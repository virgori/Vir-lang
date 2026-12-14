---
id: "VIRC-ISS-0152"
type: "ISSUE"
domain: "VIRC"
title: "Migrate compiler optimization, semantic, and AST-to-MIR scratch passes to native arena: blocks"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-12-14"
updated: "2026-12-14"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "backend/opt_backend"
  - "semantic"
  - "lower/ast_to_mir"
related:
  issues: []
  plans:
    - "VIRC-PLN-0130"
  reports:
    - "VIRC-RPT-0157"
supersedes: null
superseded_by: null
tags:
  - "memory"
  - "arena"
  - "performance"
---

# VIRC-ISS-0152 — Migrate compiler optimization, semantic, and AST-to-MIR scratch passes to native arena: blocks

## 1. Summary

Peak RAM measurement on `virc 2026.2.70` (`compiler/src/entry.vri`, `-O2`, 8,509 functions) shows `1,738.7 MiB` (`1.70 GiB`) physical footprint at `-j 1`, `1,224.3 MiB` parent footprint (`2,272.2 MiB` combined RSS) at `-j 4`, and `1,223.3 MiB` parent (`3,048.5 MiB` combined RSS) at `-j 8`. Auditing `compiler/src/` reveals multiple high-frequency MIR optimizer passes, LIR backend optimizer passes, semantic passes, and AST→MIR scratch helpers still allocating temporary tables on the TLSF heap (`vec_new_rt`) without `arena:` reclamation (or calling `avec_new_*` outside any `arena:` block), leaking memory across 8,509 functions.

## 2. Context

Measured baseline (`virc 2026.2.70`, `-O2`, `compiler/src/entry.vri`):
- `-j 1`: `peak_footprint = 1,738.7 MiB`, `max_rss = 1,567.3 MiB`
- `-j 4`: `peak_footprint(parent) = 1,224.3 MiB`, `ps_sum_all_procs = 2,272.2 MiB`
- `-j 8`: `peak_footprint(parent) = 1,223.3 MiB`, `ps_sum_all_procs = 3,048.5 MiB`

Unmigrated scratch passes identified by static audit:
- `ir/mir/opt/`: `inlining.vri`, `loops_advanced.vri`, `loop_tiling_phase2.vri`, `loop_vectorize.vri`, `loop_legality.vri`, `loop_affine.vri`, `recursion_reduce.vri`, `cfg.vri`, `arc.vri`, `snapshot.vri`.
- `backend/`: `opt_backend_generic.vri`, `opt_backend.vri`.
- `semantic/`: Pass 7 (`cfa`), Pass 8 per-function (`borrow/walk_func.vri`), Pass 9 (`constfold`).
- `lower/ast_to_mir/`: `stmt_control/async_arena.vri`, `stmt_control/pattern.vri`, `func.vri` scratch helpers using `avec_new_*` or `vec_new_rt` without `arena:` scope.

## 3. Expected Behavior

Temporary scratch data structures in MIR opt passes, LIR backend opt passes, semantic passes, and AST→MIR helpers live inside explicit `arena: ... end` blocks using `avec_new_*`, eliminating manual `vec_free_rt` cleanup boilerplate and TLSF scratch leaks while preserving 100% bit-exact binary output and zero dangling pointers.

## 4. Actual Behavior

11 MIR opt files, `opt_backend_generic.vri`, Pass 7/8-per-func/9, and `lower/ast_to_mir/` scratch routines lack `arena:` scopes, accumulating temporary vectors across 8,509 functions (`+514 MiB` bloat at `-j 1`).

## 5. Reproduction

Measure peak footprint with `/usr/bin/time -l ./bin/virc compiler/src/entry.vri -o /tmp/v_ram -O2 -j 1 -q`.

## 6. Evidence

- `CONFIRMED`: `/usr/bin/time -l` measured `1,738.7 MiB` at `-j 1` vs `1,224.3 MiB` parent at `-j 4` (`+514.4 MiB` accumulated backend TLSF/scratch in `-j 1`).
- `CONFIRMED`: Static audit found `0 arena:` across all 24 files of `lower/ast_to_mir/`, 11 files in `ir/mir/opt/`, and `opt_backend_generic.vri`.

## 7. Scope

### Affected
- `compiler/src/ir/mir/opt/{arc.vri, cfg.vri, inlining.vri, loop_affine.vri, loop_legality.vri, loop_tiling_phase2.vri, loop_vectorize.vri, loops_advanced.vri, recursion_reduce.vri}`
- `compiler/src/backend/{opt_backend.vri, opt_backend_generic.vri}`
- `compiler/src/semantic/{semantic.vri, borrow/walk_func.vri}`
- `compiler/src/lower/ast_to_mir/{stmt_control/async_arena.vri, stmt_control/pattern.vri, func.vri}`

### Not affected
- Language semantics, diagnostics contract, ABI, and bit-exact binary output.

## 8. Impact

Reduces `-j 1` and per-worker peak memory footprint, eliminates manual scratch `vec_free_rt` calls, and aligns compiler passes with Vir's canonical `arena: ... end` memory model.

## 9. Preliminary Analysis

Carefully separate escaping IR outputs (`MirBlock.head`, `MirBlock.phis`, `LirBlock.instrs`, `MirInstr`, `LirInstr`) from purely function/pass-local scratch tables (`visited`, `worklist`, `vreg_map`, `block_map`, `def_count`, `use_count`, `live`, etc.), migrating all non-escaping scratch into `arena: ... end` + `avec_new_*`.

## 10. Acceptance Criteria

- [x] Non-escaping scratch vectors in unmigrated `ir/mir/opt/` passes migrated to `arena:` + `avec_new_*` (removing manual scratch `vec_free_rt`).
- [x] Non-escaping scratch vectors in `backend/opt_backend_generic.vri` and `opt_backend.vri` migrated to `arena:` + `avec_new_*`.
- [x] Pass 7 (`cfa`), Pass 9 (`constfold`), and safe per-function scratch in Pass 8 (`borrow/walk_func.vri`) wrapped in `arena:`.
- [x] Unscoped `avec_new_*` / scratch in `lower/ast_to_mir/` wrapped in `arena:`.
- [x] Measurable reduction in `-j 1` and/or worker peak RAM with 100% bit-exact 3-stage bootstrap (`-j 1 == -j 4 == -j 8`) and zero regressions across all suites.

## 11. Related Papers

- `VIRC-PLN-0130`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-14 | Opened and set to IMPLEMENTING per user request to migrate unmigrated passes to native `arena:`. |
| 2026-12-14 | Linked VIRC-RPT-0157 |
| 2026-12-14 | Closed as verified by VIRC-RPT-0157 (`virc 2026.2.71`). |
