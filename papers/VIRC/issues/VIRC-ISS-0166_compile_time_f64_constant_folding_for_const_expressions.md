---
id: "VIRC-ISS-0166"
type: "ISSUE"
domain: "VIRC"
title: "Compile-time f64 constant folding for const expressions"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-12-17"
updated: "2026-12-17"
owners:
  - "compiler"
components:
  - "lower/ast_to_mir"
related:
  issues: []
  plans:
    - "VIRC-PLN-0145"
  reports:
    - "VIRC-RPT-0175"
supersedes: null
superseded_by: null
tags:
  - "const"
  - "f64"
  - "constant-folding"
  - "bug"
---

# VIRC-ISS-0166 — Compile-time f64 constant folding for const expressions

## 1. Summary

`const` declarations initialized with `f64` arithmetic expressions (such as `const solarMass = 4.0 * pi * pi`) silently evaluated to `0.0` instead of their IEEE-754 value.

## 2. Context

Discovered while benchmarking N-Body (`const pi = 3.141592653589793; const solarMass = 4.0 * pi * pi`), which printed `0` for energy until `solarMass` was replaced with a raw float literal.

## 3. Expected Behavior

`eval_const_expr` evaluates `f64` binary operations (`+`, `-`, `*`, `/`), unary negation (`-constFloat`), and mixed `int`/`f64` constant arithmetic in IEEE-754 `f64` precision and stores the resulting 64-bit IEEE-754 payload.

## 4. Actual Behavior

`eval_const_expr` in `compiler/src/lower/ast_to_mir/context.vri` returned raw IEEE-754 bit patterns for `LiteralFloat` and then applied 64-bit integer `*`/`+`/`-`/`/` to those bit patterns (causing `0x4010000000000000 * 0x400921fb54442d18` to overflow to `0x0` = `0.0`), and applied integer `0 - bits` for unary minus on float identifiers.

## 5. Reproduction

```vir
const pi = 3.141592653589793
const solarMass = 4.0 * pi * pi
func main(): print((solarMass * 1000000.0) as int) end.
```
Before fix: printed `0`. After fix: prints `39478417`.

## 6. Evidence

Verified in `compiler/src/lower/ast_to_mir/context.vri` lines 605-681 and reproduced with `tests/strict_v2/const_f64_fold_e2e.vri`.

## 7. Impact

Any Vir program using arithmetic in `const` `f64` declarations silently computed wrong/zero constants at compile time.

## 8. Scope

- `compiler/src/lower/ast_to_mir/context.vri`
- `tests/strict_v2/const_f64_fold_e2e.vri`

## 9. Preliminary Analysis

Track float-ness per constant entry in `g_const_is_float`, detect float expressions recursively with `eval_const_is_float`, and evaluate float `BinOp`s via IEEE-754 `f64` arithmetic in `eval_const_f64_binop`.

## 10. Acceptance Criteria

- `const solarMass = 4.0 * pi * pi`, `halfSolar = solarMass / 2.0`, `negPi = -pi`, `diffVal`, and mixed `2 * pi + 1.5` all evaluate accurately across `-O0`, `-O2`, `-O3`.
- 3-stage bit-exact self-host bootstrap (`virc 2026.2.88`) passes.

## 11. Related Papers

- `VIRC-PLN-0145`
- `VIRC-RPT-0175`

## 12. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-17 | compiler | Opened, fixed, verified, and closed `VIRC-ISS-0166` (`virc 2026.2.88`) |
