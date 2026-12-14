---
id: "VIRC-RPT-0151"
type: "REPORT"
domain: "VIRC"
title: "Verification of v3.11.0 operator precedence implementation corpus migration and full section 30 test matrix"
status: "ACCEPTED"
created: "2026-12-13"
updated: "2026-12-13"
owners:
  - "compiler"
components:
  - "frontend/parser"
  - "tests/control_precedence"
related:
  issues:
    - "VIRC-ISS-0146"
    - "VIR-ISS-0027"
  plans:
    - "VIRC-PLN-0124"
    - "VIR-PLN-0018"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "precedence"
  - "parser"
  - "v3.11.0"
  - "bootstrap"
---

# VIRC-RPT-0151 — Verification of v3.11.0 operator precedence implementation corpus migration and full section 30 test matrix

## 1. Executive Summary

`VIRC-ISS-0146` and `VIRC-PLN-0124` have been implemented and verified end-to-end on promoted self-hosted `virc 2026.2.65` (bit-exact 3-stage fixed point), rebuilt `vir-lsp 1.3.2`, and rebuilt `viron`. All `v3.11.0` operator precedence rules from `VIR-SPC-0017` / `VIR-SPC-0018` (`VIR-ISS-0027`, `VIR-PLN-0018`) are live in `compiler/src/frontend/parser/expr/pratt.vri` and `compiler/src/frontend/parser/expr/unary.vri`, legacy boolean `and`/`or` combinators across 596 repository files (13,058 sites) were migrated safely to canonical `&`/`||` without altering integer bitwise `and`/`or`/`xor`, and `tests/control_precedence/precedence.tsv` now verifies 25 contract fixtures (50 `-O0`/`-O3` runs + 4 legacy Group 30 fixtures = **54/54 PASS**) covering every §30 precedence tier (`40` → `1`).

**Closure recommendation:** `READY_FOR_CLOSE` for `VIRC-ISS-0146` and upstream `VIR-ISS-0027`.

## 2. Source Issues

- `VIRC-ISS-0146` — Implement v3.11.0 operator precedence for casts, bitwise, logical, and unary/power in parser with corpus migration.
- `VIR-ISS-0027` — Operator precedence defects for cast, bitwise/logical, unary/power, and Spec §30 normalization.

## 3. Source Plans

- `VIRC-PLN-0124` — Implement v3.11.0 operator precedence corpus migration, parser update, and complete §30 test matrix.
- `VIR-PLN-0018` — Normative operator precedence revision (`v3.11.0`).

## 4. Implementation Summary

- **Promoted Compiler:** `./bin/virc` — `virc 2026.2.65 (self-hosted)`
- **RAW Stage 2 == Stage 3 SHA-256 (pre-codesign):** `b2e70530a9447767f290078b5beae7791135b3ea6696566a9aeb1f60ba433bc1`
- **Rebuilt Tooling:**
  - `./bin/vir-lsp` (`1.3.2`): SHA-256 `641a529a329942b2d5512b0907d19d5d138eec68be95a396db12fc822b1e6250`
  - `./bin/viron`: SHA-256 `1ba185618b03604473c1436184d1777274707b12cda69d96e005e1dba3170aad`
- **Target Platform:** `macos-arm64`

## 5. Changes by Component

### Corpus Migration (`compiler/src`, `stdlib/vir`, `tools`, `tests`)
- Migrated **13,058** boolean `and`/`or` combinator occurrences across **596** `.vri` files to canonical `&`/`||` while preserving all integer bitwise `and`/`or`/`xor` expressions.
- Updated `stdlib/vir/test/parser_conformance_vtest.vri` (`_test_op_logical_*`, `_test_op_bitwise_precedence`, `_test_op_shift_precedence`).
- Verified pre-flip compilation (`./bin/virc compiler/src/entry.vri --check`: 0 errors) and canonical syntax guard (`perl tools/check_noncanonical_vir_syntax.pl`: PASS across 2,905 → 2,912 files).

### Frontend Parser (`compiler/src/frontend/parser/expr/`)
- `pratt.vri`: updated `infix_bp_left`/`infix_bp_right` (`Assign 2/1`, `LogicalOr 4/5`, `BitAnd 6/7`, `Eq..SafeNe 8/9`, `Gt..Le 10/11`, `Pattern 12/13`, `Or 14/15`, `BitXor 16/17`, `And 18/19`, `BitShl/BitShr 20/21`, `Plus/Minus 22/23`, `Mod 24/25`, `Star/Slash 26/27`, `MatMul/Fma 28/29`, `As/Cast 30`, `Power 34/33`).
- `unary.vri`: set `parse_expr_bp(..., 32)` for unary `-` and `!` so `^` (`34`) binds tighter than unary (`32`), while unary `-`, `!`, `&`, `&mut` bind tighter than cast `as`/`>>` (`30`).
- Retained contextual `&` (`&arr`, `&T`, `a & b`, and integer compatibility path) unchanged per `VIR-PLN-0018`.

### Precedence Contract Suite (`tests/control_precedence/`)
- Updated `PRECEDENCE-EDGE-008` (`precedence_shift_add.vri`) and `PRECEDENCE-EDGE-009` (`precedence_bitwise.vri`) to `v3.11.0` oracles.
- Added 7 new contract fixtures (`PRECEDENCE-EDGE-019` through `PRECEDENCE-EDGE-025`) covering every §30 tier (`40` → `1`):
  - `precedence_unary_power.vri` (`^` 30 vs unary `-`/`!` 28: `-2^2 == -4`, `!0^2 == true`, `!1^2 == false`, `-2^-2 == -0.25`)
  - `precedence_cast_arith.vri` (`as`/`>>` 26 vs unary `-` 28, `*`/`/` 20, `mod` 18, `^` 30)
  - `precedence_bitwise_compare.vri` (`shl`/`shr` 14 > `and` 12 > `xor` 11 > `or` 10 > ordering 6 > equality 5 > `&` 3 > `||` 2)
  - `precedence_logical_contextual_amp.vri` (short-circuit side-effect proof for `&`/`||` + contextual `&` borrow/`&T`/logical/int-compat coexistence)
  - `precedence_safe_eq_and_compound_assign.vri` (`?=`/`?=/=` level 5 + all compound assignments `*=`, `/=`, `%=`, `&=`, `|=`, `^=` level 1)
  - `precedence_tensor_matmul_fma.vri` (`**` and `><` level 22 vs `+` level 16 on tensors)
  - `precedence_full_chain.vri` (single unparenthesized full-chain expression across tiers `40 → 1`, plus `&mut` borrow and flux swizzle `~xy`)

## 6. Deviations from Plan

- Version bump allocated `2026.2.65` (internal) rather than `2026.2.59` because the prior baseline compiler in `bin/virc` was `2026.2.64`.
- Auditing the 11 `mul_as` occurrences in `stdlib/vir` confirmed that 9 sites in `stdlib/vir/ai/{metrics,transform}.vri` (`correct >> float / n >> float`, `total / n >> float`) were already written assuming `>>` binds tighter than `/`; no manual paren workaround was needed and v3.11.0 fixed their intended float-division semantics directly.

## 7. Verification

| Check / Command | Scope | Result | Evidence |
|---|---|---|---|
| `python3 tools/sync_virc.py --check` | Generated compiler sync | **PASS** | `virc.vri` identical to source modules |
| `./bin/vir-pass-check` | Architecture gates (5/5) | **PASS** | 0 errors across 5 gates |
| 3-stage self-host bootstrap (`-O2`) | `virc -> s1 -> s2 -> s3` | **PASS** | Raw Stage 2 == Stage 3 SHA-256 `b2e70530a9447767f290078b5beae7791135b3ea6696566a9aeb1f60ba433bc1` |
| `./run_tests.sh 30` | Group 30 (Operator Precedence, `-O0` & `-O3`) | **PASS** | **54/54 PASS** (25×2 contract fixtures + 4 legacy fixtures) |
| `./run_tests.sh 10` | Group 10 (Operators) | **PASS** | **63/63 PASS** |
| `./run_tests.sh 9` | Group 9 (Control Flow, `-O0` & `-O3`) | **PASS** | **91/91 PASS** |
| `./run_tests.sh language-boundary` | Bilingual spec/contract boundary | **PASS** | 0 errors |
| `perl tools/check_noncanonical_vir_syntax.pl` | Canonical Vir syntax guard | **PASS** | 2,912 files verified |
| `./bin/vir-stdlib-check --validate-inventory --smoke --virc ./bin/virc` | Full stdlib inventory & smoke sweep | **PASS** | **296/296 PASS** (`0` fail, `0` blocked, `0` not exercised) |
| `./run_tests.sh viron-web` | Rebuilt `viron` (`-O0` & `-O3`) | **PASS** | `56/56` web + `3/3` pkg + `9/9` lifecycle + POSIX/process PASS at both `-O0` and `-O3` |
| `./run_tests.sh lsp-completion` | Rebuilt `vir-lsp 1.3.2` | **PASS** | Handshake (4 checks) + completion contract (7 checks) PASS |
| `./bin/module-resolver-test` | Module resolver & DAG | **PASS** | **20/20 PASS** |
| `./bin/narrow-cast-test` | Narrow cast (`-O0..-O3`, ARM64/x86_64/RISC-V/WASI) | **PASS** | All narrow-cast targets & opt levels PASS |

## 8. Acceptance Criteria

- [x] Phase 1 corpus migration completed and verified on `2026.2.64` prior to parser flip.
- [x] Phase 2 `pratt.vri` and `unary.vri` updated to `v3.11.0`.
- [x] Phase 3 full §30 operator precedence test matrix passes (`54/54` in Group 30).
- [x] Phase 4 `2026.2.65` 3-stage bit-exact fixed point promoted, `vir-lsp` & `viron` rebuilt, and all targeted verification suites pass.
- [x] Contextual `&` preserved unchanged per `VIR-PLN-0018`.

## 9. Known Limitations

- `MIR_INTR_PATTERN` (`:~`) currently lowers as a runtime stub intrinsic rather than a full value matcher; parser binding power (`12/13`, strictly below `or` `14` and above relational `10`) is implemented and verified, while deterministic runtime assertions focus on implemented scalar, tensor, flux, and borrow operators.

## 10. Remaining Work

None. All acceptance criteria for `VIRC-ISS-0146` and `VIR-ISS-0027` are satisfied.

## 11. Conclusion

`READY_FOR_CLOSE` — `VIRC-ISS-0146` and `VIR-ISS-0027` are closed, and `VIRC-PLN-0124` and `VIR-PLN-0018` are completed.

## 12. Related Papers

- `VIRC-ISS-0146`
- `VIRC-PLN-0124`
- `VIR-ISS-0027`
- `VIR-PLN-0018`
- `VIR-SPC-0017`
- `VIR-SPC-0018`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-13 | Initial verification report accepted (`READY_FOR_CLOSE`). |
