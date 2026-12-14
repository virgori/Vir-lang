---
id: "VIRC-RPT-0153"
type: "REPORT"
domain: "VIRC"
title: "Verification of memoized arena scan and indexed MIR function lookup in the compiler backend"
status: "ACCEPTED"
created: "2026-12-13"
updated: "2026-12-13"
owners:
  - "compiler"
components:
  - "lower/ast_to_mir"
  - "ir/mir/opt"
related:
  issues:
    - "VIRC-ISS-0148"
  plans:
    - "VIRC-PLN-0126"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "performance"
---

# VIRC-RPT-0153 — Verification of memoized arena scan and indexed MIR function lookup in the compiler backend

## 1. Executive Summary

Memoizing the loop auto-arena scan and indexing MIR functions by name cut a compiler self-compile from 91.5 s to 59.5 s (real time, sequential runs, one machine). Generated code is unchanged: Stage 1 (built by the previous compiler) and Stage 2 (built by Stage 1) are bit-identical. All targeted suites pass on promoted `virc 2026.2.67`.

## 2. Source Issues

- `VIRC-ISS-0148`

## 3. Source Plans

- `VIRC-PLN-0126`

## 4. Implementation Summary

See `VIRC-PLN-0126` §5. Compiler version bumped to `2026.2.67`.

## 5. Changes by Component

- `lower/ast_to_mir/context.vri`: memo globals; reset in `set_global_prog_ast`.
- `lower/ast_to_mir/expr.vri`: `arena_scan_memo_slot/get/put`; `scan_func_body_has_arena_alloc` consults and fills the memo.
- `ir/mir/opt/context.vri`: index globals; reset in `mir_opt_set_program`.
- `ir/mir/opt/inlining.vri`: `mir_find_name_slot`, `mir_program_index_build`, indexed `mir_program_find_func`.

## 6. Deviations from Plan

A borrow-checker error (E5001, "use of moved value") appeared because `mir_find_name_slot` first took `name` by value; the parameter was changed to `&string`.

## 7. Verification

| Check | Result |
|---|---|
| Self-check | 0 errors, 7 warnings (unchanged) |
| Stage 1 vs Stage 2 raw SHA-256 | identical, `3353cc2ee2c28b931668055429e80910e921da98cc73d656c59a238abb554a02` |
| Self-compile `-O2`, `2026.2.66` | real 91.53 s, user 89.01 s |
| Self-compile `-O2`, `2026.2.67` | real 59.48 s, user 56.96 s |
| `./run_tests.sh 30` / `10` / `9` | 54/54, 63/63, 91/91 PASS |
| `./bin/module-resolver-test` | 20/20 PASS |
| `./bin/vir-stdlib-check --validate-inventory --smoke` | 296/296 PASS |
| `./run_tests.sh lsp-completion`, `viron-web` | PASS |
| `sync_virc.py --check`, `vir-pass-check` | PASS |

Timings are single runs. The bit-identical check is the equivalence evidence: it compares the output of the old-logic and new-logic compilers on the whole compiler source.

## 8. Acceptance Criteria

- [x] Both hot paths memoized or indexed.
- [x] Output unchanged (Stage 1 == Stage 2).
- [x] Measured speedup.
- [x] Targeted suites pass.

## 9. Known Limitations

- Output equivalence was checked on the compiler's own source only, not on a broader corpus of programs. Other suites passing is supporting evidence, not proof.
- The profile covered only AST→MIR and early MIR passes. Register allocation, machine-code emission and link were not profiled, and the time after this change has not been profiled again.
- Heavy suites such as Group 3 were not run.

## 10. Remaining Work

Re-profile the whole pipeline on `2026.2.67`; examine regalloc and codegen, the remaining `include_module_link` closure, and `fat_str_eq` call volume.

## 11. Conclusion

`READY_FOR_CLOSE`.

## 12. Related Papers

- `VIRC-ISS-0148`
- `VIRC-PLN-0126`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-13 | Initial report accepted. |
