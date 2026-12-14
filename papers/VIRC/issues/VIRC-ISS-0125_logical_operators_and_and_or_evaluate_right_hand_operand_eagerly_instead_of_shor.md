---
id: "VIRC-ISS-0125"
type: "ISSUE"
domain: "VIRC"
title: "Logical operator & evaluates right-hand operand eagerly instead of short-circuiting"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-11-29"
updated: "2026-12-07"
owners:
  - "compiler"
components:
  - "ast-to-mir"
  - "lowering"
  - "control-flow"
related:
  issues: []
  plans:
    - "VIRC-PLN-0110"
    - "VIRC-PLN-0115"
  reports:
    - "VIRC-RPT-0130"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "short-circuit"
  - "boolean-logic"
  - "lowering"
  - "correctness"
---

# VIRC-ISS-0125 — Logical operator & evaluates right-hand operand eagerly instead of short-circuiting

## 1. Summary

In Vir, `&` and `||` are the logical boolean operators (whereas `and` and `or` are bitwise operators). In `virc 2026.2.43`, `||` properly short-circuits, but logical `&` evaluates its right-hand operand eagerly even when the left-hand operand is `false`. Guarded bounds and null checks such as `if i < n & slice.get(sl, i) == 0` or `when i < n & slice.get(sl, i) != 0 loop` therefore evaluate `slice.get(sl, n)` at `i == n` and panic at runtime with `slice index out of bounds`.

## 2. Context

- Compiler baseline: `virc 2026.2.43 (self-hosted)`, commit `1e3ffa92`, macOS ARM64.
- Vir operator semantics:
  - Logical operators: `&` (logical AND), `||` (logical OR) — expected to short-circuit.
  - Bitwise operators: `and` (bitwise AND), `or` (bitwise OR), `xor` (bitwise XOR) — eager evaluation is expected and out of scope for short-circuiting.
- Discovered during migration of `intervir/middleware/compress.vri` and `iching-vir` slice scanners from raw `native_read_u8` to bounds-checked `slice.get`, where `when p < hLen & slice.get(...)` immediately panicked at runtime on loop exit.

## 3. Expected Behavior

1. For logical conjunction `&`, if the left-hand operand evaluates to `false`, the right-hand operand MUST NOT be evaluated and the expression evaluates to `false` (symmetric with `||` skipping its right-hand operand when the left-hand operand is `true`).
2. Guarded expressions like `i < len & slice.get(sl, i) == 0` or `p != 0 & load(p)` safely skip evaluating the right-hand side when the guard is `false`.
3. Bitwise operators `and` and `or` retain eager evaluation semantics unchanged.

## 4. Actual Behavior

On `virc 2026.2.43`:
- `||` short-circuits (`0` RHS evaluations when LHS is `true`).
- `&` evaluates the RHS eagerly (`1` RHS evaluation even when LHS is `false`).
- Guarded `slice.get(sl, i)` calls inside `if i < 2 & slice.get(sl, i) == 0` with `i == 2` abort at runtime with `slice index out of bounds` (`EXIT=1`).

## 5. Reproduction

### Reproducer A — Guarded bounds check panic

```vir
include slice
include rt.syscall

func main:
    let buf = alloc(2)
    let sl = slice.new(buf as ptr, 2)
    var i = 2
    if i < 2 & slice.get(sl, i) == 0 do
        write_stdout("BRANCH\n" as int, 7)
    end
    write_stdout("SURVIVED\n" as int, 9)
end.
```

Command and observed output (`virc 2026.2.43`, commit `1e3ffa92`):

```sh
./bin/virc /tmp/vps_repro/r2_short.vri -o /tmp/vps_repro/r2 && /tmp/vps_repro/r2
# Output:
slice index out of bounds
EXIT=1
```

### Reproducer B — Logical `&` vs `||` side-effect probe

```vir
include rt.syscall
var g_c: int = 0
func bump() -> bool:
    g_c = g_c + 1
    out true
end.
func pr(label: string, v: int):
    write_stdout(label as int, str_len(label))
    let b = alloc(2)
    native_write_u8(b as int, 0, 48 + v)
    native_write_u8(b as int, 1, 10)
    write_stdout(b as int, 2)
end.
func main:
    var f = false
    var t = true
    g_c = 0; if f & bump() do end;   pr("&:  ", g_c)
    g_c = 0; if t || bump() do end;  pr("||: ", g_c)
end.
```

Observed output:

```text
&:  1
||: 0
```

## 6. Evidence

- `CONFIRMED` (`VIR-SPC-0017` §§10.3–10.4): `&` and `||` are Logical AND / Logical OR; `and` and `or` are Bitwise AND / Bitwise OR.
- `CONFIRMED` (`virc 2026.2.43`, commit `1e3ffa92`): Reproducer A panics with `slice index out of bounds` (`EXIT=1`) despite `i < 2` being `false`.
- `CONFIRMED` (`virc 2026.2.43`, commit `1e3ffa92`): Reproducer B proves `&` evaluates RHS eagerly (`1`) while `||` properly short-circuits (`0`).
- `CONFIRMED` (`compiler/src/lower/ast_to_mir/expr_ops.vri:27-74`): MIR lowering **already implements** short-circuit CFG lowering for both `OpType.Land` (`mop_i == -2`) and `OpType.Lor` (`mop_i == -3`).
- `CONFIRMED` (`compiler/src/frontend/parser/expr/pratt.vri:112-116`): The parser maps `TokType.LogicalOr` (`||`) to `OpType.Lor`, but maps `TokType.BitAnd` (`&`) to `OpType.AndOp` (same as bitwise `TokType.And`) instead of `OpType.Land`, so `&` never reaches the short-circuiting `Land` lowering branch in `expr_ops.vri`.

## 7. Scope

### Affected

- MIR lowering of logical `&` expressions (`compiler/src/lower/ast_to_mir/expr_ops.vri` and related condition lowering) across all compilation targets.
- Any Vir code (stdlib, applications, tests) relying on guarded `if` / `eif` / `when` conditions or boolean value expressions using `&`.

### Not affected / Unknown

- `CONFIRMED`: Logical `||` already short-circuits.
- **Explicitly out of scope**: Bitwise `and` and `or` are bitwise operators (not logical short-circuiting operators) and MUST remain eager.
- `NOT_VERIFIED`: Whether `&&` (if accepted by parser) shares the same lowering path as `&`.

## 8. Impact

High correctness impact (`S1`): standard defensive guards (`idx < len & slice.get(s, idx) == ch`, `ptr != 0 & deref(ptr)`) silently execute out-of-bounds reads, null dereferences, or unintended side effects at runtime.

## 9. Preliminary Analysis

- `CONFIRMED`: Root cause is in `compiler/src/frontend/parser/expr/pratt.vri:112`: `if tt == TokType.BitAnd do bin.op = OpType.AndOp end` collapses logical `&` into bitwise `OpType.AndOp`, bypassing the already-implemented short-circuit lowering for `OpType.Land` (`mop_i == -2`) in `compiler/src/lower/ast_to_mir/expr_ops.vri:27-49`.
- `OBSERVED`: Because `TokType.And` (`and`) and `TokType.Or` (`or`) are bitwise operators per `VIR-SPC-0017` §10.4, mapping them to `OpType.AndOp` / `OpType.OrOp` is intentional; existing code writing `if cond1 and cond2` is misusing the bitwise operator rather than hitting a compiler short-circuit bug.
- `HYPOTHESIS`: Changing `pratt.vri:112` so infix `&` emits `OpType.Land` (while verifying that `mir_op_from_optype(OpType.Land)` returns `-2` and checking whether any legacy code relies on infix `&` as bitwise integer AND) will enable short-circuiting for `&` cleanly.
- `NOT_VERIFIED`: Whether any existing tests or stdlib modules use infix `&` for bitwise integer AND (which would break if `OpType.Land` forces boolean short-circuiting without checking operand types).

## 10. Acceptance Criteria

- [ ] Reproducer A prints `SURVIVED` and exits `0` without panicking.
- [ ] Reproducer B prints `&:  0` and `||: 0` both inside `if`/`when` conditions and in value-producing boolean expressions (`let ok = f & bump()`).
- [ ] Bitwise `and` and `or` retain eager bitwise integer semantics unchanged.
- [ ] Automated regression test covering logical `&` and `||` short-circuiting (including nested combinations and loop guards) is registered in `./run_tests.sh` and passes.

## 11. Related Papers

### Issues

- None linked yet.

### Plans

- None linked yet.

### Reports

- None linked yet.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CLOSED at the recorded original regression scope/target; no whole-repository or unexecuted-target certification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (VIRC-ISS-0125). |
| 2026-11-29 | Initial issue created with confirmed reproduction on virc 2026.2.43 (`1e3ffa92`) |
| 2026-11-29 | Narrowed scope and title strictly to logical `&`; clarified that `and`/`or` are bitwise operators and intentionally eager |
| 2026-11-29 | Linked VIRC-PLN-0107 |
| 2026-12-02 | Linked VIRC-PLN-0110 |
| 2026-12-02 | Linked VIRC-RPT-0130 |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
