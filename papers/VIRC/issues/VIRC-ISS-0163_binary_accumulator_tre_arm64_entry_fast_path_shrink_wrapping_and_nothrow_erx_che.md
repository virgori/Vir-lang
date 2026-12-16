---
id: "VIRC-ISS-0163"
type: "ISSUE"
domain: "VIRC"
title: "Binary accumulator TRE, ARM64 entry fast-path shrink-wrapping, and nothrow erx check elimination"
status: "CLOSED"
severity: "S3"
priority: "P2"
created: "2026-12-16"
updated: "2026-12-16"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "backend/opt_backend"
  - "lower/lir_to_mc"
related:
  issues:
    - "VIRC-ISS-0162"
    - "VIRC-ISS-0164"
  plans:
    - "VIRC-PLN-0142"
  reports:
    - "VIRC-RPT-0171"
supersedes: null
superseded_by: null
tags:
  - "tco"
  - "tre"
  - "shrink-wrapping"
  - "nothrow"
  - "performance"
  - "arm64"
---

# VIRC-ISS-0163 — Binary accumulator TRE, ARM64 entry fast-path shrink-wrapping, and nothrow erx check elimination

## 1. Summary

Inspecting `_fib` (`fib(40) = 102334155`, `1,214.49 ms` on Apple M2 under `virc 2026.2.84 -O3`) reveals three remaining codegen bottlenecks compared to Clang/Rust `-O3`:

1. **No binary accumulator-style TRE:** `fib(n - 1) + fib(n - 2)` emits both recursive `bl _fib` calls (~331M calls) instead of converting the second branch into an accumulator loop `acc += fib(n - 1); n -= 2` (halving call count).
2. **No entry fast-path shrink-wrapping:** Every call executes the 4-instruction stack-overflow check and pushes 4 callee-saved register pairs (`fp/lr`, `x20..x25`, 64 bytes) before checking the base case `n <= 1`, even though >50% of calls exit immediately on the base case.
3. **Redundant `x19` error-channel (`erx`) checks on nothrow self-recursive functions:** Both `bl _fib` sites emit `movz x19, #0`, `mov r, x19`, `cbz r, ok`, `b fail`, and dead error blocks even though `fib` never throws.

## 2. Context

Follows `VIRC-ISS-0162` (mutual/sibling TCO and unary associative MIR TRE).

## 3. Expected Behavior

- `mir_opt_recursion_reduce` converts associative binary self-recursion `f(n) = B(n) if n <= k else f(n - s1) <op> f(n - s2)` (`<op> ∈ {+, *, xor, or}`) into a single-call accumulator loop (`acc = acc <op> f(cur - s1); cur = cur - s2`).
- ARM64 lowering shrink-wraps simple entry base-case guards (`if x0 <= k do out x0/imm end`) before the stack-overflow check and prologue, exiting in 4 instructions (`cmp x0, #k; b.<inv> prologue; [movz x0, #c]; movz x19, #0; ret`).
- `opt_backend_run_nothrow_erx` eliminates redundant post-call `x19` checks and error branches on self-contained nothrow functions.

## 4. Actual Behavior

- `_fib` emits 2 `bl _fib`, 4-pair prologue before `cmp x20, #1`, and 2× `cbz x23` / `cbz x20` error-channel checks, taking `1,214.49 ms` for `fib(40)`.

## 5. Reproduction

Compile and benchmark `fib(40)` with `./bin/virc -O3 -S`.

## 6. Evidence

- `OBSERVED` (`virc 2026.2.84 -O3`, Apple M2): `fib(40) = 102334155` in `1,214.49 ms`, `_fib` has 2 `bl _fib`, 2 `cbz` erx checks, and 4 `stp` pushes before `cmp x20, #1`.

## 7. Scope

### Affected

- `compiler/src/ir/mir/opt/recursion_reduce.vri`
- `compiler/src/backend/opt_backend.vri`
- `compiler/src/lower/lir_to_mc/arm64.vri`

### Not affected / Unknown

- Functions that throw (`MIR_INTR_THROW`/`MIR_INTR_ERROR`) or call potentially-throwing external functions.

## 8. Impact

Cuts recursive call count in half for binary tree recurrences, eliminates prologue/epilogue overhead on base-case returns, and removes dead error-channel traffic on nothrow recursive functions.

## 9. Preliminary Analysis

- `CONFIRMED`: `_fib` MIR has a clean canonical shape matching `recursion_reduce.vri`; ARM64 `LBB_fid_0` entry guard can be shrink-wrapped cleanly before stack check and prologue.

## 10. Acceptance Criteria

- [ ] Binary accumulator-style TRE transforms `fib(n - 1) + fib(n - 2)` into a 1-call accumulator loop (`1` `bl _fib` in `_fib`).
- [ ] Self-nothrow `erx` elimination removes redundant `cbz` error checks after nothrow self-calls (`0` `cbz` in `_fib`).
- [ ] ARM64 entry fast-path shrink-wrapping exits base case `n <= 1` before stack-overflow check and `stp` prologue.
- [ ] `fib(40)` achieves `>= 3x` speedup on Apple M2 with exact result `102334155`.
- [ ] Registered E2E test passes under `./run_tests.sh 6` and 3-stage bit-exact self-host bootstrap passes.

## 11. Related Papers

### Issues

- `VIRC-ISS-0162`

### Plans

- `VIRC-PLN-0142`

### Reports

- None yet.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-16 | Opened `VIRC-ISS-0163` and linked `VIRC-PLN-0142`. |
| 2026-12-16 | Linked VIRC-RPT-0171 |
