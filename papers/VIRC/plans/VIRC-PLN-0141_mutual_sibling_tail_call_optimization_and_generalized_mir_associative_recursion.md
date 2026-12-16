---
id: "VIRC-PLN-0141"
type: "PLAN"
domain: "VIRC"
title: "Mutual/sibling tail-call optimization and generalized MIR associative recursion-to-loop elimination"
status: "COMPLETED"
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
    - "VIRC-ISS-0162"
  plans: []
  reports:
    - "VIRC-RPT-0170"
supersedes: null
superseded_by: null
tags:
  - "tco"
  - "tail-call"
  - "recursion"
  - "arm64"
  - "x86-64"
---

# VIRC-PLN-0141 — Mutual/sibling tail-call optimization and generalized MIR associative recursion-to-loop elimination

## 1. Objective

Upgrade Vir's tail-call and recursion elimination pipeline to support (1) cross-function mutual and sibling tail calls (`b _callee` on ARM64, `jmp callee` on x86-64) with strict ABI and stack-lifetime safety, (2) multi-hop `Mov` copy chains and void tail calls in `opt_backend_run_tco`, and (3) generalized associative MIR recursion-to-loop elimination (`+`, `*`, `xor`, `or`, arbitrary integer threshold `<=`/`<`/`==`, constant step `n - s`).

## 2. Source Issues

- `VIRC-ISS-0162`

## 3. Scope

### In Scope

- Symbol-operand branch support for `ARM64_B` and `X86_64_JMP` in MC encoders (`mc_encoder_arm64/inst.vri`, `mc_encoder_x86_64.vri`), verifier (`mc_verify.vri`), and printers (`inst_arm64.vri`, `inst_x86.vri`).
- Epilogue-without-return helpers for ARM64 (`lir_to_mc_emit_arm64_epilogue_no_ret`) and x86-64 (`x86_emit_epilogue_no_ret`).
- Extended `opt_backend_run_tco`:
  - Self-recursion (`TailCall` with `src1 = Imm(0)`): keeps in-place frame reuse (`b LBB_fid_0` / `jmp LBB_fid_0`).
  - Safe sibling/mutual tail call (`TailCall` with `src1 = Imm(1)`, `aux = callee_sid`): requires internal Vir callee (not foreign FFI, not `rt_*`/`___vir_*` runtime stub, not indirect), register-only args (`<= 8` ARM64, `<= 6` SysV x86-64, `<= 4` Win64), no cleanup, and no `MIR_INTR_LOAD_ADDR` stack escapes.
  - Multi-hop `Mov` copy chains (`call_dst_vr` tracked through `Mov`s) and void tail calls.
- Generalized `compiler/src/ir/mir/opt/recursion_reduce.vri`: supports `Add`, `Mul`, `Xor`, `Or` combiners, `CmpLe`/`CmpLt`/`CmpEq` base comparisons against any integer immediate `k`, and constant step `n - step` (`step > 0`).
- Registered E2E regression test `tests/strict_v2/tail_call_mutual_and_tre_e2e.vri` in `./run_tests.sh`.

### Out of Scope

- Indirect function-pointer tail calls (`CallIndirect`) and foreign FFI tail calls.
- Sibling tail calls with stack-passed arguments (`arg_count > reg_arg_limit`).

## 4. Current Architecture

- `opt_backend_run_tco` only rewrites `Call` to `TailCall` when `callee_name == f_name` and checks single-hop `Mov` copies.
- `LirOp.TailCall` unconditionally jumps to `LBB_fid_0` (self-recursion only).
- `mir_opt_recursion_reduce` only matches `CmpLe(n, 0)` + `Sub(n, 1)` + `Add`.

## 5. Proposed Architecture

1. **MC Symbol Branches:** `ARM64_B` and `X86_64_JMP` check `mc_opnd_kind(op0) == MCOperandKind.Symbol`; when true, they record a fixup in `g_arm64_call_fixups` / `g_x86_call_fixups` (preserving `B` / `JMP` opcode) and print `_sym` / `sym` in assembly.
2. **Sibling `LirOp.TailCall` Convention:**
   - `src1.imm == 0`: self-recursion (jump to `LBB_fid_0`, reuse stack frame).
   - `src1.imm == 1`, `aux == callee_sid`: sibling/mutual tail call (emit epilogue without `ret`, then `ARM64_B` / `X86_64_JMP` to `callee` symbol).
   - On `opt_backend_run_tco`, count preceding `SetArg`s for the call and reject sibling TCO if `arg_count > max_reg_args` (conservative `<= 4` on Win64, `<= 6` on x86-64, `<= 8` on ARM64 — or `<= 6` cross-platform / target-aware via `get_codegen_target()`). Also reject if function contains `MIR_INTR_LOAD_ADDR`, `MIR_MEM_MARK`/`RESET`/`DROP`, or foreign FFI callee.
3. **Generalized MIR Associative TRE (`recursion_reduce.vri`):**
   - Parameterize `mir_rr_classify` to return `(eligible, param_v, base_imm, param_ins, cmp_op, cmp_imm, step_imm, comb_op)` supporting `Add` (id `0`), `Mul` (id `1`), `Xor` (id `0`), `Or` (id `0`), `CmpLe`/`CmpLt`/`CmpEq`, and `Sub(n, step)` (`step > 0`).
   - Synthesize loop accumulator initialized to identity (`0` for `Add`/`Xor`/`Or`, `1` for `Mul`), combine `acc = acc <op> n` each iteration, step `n = n - step`, and combine `acc <op> base_imm` on exit (preserving exact semantics for all `base_imm` including `fact(n) = 1` or `fact_scaled(n) = 2`!).

## 6. Design Decisions

### Decision 1 — Reject sibling TCO when `MIR_INTR_LOAD_ADDR` is present

**Decision:** Only enable cross-function sibling TCO when the caller function has zero `MIR_INTR_LOAD_ADDR` instructions.

**Rationale:** Sibling TCO tears down the caller's stack frame before jumping to the callee. If the caller took the address of a local stack slot and passed it to the callee, tearing down the frame would create a dangling pointer.

### Decision 2 — Reuse `g_arm64_call_fixups` and `g_x86_call_fixups` for symbol `B` / `JMP`

**Decision:** Record cross-function `ARM64_B` / `X86_64_JMP` symbol targets in the existing call-fixup tables.

**Rationale:** `arm64_patch_pc_relative(..., 26)` preserves the top 6 opcode bits (`0x14000000` for `B`), and `g_x86_call_fixups` patches the 4-byte `rel32` after `0xE9` (`jmp`), requiring zero changes to Mach-O/ELF/PE linkers or parallel streaming serialization.

## 7. Implementation Plan

### Phase 1 — MC Symbol Branch Support
- `compiler/src/backend/mc_encoder_arm64/inst.vri`, `compiler/src/ir/mc/mc_printer/inst_arm64.vri`, `compiler/src/ir/mc/mc_verify.vri`
- `compiler/src/backend/mc_encoder_x86_64.vri`, `compiler/src/ir/mc/mc_printer/inst_x86.vri`

### Phase 2 — Sibling/Mutual TCO & Improved Patterns
- `compiler/src/backend/opt_backend.vri`
- `compiler/src/lower/lir_to_mc/arm64/helpers.vri`, `compiler/src/lower/lir_to_mc/arm64.vri`, `compiler/src/lower/lir_to_mc/x86_64.vri`

### Phase 3 — Generalized MIR Associative TRE
- `compiler/src/ir/mir/opt/recursion_reduce.vri`

### Phase 4 — Bootstrap, Tests & Closure
- Bump `virc` to `2026.2.84`, 3-stage bit-exact self-host bootstrap, register `tests/strict_v2/tail_call_mutual_and_tre_e2e.vri`, verify ARM64 + x86-64 disassembly, close `VIRC-ISS-0162`.

## 8. Compatibility

- Full source, ABI, and stdlib compatibility. Foreign FFI, cleanup, and stack-address-taking functions remain untouched.

## 9. Migration

No migration required.

## 10. Validation Plan

- 3-stage bit-exact self-host bootstrap (`S2 == S3`).
- `tests/strict_v2/tail_call_mutual_and_tre_e2e.vri` across `-O0..-O3`:
  - `is_even(2_000_000)` / `is_odd(2_000_000)` (would crash with stack overflow without mutual TCO).
  - 3-way mutual state machine (`state_a -> state_b -> state_c -> state_a`, `1_000_000` transitions).
  - Sibling wrapper tail call, void tail call, multi-hop copy tail call.
  - `fact(20)`, `sum_step(100000)` (step 2), `xor_rec(100000)` — verified `0` recursive `bl` in `-O2 -S`.
  - Negative test: function passing `&local` to callee MUST NOT tear down frame before callee reads it.
- Disassembly verification on `macos-arm64` (`b _is_odd`, `b _is_even`) and `linux-x86_64` (`jmp is_odd`, `jmp is_even`).

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Dangling stack pointer on sibling TCO when passing `&local` | Low | High | Explicitly forbid sibling TCO when function contains `MIR_INTR_LOAD_ADDR`. |
| Callee takes stack-passed args (`> reg_arg_limit`) | Low | High | Count preceding `SetArg`s and require `max_arg_idx < reg_arg_limit` (`<= 8` ARM64, `<= 6` SysV x86-64, `<= 4` Win64). |
| Non-internal / FFI callee symbol mismatch | Low | High | Reject foreign FFI (`ffi_import_find`), indirect calls, and `rt_*`/`___vir_*` stubs for sibling TCO. |

## 12. Rollback Strategy

Revert the single commit for `VIRC-ISS-0162`.

## 13. Exit Criteria

- [x] implementation completed;
- [x] 3-stage bit-exact self-host bootstrap passes;
- [x] test suite passes (`tail_call_mutual_and_tre_e2e` + existing TCO/recursion tests);
- [x] ARM64 & x86-64 disassembly verified;
- [x] report generated and `VIRC-ISS-0162` closed and committed.

## 14. Related Papers

- `VIRC-ISS-0162`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-16 | Authored and approved `VIRC-PLN-0141` for `VIRC-ISS-0162`. |
| 2026-12-16 | Linked VIRC-RPT-0170 |
