---
id: "VIRC-ISS-0148"
type: "ISSUE"
domain: "VIRC"
title: "Backend lowering and inlining rescan function bodies and the MIR program linearly causing quadratic compile time"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-12-13"
updated: "2026-12-14"
owners:
  - "compiler"
components:
  - "lower/ast_to_mir"
  - "ir/mir/opt"
related:
  issues: []
  plans:
    - "VIRC-PLN-0126"
  reports:
    - "VIRC-RPT-0153"
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "backend"
---

# VIRC-ISS-0148 — Backend lowering and inlining rescan function bodies and the MIR program linearly causing quadratic compile time

## 1. Summary

After `VIRC-ISS-0147`, a sampling profile of the backend phases of a compiler self-compile (about 91 s) attributed roughly one third of inclusive samples to the loop auto-arena scan and about a quarter to the inliner's callee lookup.

## 2. Context

- `should_enable_loop_auto_arena` calls `scan_has_local_arena_alloc` for every loop. That scan follows calls into callee bodies up to depth 6 through `scan_func_body_has_arena_alloc`, with no memoization.
- `mir_opt_try_inline_at` calls `mir_program_find_func`, which scans the whole MIR program from the end comparing names with `fat_str_eq`.

## 3. Expected Behavior

Repeated scans of the same function and repeated callee lookups cost O(1) amortized, with identical compiler output.

## 4. Actual Behavior

Each loop re-walks callee bodies (cost grows with call-graph depth and fan-out), and each call site scans every MIR function.

## 5. Reproduction

`virc compiler/src/entry.vri -o out -O2` on `2026.2.66`, sampled with macOS `sample` between about 45 s and 70 s.

## 6. Evidence

- Self-time: `fat_str_eq` 32%, `vec_get_rt` 16%, `fat_str_byte_at` 12%.
- Inclusive (first occurrence in call path, 20,814 samples total): `scan_func_body_has_arena_alloc` about 6,800, `mir_program_find_func` about 5,200.
- Caveat: the binary is stripped; names were mapped from function order in the compile log. The window covered AST→MIR and the early MIR passes, not register allocation or machine-code emission.

## 7. Scope

### Affected
- `lower/ast_to_mir/expr.vri`, `lower/ast_to_mir/context.vri`, `ir/mir/opt/inlining.vri`, `ir/mir/opt/context.vri`.

### Not affected
- Phases outside the sampled window (later MIR passes, regalloc, codegen, link) were not profiled.

## 8. Impact

Compiler self-compile time; no language-visible behavior.

## 9. Preliminary Analysis

The arena scan result is a pure function of (function node, depth, current module) for a given program, so it can be memoized. MIR function lookup can use a name index, because the pipeline only replaces program elements with same-named functions.

## 10. Acceptance Criteria

- [x] Both hot paths memoized or indexed.
- [x] Compiler output unchanged: Stage 1 (built by the previous compiler) and Stage 2 (built by Stage 1) are bit-identical.
- [x] Measurable self-compile speedup.
- [x] Targeted suites pass.

## 11. Related Papers

- `VIRC-PLN-0126`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-13 | Opened from backend profiling; implemented and closed. |
| 2026-12-14 | Linked VIRC-RPT-0153 |
