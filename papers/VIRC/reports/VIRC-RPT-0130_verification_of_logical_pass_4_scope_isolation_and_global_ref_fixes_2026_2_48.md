---
id: "VIRC-RPT-0130"
type: "REPORT"
domain: "VIRC"
title: "Verification of Logical &, Pass 4 Scope Isolation, and Global Ref Fixes (2026.2.48)"
status: "ACCEPTED"
created: "2026-12-02"
updated: "2026-12-02"
owners:
  - "compiler"
components:
  - "parser"
  - "semantic"
  - "ast-to-mir"
  - "lowering"
related:
  issues:
    - "VIRC-ISS-0125"
    - "VIRC-ISS-0126"
    - "VIRC-ISS-0127"
  plans:
    - "VIRC-PLN-0110"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "short-circuit"
  - "scope"
  - "globals"
  - "ref"
  - "self-host"
---

# VIRC-RPT-0130 — Verification of Logical &, Pass 4 Scope Isolation, and Global Ref Fixes (2026.2.48)

## 1. Executive Summary

Compiler version **`2026.2.48 (self-hosted)`** fixes `VIRC-ISS-0125`, `VIRC-ISS-0126`, and `VIRC-ISS-0127`, passes a clean 3-stage bit-exact `Stage-2 === Stage-3` fixpoint, passes `121/121` native LSP checks, and adds both positive regression and negative tests for every issue registered in `./run_tests.sh`.

## 2. Source Issues

- `VIRC-ISS-0125`
- `VIRC-ISS-0126`
- `VIRC-ISS-0127`

## 3. Source Plans

- `VIRC-PLN-0110`

## 4. Implementation Summary

1. **`VIRC-ISS-0125` (Logical `&` short-circuit):** Mapped `TokType.BitAnd` to `OpType.Land` in `compiler/src/frontend/parser/expr/pratt.vri`, updated `OpType.Land` type inference in `compiler/src/semantic/infer/expr.vri` and `compiler/src/semantic/typecheck/inference.vri`, and lowered pure integer-like `int & int` masks back to `OpType.AndOp` in `compiler/src/semantic/typecheck/walk_expr.vri` so boolean `&` short-circuits cleanly via `expr_ops.vri` while bitwise `and`/`or` remain eager and legacy integer bitmasks stay intact.
2. **`VIRC-ISS-0126` (Pass 4 scope isolation):** Stopped `pass4_update_symbol_type`, `pass4_update_func_return`, and `pass4_update_func_ast` in `compiler/src/semantic/types/walk.vri` from climbing into global scope (`curr == 0`) when invoked inside a function or block scope (`scopes.current_id > 0`).
3. **`VIRC-ISS-0127` (Global `ref`/`out` lowering):** Updated `lower_call_with_ref_support_ast` in `compiler/src/lower/ast_to_mir/calls.vri` to load module-level globals via `global_slot_lookup` + `MIR_INTR_GLOBAL_LOAD` before `ref` calls and persist updated values back via `MIR_INTR_GLOBAL_STORE` during post-call writeback.

## 5. Changes by Component

### `compiler/src/frontend/parser/expr/pratt.vri`, `compiler/src/semantic/infer/expr.vri`, `compiler/src/semantic/typecheck/{inference,walk_expr}.vri`

- change: Parse `&` as `OpType.Land`; keep boolean `&` as short-circuiting `OpType.Land` and lower integer-only `int & int` masks to `OpType.AndOp`.
- reason: Fix eager RHS evaluation on guarded boolean `&` checks (`VIRC-ISS-0125`).
- impact: Guarded `if`/`when`/value expressions with `&` short-circuit cleanly; Group 10 `63/63 PASS`.

### `compiler/src/semantic/types/walk.vri`

- change: Restrict global symbol/return/ast updates in Pass 4 strictly to top-level scope (`curr == 0`); never climb to `curr == 0` from nested scopes.
- reason: Prevent function parameters and locals (`buffer`, `slice`, etc.) from overwriting global namespace symbols across modules (`VIRC-ISS-0126`).
- impact: Cross-module `include http1.parser` + `include slice` + `include buffer` compiles with 0 errors while preserving lexical shadowing inside the declaring function.

### `compiler/src/lower/ast_to_mir/calls.vri`

- change: Load global slots via `MIR_INTR_GLOBAL_LOAD` for `ref` argument staging and write back via `MIR_INTR_GLOBAL_STORE` after calls.
- reason: Prevent uninitialized stack slot dereference (`SIGBUS`, exit 138) and lost mutations on global `Vec`/entity/scalar variables (`VIRC-ISS-0127`).
- impact: Global `Vec` growth/realloc, multi-field global entities, and global `out` parameters execute cleanly; Group 14 `112/112 PASS`.

## 6. Deviations from Plan

No material deviations from the approved plan.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| 3-stage bit-exact fixpoint (`2026.2.48`) | PASS | `Stage-2 === Stage-3` `RAW SHA-256 = b4fd1b336c52bff8e6bb301cedf97e252f781c73c4b41f298c3985e7c1840f8c`, `__TEXT,__text SHA-256 = 6c8bfd711e01814db4e2d0e1f05906c4daaea2df11b4023b4d9f388413f12336` (`6,502,476` B code, `378.08 MiB` peak `-O1`) |
| `tests/strict_v2/logical_and_short_circuit_e2e.vri` (`VIRC-ISS-0125` pos) | PASS | `SURVIVED`, `LOOP_OK`, `AND_SC_0`, `OR_SC_0`, `VAL_SC_0`, `NEST_SC_0`, `BIT_EAGER_1`, `BIT_VAL_8` |
| `tests/strict_v2/logical_and_invalid_operand_rejected.vri` (`VIRC-ISS-0125` neg) | PASS-REJECT | Rejected with `E3001` |
| `tests/strict_v2/param_no_shadow_global_namespace_e2e.vri` (`VIRC-ISS-0126` pos) | PASS | Includes `http1.parser`, `buffer`, `slice`; outputs `65`, `99`, `42` |
| `tests/strict_v2/param_shadow_inside_own_func_rejected.vri` (`VIRC-ISS-0126` neg) | PASS-REJECT | Rejected with `E3021` inside declaring function |
| `tests/strict_v2/global_entity_vec_ref_e2e.vri` (`VIRC-ISS-0127` pos) | PASS | Global `Vec` realloc (50 pushes), global multi-field `entity` ref, global `out` -> `GVEC_OK`, `1225`, `30`, `77` |
| `tests/strict_v2/global_immutable_ref_rejected.vri` (`VIRC-ISS-0127` neg) | PASS-REJECT | Rejected with `E3003` |
| `entry.vri --check`, `test_virc_version_policy.py`, `test_no_raw_struct_offsets.sh`, `test_arena_and_codegen_perf.sh` | PASS | `0 errors`, `0` raw offset violations / 380 files, `codegen=17ms` |
| `./bin/vir-lsp` rebuild + `./bin/vir-lsp-test` | PASS | `sha256: d25c343fd54b0ae63287e2d8d38ad624baf50e57d7804fb5419a4f23add93911`, **`121/121 PASS`** |

### Regression

- `./run_tests.sh 1`: **`64/64 PASS`** (100%)
- `./run_tests.sh 5`: `57/60` (both new tests PASS; 3 pre-existing unrelated `decl_group_*_comma_rejected` diagnostic wording failures)
- `./run_tests.sh 10`: **`63/63 PASS`** (100%)
- `./run_tests.sh 14`: **`112/112 PASS`** (100%)

### Conformance

All 6 new tests are registered in `run_tests.sh`, `sync_virc.py --check` and `bump_virc_version.py --check` pass, and promoted `./bin/virc 2026.2.48` & `./bin/vir-lsp` are ad-hoc codesigned.

## 8. Acceptance Criteria

- [x] `VIRC-ISS-0125`: Reproducers A & B pass (`SURVIVED`, `AND_SC_0`, `OR_SC_0`, `VAL_SC_0`), bitwise `and`/`or` remain eager, positive & negative tests registered and passing.
- [x] `VIRC-ISS-0126`: Minimal reproducer and cross-module `http1.parser` + `slice` + `buffer` pass with 0 errors; local shadowing inside declaring function still rejected (`E3021`); positive & negative tests registered and passing.
- [x] `VIRC-ISS-0127`: Global `Vec` growth/realloc, multi-field global `entity` ref, and global `out` pass without `SIGBUS`; immutable global `let` passed by `ref` rejected (`E3003`); positive & negative tests registered and passing.

## 9. Known Limitations

- Legacy `int & int` expressions remain supported as bitwise `AndOp` for backward compatibility with existing compiler/stdlib bitmask code; canonical bitwise code should use `and`.

## 10. Remaining Work

None within `VIRC-ISS-0125`, `VIRC-ISS-0126`, or `VIRC-ISS-0127`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0125`
- `VIRC-ISS-0126`
- `VIRC-ISS-0127`
- `VIRC-PLN-0110`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-02 | Verified and accepted `2026.2.48` fixes for `VIRC-ISS-0125`, `VIRC-ISS-0126`, and `VIRC-ISS-0127`. |
