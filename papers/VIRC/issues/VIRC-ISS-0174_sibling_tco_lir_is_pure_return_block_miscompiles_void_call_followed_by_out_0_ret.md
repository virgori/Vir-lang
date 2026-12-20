---
id: "VIRC-ISS-0174"
type: "ISSUE"
domain: "VIRC"
title: "Sibling TCO lir_is_pure_return_block miscompiles void call followed by out 0 returning callee register"
status: "CLOSED"
severity: "S1"
priority: "P0"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "backend/opt_backend"
  - "opt/tco"
related:
  issues: []
  plans:
    - "VIRC-PLN-0153"
  reports:
    - "VIRC-RPT-0183"
supersedes: null
superseded_by: null
tags:
  - "tco"
  - "regression"
  - "codegen"
  - "backend"
---

# VIRC-ISS-0174 — Sibling TCO lir_is_pure_return_block miscompiles void call followed by out 0 returning callee register

## 1. Summary

In `compiler/src/backend/opt_backend.vri:360-371`, `lir_is_pure_return_block` guards its `LirOp.Ret` return-operand validation with `if (rs1 as i64) > 4096 & cur_vr >= 0`. When a call produces no used destination VReg (`call_dst_vreg < 0`, e.g., void `print_ln(...)` / `println(...)` or a discarded call whose result was removed by DCE) and is immediately followed by `out 0` (`Ret(Imm(0))`), `cur_vr < 0` bypasses the `Ret` operand check completely. Sibling TCO then converts `print_ln(...); out 0` into a tail branch `b _print_ln`, causing `main` to return whatever value the callee leaves in `x0`/`rax` (e.g., `sys_write("\n") == 1` or an object pointer's low byte `40`, `88`, `240`) instead of `0`.

## 2. Context

Discovered during the 4-target full regression sweep (`macos-arm64`, `linux-arm64`, `linux-x86_64`, `windows-x86_64`) on `virc 2026.2.95`. This is a **real backend regression** introduced when sibling TCO (`VIRC-ISS-0162`) was enabled; it is completely unrelated to the `v3.11.0` operator precedence update (Group 30 passed `54/54`).

## 3. Expected Behavior

`lir_is_pure_return_block` must only permit tail-calling a void/discarded call (`cur_vr < 0`) when the trailing `LirOp.Ret` returns `None` (`LirOperandType.None` or `rs1 == 0`). If `Ret` returns any explicit value (including `Imm(0)` or any `VReg`), sibling TCO must reject the site so the caller materializes the explicit return value before returning.

## 4. Actual Behavior

14+ registered tests across Groups 1, 3, 10, 11, 12, 18, and 29 produce the exact expected stdout but fail with non-zero process exit codes (`1`, `40`, `88`, `240`):
- Group 1: `tests/vri/test_48.vri` (`exit 1`), `test_add.vri` (`exit 1`), `test_add_rt.vri` (`exit 1`), `test_add_rt2.vri` (`exit 1`)
- Group 3: `tests/strict_v2/net_socket_address_e2e.vri` (`exit 1`)
- Group 10: `tests/vri/test_mod_rt.vri` (`exit 1`), `test_modulo_kw.vri` (`exit 1`), `test_modulo_op.vri` (`exit 1`)
- Group 11: `tests/strict_v2/enum_constructor_for_case_out_e2e.vri` (`exit 240`), `generic_receiver_multi_param_e2e.vri` (`exit 40`), `generic_receiver_nested_e2e.vri` (`exit 88`)
- Group 12: `tests/strict_v2/fs_string_bridge_e2e.vri` (`exit 1`)
- Group 18: `tests/strict_v2/stdio_cli_e2e.vri` (`exit 1`), `stdin_string_bridge_e2e.vri` (`exit 1`)
- Group 29: `tests/test_kw_valid.vri` (`exit 1`)

## 5. Reproduction

```sh
./bin/virc tests/vri/test_48.vri -o /tmp/t48 && /tmp/t48; echo "EXIT=$?"
# Prints "0" (correct) but exits with EXIT=1 instead of EXIT=0.
```

## 6. Evidence

- `CONFIRMED` (`compiler/src/backend/opt_backend.vri:360-371`):
  ```vir
  eif op == (LirOp.Ret as i64) do
      let rs1 = lir_instr_src1(ins)
      if (rs1 as i64) > 4096 & cur_vr >= 0 do
          ...
      end
      ends_in_ret = 1
  ```
  When `cur_vr < 0`, `rs1` (`Imm(0)`) is never inspected, and `lir_is_pure_return_block` returns `1`.
- `OBSERVED` (`virc 2026.2.95`, `macos-arm64` full test run): All 14 listed tests print their exact expected output and terminate with exit code `1`/`40`/`88`/`240`.

## 7. Scope

### Affected
- `compiler/src/backend/opt_backend.vri` (`lir_is_pure_return_block`, and check any sibling callers).
- All native targets (`macos-arm64`, `linux-arm64`, `linux-x86_64`, `windows-x86_64`, `linux-riscv64`).

### Not affected
- Self-recursive TCO and value-forwarding sibling TCO (`out foo(x)` where `cur_vr >= 0` and `Ret(cur_vr)`).

## 8. Impact

Silent wrong return values and non-zero exit codes in any Vir function that ends with a void or discarded call followed by `out <const>` / `out <other_var>`.

## 9. Preliminary Analysis

- `CONFIRMED`: In `lir_is_pure_return_block`, when `(rs1 as i64) > 4096`, check `rt = lir_opnd_type(rs1 as LirOperand)`: if `cur_vr < 0` and `rt != LirOperandType.None`, immediately `out 0`. Also verify `cur_vr >= 0` with `rt == LirOperandType.None` (should likewise reject if return value is ignored? No, void return ignores callee return register safely, whereas non-void return `Imm`/`VReg != cur_vr` MUST reject).

## 10. Acceptance Criteria

- [x] `lir_is_pure_return_block` rejects sibling TCO whenever `LirOp.Ret` carries a non-`None` operand while `cur_vr < 0` (or carries an operand not equal to `cur_vr`).
- [x] All 14 affected tests across Groups 1, 3, 10, 11, 12, 18, and 29 return exit code `0` and pass on `macos-arm64`.
- [x] Regression test covering `voidCall(); out 0`, `discardedCall(); out 42`, and valid `out helper(x)` sibling TCO passes across `-O0..-O3`, and 3-stage self-host bootstrap stays bit-exact.

## 11. Related Papers

### Issues
- None linked yet (originated after `VIRC-ISS-0162` sibling TCO).

### Plans
- `VIRC-PLN-0153` — Implementation plan for `VIRC-ISS-0174`.

### Reports
- `VIRC-RPT-0183` — Verification report (`ACCEPTED`, `READY_FOR_CLOSE`).

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Opened `VIRC-ISS-0174` from 4-target full test sweep on `virc 2026.2.95` with exact root cause at `compiler/src/backend/opt_backend.vri:360-371`. |
| 2026-12-21 | Linked VIRC-PLN-0153 |
| 2026-12-21 | Linked VIRC-RPT-0183 |
