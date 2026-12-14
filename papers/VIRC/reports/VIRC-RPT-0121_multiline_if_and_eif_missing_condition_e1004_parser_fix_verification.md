---
id: "VIRC-RPT-0121"
type: "REPORT"
domain: "VIRC"
title: "Multiline if and eif missing condition E1004 parser fix verification"
status: "ACCEPTED"
created: "2026-11-28"
updated: "2026-11-28"
owners:
  - "compiler"
components:
  - "parser"
  - "diagnostics"
  - "compiler-tests"
related:
  issues:
    - "VIRC-ISS-0104"
  plans:
    - "VIRC-PLN-0101"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "eif"
  - "if"
  - "diagnostics"
  - "e1004"
  - "conformance"
---

# VIRC-RPT-0121 — Multiline if and eif missing condition E1004 parser fix verification

## 1. Executive Summary

Implemented the multiline `if`/`eif` missing-condition guard in `compiler/src/frontend/parser/stmt_control.vri`, synchronized `compiler/generated/virc.vri`, bumped the compiler version (`2026.2.39` allocated to `VIRC-ISS-0104`, promoted as `virc 2026.2.40` together with `VIRC-ISS-0119`), verified a bit-exact `Stage-2 === Stage-3` Mach-O `__TEXT` self-host fixpoint (`SHA-256: 2052317ddf8605053444a1e7506eebe4cd427f4a33da7a19d24064df03665a12`), and verified all four missing-condition fixtures (`CONTROL-EDGE-018`, `026`, `027`, `028`) and `./run_tests.sh 9` (`91/91 PASS`, `100% PASS`) on promoted `./bin/virc 2026.2.40`.

## 2. Source Issues

- `VIRC-ISS-0104`

## 3. Source Plans

- `VIRC-PLN-0101`

## 4. Implementation Summary

- Updated `parse_if_stmt` in `compiler/src/frontend/parser/stmt_control.vri` to normalize leading newlines via `p = skip_newlines(p)` after advancing past `if`/`eif` and immediately reject opener/clause tokens (`Do`, `Colon`, `Then`, `End`, `Else`, `Eif`, `Eof`) with `parse_error_code(p, 1004, ...)` (`expected expression, found keyword 'do'`) before calling `parse_expr`.
- Synchronized `compiler/generated/virc.vri` via `tools/sync_virc.py`, bumped `compiler/version.json` via `tools/bump_virc_version.py` (`2026.2.38` -> `2026.2.39` for `VIRC-ISS-0104`, then `2026.2.40` for `VIRC-ISS-0119`), unblocked and completed `Stage-1 -> Stage-2 -> Stage-3` self-host fixpoint bootstrap, and promoted `./bin/virc 2026.2.40`.
- Added and registered permanent regression fixtures `CONTROL-EDGE-026`, `CONTROL-EDGE-027`, and `CONTROL-EDGE-028` alongside `CONTROL-EDGE-018` in `tests/control_precedence/control.tsv`.

## 5. Changes by Component

### `compiler/src/frontend/parser/stmt_control.vri`

- change: Normalized leading newlines via `skip_newlines(p)` and added an immediate `E1004` guard for missing conditions preceding block openers (`do`, `:`, `then`, `end`, `else`, `eif`, `eof`) in `parse_if_stmt`.
- reason: Multiline `if\n do` and `eif\n do` previously passed a newline token into `parse_expr`, causing `do` to be misinterpreted as an undefined identifier (`E2001`) during semantic analysis instead of a parser syntax error (`E1004`).
- impact: All single-line and multiline missing `if`/`eif` conditions fail in the parser with `E1004` and zero `E2001`, leaving valid `if`/`eif`/`else` chains unaffected.

### `tests/control_precedence/`

- change: Added `control_if_missing_condition_rejected.vri` (`CONTROL-EDGE-026`), `control_if_multiline_missing_condition_rejected.vri` (`CONTROL-EDGE-027`), and `control_eif_multiline_missing_condition_rejected.vri` (`CONTROL-EDGE-028`) and registered them in `tests/control_precedence/control.tsv` (`compile_fail`, `diagnostic contains E1004 and expected expression`, `-O0,-O3`).
- reason: Prevent regressions across both `if` and `eif` single-line and multiline layouts.
- impact: Group 9 manifest expanded from 25 to 28 rows (`91/91 PASS`).

### `compiler/version.json`, `compiler/generated/virc.vri`, `bin/virc`

- change: Bumped version metadata (`2026.2.38` -> `2026.2.39` for `VIRC-ISS-0104`, promoted at `2026.2.40` with `VIRC-ISS-0119`), synced single-file bundle, and promoted bit-exact self-hosted `./bin/virc`.
- reason: Compiler source fix requires synchronized bundle, self-host fixpoint verification, and version policy compliance.
- impact: `./bin/virc --version` reports `virc 2026.2.40 (self-hosted)` and passes all version/sync policy checks.

## 6. Deviations from Plan

No material deviations from the approved plan. Both `VIRC-ISS-0104` (`2026.2.39`) and `VIRC-ISS-0119` (`2026.2.40`) were promoted together in `./bin/virc 2026.2.40` after restoring the `VIR-PLN-0016` semantic Stage-2 self-host fixpoint; each closing compiler issue received its own sequential internal patch bump under `compiler/VERSIONING.md`.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| Self-host `Stage-2 === Stage-3` (`-O1`) | PASS | Bit-exact Mach-O `__TEXT` SHA-256: `2052317ddf8605053444a1e7506eebe4cd427f4a33da7a19d24064df03665a12` |
| Direct `-O0` & `-O3` check on `CONTROL-EDGE-018, 026, 027, 028` | PASS | Nonzero exit, zero output artifact, `E1004` present, zero `E2001` on all 8 invocations (`./bin/virc 2026.2.40`) |
| `./run_tests.sh 9` on `./bin/virc 2026.2.40` | PASS | `91/91 PASS` (`100% PASS`), including all 28 rows of `tests/control_precedence/control.tsv` at `-O0` and `-O3` |
| `python3 tools/sync_virc.py --check` | PASS | `virc.vri is already identical to source modules.` |
| `python3 tools/bump_virc_version.py --check` | PASS | `Vir compiler version metadata is synchronized.` |
| `python3 tests/test_virc_version_policy.py` | PASS | `PASS: Vir compiler version policy (2026.2.40, internal)` |

### Regression

All valid `if`/`eif`/`else` chains, empty branches, nested `else`, branch evaluation order, and loop control fixtures (`CONTROL-EDGE-001..028`) passed at both `-O0` and `-O3` with 0 failures (`91/91 PASS`). `VIRC-ISS-0103` (`E4004` loop-context CFA) remained independently verified and closed.

### Conformance

Verified natively on `macos-arm64` with promoted `./bin/virc 2026.2.40 (self-hosted)`; parser frontend diagnostics (`E1004`) are target-independent.

## 8. Acceptance Criteria

- [x] `CONTROL-EDGE-018` rejected with `E1004` (`expected expression`) and zero `E2001` for opener token.
- [x] Diagnostic emitted by parser at the missing-condition location; nonzero exit and zero artifact at both `-O0` and `-O3`.
- [x] Regressions added and registered for single-line and multiline `if do` / `eif do` (`CONTROL-EDGE-026`, `027`, `028`).
- [x] Valid branch, empty body, nested `else`, and `eif` ordering fixtures continue to PASS at `-O0` and `-O3` (`91/91 PASS`).
- [x] `CONTROL-EDGE-018` passes strict `E1004` oracle without relaxing to `E2001`, separated from `VIRC-ISS-0103`.
- [x] Accepted VPS report, self-host fixpoint bootstrap, and compiler version/sync policy gates completed before closure.

## 9. Known Limitations

Verified natively on `macos-arm64`; parser condition validation in `stmt_control.vri` is target-independent across backends.

## 10. Remaining Work

None for `VIRC-ISS-0104`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0104`, `VIRC-PLN-0101`, `VIRC-ISS-0103`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-28 | Verified `stmt_control.vri` fix on self-hosted `./bin/virc 2026.2.40` (`Stage-2 === Stage-3` bit-exact `__TEXT` fixpoint), `./run_tests.sh 9` `91/91 PASS`, and version policy checks; `READY_FOR_CLOSE`. |
