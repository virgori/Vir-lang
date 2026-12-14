---
id: "VIRC-RPT-0120"
type: "REPORT"
domain: "VIRC"
title: "Break and skip outside loop E4004 CFA verification"
status: "ACCEPTED"
created: "2026-11-28"
updated: "2026-11-28"
owners:
  - "compiler"
components:
  - "semantic-cfa"
  - "control-flow"
  - "compiler-tests"
related:
  issues:
    - "VIRC-ISS-0103"
  plans:
    - "VIRC-PLN-0100"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "conformance"
  - "break"
  - "skip"
  - "e4004"
---

# VIRC-RPT-0120 — Break and skip outside loop E4004 CFA verification

## 1. Executive Summary

Verified that `bin/virc 2026.2.38` (`compiler/src/semantic/sem_pass7_cfa.vri:88-93`) rejects `break` and `skip` outside loops with diagnostic `E4004` (`Loop control statement 'break' or 'skip' outside loop body`), exits nonzero, and emits zero artifacts at both `-O0` and `-O3`. Registered three additional negative regressions (`CONTROL-EDGE-023..025`) covering post-loop `break`/`skip` and cross-function `break` called from a loop. `./run_tests.sh 9` passed `85/85` (`100% PASS`).

## 2. Source Issues

- `VIRC-ISS-0103`

## 3. Source Plans

- `VIRC-PLN-0100`

## 4. Implementation Summary

- Confirmed `compiler/src/semantic/sem_pass7_cfa.vri:88-93` traverses `FuncDef` starting at `body_idx` with `loop_depth = 0`, reaching the `E4004` guards for `AstType.BreakStmt` and `AstType.ContinueStmt`. No compiler source modification or compiler version bump was needed (fix already present in `bin/virc 2026.2.38`).
- Added three negative regression fixtures in `tests/control_precedence/` and registered them in `tests/control_precedence/control.tsv`:
  - `CONTROL-EDGE-023`: `control_break_after_loop_rejected.vri`
  - `CONTROL-EDGE-024`: `control_skip_after_loop_rejected.vri`
  - `CONTROL-EDGE-025`: `control_break_in_called_func_rejected.vri`

## 5. Changes by Component

- `tests/control_precedence/control_break_after_loop_rejected.vri`: negative test for `break` after `when ... loop` ends.
- `tests/control_precedence/control_skip_after_loop_rejected.vri`: negative test for `skip` after `for ... in` loop ends.
- `tests/control_precedence/control_break_in_called_func_rejected.vri`: negative test for `break` inside a helper function called from inside a loop.
- `tests/control_precedence/control.tsv`: registered `CONTROL-EDGE-023`, `CONTROL-EDGE-024`, `CONTROL-EDGE-025` (`compile_fail`, `diagnostic contains E4004`, `-O0,-O3`).

## 6. Deviations from Plan

None.

## 7. Verification

- Command: `./run_tests.sh 9` on `macos-arm64` with `bin/virc 2026.2.38`.
- Result: **85/85 PASS** (`100% PASS`, exit `0`), including all 25 rows of `tests/control_precedence/control.tsv` at both `-O0` and `-O3` (`CONTROL-EDGE-013`, `014`, `023`, `024`, `025` rejected with `E4004` and zero generated artifact; all positive nested-loop fixtures passed).
- Direct `--check` JSON verification confirmed `phase: "ControlFlow"`, `code: "E4004"`, exact offending source line (`start_line: 2` for bare `break`, `start_line: 3` for `skip` inside `if`), and `exitCode: 1`.
- Note: `VIRC-ISS-0104` (multiline `if`/`eif` missing-condition diagnostics) is verified and tracked separately under `VIRC-PLN-0101`.

## 8. Acceptance Criteria

- [x] `CONTROL-EDGE-013` and `CONTROL-EDGE-014` rejected with `E4004`, zero artifact at `-O0` and `-O3` on `macos-arm64`.
- [x] Diagnostic points to the offending `break`/`skip` statement with `ControlFlow` / `E4004` classification.
- [x] Added post-loop `break`/`skip` (`CONTROL-EDGE-023`, `024`) and cross-function `break` (`CONTROL-EDGE-025`) regressions.
- [x] All positive nested-loop fixtures continue to PASS (`85/85 PASS` in Group 9).
- [x] Independent `VIRC-ISS-0104` kept separate.

## 9. Known Limitations

- Verified natively on `macos-arm64`; semantic pass 7 CFA is target-independent.

## 10. Remaining Work

None for `VIRC-ISS-0103`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0103`, `VIRC-PLN-0100`, `VIRC-ISS-0104`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-28 | Verified `E4004` enforcement and registered `CONTROL-EDGE-023..025`; `./run_tests.sh 9` 85/85 PASS; `READY_FOR_CLOSE`. |
