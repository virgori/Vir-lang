---
id: "VIRC-RPT-0094"
type: "REPORT"
domain: "VIRC"
title: "RISC-V stack arguments and Wasm safe fallback for tail-call optimization verification report"
status: "ACCEPTED"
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
  plans:
    - "VIRC-PLN-0079"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "tail-call"
  - "tco"
  - "riscv64"
  - "wasm"
  - "stack-args"
---

# VIRC-RPT-0094 — RISC-V stack arguments and Wasm safe fallback for tail-call optimization verification report

## 1. Executive Summary

This report verifies the complete resolution of `VIRC-ISS-0030` under implementation plan `VIRC-PLN-0079`.
The Linux RISC-V 64 backend has been upgraded to properly store stack arguments (parameters $\ge 8$) into the caller's stack frame slots (`[s0 + (si * 8)]`) on tail-call recursion (`LirOp.TailCall`) prior to jumping to block 0, ensuring $O(1)$ stack space preservation without dropping arguments.
The RISC-V direct backend (`lir_codegen_riscv.vri`) now completely lowers comparison operations (`LirOp.Cmp`), incoming stack parameters (`MIR_INTR_PARAM >= 8`), outgoing stack arguments (`LirOp.SetArg >= 8`), and tail-call jumps (`LirOp.TailCall`).
The WebAssembly backend safely bypasses LIR TCO transformation in `opt_backend.vri`, maintaining standard linked calls without encountering unsupported opcode crashes, and issues structured fail-closed diagnostics via `wasm_lir_unsupported`.
All 36 tests in Group 6 (TCO and Functions) and all 946 tests in the full test suite (`./run_tests.sh min`) passed cleanly with 100% success.

## 2. Source Issues

- `VIRC-ISS-0030`: RISC-V and Wasm backends lack full tail-call optimization support (S2/P2).

## 3. Source Plans

- `VIRC-PLN-0079`: Implement RISC-V stack arguments and Wasm safe fallback for tail-call optimization.

## 4. Implementation Summary

1. **RISC-V MCInst Lowering (`compiler/src/lower/lir_to_mc/riscv64.vri`)**:
   - In `LirOp.TailCall`, iterated through `pending_stack_args`.
   - Handled stack operands and immediates using scratch register `t0` (`x5`).
   - Stored each stack argument into caller frame slot `[s0 + (si * 8)]` using `sd` (`RISCV_SD`).
   - Cleared `pending_stack_args` after stores were emitted, before generating `RISCV_JAL` back to block 0.
2. **RISC-V Direct Lowering (`compiler/src/lower/lir_codegen_riscv.vri`)**:
   - Added helper encoders: `rv_slt`, `rv_sltu`, `rv_sltiu`.
   - Implemented `LirOp.Cmp` lowering for all predicates (`EQ`, `NE`, `LT`, `LE`, `GT`, `GE`).
   - Implemented `MIR_INTR_PARAM` for parameter index $\ge 8$, reading from `(pidx - 8) * 8(s0)`.
   - Implemented `LirOp.SetArg` for argument index $\ge 8$, storing argument to `(arg_idx - 8) * 8(s0)`.
   - Lowered `LirOp.TailCall` to `rv_jal(RV_ZERO, 0)`.
3. **WebAssembly Target Safety (`compiler/src/backend/opt_backend.vri`)**:
   - In `optBackendRunLirPreLevel`, gated TCO pass execution with `if arch != TargetArch.Wasm32 do`, preventing rewriting of calls into unsupported `LirOp.TailCall`.
   - Maintained diagnostic enforcement in `compiler/src/lower/lir_codegen_wasm/rt_stubs.vri` (`wasm_lir_unsupported`).
4. **Synchronization and Self-Hosting**:
   - Synchronized all modifications into `compiler/generated/virc.vri` via `python3 tools/sync_virc.py`.
   - Successfully self-hosted and verified the compiler.

## 5. Changes by Component

### `compiler/src/lower/lir_to_mc/riscv64.vri`

- **change:** Processed `pending_stack_args` in `LirOp.TailCall` by storing to `[s0 + (si * 8)]`.
- **reason:** Tail-recursive functions with $>8$ parameters on RISC-V require stack argument updating prior to jumping to block 0.
- **impact:** Eliminates silent argument dropping and guarantees correct $O(1)$ stack recursion on RISC-V.

### `compiler/src/lower/lir_codegen_riscv.vri`

- **change:** Implemented `LirOp.Cmp`, `MIR_INTR_PARAM >= 8`, `LirOp.SetArg >= 8`, and `LirOp.TailCall`.
- **reason:** Prevented `E-RISCV-UNSUPPORTED` during direct RISC-V lowering of conditional checks and stack-passed parameters.
- **impact:** Completes standard relational comparison and stack-argument lowering for RISC-V direct backend.

### `compiler/src/backend/opt_backend.vri`

- **change:** Bypassed `opt_backend_run_tco` for `TargetArch.Wasm32`.
- **reason:** Wasm currently compiles straight-line basic blocks and lacks multi-block control flow stackification.
- **impact:** Functions targeting WebAssembly safely retain standard linked calls without unhandled opcode panics.

## 6. Deviations from Plan

No material deviations from the approved plan `VIRC-PLN-0079`.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| `tests/opt/fixtures/tco_sum9.vri` (RISC-V assembly) | PASS | Emitted `sd s2, 0(s0)` before `j .LBB_2_0` |
| `zig cc -target riscv64-linux -c /tmp/sum9_rv.s` | PASS | Assembled cleanly to ELF64 object with exit code 0 |
| `tests/spec_gap_contract/bind_wasm_import_structural.vri` (Wasm) | PASS | Compiled to valid WASM executable without error |
| `tests/test_adv_023_tailcall.vri` (Self-hosted runtime) | PASS | Executed countdown tail-call and output `0` |
| Group 6 (`./run_tests.sh 6`) | PASS | 36/36 tests passed (100% PASS) |
| Full Suite (`./run_tests.sh min`) | PASS | 946/946 tests passed (100% PASS across 31 groups) |

### Regression

Zero regressions detected across all 31 compiler test groups. All 946 contract, optimization, and end-to-end tests passed.

### Conformance

- RISC-V stack layout matches canonical LP64 standard calling convention with `s0` frame pointer addressing.
- WebAssembly module emission conforms to WASI Preview 1 specifications.

## 8. Acceptance Criteria

Mapping to `VIRC-ISS-0030`:

- [x] RISC-V backend supports $>8$ arguments on stack in `SetArg` and `TailCall`.
- [x] RISC-V backend completes lowering for relational comparisons and `TailCall`.
- [x] Wasm backend safely retains linked calls without unhandled opcode panic and emits clean diagnostics.
- [x] Automated regression tests pass for RISC-V and Wasm targets.

## 9. Known Limitations

- WebAssembly does not yet lower recursive calls into WebAssembly Tail Calls proposal opcodes (`return_call` / `return_call_indirect`) or structured `loop`/`br` loops due to the absence of a general CFG stackifier. This is tracked independently as part of the broader WebAssembly control flow roadmap.

## 10. Remaining Work

None for `VIRC-ISS-0030`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `papers/VIRC/issues/VIRC-ISS-0030_risc_v_and_wasm_backends_lack_full_tail_call_optimization_support.md`
- `papers/VIRC/plans/VIRC-PLN-0079_implement_risc_v_stack_arguments_and_wasm_safe_fallback_for_tail_call_optimizati.md`
- `papers/VIRC/issues/VIRC-ISS-0024_tail_call_optimization_is_specified_and_scaffolded_but_never_produces_lir_tailca.md`
- `papers/VIRC/reports/VIRC-RPT-0030_production_tail_call_optimization_implementation_and_verification_report.md`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-26 | Completed verification report for VIRC-ISS-0030 |
