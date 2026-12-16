---
id: "VIRC-PLN-0142"
type: "PLAN"
domain: "VIRC"
title: "Binary accumulator TRE, ARM64 entry fast-path shrink-wrapping, and nothrow erx check elimination"
status: "COMPLETED"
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
    - "VIRC-ISS-0163"
  plans: []
  reports:
    - "VIRC-RPT-0171"
supersedes: null
superseded_by: null
tags:
  - "tco"
  - "tre"
  - "shrink-wrapping"
  - "nothrow"
  - "arm64"
---

# VIRC-PLN-0142 — Binary accumulator TRE, ARM64 entry fast-path shrink-wrapping, and nothrow erx check elimination

## 1. Objective

Implement three complementary optimizations targeting recursive functions such as `fib(n)`: (1) binary accumulator-style TRE in `recursion_reduce.vri`, (2) self-nothrow `erx` check elimination in `opt_backend.vri`, and (3) ARM64 entry fast-path shrink-wrapping in `arm64.vri`.

## 2. Source Issues

- `VIRC-ISS-0163`

## 3. Scope

### In Scope

- `compiler/src/ir/mir/opt/recursion_reduce.vri`: add binary associative self-recursion matcher & rewriter (`f(n) = B(n) if n <= k else f(n - s1) <op> f(n - s2)` -> 1-call accumulator loop).
- `compiler/src/backend/opt_backend.vri`: add `opt_backend_run_nothrow_erx(lf, level)` to fold post-call `MIR_INTR_ERX + JmpCond + Jmp` into unconditional `Jmp(ok_bid)` when a function never throws and only calls itself.
- `compiler/src/lower/lir_to_mc/arm64.vri`: add entry fast-path shrink-wrapping before stack-overflow check and prologue for simple `Param 0` compare + immediate/param leaf base-case returns.
- Registered E2E test `tests/strict_v2/fib_tre_shrinkwrap_nothrow_e2e.vri` in `./run_tests.sh` Group 6.

### Out of Scope

- Interprocedural whole-program nothrow call-graph propagation across arbitrary modules (may be tracked separately).

## 4. Current Architecture

- `recursion_reduce.vri` only reduces unary associative recursion (`n <op> f(n - s)`).
- `opt_backend.vri` emits and checks `x19` (`MIR_INTR_ERX`) around every call regardless of whether the function can throw.
- `arm64.vri` always emits stack-overflow check and full callee-saved prologue before `LBB_fid_0`.

## 5. Proposed Architecture

1. **Binary Accumulator TRE (`recursion_reduce.vri`):**
   - Recognize integer 1-param functions whose entry compares `n <= k` (or `< k`, `== k`), base returns `n` or an integer imm `c`, and recursive path calls `f(n - s1)` then `f(n - s2)` and combines them with associative/commutative `Add`/`Mul`/`Xor`/`Or`.
   - Rewrite into `[preheader -> header(n_phi, acc_phi) -> body(call f(n_phi - s1), acc_next = acc_phi <op> r, n_next = n_phi - s2) -> header]` and exit returning `acc_phi <op> B(n_phi)`.
2. **Self-Nothrow `erx` Elimination (`opt_backend.vri`):**
   - Scan `LirFunc`: if zero `MIR_INTR_THROW`/`MIR_INTR_ERROR`/`MIR_INTR_REVERT`, zero non-self `LirOp.Call`, and zero throwing intrinsics, then every post-self-call `MIR_INTR_ERX` (`aux == 35`) + `JmpCond` + `Jmp` is folded directly to `Jmp(ok_bid)` (and dead error blocks are cleared).
3. **ARM64 Entry Fast-Path Shrink-Wrapping (`arm64.vri`):**
   - Inspect `blocks[0]` before emitting stack check + prologue: if `blocks[0]` starts with `Param 0 -> v_p`, optional `Mov`, `Cmp(v_p, Imm(k))` (`0 <= k <= 4095`, integer), `JmpCond` to `base_blk`, and `base_blk` purely returns `v_p` or `Imm(c)` (`0 <= c <= 65535`) with no cleanup/arena/calls:
   - Emit `cmp x0, #k; b.<inv> LBB_fid_9998; [movz x0, #c]; movz x19, #0; ret; LBB_fid_9998:` right at function entry before the stack-overflow check and prologue.

## 6. Design Decisions

### Decision 1 — Keep fast-path shrink-wrapping non-destructive

**Decision:** Emit the entry fast-path as a pure pre-prologue guard without deleting the original `LBB_fid_0` base check.

**Rationale:** Preserves 100% of existing LIR block IDs, branch relaxation, and self-TCO jump targets (`LBB_fid_0`) with zero risk of breaking internal branches, while giving every base-case caller a 4-instruction zero-stack return.

## 7. Implementation Plan

- Phase 1: Binary accumulator TRE in `recursion_reduce.vri`.
- Phase 2: Self-nothrow `erx` elimination in `opt_backend.vri`.
- Phase 3: ARM64 entry fast-path shrink-wrapping in `arm64.vri`.
- Phase 4: Bump `virc` to `2026.2.85`, 3-stage bit-exact bootstrap, benchmark `fib(40)`, E2E tests, close `VIRC-ISS-0163`.

## 8. Compatibility

- Full source, ABI, and error-propagation compatibility (`movz x19, #0` is always set on fast-path return).

## 9. Migration

No migration required.

## 10. Validation Plan

- 3-stage bit-exact self-host bootstrap (`S2 == S3`).
- `tests/strict_v2/fib_tre_shrinkwrap_nothrow_e2e.vri` verifying `fib(0..25)`, `fib(40) == 102334155`, constant-base binary recursion, and error-throwing recursion negative test.
- Disassembly verification (`1` `bl _fib`, `0` `cbz` erx checks, pre-prologue `cmp x0, #1; b.gt ...; movz x19, #0; ret`).
- `fib(40)` benchmark confirming `>= 3x` speedup over `1,214.49 ms` baseline.
- Full `./run_tests.sh 6`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Fast-path skips `x19 = 0` on return | Low | High | Always emit `movz x19, #0` before `ret` in fast-path. |
| Fast-path matches float compare or unsigned compare | Low | High | Require integer `LirType` (`!= F32/F64`) and `0 <= k <= 4095`. |

## 12. Rollback Strategy

Revert the single commit for `VIRC-ISS-0163`.

## 13. Exit Criteria

- [ ] implementation completed;
- [ ] 3-stage bit-exact self-host bootstrap passes;
- [ ] `fib(40)` achieves `>= 3x` speedup and disassembly verified;
- [ ] Group 6 (`./run_tests.sh 6`) passes 100%;
- [ ] report generated and `VIRC-ISS-0163` closed and committed.

## 14. Related Papers

- `VIRC-ISS-0163`
- `VIRC-ISS-0162`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-16 | Authored and approved `VIRC-PLN-0142` for `VIRC-ISS-0163`. |
| 2026-12-16 | Linked VIRC-RPT-0171 |
