---
id: "VIRC-ISS-0162"
type: "ISSUE"
domain: "VIRC"
title: "Expand tail-call optimization to mutual/sibling tail calls and generalized associative recursion elimination"
status: "CLOSED"
severity: "S3"
priority: "P2"
created: "2026-12-16"
updated: "2026-12-16"
owners:
  - "compiler"
components:
  - "backend/opt_backend"
  - "ir/mir/opt"
  - "lower/lir_to_mc"
related:
  issues:
    - "VIRC-ISS-0163"
  plans:
    - "VIRC-PLN-0141"
  reports:
    - "VIRC-RPT-0170"
supersedes: null
superseded_by: null
tags:
  - "tco"
  - "tail-call"
  - "recursion"
  - "performance"
  - "arm64"
  - "x86-64"
---

# VIRC-ISS-0162 — Expand tail-call optimization to mutual/sibling tail calls and generalized associative recursion elimination

## 1. Summary

Vir's current tail-call optimization (`opt_backend_run_tco` in `compiler/src/backend/opt_backend.vri`) only optimizes direct self-recursion (`f -> f`), leaving mutual tail recursion (`is_even <-> is_odd`, state machines, AST walkers) and sibling tail calls (`foo -> bar`) to grow the call stack linearly (`bl`/`call`) and overflow on deep recursion. Furthermore, `compiler/src/ir/mir/opt/recursion_reduce.vri` only reduces a single hardcoded additive recurrence (`f(n) = B if n <= 0 else n + f(n - 1)`), missing multiplicative recursion (`fact(n) = 1 if n <= 1 else n * fact(n - 1)`), non-zero base thresholds (`n <= 1`, `n < 1`, `n == 0`), and non-unit steps (`n - 2`).

## 2. Context

In Vir, functional-style state machines, mutual recursion, wrapper functions, and associative numeric recurrences (`fact`, `sum_step`) are idiomatic. Without sibling/mutual TCO and generalized accumulator-introduction recursion elimination, deep calls trigger `___vir_stack_overflow` and incur unnecessary prologue/epilogue overhead.

## 3. Expected Behavior

- **Mutual & sibling tail-call optimization (`-O1`..`-O3`):** Direct tail calls to internal Vir functions (non-foreign, register-passed arguments `<= 8` on ARM64 / `<= 6` on SysV x86-64 / `<= 4` on Win64, no cleanup/`MIR_INTR_LOAD_ADDR` stack escapes) are lowered to epilogue teardown + unconditional tail branch (`b _callee` on ARM64, `jmp callee` on x86-64), executing in `O(1)` stack space even at `10,000,000+` mutual recursion depth.
- **Expanded TCO pattern matching:** Recognizes multi-hop `Mov` copy chains (`r1 = call(); r2 = r1; out r2`) and void tail calls (`call(); out`).
- **Generalized MIR associative recursion-to-loop elimination:** Transforms associative self-recursion (`+`, `*`, `xor`, `or`) with arbitrary integer base threshold (`n <= k`, `n < k`, `n == k`) and constant step (`n - s`) — including `fact(n) = 1 if n <= 1 else n * fact(n - 1)` — into an `O(1)`-stack MIR loop.

## 4. Actual Behavior

- `opt_backend_run_tco` rejects any call where `callee_name != f_name`, so `is_even(1_000_000)` / `is_odd(1_000_000)` overflows the stack.
- `ARM64_B` and `X86_64_JMP` encoders/printers only accept local block labels, not cross-function symbol operands.
- `mir_opt_recursion_reduce` rejects `fact(n) = 1 if n <= 1 else n * fact(n - 1)` and `n <= k` / `n - step` recurrences.

## 5. Reproduction

Compile and run a mutual tail recursion `is_even(2_000_000)` / `is_odd(n - 1)` or `fact(n)` at `-O2`/`-O3`:
- `is_even` emits `bl _is_odd` instead of `b _is_odd` and aborts with stack overflow.
- `fact(n)` emits `bl _fact` instead of an `O(1)` accumulator loop.

## 6. Evidence

- `CONFIRMED` (`compiler/src/backend/opt_backend.vri:353`): `opt_backend_run_tco` checks `if opt_tco_str_eq(callee_name, f_name) == 1` exclusively.
- `CONFIRMED` (`compiler/src/backend/mc_encoder_arm64/inst.vri:313`, `compiler/src/backend/mc_encoder_x86_64.vri:121`): `ARM64_B` and `X86_64_JMP` only handle integer label IDs, not `MCOperandKind.Symbol`.
- `CONFIRMED` (`compiler/src/ir/mir/opt/recursion_reduce.vri:81-165`): only accepts `CmpLe(n, 0)`, `Sub(n, 1)`, and `Add`.

## 7. Scope

### Affected

- `compiler/src/backend/mc_encoder_arm64/inst.vri`, `compiler/src/ir/mc/mc_printer/inst_arm64.vri`
- `compiler/src/backend/mc_encoder_x86_64.vri`, `compiler/src/ir/mc/mc_printer/inst_x86.vri`
- `compiler/src/backend/opt_backend.vri`
- `compiler/src/lower/lir_to_mc/arm64.vri`, `compiler/src/lower/lir_to_mc/arm64/helpers.vri`, `compiler/src/lower/lir_to_mc/x86_64.vri`
- `compiler/src/ir/mir/opt/recursion_reduce.vri`

### Not affected / Unknown

- Foreign FFI tail calls and indirect function-pointer tail calls (`CallIndirect`).
- Functions with `ensure:`/`revert:`/`arena:` cleanup or local stack-address escapes (`MIR_INTR_LOAD_ADDR`).

## 8. Impact

Eliminates stack overflows for arbitrarily deep mutual tail recursion and sibling tail-call chains, removes call/return frame overhead on tail wrappers, and converts `fact(n)` and generalized associative recurrences into zero-call native loops.

## 9. Preliminary Analysis

- `CONFIRMED`: `arm64_patch_pc_relative(cb, site, target_offset, 26)` in `finalize.vri:554` already preserves the top 6 opcode bits (`B` vs `BL`), and `g_x86_call_fixups` patches the 4-byte `rel32` after both `0xE8` (`call`) and `0xE9` (`jmp`), making cross-function symbol branches minimal and rock-solid.

## 10. Acceptance Criteria

- [x] `ARM64_B` and `X86_64_JMP` support `MCOperandKind.Symbol` in MC encoding, verification, and assembly printing.
- [x] `opt_backend_run_tco` optimizes both self-recursion and safe direct sibling/mutual tail calls (register-arg only, non-foreign, no cleanup, no `MIR_INTR_LOAD_ADDR`), plus multi-hop `Mov` copy chains and void tail calls.
- [x] `mir_opt_recursion_reduce` generalizes to `+`, `*`, `xor`, `or` with arbitrary base threshold (`<=`, `<`, `==`) and constant step `n - s` (including `fact(n)`).
- [x] `-O2 -S` disassembly verifies `b _is_odd` / `b _is_even` on ARM64 and `jmp is_odd` / `jmp is_even` on x86-64, and `0` recursive `bl` in `fact(n)`.
- [x] Registered E2E test runs `is_even(2_000_000)` / `is_odd` in `O(1)` stack space without stack overflow and verifies `fact`, `sum_step`, void tail calls, and local-address negative tests.

## 11. Related Papers

### Issues

- None yet.

### Plans

- `VIRC-PLN-0141`

### Reports

- None yet.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-16 | Opened `VIRC-ISS-0162` and linked `VIRC-PLN-0141`. |
| 2026-12-16 | Closed `VIRC-ISS-0162` (`virc 2026.2.84`, `VIRC-RPT-0170`, Group 6 `43/43 PASS`, `-180 KB` self-host code size). |
| 2026-12-16 | Linked VIRC-RPT-0170 |
