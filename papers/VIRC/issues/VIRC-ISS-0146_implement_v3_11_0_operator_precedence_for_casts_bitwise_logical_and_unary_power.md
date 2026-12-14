---
id: "VIRC-ISS-0146"
type: "ISSUE"
domain: "VIRC"
title: "Implement v3.11.0 operator precedence for casts bitwise logical and unary power in parser with corpus migration"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-12-13"
updated: "2026-12-13"
owners:
  - "compiler"
components: []
related:
  issues:
    - "VIR-ISS-0027"
  plans:
    - "VIR-PLN-0018"
    - "VIRC-PLN-0124"
  reports:
    - "VIRC-RPT-0151"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-ISS-0146 — Implement v3.11.0 operator precedence for casts bitwise logical and unary power in parser with corpus migration

## 1. Summary

Downstream compiler implementation and corpus migration ticket handed off from `VIR-ISS-0027` and `VIR-PLN-0018` (`VIR-SPC-0017` / `VIR-SPC-0018` v3.11.0). Updates `virc`'s Pratt and unary expression parsers (`compiler/src/frontend/parser/expr/pratt.vri`, `unary.vri`) to match the v3.11.0 operator precedence contract after migrating legacy boolean `and`/`or` expressions across `compiler/src`, `stdlib/vir`, `tools`, and `tests`.

## 2. Context

`VIR-SPC-0017` and `VIR-SPC-0018` v3.11.0 lock the revised precedence rules:
- `as` / `>>` elevated from level 12 to level **26** (below unary **28**, above `**`/`><` **22** and `*`/`/` **20**).
- Bitwise operators (`shl`/`shr` **14**, `and` **12**, `xor` **11**, `or` **10**) separated strictly above comparisons (**6**, **5**), while Logical operators (`&` **3**, `||` **2**) remain below comparisons.
- Contextual `&` (`&arr`, `&T`, `a & b`) is explicitly retained.
- Unary `!` reconciled with unary `-` at level **28** strictly below power `^` (**30**).

## 3. Expected Behavior

- `a * b as i32` parses as `a * (b as i32)`; `-1 as ptr` parses as `(-1) as ptr`; `&status as ptr` parses as `(&status) as ptr`.
- `flags and MASK == 0` parses as `(flags and MASK) == 0`; `a and b xor c or d` parses as `((a and b) xor c) or d`.
- `a == 1 & b == 2 || c == 3` parses as `((a == 1) & (b == 2)) || (c == 3)`.
- `-x^2` parses as `-(x^2)`, `!x^2` parses as `!(x^2)`, and `2^-3` parses as `2^(-3)`.
- `virc` reaches a bit-exact Stage-2 === Stage-3 self-host fixed point after corpus migration.

## 4. Actual Behavior

- `pratt.vri:21-35` currently places `As`/`Cast` at `lbp=17` (below `Star`/`Slash` at `21` and `Mod` at `19`), and merges `And`/`BitAnd` at `lbp=7` and `LogicalOr`/`Or`/`BitXor` at `lbp=3` (below comparisons at `9`/`11`).
- `unary.vri:69` parses `!` via `parse_unary(p2)` (tighter than `^`), whereas `unary.vri:44` parses `-` via `parse_expr_bp(p_operand, 24)` (looser than `^`).

## 5. Reproduction

- Parse `a * b as i32` in current `virc 2026.2.58` → produces `CastExpr(BinOp(Mul, a, b), i32)`.
- Parse `flags and MASK == 0` in current `virc 2026.2.58` → produces `BinOp(AndOp, flags, Compare(Eq, MASK, 0))`.
- Parse `!a^b` vs `-a^b` in current `virc 2026.2.58` → `BinOp(PowOp, Compare(Eq, a, 0), b)` vs `BinOp(Sub, 0, BinOp(PowOp, a, b))`.

## 6. Evidence

- `CONFIRMED`: Static corpus audit (`2026-12-13`, `compiler/src` + `stdlib/vir`):
  - **4** stdlib sites depend on unary > `as` (`stdlib/vir/db/sqlite.vri:148`, `stdlib/vir/thread/thread.vri:138`, `stdlib/vir/process/process.vri:135,152`).
  - **307** lines match `[*/] ... as` (must be audited for unparenthesized `(a * b) as T` intent before changing `lbp(As)`).
  - **6,138** lines use legacy `and`/`or` alongside comparisons (e.g. `compiler/src/pipeline.vri:128: if fat_cstr_eq(...) == 1 or ...`), requiring migration to `&`/`||` prior to elevating bitwise `and`/`or`/`xor` above comparisons.
- `CONFIRMED`: Audit of the existing registered operator-precedence suite (`tests/control_precedence/precedence.tsv`, registered in `run_tests.sh:3415` Group 30) shows:
  1. **2 existing tests directly assert outdated v3.10.1 precedence and MUST be updated:**
     - `tests/control_precedence/precedence_shift_add.vri` (`PRECEDENCE-EDGE-008`): asserts `1 + 3 shl 1 == 7` (old `shl` 12 > `+` 10); under v3.11.0 (`+` 16 > `shl`/`shr` 14), `1 + 3 shl 1 == 8`, `8 shr 1 + 5 == 0`, and `1 + 3 shl 1 + 2 == 32`.
     - `tests/control_precedence/precedence_bitwise.vri` (`PRECEDENCE-EDGE-009`): asserts `1 or 2 xor 3 == 0` (old shared level 2); under v3.11.0 (`and` 12 > `xor` 11 > `or` 10), `1 or 2 xor 3 == 1`.
  2. **1 existing test is incomplete for v3.11.0 and MUST be expanded:**
     - `tests/control_precedence/precedence_cast.vri` (`PRECEDENCE-EDGE-012`): currently checks only `+` vs `as`/`>>`, not `*`, `/`, `mod`, unary `-`, unary `&`, or `^`.
  3. **Missing §30 precedence tiers & adjacent-pair tests** (must be added to `tests/control_precedence/precedence.tsv` and Group 30):
     - Postfix `?.` (40), `~` swizzle (39), `!!` atomic (38) vs unary/arithmetic.
     - Power `^` (30) vs unary `-` and `!` (28): `-2^2 == -4` (`-(2^2)`), `!0^2 == true` / `!1^2 == false` (`!(x^2)`), and `2^-3 == 0.125`.
     - Unary `-`/`&` (28) vs Cast `as`/`>>` (26): `-1 as i64`, `-1 as ptr`, `&x as ptr` (`(-1) as ...`, `(&x) as ...`).
     - Cast `as`/`>>` (26) vs `**`/`><` (22), `*`/`/` (20), `%`/`mod` (18), `+`/`-` (16): e.g. `1000 * 258 as u8 == 2000` vs `(1000 * 258) as u8 == 208`, `512 / 258 as u8 == 256`, `10 mod 259 as u8 == 1`, `2 * 258 >> u8`.
     - Matrix/FMA `**`, `><` (22) vs `^` (30) and `*`/`/` (20).
     - Shifts `shl`/`shr` (14) vs `+`/`-` (16) and vs `and` (12): `1 shl 2 and 4 == 4`.
     - Bitwise `and` (12) > `xor` (11) > `or` (10) vs Pattern `:~` (8) vs Comparisons (`>` `<` `>=` `<=` 6 > `==` `!=` `?=` `?=/=` 5): `flags and MASK == 0`, `a or b == c`, `a xor b != 0`, `a and b < c`, safe equality `?=`/`?=/=`, and `:~` vs `or`/`==`.
     - Logical `&` (3) > `||` (2): short-circuit side-effect evaluation (RHS skipped on short-circuit) AND contextual `&` coexistence (`&arr` borrow, `&T` ref type, `a & b` logical AND).
     - Assignment (`=`, `+=`, `-=`, `*=`, `/=`, `%=`, `&=`, `|=`, `^=`, level 1, Right) vs logical/arithmetic RHS.

## 7. Scope

### Affected

- `compiler/src/frontend/parser/expr/pratt.vri` and `compiler/src/frontend/parser/expr/unary.vri`.
- Boolean `and`/`or` → `&`/`||` migration and cast-precedence audit across `compiler/src/`, `stdlib/vir/`, `tools/`, and `tests/`.
- Existing precedence tests in `tests/control_precedence/` (`precedence_shift_add.vri`, `precedence_bitwise.vri`, `precedence_cast.vri`, `precedence.tsv`, `README.md`) plus any other tests in `tests/` relying on pre-v3.11.0 precedence.
- New comprehensive precedence tests in `tests/control_precedence/precedence.tsv` (registered in `run_tests.sh` Group 30) covering every operator and adjacent precedence tier in §30 (levels `40` → `1`).

### Not affected

- Contextual `&` syntax (`&arr`, `&T`, `a & b`) is unchanged by design (`VIR-ISS-0027`, `VIR-PLN-0018`).

## 8. Impact

Aligns the self-hosted compiler and its registered precedence test suite with `VIR-SPC-0017`/`0018` v3.11.0 and eliminates silent arithmetic-cast, bitwise-comparison, and `!`-vs-`^` precedence defects.

## 9. Preliminary Analysis

- `CONFIRMED`: Corpus migration of legacy boolean `and`/`or` expressions must precede flipping `pratt.vri` binding powers to preserve self-host compilation.
- `CONFIRMED`: Existing `PRECEDENCE-EDGE-008` (`precedence_shift_add.vri`) and `PRECEDENCE-EDGE-009` (`precedence_bitwise.vri`) encode pre-v3.11.0 expectations and must be updated alongside the parser change; `tests/control_precedence/precedence.tsv` also has gaps across `?.`/`~`/`!!`, `**`/`><`, `!` vs `^`, unary vs `as`/`>>`, `*`/`/`/`mod` vs `as`/`>>`, bitwise vs comparison, `:~`, `?=`/`?=/=`, short-circuit `&`/`||`, contextual `&`, and compound assignments.
- `HYPOTHESIS`: A native Vir token-aware migrator (following `compiler/src/tools/saga_migrate.vri` and `generic_migrate.vri`) can safely migrate unambiguous comparison-combined `and`/`or` expressions while leaving integer bitwise masks untouched.

## 10. Acceptance Criteria

- [ ] Approved `VIRC-PLN` sequences corpus migration before parser precedence switch.
- [ ] All legacy boolean `and`/`or` expressions and affected unparenthesized cast sites across `compiler/src`, `stdlib/vir`, `tools`, and `tests` are audited and migrated cleanly.
- [ ] `pratt.vri` and `unary.vri` implement the exact v3.11.0 §30 precedence table (`as`/`>>` at 26, `+`/`-` at 16, `shl`/`shr` at 14, `and` at 12, `xor` at 11, `or` at 10, `:~` at 8, ordering at 6, equality at 5, `&` at 3, `||` at 2, assignment at 1, `^` at 30 > unary `!`/`-`/`&`/`&mut` at 28).
- [ ] Outdated existing operator-precedence tests (`precedence_shift_add.vri`, `precedence_bitwise.vri`, `precedence_cast.vri`, `tests/control_precedence/README.md`, and any other test files encoding old v3.10.1 precedence) are updated to match v3.11.0.
- [ ] Complete operator-precedence test coverage is added and registered in `tests/control_precedence/precedence.tsv` (`./run_tests.sh 30`), verifying every precedence level (`40` → `1`), every adjacent-tier boundary, associativity (left vs right), short-circuit `&`/`||`, contextual `&` (`&arr`, `&T`, `a & b`), and negative syntax diagnostics across `-O0..-O3`.
- [ ] Generated `compiler/generated/virc.vri` synced, per-ISSUE compiler version bumped, 3-stage bit-exact self-host fixed point verified, and `./run_tests.sh 30` (plus owning regression groups) passes 100%.

## 11. Related Papers

### Issues

- `VIR-ISS-0027` — normative language contract issue.

### Plans

- `VIR-PLN-0018` — normative operator precedence plan (`v3.11.0`).

### Reports

- None yet.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-13 | OPEN: created compiler implementation & corpus migration handoff from `VIR-ISS-0027` / `VIR-PLN-0018` (`v3.11.0`). |
| 2026-12-13 | Audited existing `tests/control_precedence/precedence.tsv` (`run_tests.sh` Group 30); catalogued 2 outdated v3.10.1 tests (`PRECEDENCE-EDGE-008`, `PRECEDENCE-EDGE-009`), 1 incomplete cast test (`PRECEDENCE-EDGE-012`), and full §30 all-operator precedence coverage acceptance criteria per user request. |
| 2026-12-13 | Linked VIRC-PLN-0124 |
| 2026-12-13 | Linked VIRC-RPT-0151 |
