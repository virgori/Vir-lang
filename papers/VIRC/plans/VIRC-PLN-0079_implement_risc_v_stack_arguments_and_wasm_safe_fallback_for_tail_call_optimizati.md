---
id: "VIRC-PLN-0079"
type: "PLAN"
domain: "VIRC"
title: "Implement RISC-V stack arguments and Wasm safe fallback for tail-call optimization"
status: "COMPLETED"
created: "2026-10-26"
updated: "2026-10-26"
owners:
  - "compiler"
  - "backend"
components:
  - "lir"
  - "codegen"
  - "riscv64"
  - "wasm"
related:
  issues:
    - "VIRC-ISS-0030"
  plans: []
  reports:
    - "VIRC-RPT-0094"
supersedes: null
superseded_by: null
tags:
  - "tail-call"
  - "tco"
  - "riscv64"
  - "wasm"
  - "stack-args"
---

# VIRC-PLN-0079 — Implement RISC-V stack arguments and Wasm safe fallback for tail-call optimization

## 1. Objective

Resolve `VIRC-ISS-0030` by implementing complete stack-argument handling (>8 parameters) for low-level LIR tail calls (`LirOp.TailCall`) on Linux RISC-V 64, completing comparison and parameter lowering in the RISC-V direct backend, and establishing safe fallback and structured error diagnostics for WebAssembly (`wasm32-wasi-p1`) target lowering.

## 2. Source Issues

- `VIRC-ISS-0030`: RISC-V and Wasm backends lack full tail-call optimization support (S2/P2).

## 3. Scope

### In Scope

- **Linux RISC-V 64 MCInst Lowering (`compiler/src/lower/lir_to_mc/riscv64.vri`)**:
  - In `LirOp.TailCall`, process `pending_stack_args` (stack arguments for parameters $\ge 8$) by storing each stack argument value into the caller's stack frame slot at `(si * 8)(s0)`, where `s0` is the frame pointer (`x8`), before emitting the unconditional branch `RISCV_JAL` back to block 0.
  - Reset `pending_stack_args = vec_new_rt()` after storing.
- **Linux RISC-V 64 Direct Lowering (`compiler/src/lower/lir_codegen_riscv.vri`)**:
  - Implement `LirOp.Cmp` lowering for all comparison predicates (`LIR_CMP_EQ`, `NE`, `LT`, `LE`, `GT`, `GE`), storing the boolean result into the destination register slot.
  - In `MIR_INTR_PARAM`, support `pidx >= 8` by loading incoming parameters from `(pidx - 8) * 8(s0)` into temporary `RV_T0` and storing into destination slot `d_off`.
  - In `LirOp.SetArg`, handle `arg_idx >= 8` by storing argument `s2` into `(arg_idx - 8) * 8(s0)`.
  - Support `LirOp.TailCall` by emitting `rv_jal(RV_ZERO, 0)`.
- **WebAssembly WASI Preview 1 Safe Fallback (`compiler/src/backend/opt_backend.vri`, `compiler/src/lower/lir_codegen_wasm.vri`)**:
  - In `optBackendRunLirPreLevel`, gate `opt_backend_run_tco` so that `arch == TargetArch.Wasm32` falls back safely to ordinary linked calls (`LirOp.Call`) rather than rewriting into unsupported `LirOp.TailCall`.
  - In `wasm_lir_validate_supported`, provide a clean and explicit diagnostic if an unsupported `LirOp.TailCall` is encountered.
- **Verification & Self-Hosting**:
  - Add isolated RISC-V assembly and ABI verification tests covering 9-argument tail calls (`tests/opt/fixtures/tco_sum9.vri`).
  - Perform self-hosting bootstrap fixed-point verification (Stage 1 == Stage 2 byte-for-byte machine code parity).
  - Run the full test suite (`./run_tests.sh min`).

### Out of Scope

- Implementing a full general-purpose Wasm CFG stackifier / relooper for arbitrary non-structured graphs (a broad multi-month compiler initiative tracked independently).
- Mutual recursion / sibling calls across different functions.

## 4. Current Architecture

- **ARM64 and x86-64**: In `lir_to_mc/arm64.vri:972-997` and `lir_to_mc/x86_64.vri:1314-1341`, `LirOp.TailCall` iterates over `pending_stack_args` and writes them into `[FP + 16 + (si * 8)]` (ARM64) or `[RBP + 16 + (si * 8)]` (x86-64) before jumping to block 0.
- **RISC-V (`lir_to_mc/riscv64.vri:334-338`)**: `LirOp.TailCall` only emits `mc_inst_new(MCOpcode.RISCV_JAL, ...)` and discards `pending_stack_args`. Consequently, parameters $\ge 8$ are never updated across recursive tail calls, resulting in stale argument values.
- **RISC-V (`lir_codegen_riscv.vri`)**: `LirOp.Cmp` is unhandled and panics with `E-RISCV-UNSUPPORTED`; `MIR_INTR_PARAM` and `SetArg` only handle indices $0..7$.
- **Wasm (`lir_codegen_wasm.vri`)**: Wasm currently supports straight-line user functions. If `opt_backend_run_tco` runs, self-recursive calls are rewritten to `LirOp.TailCall`, which causes `E-WASM-UNSUPPORTED`.

## 5. Proposed Architecture

1. **RISC-V Stack Argument Update on Tail Call**:
   When lowering `LirOp.TailCall` in `lir_to_mc/riscv64.vri`:
   ```vir
   let n_stk = vec_len_rt(pending_stack_args)
   if n_stk > 0 do
       var si = 0
       when si < n_stk loop
           let s_ins = vec_get_rt(pending_stack_args, si)
           let s_s2 = native_read_i64(s_ins as i64, 32)
           let s_rs2 = resolve_mc_reg(s_s2 as LirOperand, assigned_phys)
           var r_val = s_rs2
           if is_stack_mem(s_s2 as LirOperand) do
               let op_t0 = mc_opnd_reg(5)
               let op_s0_b = mc_opnd_reg(8)
               let op_off_src = mc_opnd_imm(stack_mem_off(s_s2 as LirOperand))
               insts = vec_push_rt(insts, mc_inst_new(MCOpcode.RISCV_LD, op_t0, op_s0_b, op_off_src, op_n0, 0) as i64)
               r_val = 5
           eif (s_s2 as i64) > 4096 and native_read_i64(s_s2 as i64, 0) == 5 do
               let imm = native_read_i64(s_s2 as i64, 32)
               let op_t0 = mc_opnd_reg(5)
               let op_imm = mc_opnd_imm(imm)
               insts = vec_push_rt(insts, mc_inst_new(MCOpcode.RISCV_LI, op_t0, op_imm, op_n0, op_n1, 0) as i64)
               r_val = 5
           end
           let op_val = mc_opnd_reg(r_val)
           let op_s0_b = mc_opnd_reg(8)
           let op_off = mc_opnd_imm(si * 8)
           insts = vec_push_rt(insts, mc_inst_new(MCOpcode.RISCV_SD, op_val, op_s0_b, op_off, op_n0, 0) as i64)
           si = si + 1
       end
       pending_stack_args = vec_new_rt()
   end
   ```
2. **RISC-V Direct Lowering Completeness**:
   In `lir_codegen_riscv.vri`:
   - Handle `LirOp.Cmp`: load operands `s1` and `s2` into `t0` and `t1`, evaluate comparison using `sub`, `slt`, `sltu`, and `xori`, and store boolean result in destination slot.
   - Handle `MIR_INTR_PARAM (abi >= 8)`: load from `(abi - 8) * 8(s0)`.
   - Handle `LirOp.SetArg (arg >= 8)`: write to `(arg - 8) * 8(s0)`.
3. **Wasm Target-Specific Safe Fallback**:
   In `optBackendRunLirPreLevel`, run `opt_backend_run_tco` only for targets where tail-call branch optimization is implemented (`arch != TargetArch.Wasm32`). Wasm targets safely retain standard linked calls.

## 6. Design Decisions

### Decision 1 — Canonical caller stack slot update matching LP64 ABI

**Decision:** Write `pending_stack_args` directly into `[s0 + (si * 8)]`.
**Rationale:** In standard RISC-V LP64 ABI and Vir's RISC-V prologue, `s0` is initialized to the caller's `sp` after stack arguments have been pushed (`addi s0, sp, total_ssz`). The caller's stack arguments are therefore located at positive offsets `si * 8` from `s0`. Writing to these slots updates the incoming arguments in place before jumping to block 0, guaranteeing $O(1)$ stack usage for functions with arbitrarily many parameters.

### Decision 2 — Safe fallback for Wasm instead of unhandled opcode abort

**Decision:** Skip TCO rewrite for Wasm and retain linked function calls.
**Rationale:** WebAssembly WASI currently compiles straight-line basic blocks without general control flow stackification. Retaining linked calls allows recursive programs to execute cleanly in WebAssembly without triggering opcode lowering aborts.

## 7. Implementation Plan

### Phase 1 — RISC-V Stack Argument Update in MCInst Pipeline

- Update `compiler/src/lower/lir_to_mc/riscv64.vri` to store `pending_stack_args` into `[s0 + (si * 8)]` upon `LirOp.TailCall`.
- Verify assembly output for `tests/opt/fixtures/tco_sum9.vri` targeting `linux-riscv64`.

### Phase 2 — RISC-V Direct Lowering Completeness

- Update `compiler/src/lower/lir_codegen_riscv.vri`:
  - Add `LirOp.Cmp` comparison lowering.
  - Add parameter loading for `abi >= 8` in `MIR_INTR_PARAM`.
  - Add argument store for `arg_idx >= 8` in `LirOp.SetArg`.
  - Handle `LirOp.TailCall`.

### Phase 3 — Wasm Safe Fallback & Diagnostic

- In `compiler/src/backend/opt_backend.vri`: gate `opt_backend_run_tco` by `arch != TargetArch.Wasm32`.
- In `compiler/src/lower/lir_codegen_wasm.vri`: clarify diagnostic for `LirOp.TailCall` in `wasm_lir_validate_supported`.

### Phase 4 — Synchronization, Self-Hosting & Full Verification

- Synchronize `compiler/generated/virc.vri` using `python3 tools/sync_virc.py`.
- Rebuild Stage 1 and Stage 2 compiler binaries and verify machine code fixed point.
- Run `./run_tests.sh min` to guarantee 100% green tests across all 31 groups.
- Run Group 6 TCO contract tests.

## 8. Compatibility

- Fully backwards compatible with existing ARM64 and x86-64 code generation.
- Zero breaking changes to Vir language syntax or semantics.
- Fixes silent argument dropping in RISC-V tail recursion with $>8$ parameters.

## 9. Migration

No code migration required.

## 10. Validation Plan

- Verify `tco_sum9.vri` compiles with `--target linux-riscv64 -S` and generates `sd ..., 0(s0)` before `j .LBB_2_0`.
- Assemble generated RISC-V assembly with `zig cc -target riscv64-linux`.
- Verify `tests/test_adv_023_tailcall.vri` compiles cleanly.
- Verify `./run_tests.sh min` passes 100% (946/946 tests).
- Verify Group 6 `./run_tests.sh 6` passes 100% (36/36 tests).

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Offset mismatch for RISC-V stack arguments | Low | High | Verified against LP64 ABI and `MIR_INTR_PARAM` offset calculation (`(abi - 8) * 8`) |
| Register clobber during stack arg store | Low | Medium | Use designated scratch register `t0` (x5) for loads/immediates before store |
| Regressions in existing Group 6 TCO tests | Low | High | Run full Group 6 suite and full test suite |

## 12. Rollback Strategy

Restore modified files via `git checkout` and rebuild `virc` from backup compiler binary.

## 13. Exit Criteria

- [x] RISC-V backend stores stack arguments to `[s0 + (si * 8)]` on `LirOp.TailCall`.
- [x] RISC-V direct lowering handles `LirOp.Cmp`, `MIR_INTR_PARAM >= 8`, and `SetArg >= 8`.
- [x] Wasm backend safely retains linked calls without unhandled opcode panic.
- [x] Cross-target verification tests pass.
- [x] Self-hosting fixed point verified.
- [x] Full test suite green.

## 14. Related Papers

- `papers/VIRC/issues/VIRC-ISS-0030_risc_v_and_wasm_backends_lack_full_tail_call_optimization_support.md`
- `papers/VIRC/issues/VIRC-ISS-0024_tail_call_optimization_is_specified_and_scaffolded_but_never_produces_lir_tailca.md`
- `papers/VIRC/plans/VIRC-PLN-0014_implement_production_tail_call_optimization_in_lir.md`
- `papers/VIRC/reports/VIRC-RPT-0030_production_tail_call_optimization_implementation_and_verification_report.md`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-26 | Initial plan for VIRC-ISS-0030 resolution |
| 2026-10-26 | Linked VIRC-RPT-0094 |
