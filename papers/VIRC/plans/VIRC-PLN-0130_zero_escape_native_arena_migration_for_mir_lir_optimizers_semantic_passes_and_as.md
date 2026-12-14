---
id: "VIRC-PLN-0130"
type: "PLAN"
domain: "VIRC"
title: "Zero-escape native arena: migration for MIR/LIR optimizers, semantic passes, and AST-to-MIR scratch"
status: "COMPLETED"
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
  issues:
    - "VIRC-ISS-0152"
  plans: []
  reports:
    - "VIRC-RPT-0157"
supersedes: null
superseded_by: null
tags:
  - "memory"
  - "arena"
  - "performance"
---

# VIRC-PLN-0130 — Zero-escape native arena: migration for MIR/LIR optimizers, semantic passes, and AST-to-MIR scratch

## 1. Objective

Migrate unmigrated compiler passes across MIR optimization, LIR backend optimization, semantic analysis, and AST→MIR lowering to Vir's native `arena: ... end` + `avec_new_*` model, strictly preserving zero-escape lifetime safety and 100% bit-exact determinism.

## 2. Source Issues

- `VIRC-ISS-0152`

## 3. Scope

### In Scope
- Phase 1: Migrate non-escaping scratch vectors in `ir/mir/opt/` (`inlining.vri`, `loops_advanced.vri`, `loop_tiling_phase2.vri`, `loop_vectorize.vri`, `loop_legality.vri`, `loop_affine.vri`, `recursion_reduce.vri`, `cfg.vri`, `arc.vri`) to `arena:` + `avec_new_*`.
- Phase 2: Migrate non-escaping scratch vectors in `backend/opt_backend_generic.vri` and `backend/opt_backend.vri` to `arena:` + `avec_new_*`.
- Phase 3: Wrap Pass 7 (`cfa`), Pass 9 (`constfold`), and verified non-escaping per-function Pass 8 (`borrow/walk_func.vri`) scratch in `arena:` blocks.
- Phase 4: Wrap unscoped `avec_new_*` and scratch vectors in `lower/ast_to_mir/` (`stmt_control/async_arena.vri`, `stmt_control/pattern.vri`, `func.vri`) in `arena:` blocks.

### Out of Scope
- Changing persistent IR node ownership (`MirBlock.head`, `MirBlock.phis`, `LirBlock.instrs`, `AstNode` arena) or altering optimization semantics.

## 4. Current Architecture

In `virc 2026.2.70`, `step_parallel.vri` wraps each function's compilation in an `arena:`, which reclaims bump allocations (`MirInstr`, `LirInstr`, `avec_new_*`) but **cannot** reclaim `vec_new_rt()` TLSF allocations leaked inside MIR/LIR optimization passes. Likewise, `semantic_run` shares one giant outer `arena:` across Passes 1–7 and 9, and `lower/ast_to_mir` runs outside any `arena:`.

## 5. Proposed Architecture

1. **Strict Escape Audit Rule:** Before converting any `vec_new_*` to `avec_new_*` inside `arena:`, verify that neither the vector nor any bump-allocated struct (`MirInstr`, `MirBlock`, `LirInstr`, `SymbolNode`, `Diagnostic`) created inside the `arena:` escapes to the caller!
   - When a function BOTH builds temporary analysis tables AND mutates/creates IR instructions (`MirInstr` / `LirInstr` allocated on bump arena): **NEVER** allocate the escaping `MirInstr`/`LirInstr` inside the inner analysis `arena:`! Keep analysis in its own `arena:` block (or compute scalar decisions inside `arena:` and emit IR outside `arena:`), OR note that `MirInstr` allocated inside `vircParallelCompileOneMirFunc`'s outer `arena:` only needs to survive until `lir_lower_func`, so inner analysis-only passes (`is_legal`, `find_loops`, `collect_uses`, `build_def_counts`) can freely wrap their entire body in `arena:`!
2. **Zero-Leak Scratch Tables:** Replace every non-escaping `vec_new_rt` / `vec_new_cap_rt` / `vec_new_zeroed_rt` + manual `vec_free_rt` with `arena:` + `avec_new_rt` / `avec_new_cap_rt` / `avec_new_zeroed_rt`.

## 6. Design Decisions

### Decision 1 — Separate Analysis `arena:` from IR-Mutating Code
- **Decision:** Only wrap pure analysis blocks (returning scalars, booleans, or filling caller-owned `vec_new_rt` outputs) or blocks whose allocations are proven non-escaping in inner `arena:` blocks.
- **Rationale:** `MirInstr(...)` and `LirInstr(...)` allocate on the bump arena; putting IR construction inside an inner `arena:` that exits before lowering would create dangling bump pointers.
- **Alternatives considered:** Wrapping whole transforming passes in `arena:`. Rejected due to dangling `MirInstr`/`LirInstr` hazard.

## 7. Implementation Plan

- Phase 1: Audit and migrate `ir/mir/opt/` passes (`cfg.vri`, `arc.vri`, `inlining.vri`, `loops_advanced.vri`, `loop_tiling_phase2.vri`, `loop_vectorize.vri`, `loop_legality.vri`, `loop_affine.vri`, `recursion_reduce.vri`).
- Phase 2: Audit and migrate `backend/opt_backend_generic.vri` and `backend/opt_backend.vri`.
- Phase 3: Audit and wrap Pass 7, Pass 9, and per-function Pass 8 (`borrow/walk_func.vri`).
- Phase 4: Audit and wrap unscoped `avec_new_*` / scratch in `lower/ast_to_mir/`.
- Phase 5: Bump version to `2026.2.71`, sync `virc.vri`, verify 3-stage bit-exact fixed point, measure before/after peak RAM (`-j 1`, `-j 4`, `-j 8`), run sequential test suites, write closure REPORT.

## 8. Compatibility

Zero language, CLI, ABI, or binary output changes (100% bit-exact).

## 9. Migration

No user migration required.

## 10. Validation Plan

1. `python3 tools/sync_virc.py --check` & `./bin/vir-pass-check`.
2. 3-stage bit-exact bootstrap (`Stage 2 == Stage 3`, `-j 1 == -j 4 == -j 8`).
3. Measure peak RAM (`/usr/bin/time -l` + `ps`) at `-j 1`, `-j 4`, `-j 8` and compare against `2026.2.70` (`1,738.7 MiB` / `1,224.3 MiB` / `1,223.3 MiB`).
4. Run Groups 30/10/9/22, `module-resolver-test`, `lsp-completion`, `vir-stdlib-check`, `viron-web`, and `check_noncanonical_vir_syntax.pl`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Bump-allocated `MirInstr` / `LirInstr` / `SymbolNode` escapes an inner `arena:` | Medium | High | Audit every allocation inside each new `arena:` block; never construct escaping IR entities inside an inner `arena:`; verify with 3-stage self-host bootstrap and full `-O0`/`-O2`/`-O3` suites. |

## 12. Rollback Strategy

Each file's `arena:` migration is localized and can be reverted cleanly without affecting other passes.

## 13. Exit Criteria

- [ ] Target MIR opt, LIR backend opt, semantic, and AST→MIR passes migrated to native `arena:` with zero escaping bump pointers.
- [ ] Peak RAM measured and improved with 100% bit-exact 3-stage bootstrap.
- [ ] All verification suites pass and closure REPORT accepted.

## 14. Related Papers

- `VIRC-ISS-0152`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-14 | Initial plan authored and approved. |
| 2026-12-14 | Linked VIRC-RPT-0157 |
