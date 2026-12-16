---
id: "VIRC-RPT-0170"
type: "REPORT"
domain: "VIRC"
title: "Mutual/sibling tail-call optimization and generalized MIR associative recursion elimination verification report"
status: "ACCEPTED"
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
  plans:
    - "VIRC-PLN-0141"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "tco"
  - "tail-call"
  - "recursion"
  - "arm64"
  - "x86-64"
  - "verification"
---

# VIRC-RPT-0170 — Mutual/sibling tail-call optimization and generalized MIR associative recursion elimination verification report

## 1. Executive Summary

Expanded Vir's tail-call optimization (`opt_backend_run_tco`) to optimize direct mutual and sibling tail calls (`b _callee` on ARM64, `jmp callee` on x86-64) with strict ABI and stack-lifetime safety guards, added multi-hop `Mov` copy-chain tracking, and generalized MIR associative recursion-to-loop elimination (`compiler/src/ir/mir/opt/recursion_reduce.vri`) to support `+`, `*`, `xor`, `or`, arbitrary integer base thresholds (`<=`, `<`, `==`), and positive constant steps (`n - step`) in `virc 2026.2.84`. On the self-hosted compiler itself (`8,953` functions), sibling/mutual TCO reduced total ARM64 machine code size by **`179,872` bytes (`10,399,524 -> 10,219,652` bytes)** with bit-exact 3-stage self-host bootstrap (`S2 == S3`) and `43/43` Group 6 PASS (`100%`).

## 2. Source Issues

- `VIRC-ISS-0162`

## 3. Source Plans

- `VIRC-PLN-0141`

## 4. Implementation Summary

- Added cross-function `MCOperandKind.Symbol` branch encoding, verification, relaxation skip, and assembly printing for `ARM64_B` and `X86_64_JMP`.
- Split ARM64 epilogue into `lir_to_mc_emit_arm64_epilogue_body` + `ret` and implemented sibling `LirOp.TailCall` (`src1.imm == 1`, `aux == callee_sid`) lowering on both ARM64 (`b _callee`) and x86-64 (`jmp callee`, SysV and Win64 ABIs).
- Extended `opt_backend_run_tco` (`compiler/src/backend/opt_backend.vri`) with sibling/mutual TCO guarded by: direct internal Vir callee (rejects indirect calls, foreign FFI via `ffi_import_find`, `rt_*`/`___vir_*`/`__vir_*`/`main`), register-only args (`<= 8` ARM64, `<= 6` SysV x86-64, `<= 4` Win64), no cleanup, and no `MIR_INTR_LOAD_ADDR` stack escapes; plus multi-hop `Mov` copy-chain tracking and exact `Ret` operand verification.
- Generalized `compiler/src/ir/mir/opt/recursion_reduce.vri` to eliminate associative integer self-recursion (`Add`, `Mul`, `Xor`, `Or`) with `CmpLe`/`CmpLt`/`CmpEq` against any integer threshold and any positive step `n - step`.
- Bumped `virc` to `2026.2.84` and registered `tests/strict_v2/tail_call_mutual_and_tre_e2e.vri` in `./run_tests.sh` Group 6.

## 5. Changes by Component

- `compiler/src/backend/mc_encoder_arm64/inst.vri`, `compiler/src/backend/mc_encoder_arm64/relax.vri`, `compiler/src/ir/mc/mc_printer/inst_arm64.vri`
- `compiler/src/backend/mc_encoder_x86_64.vri`, `compiler/src/ir/mc/mc_printer/inst_x86.vri`, `compiler/src/ir/mc/mc_verify.vri`
- `compiler/src/backend/opt_backend.vri`, `compiler/src/lower/lir_to_mc/arm64/helpers.vri`, `compiler/src/lower/lir_to_mc/arm64.vri`, `compiler/src/lower/lir_to_mc/x86_64.vri`
- `compiler/src/ir/mir/opt/recursion_reduce.vri`
- `compiler/src/main/driver/config.vri`, `tests/strict_v2/tail_call_mutual_and_tre_e2e.vri`, `run_tests.sh`

## 6. Deviations from Plan

- Also updated `compiler/src/backend/mc_encoder_arm64/relax.vri` so cross-function symbol `ARM64_B` instructions bypass local intra-function label relaxation.

## 7. Verification

| Check | Result | Evidence |
|---|---|---|
| 3-stage bit-exact self-host bootstrap (`-O2 -j 4`) | **PASS** | `S2 == S3` SHA-256 `1627bc50b7561c4064b658aeadf1cb07442475384404cca80433678ad53e2ed7` (`virc 2026.2.84`, `-179,872` bytes self-host code size) |
| `tests/strict_v2/tail_call_mutual_and_tre_e2e.vri` (`-O1`, `-O2`, `-O3`) | **PASS** | `is_even(2_000_000)`, `is_odd(2_000_001)`, 3-way `fsm_a(1_500_000)`, `wrapper_multihop`, `fact(20)`, `sum_step(100_000)`, `xor_rec(100_000)`, `local_addr_no_sibling_tco` all PASS in `O(1)` stack |
| ARM64 `-O2 -S` disassembly (`macos-arm64`) | **PASS** | `b _is_odd` (1), `b _is_even` (1), `b _fsm_b` (1); `0` recursive `bl` in `_fact`, `_sum_step`, `_xor_rec` |
| x86-64 `-O2 -S` disassembly (`linux-x86_64`) | **PASS** | `jmp is_odd` (1), `jmp is_even` (1); `0` recursive `call` in `fact` |
| `./run_tests.sh 6` (Functions, Recursion, TCO suite) | **PASS** | **`43/43 PASS` (`100%`)**, including `LIR Tail-Call Optimization contract and stack boundaries` and `PARAMEDGE-001..006` |

## 8. Acceptance Criteria

- [x] `ARM64_B` and `X86_64_JMP` support `MCOperandKind.Symbol` in MC encoding, verification, relaxation, and assembly printing.
- [x] `opt_backend_run_tco` optimizes self-recursion and safe direct sibling/mutual tail calls plus multi-hop `Mov` copy chains.
- [x] `mir_opt_recursion_reduce` generalizes to `+`, `*`, `xor`, `or`, arbitrary base threshold (`<=`, `<`, `==`), and constant step `n - s`.
- [x] `-O2 -S` disassembly verified on `macos-arm64` and `linux-x86_64`.
- [x] Registered E2E test passes under `./run_tests.sh 6` (`43/43 PASS`).

## 9. Known Limitations

- Indirect function-pointer tail calls (`CallIndirect`), foreign FFI tail calls, and sibling tail calls with stack-passed arguments (`> max_reg_args`) remain non-TCO.
- x86-64 sibling tail-call emission was verified via cross-compilation and `-O2 -S` disassembly; live x86-64 runtime execution is covered under `VIRC-ISS-0161`.

## 10. Remaining Work

- None for `VIRC-ISS-0162`.

## 11. Conclusion

`READY_FOR_CLOSE`

## 12. Related Papers

- `VIRC-ISS-0162`
- `VIRC-PLN-0141`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-16 | Generated and accepted `VIRC-RPT-0170` (`READY_FOR_CLOSE`, `virc 2026.2.84`). |
