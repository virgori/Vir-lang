---
id: "VIRC-RPT-0183"
type: "REPORT"
domain: "VIRC"
title: "Verification of VIRC-ISS-0174 sibling TCO void call explicit return fix"
status: "ACCEPTED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "backend/opt_backend"
  - "opt/tco"
related:
  issues:
    - "VIRC-ISS-0174"
  plans:
    - "VIRC-PLN-0153"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "tco"
  - "regression"
  - "backend"
---

# VIRC-RPT-0183 — Verification of VIRC-ISS-0174 sibling TCO void call explicit return fix

## 1. Executive Summary

`VIRC-ISS-0174` is fixed, verified on `virc 2026.2.96` with a 3-stage bit-exact self-host bootstrap (`8,822,220` bytes), and eliminates all 14+ non-zero exit-code miscompilations across Groups 1, 3, 6, 10, 11, 12, 18, and 29 while preserving valid sibling TCO (`out helper(x)`), mutual TCO, and recursive TRE.

## 2. Source Issues

- `VIRC-ISS-0174`

## 3. Source Plans

- `VIRC-PLN-0153`

## 4. Implementation Summary

Added `opt_tco_ret_matches(rs1, cur_vr)` and depth-bounded recursive `lir_is_pure_return_block_d` in `compiler/src/backend/opt_backend.vri`, rejecting sibling TCO whenever a void or discarded call (`cur_vr < 0`) is followed by an explicit non-`None` `LirOp.Ret` operand (such as `out 0` or `out 42`) or jumps to a return block whose `Ret` operand does not match `cur_vr`. Allowed normal-return `MIR_INTR_ERX` (`aux == 35`, `dst == None`) clears inside merge-return blocks so mutual/sibling TCO on non-throwing helpers remains active.

## 5. Changes by Component

### `compiler/src/backend/opt_backend.vri`

- change: Added `opt_tco_ret_matches`, replaced `lir_is_pure_return_block` with `lir_is_pure_return_block_d` (depth-bounded recursive jump verification allowing normal-return `erx=0` intrinsics), and updated Pattern B inline `LirOp.Ret` validation.
- reason: Previously `if (rs1 as i64) > 4096 & cur_vr >= 0` skipped validating `Ret(Imm(0))` whenever `cur_vr < 0`, and `lir_block_has_ret` ignored mismatched operands across `LirOp.Jmp`.
- impact: Void or discarded calls followed by explicit return values no longer tail-branch and leak the callee's `x0`/`rax` register as the caller's return value.

### `compiler/src/main/driver/config.vri`

- change: Bumped compiler version to `2026.2.96`.
- reason: Identify the fixed self-hosted compiler binary across 3-stage bootstrap and cross-target tests.
- impact: `virc --version` reports `2026.2.96`.

### `tests/strict_v2/tco_void_call_explicit_ret_e2e.vri` & `run_tests.sh`

- change: Added Group 6 regression test covering `voidCall(); out 0`, `discardedCall(); out 42`, `print_ln(...); out 0`, and valid sibling TCO `out helper(x)`.
- reason: Prevent future regressions in sibling TCO return-value validation.
- impact: Group 6 now executes `51/51` tests.

## 6. Deviations from Plan

- Minor refinement during implementation: `lir_is_pure_return_block_d` explicitly permits `MIR_INTR_ERX` (`aux == 35`, `dst == None`) normal-return clears in merge-return blocks so `tests/strict_v2/tail_call_mutual_and_tre_e2e.vri` keeps tail-call optimization without overflowing the stack.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| 3-stage self-host bootstrap (`virc 2026.2.96`) | PASS | `BIT_EXACT_BOOTSTRAP_OK` (`cmp -s virc_s2 virc_s3`, `8,822,220` bytes) |
| `./run_tests.sh 1` | PASS | `65/65 PASS` (up from `61/65`; `test_48`, `test_add`, `test_add_rt`, `test_add_rt2` all fixed) |
| `./run_tests.sh 6` | PASS | `51/51 PASS` (including `tco_void_call_explicit_ret_e2e`, `tail_call_mutual_and_tre_e2e`, `fib_tre_shrinkwrap_nothrow_e2e`) |
| `./run_tests.sh 10` | PASS | `63/63 PASS` (up from `60/63`; `test_mod_rt`, `test_modulo_kw`, `test_modulo_op` all fixed) |
| `./run_tests.sh 29` | PASS | `9/9 PASS` (up from `8/9`; `test_kw_valid` fixed) |
| Group 18 `stdio_cli_e2e` & `stdin_string_bridge_e2e` | PASS | Both pass under `./run_tests.sh 18` (`22/23 PASS`) |
| Direct `-O3` affected E2E suite | PASS | `net_socket_address_e2e`, `enum_constructor_for_case_out_e2e`, `generic_receiver_multi_param_e2e`, `generic_receiver_nested_e2e`, `fs_string_bridge_e2e` all exit `0` with expected stdout |
| `benchmarks/suite/vm/vm.vri` (`-O0`, `-O1`, `-O2`, `-O3`) | PASS | Outputs exact `1679159690` across all 4 optimization levels |

### Regression

No regressions introduced; all TCO/TRE and JumpTable benchmarks pass identically.

### Conformance

Restores exact Vir v2.0 return-value semantics when a function executes a void or discarded call before `out <expr>`.

## 8. Acceptance Criteria

- [x] `lir_is_pure_return_block` rejects sibling TCO whenever `LirOp.Ret` carries a non-`None` operand while `cur_vr < 0` (or carries an operand not equal to `cur_vr`).
- [x] All 14 affected tests across Groups 1, 3, 10, 11, 12, 18, and 29 return exit code `0` and pass on `macos-arm64`.
- [x] Regression test covering `voidCall(); out 0`, `discardedCall(); out 42`, and valid `out helper(x)` sibling TCO passes across `-O0..-O3`, and 3-stage self-host bootstrap stays bit-exact.

## 9. Known Limitations

- Remaining unrelated failures in other test groups are tracked separately in `VIRC-ISS-0175`, `VIRC-ISS-0176`, `VIRC-ISS-0177`, `VIRC-ISS-0178`, and `VIRC-ISS-0179`.

## 10. Remaining Work

None for `VIRC-ISS-0174`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0174` — Sibling TCO `lir_is_pure_return_block` miscompiles void call followed by `out 0` returning callee register.
- `VIRC-PLN-0153` — Fix sibling TCO `lir_is_pure_return_block` check for void call followed by explicit return value.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Initial verification report accepted (`READY_FOR_CLOSE`). |
