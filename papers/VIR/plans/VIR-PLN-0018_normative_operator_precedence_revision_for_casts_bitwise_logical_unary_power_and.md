---
id: "VIR-PLN-0018"
type: "PLAN"
domain: "VIR"
title: "Normative operator precedence revision for casts bitwise logical unary power and spec section 30 normalization"
status: "COMPLETED"
created: "2026-12-13"
updated: "2026-12-13"
owners:
  - "language"
components: []
related:
  issues:
    - "VIR-ISS-0027"
    - "VIRC-ISS-0146"
  plans:
    - "VIRC-PLN-0124"
  reports:
    - "VIRC-RPT-0151"
supersedes: null
superseded_by: null
tags: []
---

# VIR-PLN-0018 — Normative operator precedence revision for casts bitwise logical unary power and spec section 30 normalization

## 1. Objective

Resolve `VIR-ISS-0027` normatively in both active language specifications (`VIR-SPC-0017` English and `VIR-SPC-0018` Vietnamese, v3.11.0) by fixing cast (`as`/`>>`), bitwise-vs-logical, and unary-vs-power operator precedence, eliminating EN/VI §4.2/§10/§30 inconsistencies, explicitly preserving rule-governed contextual `&`, and handing off parser/corpus migration cleanly to `VIRC-ISS-0146`.

## 2. Source Issues

- `VIR-ISS-0027` — Operator precedence defects for cast, bitwise, logical, unary/power, and spec §30 inconsistencies.
- Downstream implementation handoff: `VIRC-ISS-0146`.

## 3. Scope

### In Scope

- Normative precedence revision in `VIR-SPC-0017` and `VIR-SPC-0018` (bump `3.10.1` → `3.11.0`):
  - Elevate `as` / `>>` from level 12 to level **26** (strictly below unary **28**, strictly above `**`/`><` **22**, `*`/`/` **20**, `%`/`mod` **18**, `+`/`-` **16**).
  - Separate Bitwise (`shl`/`shr` **14**, `and` **12**, `xor` **11**, `or` **10**) strictly above comparisons (**6**, **5**), while keeping Logical (`&` **3**, `||` **2**) strictly below comparisons.
  - Lock unary `!`, `-`, `&`, `&mut` at level **28** strictly below power `^` at level **30** (fixing the inverted row order in §30 and resolving the current parser's unstated split between `-x^2` and `!a^b`).
  - Explicitly document `&`'s rule-governed contextual polysemy (`&arr` borrow prefix, `&T` reference type, `a & b` binary logical AND / documented integer compatibility path) as intentional, unambiguous syntax.
  - Normalize EN/VI §4.2 (`#### 4.1.1 String Memory Model` in both specs; remove duplicate `### 4.2` in EN; replace erroneous `s :~ " World"` concatenation example with string interpolation `"$s World"`), sync VI §10.4 (`bnot(x)` / `__not(x)`), and use portable HTML entities (`<code>&#124;&#124;</code>`) for `||` in Markdown tables (§10.3 & §30).
- Corpus impact & migration boundary documentation for `VIRC-ISS-0146`.

### Out of Scope

- Changing `&` operator spelling or removing contextual `&` roles (explicitly excluded by user decision 2026-12-13).
- Modifying compiler parser code (`pratt.vri`, `unary.vri`), stdlib/compiler source files, or promoting `bin/virc` in this language-specification revision (handled by `VIRC-ISS-0146`).

## 4. Current Architecture

- Active specs (`VIR-SPC-0017` / `VIR-SPC-0018` v3.10.1) and `compiler/src/frontend/parser/expr/pratt.vri` currently implement:
  - `*`/`/` (20, `lbp=21`) > `%`/`mod` (18, `lbp=19`) > `as`/`>>`/`shl`/`shr` (12, `lbp=17`) > `+`/`-` (10, `lbp=15`) > `:~` (8, `lbp=13`) > ordering (6, `lbp=11`) > equality (5, `lbp=9`) > `&`/`and` (3, `lbp=7`) > `||`/`or`/`xor` (2, `lbp=3`).
- `compiler/src/frontend/parser/expr/unary.vri:44,69` binds unary `-` looser than `^` (`parse_expr_bp(p_operand, 24)` vs `Power lbp=25`), while binding unary `!` tighter than `^` (`parse_unary(p2)`).
- Static corpus audit (`2026-12-13`, `compiler/src` + `stdlib/vir`):
  - **4** active stdlib sites rely on unary binding tighter than `as`: `-1 as ptr` (`stdlib/vir/db/sqlite.vri:148`), `&th as int` (`stdlib/vir/thread/thread.vri:138`), `&child_pid as ptr` / `&status as ptr` (`stdlib/vir/process/process.vri:135,152`).
  - **307** lines match `[*/] ... as` (predominantly parenthesized `(base + idx * 16) as Type`, which remain unaffected; unparenthesized `a * b as T` sites must be audited in `VIRC-ISS-0146`).
  - **6,138** lines in `compiler/src` and `stdlib/vir` currently use legacy `and`/`or` in boolean comparison expressions (e.g. `if a == 1 or b == 1 do`), which will break if bitwise `and`/`or` is raised above `==`/`!=`/`<`/`>` without prior migration to `&`/`||`!

## 5. Proposed Architecture

The revised v3.11.0 operator precedence hierarchy orders all levels strictly from highest (`40`) to lowest (`1`):

- `40`–`38`: Postfix (`.` `?.` > `~` > `!!`)
- `30`: Exponentiation (`^`, Right)
- `28`: Unary prefix (`!` `-` `&` `&mut`, Right)
- `26`: Cast / type conversion (`as` `>>`, Left)
- `22`–`16`: Arithmetic (`**` `><` > `*` `/` > `%` `mod` > `+` `-`)
- `14`–`10`: Bitwise (`shl` `shr` > `and` > `xor` > `or`)
- `8`: Pattern match (`:~`)
- `6`–`5`: Comparisons (`>` `<` `>=` `<=` > `==` `!=` `?=` `?=/=`)
- `3`–`2`: Logical short-circuit (`&` > `||`)
- `1`: Assignment (`=` and compound forms, Right)

## 6. Design Decisions

### Decision 1 — Cast (`as`, `>>`) at Precedence 26 (Below Unary 28, Above `**`/`*`/`/`/`+`/`-`)
- **Chosen:** Level **26** (Left-associative), strictly below unary prefix (`!`, `-`, `&`, `&mut` at 28) and strictly above matrix/FMA (`**`, `><` at 22) and multiplicative (`*`, `/` at 20).
- **Why:** Matches Rust's proven cast precedence and preserves all real-world Vir idioms (`-1 as ptr` → `(-1) as ptr`, `&status as ptr` → `(&status) as ptr`) while completely eliminating the `a * b as i32` silent-overflow trap (`a * (b as i32)`) and making `*` and `+` consistent with `as`.
- **Rejected alternative:** Placing `as`/`>>` above unary (level 32) would break `-1 as ptr` (parsed as `-(1 as ptr)`) and `&status as ptr` (parsed as `&(status as ptr)`), forcing parentheses on every negative-sentinel and FFI address cast.

### Decision 2 — Bitwise Above Comparisons, Logical Below Comparisons, Contextual `&` Retained
- **Chosen:**
  - Bitwise shifts: `shl`, `shr` at **14** (below additive `+`/`-` at **16**, matching C/Rust/Java).
  - Bitwise AND: `and` at **12**; Bitwise XOR: `xor` at **11**; Bitwise OR: `or` at **10** (all strictly above comparisons at **6** and **5**).
  - Logical AND: `&` at **3** (short-circuit); Logical OR: `||` at **2** (short-circuit) — strictly below comparisons.
  - Contextual `&`: explicitly retained across its three syntactically disjoint positions (`&arr` prefix borrow at level 28, `&T` type syntax, `a & b` binary logical AND at level 3).
- **Why:** Fixes the `flags and MASK == 0` precedence trap, establishes standard boolean-algebra precedence `and > xor > or`, keeps shifts naturally bound below `+`/`-` (`(a + b) shl 1`), and respects Vir's rule-governed syntactic polysemy for `&`.
- **Rejected alternative:** Removing `&` for logical AND or merging `or` and `xor` at the same level. Rejected because `&` is syntactically unambiguous across prefix/type/infix contexts and `xor` should bind tighter than `or`.

### Decision 3 — Power `^` (30) Strictly Above All Unary Prefix Operators (`!`, `-`, `&`, `&mut` at 28)
- **Chosen:** Keep `^` at **30** (Right) and list it **above** unary `!`, `-`, `&`, `&mut` at **28** (Right) in §30, with an explicit §10.1 / §30 rule:
  - Both `-x^2` and `!x^2` bind `^` first (`-(x^2)`, `!(x^2)`), while right-hand unary exponents (`2^-3`) remain valid per §10.1 right-associative exponent grammar.
  - `unary.vri:69` (`!`) will be reconciled with `unary.vri:44` (`-`) in `VIRC-ISS-0146`.

### Decision 4 — Bilingual Spec Normalization (`VIR-SPC-0017` & `VIR-SPC-0018` v3.11.0)
- Renumber EN `### 4.2 String Memory Model` → `#### 4.1.1 String Memory Model` and add the symmetric Vietnamese `#### 4.1.1 Mô hình bộ nhớ chuỗi` to `VIR-SPC-0018` (preserving all existing `§4.2`–`§4.8` anchors).
- Replace the contradictory EN §4.1.1 (formerly §4.2) example `var t = s :~ " World"` with `var t = "$s World"` (canonical string interpolation, matching §12).
- Add missing `bnot(x)` / `__not(x)` rows to VI §10.4 for EN/VI parity.
- Replace `` `\|\|` `` and `` `\|=` `` in §10.3 and §30 tables with `<code>&#124;&#124;</code>` and `<code>&#124;=</code>` for portable rendering across Markdown viewers.

## 6. Implementation Plan

- **Phase 1 (This Plan — Normative Spec Revision `v3.11.0`):** Update `VIR-SPC-0017` (EN) and `VIR-SPC-0018` (VI) symmetrically to v3.11.0, link `VIR-ISS-0027` and `VIR-PLN-0018`, create downstream compiler ticket `VIRC-ISS-0146`, and validate with `./paper registry --check`, `./paper validate`, and `./run_tests.sh language-boundary`.
- **Phase 2 (Compiler Handoff — `VIRC-ISS-0146`):** Separate compiler implementation plan, corpus migration of legacy boolean `and`/`or` expressions and unparenthesized mul-casts, Pratt/unary parser update, registered regressions, and 3-stage bit-exact self-host bootstrap.

## 7. Compatibility

- Existing idioms `-1 as ptr`, `&th as int`, `&status as ptr`, `(base + idx * 16) as Type`, and all contextual uses of `&` remain 100% source-compatible.
- Unparenthesized `a * b as T` / `a / b as T` changes meaning from `(a * b) as T` to `a * (b as T)`.
- Legacy boolean expressions written with bitwise keywords `and`/`or` across comparisons (`if a == 1 or b == 1`) are incompatible with bitwise-above-comparison precedence and require migration to `&`/`||` prior to parser enforcement (`VIR-SPC-0026`).

## 8. Migration

Because raising bitwise `and`/`or`/`xor` above comparisons affects **6,138** legacy boolean lines across `compiler/src` and `stdlib/vir`, compiler rollout under `VIRC-ISS-0146` MUST run in two phases:
1. **Phase A (Corpus Migration — mandatory prerequisite):** Migrate boolean `and`/`or` conditions in `compiler/src`, `stdlib/vir`, `tools`, and `tests` to canonical logical `&`/`||`, and audit the 307 `[*/] ... as` lines for unparenthesized cast intent.
2. **Phase B (Parser & Regression Enforcement):** Update `pratt.vri` and `unary.vri` to v3.11.0 binding powers, register precedence regression suites across `-O0..-O3`, and prove Stage-2 === Stage-3 self-host convergence.

## 9. Validation Plan

- Verify symmetric EN/VI updates across `VIR-SPC-0017` and `VIR-SPC-0018` (`v3.11.0`, §§4.1.1, 10.1–10.5, 30, 99).
- Run `./paper registry --write`, `./paper registry --check`, and `./paper validate` (0 errors).
- Run `./run_tests.sh language-boundary` to confirm existing bilingual SPEC consistency gates remain green.

## 10. Risks

- **Risk:** Prematurely changing `pratt.vri` before migrating the 6,138 legacy boolean `and`/`or` expressions in `compiler/src` would break self-host compilation.
- **Mitigation:** Strict separation between Phase 1 (normative SPEC v3.11.0 in `VIR-PLN-0018`) and Phase 2 (phased corpus migration + parser switch in `VIRC-ISS-0146`).

## 11. Rollback Strategy

Spec revision is isolated to `VIR-SPC-0017` / `VIR-SPC-0018` markdown commits and governance papers; reverting those files restores v3.10.1 cleanly without affecting shipped `virc 2026.2.58`.

## 12. Exit Criteria

- [x] Normative decisions locked for `as`/`>>` (26), Bitwise (14/12/11/10) vs Logical (3/2), contextual `&` retention, and `^` (30) vs unary `!`/`-`/`&`/`&mut` (28).
- [x] `VIR-SPC-0017` and `VIR-SPC-0018` updated symmetrically to `v3.11.0` with §4.1.1, §10.1–10.5, §30, and §99 synchronized.
- [x] Follow-up compiler ticket `VIRC-ISS-0146` linked and populated with the 6,138-site / 307-site corpus audit findings.
- [x] `./paper registry --check`, `./paper validate`, and `./run_tests.sh language-boundary` pass cleanly.

## 13. Related Papers

- Issues: `VIR-ISS-0027`, `VIRC-ISS-0146`, `VIR-ISS-0013`
- Specs: `VIR-SPC-0017`, `VIR-SPC-0018`, `VIR-SPC-0026`

## 14. Revision History

| Date | Change |
|---|---|
| 2026-12-13 | APPROVED: drafted normative operator precedence plan per user direction; recorded corpus impact audit (4 unary-cast sites, 307 mul-cast sites, 6,138 legacy boolean `and`/`or` sites) and linked compiler handoff `VIRC-ISS-0146`. |
| 2026-12-13 | Linked VIRC-PLN-0124 |
| 2026-12-13 | Linked VIRC-RPT-0151 |
