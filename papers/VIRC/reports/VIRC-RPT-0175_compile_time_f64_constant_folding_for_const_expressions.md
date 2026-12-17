---
id: "VIRC-RPT-0175"
type: "REPORT"
domain: "VIRC"
title: "Compile-time f64 constant folding for const expressions"
status: "ACCEPTED"
created: "2026-12-17"
updated: "2026-12-17"
owners:
  - "compiler"
components:
  - "lower/ast_to_mir"
related:
  issues:
    - "VIRC-ISS-0166"
  plans:
    - "VIRC-PLN-0145"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "const"
  - "f64"
  - "constant-folding"
---

# VIRC-RPT-0175 — Compile-time f64 constant folding for const expressions

## 1. Executive Summary

Fixed compile-time `f64` constant folding in `virc 2026.2.88` (3-stage bit-exact self-host bootstrap `9c625e554f3e72fd...`). Expressions like `const solarMass = 4.0 * pi * pi`, `const halfSolar = solarMass / 2.0`, `const negPi = -pi`, and mixed `2 * pi + 1.5` now fold accurately in IEEE-754 `f64` arithmetic across `-O0`, `-O2`, and `-O3`.

## 2. Source Issues

- `VIRC-ISS-0166`

## 3. Source Plans

- `VIRC-PLN-0145`

## 4. Implementation Summary

- Added `g_const_is_float`, `eval_const_is_float`, and `eval_const_f64_binop` in `compiler/src/lower/ast_to_mir/context.vri`.
- Updated `eval_const_expr` to handle float `UnaryMinus` (sign-bit flip) and float/mixed `BinOp` (`+`, `-`, `*`, `/`) in IEEE-754 `f64` precision.
- Added E2E regression test `tests/strict_v2/const_f64_fold_e2e.vri`.

## 5. Changes by Component

### `compiler/src/lower/ast_to_mir/context.vri`
- change: Track `g_const_is_float` alongside `g_const_values` and evaluate float constant arithmetic in IEEE-754 `f64`.
- reason: Prevent integer multiplication/addition on raw IEEE-754 bit patterns that overflowed to `0.0`.
- impact: All `f64` and mixed `int`/`f64` `const` expressions fold accurately at compile time.

### `tests/strict_v2/const_f64_fold_e2e.vri`
- change: Added E2E test covering `4.0 * pi * pi`, `/ 2.0`, `-pi`, subtraction, and `2 * pi + 1.5`.
- reason: Prevent regressions in float constant folding.
- impact: Verified at `-O0`, `-O2`, `-O3`.

## 6. Deviations from Plan

- None.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| 3-stage self-host bootstrap (`virc 2026.2.88`, `-O2 -j 4`) | PASS | `STAGE2_STAGE3_BIT_EXACT_MATCH` (`sha256: 9c625e554f3e72fd...`) |
| `tests/strict_v2/const_f64_fold_e2e.vri` (`-O0/-O2/-O3`) | PASS | `out=1 rc=0` at all three optimization levels |
| `./paper registry --check && ./paper validate` | PASS | Zero VPS errors/warnings |

## 8. Acceptance Criteria

| Criterion | Status | Evidence |
|---|---|---|
| `const f64` expressions (`+`, `-`, `*`, `/`, unary `-`, mixed `int`/`f64`) evaluate accurately | PASS | `const_f64_fold_e2e.vri` passes at `-O0`, `-O2`, `-O3` |
| 3-stage bit-exact self-host bootstrap | PASS | `STAGE2_STAGE3_BIT_EXACT_MATCH` |

## 9. Known Limitations

- None.

## 10. Remaining Work

- None for `VIRC-ISS-0166`.

## 11. Conclusion

`READY_FOR_CLOSE`

`VIRC-ISS-0166` is resolved and verified with bit-exact 3-stage bootstrap and E2E regression tests.

## 12. Related Papers

- `VIRC-ISS-0166`
- `VIRC-PLN-0145`

## 13. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-17 | compiler | Accepted verification report for `VIRC-ISS-0166` (`virc 2026.2.88`) |
