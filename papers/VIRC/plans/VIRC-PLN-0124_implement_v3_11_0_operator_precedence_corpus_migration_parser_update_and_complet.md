---
id: "VIRC-PLN-0124"
type: "PLAN"
domain: "VIRC"
title: "Implement v3.11.0 operator precedence corpus migration parser update and complete section 30 test matrix"
status: "COMPLETED"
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
    - "VIR-PLN-0018"
  reports:
    - "VIRC-RPT-0151"
supersedes: null
superseded_by: null
tags:
  - "precedence"
  - "parser"
  - "v3.11.0"
---

# VIRC-PLN-0124 — Implement v3.11.0 operator precedence corpus migration parser update and complete section 30 test matrix

## 1. Objective

Implement the normative `v3.11.0` operator precedence revision from `VIR-SPC-0017` / `VIR-SPC-0018` (`VIR-ISS-0027`, `VIR-PLN-0018`) in the self-hosted `virc` compiler (`2026.2.59`), safely migrate affected repository corpus expressions (`compiler/src`, `stdlib/vir`, `tools`, `tests`) before flipping parser binding powers, and expand `tests/control_precedence/` so every operator and adjacent precedence tier in Spec §30 (levels `40` → `1`) is verified end-to-end.

## 2. Source Issues

- `VIRC-ISS-0146` (implementation ticket)
- `VIR-ISS-0027` (normative language specification ticket)
- `VIR-PLN-0018` (normative specification revision plan)

## 3. Scope

### In Scope

1. Corpus audit and safe pre-flip migration across `compiler/src`, `stdlib/vir`, `tools`, and `tests`:
   - Migrate boolean combinator uses of bitwise `and` / `or` to canonical logical `&` / `||` while leaving integer bitwise `and` / `or` / `xor` untouched.
   - Audit all `mul_as` (`*`/`/`/`mod` adjacent to `as`/`>>`), `shift_add` (`shl`/`shr` adjacent to `+`/`-`), `or`/`xor`, unary-cast (`-1 as ptr`, `&x as ptr`), and `! ... ^` sites.
2. Parser binding-power update in:
   - `compiler/src/frontend/parser/expr/pratt.vri` (`infix_bp_left`, `infix_bp_right`, comments).
   - `compiler/src/frontend/parser/expr/unary.vri` (unary `-` and `!` operand binding power `32` so `^` at `34/33` binds tighter than unary `-`/`!`, while unary `-`/`!`/`&`/`&mut` bind tighter than cast `as`/`>>` at `30`).
3. Update outdated operator precedence tests (`tests/control_precedence/precedence_shift_add.vri`, `precedence_bitwise.vri`, `precedence_cast.vri`, `stdlib/vir/test/parser_conformance_vtest.vri`) and add comprehensive §30 precedence tests covering every operator level (`40` → `1`) and adjacent-tier boundary in `tests/control_precedence/precedence.tsv`.
4. Bump internal compiler version (`2026.2.59`), sync `compiler/generated/virc.vri`, achieve a 3-stage bit-exact self-hosted bootstrap fixed point, promote `./bin/virc`, rebuild `./bin/vir-lsp` and `./bin/viron`, and run sequential regression verification.

### Out of Scope

- Changing contextual `&` (`&arr`, `&T`, `a & b`); retained unchanged per `VIR-PLN-0018`.
- Adding new operators or changing lexer token kinds.
- Performance optimization of unrelated compiler passes.

## 4. Current Architecture

In `virc 2026.2.58`:
- `compiler/src/frontend/parser/expr/pratt.vri` encodes the `v3.10.1` binding-power table (`lbp` `2..25`):
  - `Assign = 2/1`, `LogicalOr`/`Or`/`BitXor = 3`, `And`/`BitAnd = 7`, `Eq..SafeNe = 9`, `Gt..Le = 11`, `Pattern = 13`, `Plus`/`Minus = 15`, `As`/`Cast`/`BitShl`/`BitShr = 17`, `Mod = 19`, `Star`/`Slash = 21`, `MatMul`/`Fma = 23`, `Power = 25/24`.
- `compiler/src/frontend/parser/expr/unary.vri`:
  - Unary `-` calls `parse_expr_bp(p_operand, 24)` (`^` at 25 binds tighter than `-`).
  - Unary `!` calls `parse_unary(p2)` (cannot parse `!(x^2)` because `^` is handled in `pratt.vri`).
- Corpus static audit across all **2,913** `.vri` files revealed:
  - **8,260** lines across **626** files use legacy boolean `and` / `or` combining comparison/boolean expressions.
  - **11** `mul_as` lines (0 in `compiler/src`): 9 in `stdlib/vir/ai/{metrics,transform}.vri` (`correct >> float / n >> float`, `total / n >> float`, which actually benefit from v3.11.0 cast > `/`) and 2 type-invariant `int`/`i64` lines in `stdlib/vir/codegen/binary.vri`.
  - **4** `shift_add` lines (0 in `compiler/src`): `tests/control_precedence/precedence_shift_add.vri` (3 lines) and `stdlib/vir/test/parser_conformance_vtest.vri:229` (1 line).
  - **1** `or`/`xor` line: `tests/control_precedence/precedence_bitwise.vri:12`.
  - **4** unary-cast sites (`-1 as ptr`, `&x as ptr` in `stdlib/vir/{db/sqlite,thread/thread,process/process}.vri`), all preserved by unary (`28`) > cast (`26`).
  - **0** `! ... ^` sites.

## 5. Proposed Architecture

Update Pratt binding powers (`pratt.vri`) and unary operand binding powers (`unary.vri`) to map `VIR-SPC-0017` / `VIR-SPC-0018` `v3.11.0` §30 one-to-one:

| Spec §30 Level | Operators | Assoc | `infix_bp_left` | `infix_bp_right` / `min_bp` |
|---|---|---|---|---|
| 40 | `.`, `?.`, `~mask`, `!!`, `()`, `[]`, `%` (postfix), `?` | Left | postfix in `parse_unary` | — |
| 30 | `^` | Right | `34` | `33` |
| 28 | `!` (`not`), `-`, `&`, `&mut` | Right | prefix in `parse_unary` | `-` / `!` call `parse_expr_bp(..., 32)`; `&`/`&mut` call `parse_unary(...)` |
| 26 | `as`, `>>` | Left | `30` | postfix type target in `parse_expr_bp` |
| 22 | `**`, `><` | Left | `28` | `29` |
| 20 | `*`, `/` | Left | `26` | `27` |
| 18 | `mod` | Left | `24` | `25` |
| 16 | `+`, `-` | Left | `22` | `23` |
| 14 | `shl`, `shr` | Left | `20` | `21` |
| 12 | `and` (bitwise AND) | Left | `18` | `19` |
| 11 | `xor` (bitwise XOR) | Left | `16` | `17` |
| 10 | `or` (bitwise OR) | Left | `14` | `15` |
| 8 | `:~` | Left | `12` | `13` |
| 6 | `>`, `<`, `>=`, `<=` | Left | `10` | `11` |
| 5 | `==`, `!=`, `?=`, `?=/=` | Left | `8` | `9` |
| 3 | `&` (logical AND / int compat) | Left | `6` | `7` |
| 2 | `||` (logical OR) | Left | `4` | `5` |
| 1 | `=`, compound assigns | Right | `2` | `1` |

Verification of critical boundary interactions under these numbers:
- `-2^2`: unary `-` calls `parse_expr_bp(32)` → `^` (`34 >= 32`) binds first → `-(2^2)`.
- `!0^2`: unary `!` calls `parse_expr_bp(32)` → `^` (`34 >= 32`) binds first → `!(0^2)`.
- `2^-3`: `^` calls `parse_expr_bp(33)` → `parse_unary` parses `-3` → `2^(-3)`.
- `-1 as ptr`, `&x as ptr`: unary stops before `as` (`30 < 32`) → `(-1) as ptr`, `(&x) as ptr`.
- `a * b as i32`: `*` calls `parse_expr_bp(27)` → `as` (`30 >= 27`) binds `b as i32` first → `a * (b as i32)`.
- `2 ^ x as f64`: `^` calls `parse_expr_bp(33)` → stops before `as` (`30 < 33`) → `(2 ^ x) as f64`.
- `flags and MASK == 0`: `and` (`18`) > `==` (`8`) → `(flags and MASK) == 0`.
- `a == 1 & b == 2 || c == 3`: `==` (`8`) > `&` (`6`) > `||` (`4`) → `((a == 1) & (b == 2)) || (c == 3)`.

## 6. Design Decisions

### Decision 1 — Pre-flip Corpus Migration Order

**Decision:** Migrate all boolean `and` / `or` combinators across `compiler/src`, `stdlib/vir`, `tools`, and `tests` to `&` / `||` BEFORE changing `pratt.vri` / `unary.vri`, and verify `./bin/virc compiler/src/entry.vri --check` passes both before and after the parser flip.

**Rationale:** Because `and`/`or` currently sit at the same level as `&`/`||` in `virc 2026.2.58`, migrating boolean `and`/`or` to `&`/`||` is semantics-preserving under BOTH v3.10.1 and v3.11.0. This guarantees the self-hosting Stage 0 compiler (`2026.2.58`) can compile Stage 1 (`2026.2.59`) cleanly with zero bootstrap discontinuity.

**Alternatives considered:** Adding a temporary dual-mode parser flag or keeping `and`/`or` below comparisons. Rejected: dual-mode flags add technical debt, and keeping `and`/`or` below comparisons violates `VIR-SPC-0017` v3.11.0.

**Trade-offs:** Touches ~626 `.vri` files; mitigated by a strict token-aware, paren-depth-accurate migration pass that only rewrites boolean-context `and`/`or` and leaves integer bitwise `and`/`or`/`xor` untouched.

### Decision 2 — Unary `!` Binding Power `32`

**Decision:** Change `TokType.Not` in `unary.vri` from `parse_unary(p2)` to `parse_expr_bp(p2, 32)`, matching unary `-`.

**Rationale:** Directly aligns `!` and `-` at level `28` strictly below `^` (`30`) and strictly above `as`/`>>` (`26`), so `!x^2` parses as `!(x^2)` while `!a == true` continues parsing as `(!a) == true` and `!a as int` parses as `(!a) as int`.

**Alternatives considered:** Leaving `!` calling `parse_unary(p2)`. Rejected: contradicts Spec §30 where `^` (30) > `!` (28).

**Trade-offs:** None; zero existing corpus regressions (0 `! ... ^` occurrences in repo).

## 7. Implementation Plan

### Phase 1 — Corpus Migration (`compiler/src`, `stdlib/vir`, `tools`, `tests`)
- files/modules: `.vri` files with boolean `and`/`or`, plus `stdlib/vir/test/parser_conformance_vtest.vri`.
- changes: Token-aware migration of boolean `and` → `&` and boolean `or` → `||`; preserve integer bitwise `and`/`or`/`xor`. Update `parser_conformance_vtest.vri` lines 223 & 229.
- dependencies: None.
- expected result: `python3 tools/sync_virc.py && ./bin/virc compiler/src/entry.vri --check` passes with 0 errors on `virc 2026.2.58`.

### Phase 2 — Parser Update (`pratt.vri` & `unary.vri`)
- files/modules: `compiler/src/frontend/parser/expr/pratt.vri`, `compiler/src/frontend/parser/expr/unary.vri`.
- changes: Apply v3.11.0 binding powers (`2..34`) in `infix_bp_left`/`infix_bp_right`, update §30 header comment, and set `parse_expr_bp(..., 32)` for unary `-` and `!`.
- dependencies: Phase 1.
- expected result: Stage 1 compiler builds cleanly from Stage 0 (`2026.2.58`) and enforces v3.11.0 precedence.

### Phase 3 — Update & Expand Full §30 Precedence Test Suite
- files/modules: `tests/control_precedence/precedence.tsv`, `tests/control_precedence/README.md`, updated fixtures (`precedence_shift_add.vri`, `precedence_bitwise.vri`, `precedence_cast.vri`, `precedence_unary.vri`), and new fixtures covering every §30 level (`40` → `1`) and adjacent-tier boundary.
- changes: Update changed v3.11.0 expected outputs (`shift_add`, `bitwise`, `cast`) and add complete adjacent-tier boundary fixtures (postfix `?.`/`~`/`!!`/`%`/`?`, `^` vs `-`/`!`, unary vs cast, cast vs `**`/`><`/`*`/`/`/`mod`/`+`/`-`, `shl`/`shr` vs `+`/`-`/`and`, `and` > `xor` > `or` vs `:~` vs ordering vs equality, `&` > `||` with short-circuit proof + contextual `&` coexistence, simple & compound assignments).
- dependencies: Phase 2.
- expected result: `./run_tests.sh 30` passes 100% across `-O0,-O3` (and `-O1,-O2` spot-check).

### Phase 4 — Version Bump (`2026.2.59`), 3-Stage Bit-Exact Bootstrap, & Sequential Verification
- files/modules: Version metadata via `tools/bump_virc_version.py`, `compiler/generated/virc.vri`, `./bin/virc`, `./bin/vir-lsp`, `./bin/viron`.
- changes: Bump to `2026.2.59`, sync generated source, run 3-stage bootstrap verifying RAW Stage 2 == Stage 3 SHA-256 before codesign, promote Stage 3, rebuild `vir-lsp` & `viron`, and run sequential targeted test suites.
- dependencies: Phases 1–3.
- expected result: Bit-exact 3-stage fixed point and green verification across all targeted suites.

## 8. Compatibility

- **Source compatibility:** Breaking change for unparenthesized expressions relying on old v3.10.1 precedence (`a * b as T`, `a + b shl c`, `a or b xor c`, and boolean `and`/`or` across comparisons). All repository sources are migrated in Phase 1.
- **ABI / Serialized formats / LSP protocol:** Unchanged; `vir-lsp` is rebuilt against the updated parser so IDE ASTs match `virc 2026.2.59`.
- **Stdlib behavior:** `stdlib/vir/ai/{metrics,transform}.vri` expressions (`correct >> float / n >> float`, `total / n >> float`) gain the intended cast-before-division semantics.

## 9. Migration

Repository migration is executed in Phase 1 via a deterministic token-aware rewriter for boolean `and`/`or` → `&`/`||`, audited by diff inspection and verified by full compiler check before flipping parser binding powers. External Vir users migrating from `v3.10.1` to `v3.11.0` follow `VIR-PLN-0018` §9.

## 10. Validation Plan

Run sequentially (to avoid excessive parallel thermal load):
1. `python3 tools/sync_virc.py --check` and `./bin/vir-pass-check`.
2. 3-stage self-hosted bootstrap with raw Stage 2 == Stage 3 SHA-256 verification.
3. `./run_tests.sh 30` (full §30 operator precedence contract suite).
4. `./run_tests.sh 10` (operators suite).
5. `./run_tests.sh language-boundary` and `perl tools/check_noncanonical_vir_syntax.pl`.
6. `./bin/vir-stdlib-check --validate-inventory --smoke --virc ./bin/virc`.
7. Rebuilt `./bin/vir-lsp` test suite (`./run_tests.sh lsp` / `vir-lsp-test`) and `./run_tests.sh viron-web`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Migration script accidentally rewrites bitwise integer `and`/`or` to `&`/`||` | Medium | High | Restrict rewrites strictly to boolean/comparison contexts (and `if`/`eif`/`when` conditions with comparison/boolean operands), audit non-trivial hunks, and verify `int` bitwise sites remain `and`/`or`. |
| Unmigrated boolean `and`/`or` in tests fails after parser flip | Medium | Medium | Run targeted test suites after Stage 1 build and migrate any remaining test fixtures using boolean `and`/`or`. |
| Precedence edge case in `as`/`>>` vs `^` or unary `-`/`!` | Low | High | Verify every adjacent-tier interaction in `tests/control_precedence/precedence.tsv` at `-O0` and `-O3`. |

## 12. Rollback Strategy

Revert the `pratt.vri` / `unary.vri` binding-power changes and restore the prior `./bin/virc` (`2026.2.58`) binary. Because boolean `&`/`||` migration is valid under both `v3.10.1` and `v3.11.0`, Phase 1 corpus cleanup does not need to be rolled back if the parser flip were ever reverted.

## 13. Exit Criteria

- [ ] Phase 1 corpus migration completed and verified on `2026.2.58`.
- [ ] Phase 2 `pratt.vri` and `unary.vri` updated to `v3.11.0`.
- [ ] Phase 3 full §30 operator precedence test matrix passes (`./run_tests.sh 30`).
- [ ] Phase 4 `2026.2.59` 3-stage bit-exact fixed point promoted and targeted suites pass.
- [ ] Closure REPORT created and `VIRC-ISS-0146` moved to `CLOSED`.

## 14. Related Papers

- `VIR-SPC-0017`
- `VIR-SPC-0018`
- `VIR-ISS-0027`
- `VIR-PLN-0018`
- `VIRC-ISS-0146`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-13 | Initial plan authored and approved for `VIRC-ISS-0146`. |
| 2026-12-13 | Linked VIRC-RPT-0151 |
