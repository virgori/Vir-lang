---
id: "VIR-ISS-0027"
type: "ISSUE"
domain: "VIR"
title: "Operator precedence defects for cast bitwise logical unary power and spec section 30 inconsistencies"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-12-13"
updated: "2026-12-13"
owners:
  - "language"
components: []
related:
  issues:
    - "VIRC-ISS-0146"
  plans:
    - "VIR-PLN-0018"
    - "VIRC-PLN-0124"
  reports:
    - "VIRC-RPT-0151"
supersedes: null
superseded_by: null
tags: []
---

# VIR-ISS-0027 — Operator precedence defects for cast bitwise logical unary power and spec section 30 inconsistencies

## 1. Summary

Audit of the active Vir language specifications (`VIR-SPC-0017` English and `VIR-SPC-0018` Vietnamese, §§4.2, 4.8, 10.3–10.5, and 30) against the self-hosted parser (`compiler/src/frontend/parser/expr/pratt.vri` and `unary.vri`) confirms three language-level precedence and specification-consistency defects:

1. Cast operators (`as`, `>>`) sit at precedence 12 — weaker than multiplicative (`*`, `/` at 20) and modulo (`%`, `mod` at 18), causing `a * b as i32` to bind as `(a * b) as i32` instead of `a * (b as i32)`.
2. Bitwise (`and`, `or`, `xor`) and logical (`&`, `||`) operators are conflated into the same low precedence tiers (levels 3 and 2, below comparisons at 5–6), creating precedence traps such as `flags and MASK == 0` parsing as `flags and (MASK == 0)`. (By contrast, `&` serving distinct syntactic contexts — `&arr` borrow, `&T` reference type, `a & b` infix logical AND — is rule-governed contextual polysemy and is **not** a design defect.)
3. Both specs contain §30 ordering/rendering defects and EN/VI inconsistencies: `:~` is shown as string concatenation in EN §4.2 while defined as Pattern match (level 8) in §10.5/§30; EN has duplicate `### 4.2` headings; §30 lists unary `! -` (level 28) above `^` (level 30) despite claiming highest-to-lowest order while the parser diverges between `-` and `!` relative to `^`; and `` `\|\|` `` in §10.3/§30 tables degrades on non-GFM Markdown renderers.

## 2. Context

This is a **language-contract (`VIR-ISS`)** ticket capturing normative defects and user-confirmed direction (2026-12-13). Per VPS domain separation (`VIR-RPT-0017`), this issue governs normative language design, specification normalization, and compatibility/migration rules (`VIR-SPC-0026` / `VIR-ISS-0013`). Subsequent parser, semantic, migration-tool, and bootstrap implementation changes belong to follow-up `VIRC-ISS` work once the normative contract is approved via a `VIR-PLN`.

## 3. Expected Behavior

1. **Cast precedence (`as`, `>>`):** Casts bind tighter than arithmetic/multiplicative operators so `a * b as i32` evaluates `b as i32` before multiplying (preventing silent intermediate overflow and eliminating the inconsistency between `a * b as i32` and `a + b as i32`).
2. **Bitwise vs Logical precedence separation (preserving contextual `&`):**
   - Bitwise operators (`shl`, `shr`, `and`, `or`, `xor`) and logical operators (`&`, `||`) occupy distinct, well-ordered precedence tiers (bitwise above comparisons, logical below comparisons, avoiding `flags and MASK == 0` traps).
   - `&` retains its syntactically unambiguous contextual roles (`&arr` unary borrow expression, `&T` reference type, and `a & b` binary logical AND with any documented compatibility behavior), with explicit specification wording distinguishing syntactic context from semantic ambiguity.
3. **Normalized EN/VI specifications & unary/power contract:**
   - `VIR-SPC-0017` and `VIR-SPC-0018` agree on all §4.2, §10.1–10.5, and §30 entries (`String Memory Model`, `bnot(x)`/`__not(x)`, no duplicate `### 4.2` headings, and `:~` unambiguously defined without the contradictory string-concatenation example in EN §4.2).
   - §30 lists precedence strictly from highest to lowest and specifies the exact normative precedence among `^`, unary `-`, and unary `!` (eliminating both the inverted table row order and the parser's unstated split between `-x^2` and `!a^b`).
   - Logical OR table cells in §10.3 and §30 render portably across Markdown viewers without breaking column delimiters or exposing backslash escapes.

## 4. Actual Behavior

1. **Cast precedence defect:** Both `VIR-SPC-0017` (§10.5, §30) and `VIR-SPC-0018` (§10.5, §30) place `as` and `>>` at precedence **12** alongside `shl`/`shr`, below `*`/`/` (**20**) and `%`/`mod` (**18**) and above `+`/`-` (**10**). `pratt.vri:30-32` implements `As`/`Cast` at `lbp = 17` vs `Star`/`Slash` at `21` and `Mod` at `19`, so `a * b as i32` parses as `(a * b) as i32` while `a + b as i32` parses as `a + (b as i32)`.
2. **Bitwise/Logical precedence conflation:**
   - Both specs (§10.3, §10.4, §30) and `pratt.vri:23-25` assign `&` (logical AND) and `and` (bitwise AND) to shared level **3** (`lbp = 7`), and `||` (logical OR) and `or`/`xor` (bitwise OR/XOR) to shared level **2** (`lbp = 3`) — all below comparisons (`>`, `<`, `==`, `!=` at levels **5–6**).
   - Note: `pratt.vri:111` also notes a Pass 6 integer compatibility lowering for `int & int`; the contextual syntax of `&` (`&arr`, `&T`, `a & b`) is grammatically distinct and is not itself the defect, whereas the shared precedence tier between bitwise and logical operators is.
3. **Spec §4.2 / §10.5 / §30 contradictions and ordering bugs:**
   - `VIR-SPC-0017` line 715 (§4.2 `String Memory Model`) shows `var t = s :~ " World" # concatenation → new string "Hello World"`, contradicting §10.5 (`VIR-SPC-0017:1980`, `VIR-SPC-0018:1963`), §30 (`VIR-SPC-0017:4525`, `VIR-SPC-0018:4540`), and `pratt.vri:90-97` where `:~` is `PatternExpr` (`PatternOp`, level 8).
   - `VIR-SPC-0017` has two `### 4.2` headings (line 688 `String Memory Model` and line 735 `Compound Types`); `VIR-SPC-0018` omits `String Memory Model` and omits `bnot(x)`/`__not(x)` in §10.4.
   - §30 in both specs (`VIR-SPC-0017:4518-4519`, `VIR-SPC-0018:4533-4534`) places level **28** (`! -` unary) above level **30** (`^`). Meanwhile `unary.vri:44` parses unary `-` with `parse_expr_bp(p_operand, 24)` (`-x^2` → `-(x^2)`), whereas `unary.vri:69` parses unary `!` with `parse_unary(p2)` (`!a^b` → `(!a)^b`), so `-` and `!` do not share a single precedence relative to `^`.
   - §10.3 and §30 encode `||` inside table cells as `` `\|\|` `` (`VIR-SPC-0017:1958,4529`, `VIR-SPC-0018:1943,4544`), which renders cleanly in strict GFM but exposes escapes or degrades to `\\` on non-GFM Markdown viewers/extractors.

## 5. Reproduction

Direct inspection of active specifications and parser source on commit/checkout `2026-12-13`:

- `papers/VIR/specs/VIR-SPC-0017_language_specification_english.md`: lines 688–745 (§4.2 duplicate heading & `s :~ " World"`), 1953–1983 (§10.3–10.5), 4509–4531 (§30).
- `papers/VIR/specs/VIR-SPC-0018_language_specification_vietnamese.md`: lines 681–700 (§4.2), 1938–1966 (§10.3–10.5), 4524–4546 (§30).
- `compiler/src/frontend/parser/expr/pratt.vri`: lines 21–36 (`infix_bp_left`), 90–97 (`PatternExpr`), 111–118 (`BitAnd`/`And`/`Or`/`LogicalOr`).
- `compiler/src/frontend/parser/expr/unary.vri`: lines 37–79 (`Minus` vs `Not`), 91 (`BorrowMut`).

## 6. Evidence

- `CONFIRMED`: `VIR-SPC-0017:4521-4523`, `VIR-SPC-0018:4536-4538`, and `pratt.vri:30-32` give `*`/`/` > `%`/`mod` > `as`/`>>`/`shl`/`shr` > `+`/`-`.
- `CONFIRMED`: `VIR-SPC-0017:1953-1969,4528-4529`, `VIR-SPC-0018:1938-1955,4543-4544`, and `pratt.vri:23-25,111-118` share level 3 (`&`, `and`) and level 2 (`||`, `or`, `xor`) below comparison (5–6).
- `CONFIRMED`: `VIR-SPC-0017:688,715,735` duplicates `### 4.2` and documents `s :~ " World"` as concatenation, contradicting §10.5/§30 and `pratt.vri:90-97` (`PatternExpr`).
- `CONFIRMED`: `VIR-SPC-0017:4518-4519` and `VIR-SPC-0018:4533-4534` list level `28` (`! -`) above level `30` (`^`), while `unary.vri:44,69` binds `-` looser than `^` (`bp 24 < 25`) and `!` tighter than `^` (recursive `parse_unary`).
- `CONFIRMED`: `VIR-SPC-0017:1958,4529` and `VIR-SPC-0018:1943,4544` write `` `\|\|` `` in Markdown table cells (not literal `\\`, but renderer-fragile outside strict GFM).
- `CONFIRMED_USER` (2026-12-13):
  1. Accepted `as`/`>>` precedence as a defect.
  2. Accepted adjusting Bitwise vs Logical precedence sensibly, while explicitly **rejecting** the claim that `&` serving multiple syntactic contexts (`&arr` borrow, `&T` ref type, `a & b` logical AND / spec integer compatibility) is a design defect — contextual polysemy in distinct syntactic positions is valid and retained.
  3. Accepted standardizing EN/VI specs and clarifying `^` vs `!`/`-` precedence.
- `NOT_VERIFIED`: Exact numeric cast precedence tier relative to unary/power, exact separated bitwise vs logical precedence numbers, and corpus-wide breakage count across `compiler/src`, `stdlib/vir`, `tools`, and `tests`.

## 7. Scope

### Affected

- Normative operator precedence table and operator chapters in `VIR-SPC-0017` (EN) and `VIR-SPC-0018` (VI): §§4.2, 10.1–10.5, 30.
- Compatibility, deprecation window, and migration rules under `VIR-SPC-0026` (`VIR-ISS-0013`) for precedence adjustments (`as`/`>>`, Bitwise vs Logical, `!` vs `^`).
- Downstream handoff scope (tracked in separate `VIRC-ISS` after normative approval): `parser/expr/{pratt,unary}.vri`, diagnostics/warnings if any, and corpus regression tests.

### Not affected / Excluded by Design

- **Contextual roles of `&` are explicitly retained:** `&arr` (prefix borrow), `&T` (reference type), and `a & b` (binary logical AND / documented integer compatibility path) occupy distinct syntactic contexts and are NOT redesigned or removed by this issue.
- Does not modify compiler code, `bin/virc`, or active canonical SPECs in this issue-capture step.
- Exact repository impact of tightening `as`/`>>` and elevating bitwise operators above comparisons is not yet measured (`NOT_VERIFIED` until planning audit).

## 8. Impact

- **Correctness / Safety:** Low cast precedence (`a * b as i32`) and bitwise-below-comparison precedence (`flags and MASK == 0`) are silent miscompilation / logic-bug traps for users migrating from C, Rust, or Go.
- **Specification Trustworthiness:** Contradictory `:~` examples, duplicate `§4.2` headings, inverted §30 rows (`28` above `30`), and parser-vs-spec divergence on `!` vs `-` vs `^` undermine `VIR-SPC-0017`/`0018` as authoritative contracts.

## 9. Preliminary Analysis

- `CONFIRMED`: All three scoped defect areas (`as`/`>>` precedence, Bitwise vs Logical precedence conflation, and §4.2/§10.5/§30 spec inconsistencies + `!`/`-`/`^` divergence) are grounded in both active SPECs and the live Pratt/unary parser.
- `CONFIRMED_USER`: Multi-context `&` (`&arr`, `&T`, `a & b`) is rule-governed syntactic polysemy (analogous to Rust/C context separation), not semantic ambiguity, and is excluded from redesign.
- `HYPOTHESIS`: Tightening `as`/`>>` above `*`/`/` (e.g. at/near postfix or between unary and `^`, consistent with Rust/modern systems languages) will require auditing existing expressions of the form `a + b as T` or `a * b as T` across `compiler/src` and `stdlib/vir` to distinguish intended `(a * b) as T` from `a * (b as T)`.
- `HYPOTHESIS`: Elevating bitwise `and`/`or`/`xor` above comparisons (`==`, `!=`, `<`, `>`, `<=`, `>=`) while keeping logical `&` and `||` below comparisons eliminates the `flags and MASK == 0` trap while keeping all existing operator spellings intact.
- `HYPOTHESIS`: Explicitly specifying unary `-` (below `^`, so `-2^2 == -(2^2)` and `2^-3` works per §10.1) and unary `!` (reconciling `unary.vri:69` with §30) will make §30 and the parser 100% consistent.
- `NOT_VERIFIED`: Whether `:~` needs additional semantic clarification beyond removing the erroneous §4.2 concatenation example.

## 10. Acceptance Criteria

- [x] An approved `VIR-PLN` (`VIR-PLN-0018`) evaluates and locks the normative design for:
  1. New precedence tier of `as` and `>>` (26 — strictly below unary 28, strictly tighter than `**`, `><`, `*`, `/`, `%`, `mod`, `+`, `-`).
  2. Separated Bitwise (`shl`/`shr` 14, `and` 12, `xor` 11, `or` 10) vs Logical (`&` 3, `||` 2) precedence tiers (bitwise above comparisons, logical below comparisons), while preserving `&` in its distinct syntactic contexts (`&arr`, `&T`, `a & b`).
  3. Explicit normative precedence among `^` (30), unary `-` (28), and unary `!` (28) (eliminating the `28`-above-`30` inversion and reconciling `-x^2` vs `!a^b`).
- [x] Both `VIR-SPC-0017` (EN) and `VIR-SPC-0018` (VI) are updated symmetrically in versioned normative revision `v3.11.0`:
  - §30 table strictly ordered highest-to-lowest with consistent levels matching §10.1–10.5.
  - EN §4.2 duplicate heading fixed (`#### 4.1.1 String Memory Model`), erroneous `s :~ " World"` concatenation example corrected to `"$s World"`, and EN/VI parity restored for `String Memory Model` and §10.4 (`bnot(x)`/`__not(x)`).
  - Portable Markdown rendering (`<code>&#124;&#124;</code>`, `<code>&#124;=</code>`) for logical OR and compound-OR cells in §10.3 and §30 tables across both specs.
- [x] Corpus impact (4 unary-cast sites, 307 mul-cast sites, 6,138 legacy boolean `and`/`or` sites) and breaking-change migration boundary are documented in `VIR-PLN-0018` before any `VIRC` parser/compiler change is authorized.
- [x] Follow-up `VIRC-ISS-0146` implementation ticket is created and linked for compiler, LSP, and regression test updates; `./paper registry --check` and `./paper validate` pass cleanly.

## 11. Related Papers

### Issues

- `VIR-ISS-0013` — language syntax deprecation and migration policy (`VIR-SPC-0026`).
- `VIRC-ISS-0048` — canonical Vir operator/keyword spellings (`tools/check_noncanonical_vir_syntax.pl`).

### Plans

- None yet (pending `VIR-PLN` design approval).

### Reports

- None yet.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-13 | OPEN: captured verified operator precedence defects (`as`/`>>`, Bitwise vs Logical, `^` vs `!`/`-`) and EN/VI §4.2/§10.5/§30 inconsistencies; pending normative `VIR-PLN`. |
| 2026-12-13 | Clarified per user direction: `&` in distinct syntactic contexts (`&arr`, `&T`, `a & b`) is rule-governed contextual polysemy (not a defect) and is explicitly retained; Item 2 scope is strictly Bitwise vs Logical precedence separation. |
| 2026-12-13 | VERIFYING: approved `VIR-PLN-0018`, updated `VIR-SPC-0017` and `VIR-SPC-0018` symmetrically to `v3.11.0`, and created compiler handoff `VIRC-ISS-0146`. |
| 2026-12-13 | Linked VIR-PLN-0018 |
| 2026-12-13 | Linked VIRC-ISS-0146 |
| 2026-12-13 | Linked VIRC-PLN-0124 |
| 2026-12-13 | Linked VIRC-RPT-0151 |
