---
id: "VIRC-ISS-0176"
type: "ISSUE"
domain: "VIRC"
title: "ARM64 mc_verify unresolved symbol in parallel workers on SQL HTML allocator tests and pass_architecture_check SIGTRAP"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "main/driver/pipeline"
  - "ir/mc/mc_verify"
  - "lower/lir_to_mc"
related:
  issues: []
  plans:
    - "VIRC-PLN-0155"
  reports:
    - "VIRC-RPT-0185"
supersedes: null
superseded_by: null
tags:
  - "arm64"
  - "mc_verify"
  - "parallel"
  - "sigtrap"
  - "regression"
---

# VIRC-ISS-0176 — ARM64 mc_verify unresolved symbol in parallel workers on SQL HTML allocator tests and pass_architecture_check SIGTRAP

## 1. Summary

On `macos-arm64` (`virc 2026.2.95`), compiling multi-module stdlib programs in Group 12 (`sql_*`, `sqlite_*`, `html_*` — 12 tests) and Group 27 (`allocator_realloc_growth_e2e.vri`) fails during ARM64 streaming MC verification with:
- `mc_verify: error: missing or invalid symbol operand in instruction`
- `virc: linker error: unresolved direct function call`
- `virc: error: MCInst verification failed` (and `virc: worker 1 exited with wait4 status=256` under `-j 4`).

Additionally, in Group 3 on both `macos-arm64` and `linux-arm64`, the compiled `pass_architecture_check` binary crashes with `Trace/BPT trap: 5` (`SIGTRAP`), and `tests/strict_v2/mold_packed_e2e.vri` (Group 16) + `tests/strict_v2/test_map_statement_in_body_e2e.vri` (Group 20) print raw pointer addresses (`481036369936`) instead of values/strings.

## 2. Context

Discovered during the full 33-group test sweep on `macos-arm64` (`virc 2026.2.95`). Even with `-j 1`, `sql_value_e2e.vri` and `allocator_realloc_growth_e2e.vri` fail deterministically inside `mc_verify` on streaming ARM64 compilation — confirming a real ARM64 lowering/verification regression unrelated to operator precedence `v3.11.0`.

## 3. Expected Behavior

- All SQL, SQLite, HTML, and `allocator_realloc_growth_e2e.vri` tests compile cleanly with zero `mc_verify` unresolved-symbol errors under both `-j 1` and `-j 4` across `-O0..-O3`.
- `pass_architecture_check` executes cleanly without `SIGTRAP`.
- `mold_packed_e2e.vri` and `test_map_statement_in_body_e2e.vri` print their expected scalar/string outputs.

## 4. Actual Behavior

- Group 12 (12 compile failures): `sql_value_e2e`, `sql_parser_e2e`, `sql_builder_e2e`, `sql_security_e2e`, `sql_growth_e2e`, `sql_namespace_e2e`, `sqlite_engine_e2e`, `edges`, `html_processing_e2e`, `html_dom_api_e2e`, `html_growth_e2e`, `html_entities_corpus_e2e`.
- Group 27: `tests/strict_v2/allocator_realloc_growth_e2e.vri` fails at `stream func 1 : vir.rt.alloc.to_i8` with `mc_verify: error: missing or invalid symbol operand in instruction`.
- Group 3: `run_tests.sh: line 1134: Trace/BPT trap: 5 "$pass_chk"`.
- Group 16 & 20: `mold_packed_e2e.vri` prints `481036369936` instead of `8`; `test_map_statement_in_body_e2e.vri` prints `481036370184` / `481036370328` instead of `0:a` / `1:b`.

## 5. Reproduction

```sh
./bin/virc -j 1 tests/strict_v2/sql_value_e2e.vri -o /tmp/t_sql
./bin/virc -j 1 tests/strict_v2/allocator_realloc_growth_e2e.vri -o /tmp/t_realloc
./run_tests.sh 3
```

## 6. Evidence

- `CONFIRMED` (`virc 2026.2.95 -j 1`, `macos-arm64`):
  - `allocator_realloc_growth_e2e.vri`: fails on `stream func 1 : vir.rt.alloc.to_i8` with `mc_verify: error: missing or invalid symbol operand in instruction`.
  - `sql_value_e2e.vri`: fails on `stream func 500 : str.unicode.is_supplementary` with `mc_verify: error: missing or invalid symbol operand in instruction`.
- `OBSERVED` (`macos-arm64` & `linux-arm64` full logs): `./run_tests.sh: line 1134: Trace/BPT trap: 5 "$pass_chk"`.

## 7. Scope

### Affected
- `compiler/src/main/driver/pipeline/step_parallel.vri` / `step_parallel_worklist.vri` (streaming ARM64 symbol registration / `mc_verify` for isolated module methods and foreign/helper calls).
- `compiler/src/lower/lir_to_mc/arm64/` (`peephole.vri` or `intrinsics_core.vri` if an instruction dropped/corrupted a symbol operand or emitted `brk` / trap).
- `mold_packed_e2e.vri` and `test_map_statement_in_body_e2e.vri` codegen/printing.

### Not affected
- Self-host bootstrap (`compiler/src/entry.vri`) and Groups 2, 6, 7, 8, 9, 14, 15, 17, 19, 21–25, 30, 31.

## 8. Impact

Blocks compilation of SQL/SQLite/HTML stdlib consumers and `allocator_realloc_growth_e2e.vri` on ARM64, and crashes the architecture-hygiene checker binary (`SIGTRAP`).

## 9. Preliminary Analysis

- `HYPOTHESIS`: Because `allocator_realloc_growth_e2e.vri` fails on the very first streamed function (`vir.rt.alloc.to_i8`) at `-O0` / `-j 1`, a recent change to `step_parallel_worklist.vri`, `mc_verify.vri`, or `peephole.vri` (such as `ARM64_MOVZ` or `BL` symbol preservation) is leaving a `BL`/`ADRP` instruction with an unregistered or cleared symbol operand.

## 10. Acceptance Criteria

- [x] `allocator_realloc_growth_e2e.vri` and all 12 SQL/SQLite/HTML tests compile and pass under both `-j 1` and `-j 4` across `-O0..-O3`.
- [x] `pass_architecture_check` runs without `SIGTRAP` in Group 3.
- [x] `mold_packed_e2e.vri` and `test_map_statement_in_body_e2e.vri` match expected stdout.
- [x] 3-stage self-host bootstrap remains bit-exact.

## 11. Related Papers

### Issues
- None linked yet.

### Plans
- `VIRC-PLN-0155` — Implementation plan (`COMPLETED`).

### Reports
- `VIRC-RPT-0185` — Verification report (`ACCEPTED`, `READY_FOR_CLOSE`).

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Opened `VIRC-ISS-0176` from full `macos-arm64` test sweep on `virc 2026.2.95` (`mc_verify` unresolved symbol on SQL/HTML/realloc, `pass_chk` `SIGTRAP`, `mold_packed`/`map` output mismatches). |
| 2026-12-21 | Linked VIRC-PLN-0155 |
| 2026-12-21 | Linked VIRC-RPT-0185 |
