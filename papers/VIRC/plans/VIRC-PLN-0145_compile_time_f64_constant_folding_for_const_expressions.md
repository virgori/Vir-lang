---
id: "VIRC-PLN-0145"
type: "PLAN"
domain: "VIRC"
title: "Compile-time f64 constant folding for const expressions"
status: "COMPLETED"
created: "2026-12-17"
updated: "2026-12-17"
owners:
  - "compiler"
components:
  - "lower/ast_to_mir"
related:
  issues:
    - "VIRC-ISS-0166"
  plans: []
  reports:
    - "VIRC-RPT-0175"
supersedes: null
superseded_by: null
tags:
  - "const"
  - "f64"
  - "constant-folding"
---

# VIRC-PLN-0145 — Compile-time f64 constant folding for const expressions

## 1. Objective

Fix compile-time constant evaluation in `compiler/src/lower/ast_to_mir/context.vri` so `f64` `const` expressions evaluate in IEEE-754 `f64` arithmetic rather than 64-bit integer arithmetic on raw float bits.

## 2. Source Issues

- `VIRC-ISS-0166`

## 3. Scope

- `compiler/src/lower/ast_to_mir/context.vri`
- `compiler/src/main/driver/config.vri` (`2026.2.88`)
- `tests/strict_v2/const_f64_fold_e2e.vri`

## 4. Current Architecture

`eval_const_expr` stores `i64` payloads in `g_const_values` without tracking whether an entry is float or int, causing `BinOp` and `UnaryMinus` on float consts to execute integer ops on IEEE-754 bit patterns.

## 5. Proposed Architecture

Add `g_const_is_float` parallel to `g_const_values`, add `eval_const_is_float` and `eval_const_f64_binop`, and dispatch float `UnaryMinus` (`xor (1 shl 63)`) and float `BinOp` (`+`, `-`, `*`, `/`) in `eval_const_expr`.

## 6. Design Decisions

- Convert between `i64` IEEE-754 bits and `f64` inside a scoped `arena:` block in `eval_const_f64_binop` with zero heap leak.

## 7. Implementation Plan

1. Add `g_const_is_float`, `eval_const_is_float`, and `eval_const_f64_binop` to `compiler/src/lower/ast_to_mir/context.vri`.
2. Add `tests/strict_v2/const_f64_fold_e2e.vri`.
3. Bump `virc` to `2026.2.88`, run 3-stage bit-exact bootstrap, and verify `-O0/-O2/-O3`.

## 8. Compatibility

- Pure bugfix; integer `const` evaluation is unchanged.

## 9. Migration

- None required.

## 10. Validation Plan

- 3-stage bit-exact self-host bootstrap (`cmp -s virc_s2 virc_s3`).
- `tests/strict_v2/const_f64_fold_e2e.vri` at `-O0`, `-O2`, `-O3`.

## 11. Risks

- None; integer-only expressions never enter `eval_const_f64_binop`.

## 12. Rollback Strategy

- Revert the single commit for `VIRC-ISS-0166`.

## 13. Exit Criteria

- `const_f64_fold_e2e.vri` passes at `-O0/-O2/-O3` and 3-stage bootstrap is bit-exact.

## 14. Related Papers

- `VIRC-ISS-0166`
- `VIRC-RPT-0175`

## 15. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-17 | compiler | Approved and completed plan for `VIRC-ISS-0166` |
