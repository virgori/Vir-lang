---
id: "VIRC-ISS-0088"
type: "ISSUE"
domain: "VIRC"
title: "String equality compares addresses instead of UTF-8 contents"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-10-23"
updated: "2026-10-24"
owners:
  - "compiler"
components:
  - "ast-to-mir"
  - "string"
  - "comparison"
related:
  issues:
    - "STLB-ISS-0031"
    - "STLB-ISS-0041"
  plans:
    - "VIRC-PLN-0065"
  reports:
    - "VIRC-RPT-0083"
supersedes: null
superseded_by: null
tags:
  - "equality"
  - "2026.2.19"
  - "macos-arm64"
---

# VIRC-ISS-0088 — String equality compares addresses instead of UTF-8 contents

## 1. Summary

CONFIRMED on native ARM64 compiler `virc 2026.2.19`: two explicitly typed
`string` values with equal UTF-8 contents but distinct allocations compare
unequal with `==`, equal with `!=`, and equal with `str_eq`. This contradicts
VIR-SPC-0017 §4.2, which requires byte-content comparison.

## 2. Context

- Checkout HEAD: `37ba196ea26e607b1b6042fd4943f5171d60fc9d`, dirty working tree.
- Binary: `bin/virc`, `2026.2.19 (self-hosted)`.
- Observed target: native macOS ARM64, optimization levels O0 through O3.
- During the following naming migration, old helpers moved from public `string`
  to `string.legacy`; this changes the reproduction import provider only.

## 3. Expected Behavior

Equal UTF-8 byte sequences compare equal independently of allocation identity.
`==` and `!=` are complements. Raw pointer casts may still compare addresses.
Byte equality does not imply Unicode normalization or locale collation.

## 4. Actual Behavior

The six output lines from the reproduction are `0, 0, 1, 1, 0, 0` at every
observed optimization level; expected output is `0, 1, 0, 1, 0, 0`.
The first line confirms distinct addresses; `str_eq` and `str_cmp` confirm
identical contents. All four compiled programs exit 0 because this is an
observational probe, not a passing correctness assertion.

## 5. Reproduction

Compile the following standalone file with `bin/virc -O0 <file> -o <output>`
and execute the output; repeat with `-O1`, `-O2`, `-O3`.

```vir
import str_new, str_eq, str_cmp from string.legacy

func main:
    let a: string = str_new("Việt → text")
        b: string = str_new("Việt → text")
        c: string = str_new("different")
    if ((a as ptr) as int) == ((b as ptr) as int) do print(1) else print(0) end
    if a == b do print(1) else print(0) end
    if a != b do print(1) else print(0) end
    if str_eq(a, b) do print(1) else print(0) end
    if str_eq(a, c) do print(1) else print(0) end
    print(str_cmp(a, b))
    out 0
end.
```

Initial executed artifact: `/private/tmp/vir-string-equality-audit.vri` and
`/private/tmp/vir-string-equality-audit-O0` through `-O3`. Before the namespace
migration, the provider in line 1 was `string`; the source above records the
new explicit compatibility identity. The inline source remains reproducible
when temporary files are removed.

## 6. Evidence

- CONFIRMED: native compile/run O0–O3 emitted the actual outputs in §4.
- CONFIRMED: language spec explicitly says `==` compares contents, not pointers.
- OBSERVED: `compiler/src/lower/ast_to_mir/expr_ops.vri` maps equality to
  `MirOp.CmpEq` / `CmpNe` without the string-specific path used for concatenation.
- HYPOTHESIS: generic address comparison survives lowering to native code;
  a MIR/LIR dump is still needed to identify the exact repair point.

## 7. Scope

### Affected

Native string equality/inequality for distinct allocations in this probe.

### Not affected / Unknown

Other targets, nested aggregate equality, embedded NUL storage, dictionary
key equality and normalization-sensitive comparison have not been established
by this reproduction. Same-literal comparisons can hide the defect through
shared storage and are insufficient as the sole regression test.

## 8. Impact

Valid content comparisons can take incorrect control-flow branches. S1 reflects
core correctness; P1 schedules follow-up independently of that severity.

## 9. Preliminary Analysis

- CONFIRMED: pointer inequality and content equality coexist in the same run.
- OBSERVED: behavior is unchanged across O0–O3.
- HYPOTHESIS: missing type-directed equality lowering.
- NOT_VERIFIED: fix, IR trace, cross-target behavior or storage-model migration.

## 10. Acceptance Criteria

- [x] Durable regression proves equal-content distinct allocations compare equal.
- [x] `!=` is the complement for equal, unequal and empty strings, O0–O3.
- [x] Literal, dynamically constructed and explicitly typed function-parameter
  comparisons preserve the same byte-content semantics.
- [x] Inferred string locals (e.g. `let a = string.concat("sa", "me")`), direct call operands,
  and inferred function returns preserve byte-content semantics across O0–O3.
- [x] Raw pointer equality retains address semantics.
- [x] MIR/LIR evidence identifies the repaired path and affected targets.
- [x] Compiler version gate and accepted implementation REPORT are complete
  before closure; compatibility helpers are not substituted for fixing `==`.

## 11. Related Papers

### Issues

No duplicate string-operator issue was found in the preceding survey.

### Plans

- `VIRC-PLN-0065`: Implement type-directed string equality and inequality lowering.

### Reports

- `VIRC-RPT-0083`: Type-directed string equality and inequality lowering verification report.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-23 | Recorded independently executed typed-string O0–O3 reproduction and source/spec conflict; left OPEN for compiler investigation. |
| 2026-10-23 | Linked STLB-ISS-0031 |
| 2026-10-23 | Linked STLB-ISS-0041 |
| 2026-10-23 | Linked VIRC-PLN-0065 |
| 2026-10-23 | Transitioned to IMPLEMENTING under VIRC-PLN-0065. |
| 2026-10-23 | Linked VIRC-RPT-0083 |
| 2026-10-23 | Verified reproduction and durable strict_v2 test across -O0..-O3. |
| 2026-10-23 | Rebuilt bit-for-bit Stage 3/4 bootstrap and bumped compiler version to 2026.2.20. |
| 2026-10-23 | CLOSED with accepted verification report VIRC-RPT-0083. |
| 2026-10-23 | REOPENED: P1 defect identified where inferred string locals, direct call operands, and inferred function returns still compare addresses because type_infer.vri only retrieved explicit return types. |
| 2026-10-24 | CLOSED: Inferred string types fixed via AST return type scanning, module function lookup, StringNamespace return types, and 4-stage fixed point bootstrap. Verified on probe and string_equality_content_e2e.vri across O0-O3 with accepted VIRC-RPT-0083. |
