---
id: "VIRC-PLN-0153"
type: "PLAN"
domain: "VIRC"
title: "Fix sibling TCO lir_is_pure_return_block check for void call followed by explicit return value"
status: "COMPLETED"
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
  plans: []
  reports:
    - "VIRC-RPT-0183"
supersedes: null
superseded_by: null
tags:
  - "tco"
  - "regression"
  - "backend"
---

# VIRC-PLN-0153 — Fix sibling TCO lir_is_pure_return_block check for void call followed by explicit return value

## 1. Objective

Fix the sibling TCO return-value validation defect in `compiler/src/backend/opt_backend.vri` so a void or discarded call followed by an explicit return value (`print_ln(...); out 0`, `discardedCall(); out 42`, or a jump to a return block returning a constant/different VReg) is never miscompiled into a tail call.

## 2. Source Issues

- `VIRC-ISS-0174` — Sibling TCO `lir_is_pure_return_block` miscompiles void call followed by `out 0` returning callee register.
- `VIRC-RPT-0183` — Verification report (`READY_FOR_CLOSE`).

## 3. Scope

### In Scope
- `compiler/src/backend/opt_backend.vri`: add `opt_tco_ret_matches(rs1, cur_vr)` and depth-bounded recursive `lir_is_pure_return_block_d`, fixing all 3 `LirOp.Ret` / `LirOp.Jmp` validation sites (`lir_is_pure_return_block` lines 360–388 and Pattern B line 571–582).
- `compiler/src/main/driver/config.vri`: bump compiler version to `2026.2.96`.
- `tests/strict_v2/tco_void_call_explicit_ret_e2e.vri` + `run_tests.sh` Group 6 registration.

### Out of Scope
- `tests/test_q80_codegen_contract.sh` regex update (separate test harness check).

## 4. Current Architecture

Both `lir_is_pure_return_block` (line 362) and Pattern B (line 573) check `if (rs1 as i64) > 4096 & cur_vr >= 0`, skipping return-operand validation whenever `cur_vr < 0` (void or dead-result call). Furthermore, `lir_is_pure_return_block` follows `LirOp.Jmp` via `lir_block_has_ret(b_tgt)`, which ignores whether `b_tgt` performs extra instructions or returns a constant/different VReg.

## 5. Proposed Architecture

1. Add `opt_tco_ret_matches(rs1: i64, cur_vr: i64) -> int` returning `1` iff `rs1` is absent/`None` OR (`cur_vr >= 0` and `rs1` is a VReg equal to `cur_vr`).
2. Use `opt_tco_ret_matches` in both `lir_is_pure_return_block_d` and Pattern B inline `LirOp.Ret`.
3. Replace `lir_block_has_ret(b_tgt)` in `lir_is_pure_return_block_d` with `lir_is_pure_return_block_d(blocks, b_tgt, cur_vr, depth + 1)` (guarded by `depth < 4`).

## 6. Design Decisions

- Keeping valid `out helper(x)` sibling TCO and valid void-tail-call `helper()` (ending in `Ret(None)`) intact while rejecting every explicit-value return after a void/discarded call (`print_ln(...); out 0`).

## 7. Implementation Plan

1. Update `compiler/src/backend/opt_backend.vri` with `opt_tco_ret_matches` and `lir_is_pure_return_block_d`.
2. Bump `compiler/src/main/driver/config.vri` to `2026.2.96`.
3. Add `tests/strict_v2/tco_void_call_explicit_ret_e2e.vri` to Group 6.
4. Run 3-stage bit-exact self-host bootstrap, verify all 14 previously failing tests (Groups 1, 3, 10, 11, 12, 18, 29), and run `./run_tests.sh 1`, `./run_tests.sh 6`, `./run_tests.sh 10`.

## 8. Compatibility

100% backward-compatible; restores exact language semantics for `out 0` and all explicit returns after void/discarded calls.

## 9. Migration

None required.

## 10. Validation Plan

- 3-stage bit-exact bootstrap (`cmp -s ./bin/virc_s2 ./bin/virc_s3`).
- `./run_tests.sh 1` (`65/65 PASS`), `./run_tests.sh 6` (`51/51 PASS`), `./run_tests.sh 10` (`63/63 PASS`).
- Direct verification of `net_socket_address_e2e`, `enum_constructor_for_case_out_e2e`, `generic_receiver_multi_param_e2e`, `generic_receiver_nested_e2e`, `fs_string_bridge_e2e`, `stdio_cli_e2e`, `stdin_string_bridge_e2e`, `test_kw_valid` all returning exit code `0`.

## 11. Risks

Low: tightening TCO legality can never introduce miscompilation; we verify `tail_call_mutual_and_tre_e2e.vri` and `fib_tre_shrinkwrap_nothrow_e2e.vri` still pass in Group 6.

## 12. Rollback Strategy

Revert the single commit for `VIRC-ISS-0174`.

## 13. Exit Criteria

- All 3 acceptance criteria in `VIRC-ISS-0174` verified and checked.
- 3-stage bit-exact bootstrap passes on `virc 2026.2.96`.
- `VIRC-RPT-0183` accepted, `VIRC-ISS-0174` closed, VPS validated, 1 dedicated local commit created.

## 14. Related Papers

- `VIRC-ISS-0174` — Sibling TCO `lir_is_pure_return_block` miscompiles void call followed by `out 0` returning callee register.
- `VIRC-RPT-0183` — Verification report (`READY_FOR_CLOSE`).

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Initial plan approved for `VIRC-ISS-0174`. |
| 2026-12-21 | Completed and verified in `VIRC-RPT-0183` (`virc 2026.2.96`). |
| 2026-12-21 | Linked VIRC-RPT-0183 |
