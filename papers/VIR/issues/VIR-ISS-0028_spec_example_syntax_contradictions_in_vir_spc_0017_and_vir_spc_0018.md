---
id: "VIR-ISS-0028"
type: "ISSUE"
domain: "VIR"
title: "Spec example syntax contradictions in VIR-SPC-0017 and VIR-SPC-0018"
status: "OPEN"
severity: "S3"
priority: "P2"
created: "2026-12-17"
updated: "2026-12-17"
owners:
  - "language"
components: []
related:
  issues: []
  plans: []
  reports: []
supersedes: null
superseded_by: null
tags:
  - "spec-examples"
  - "syntax"
  - "conformance"
---

# VIR-ISS-0028 — Spec example syntax contradictions in VIR-SPC-0017 and VIR-SPC-0018

## 1. Summary

Audit of the Vir code blocks inside the active language specifications (`VIR-SPC-0017 v3.11.0` English and `VIR-SPC-0018 v3.11.0` Vietnamese) against their own normative grammar and operator rules reveals four recurring example-vs-spec contradictions present symmetrically in both documents:

1. **§1.1 (`try:` closed with `end.`):** The `try: ... ensure ... revert ...` example closes with `end.` instead of `end`, directly contradicting §1 (`Overview`) and the parenthetical rule on the immediately following line.
2. **§20.1.4 (`Hashable` entity/operator examples use bitwise `and` for boolean logic and omit `:` block openers):** `method hash -> u64`, `method equals(other: Point) -> bool`, and `operator ==(a: Point, b: Point) -> bool` omit the `:` block opener, and both equality bodies write `a == b and c == d` using bitwise `and` (precedence 12, above `==` since `v3.11.0` / `VIR-ISS-0027`) instead of logical `&` (precedence 3, below `==`).
3. **§22.6 (`stop` instead of `break`):** The `await pass` example exits a loop with `stop`, which is not a Vir loop-control keyword (`break` is canonical per §9.6 and §29).
4. **§§22.6, 23.3, 23.4 (`loop:` instead of `loop`):** Four infinite-loop examples use `loop:` with a trailing colon, contradicting §4.6 and §9.4–9.5 where unconditional infinite loops use `loop ... end` (without `:`) while counted loops use `loop N: ... end`.

## 2. Context

During a website-wide Vir syntax conformance audit (`dev.virgori.com/stdlib/*` and synced `VIR-SPC` portals), automated block-closer and operator-precedence checks against `VIR-SPC-0017 v3.11.0` flagged these mismatches inside the normative spec files themselves. Per VPS governance, this `VIR-ISS` records the verified discrepancies without mutating `VIR-SPC-0017` or `VIR-SPC-0018` until a follow-up plan/editorial revision is approved.

## 3. Expected Behavior

Every non-negative (`valid`) Vir code example in `VIR-SPC-0017` and `VIR-SPC-0018` should strictly conform to the normative rules stated in those same specifications:

1. **§1.1:** A standalone `try:` block with `ensure` / `revert` closes with `end` (reserving `end.` strictly for top-level declarations such as `func`, `entity`, `enum`, `register`, `mold`).
2. **§20.1.4:**
   - Entity methods and operator definitions with bodies use `:` block openers (e.g., `method hash() -> u64:`, `method equals(other: Point) -> bool:`, `operator ==(a: Point, b: Point) -> bool:`).
   - Boolean conjunction over `==` comparisons uses logical `&` (`this.x == other.x & this.y == other.y` and `a.x == b.x & a.y == b.y`), not bitwise `and`.
3. **§22.6:** Loop exit uses canonical `break` per §9.6 (`break` / `skip`).
4. **§§22.6, 23.3, 23.4:** Unconditional infinite loops use `loop` (matching §4.6 and §9.4–9.5), or the grammar in §9.4–9.5 explicitly documents whether `loop:` is an accepted synonym.

## 4. Actual Behavior

1. **§1.1 (`try:` closed with `end.`):**
   - `VIR-SPC-0017` L231–238 and `VIR-SPC-0018` L228–235 show:
     ```vir
     try:
         ...
     ensure
         ...
     revert
         ...
     end.
     ```
     immediately above the note stating *"local `ensure` / `revert` inside `try` close with that `try`’s `end`"* (`VIR-SPC-0017` L241, `VIR-SPC-0018` L238).
2. **§20.1.4 (`Hashable` examples):**
   - `VIR-SPC-0017` L3387–3404 and `VIR-SPC-0018` L3387–3404 write:
     - `method hash -> u64` (missing `:` and `()`)
     - `method equals(other: Point) -> bool` (missing `:`)
     - `out this.x == other.x and this.y == other.y` (uses bitwise `and` at precedence 12 instead of logical `&` at precedence 3)
     - `operator ==(a: Point, b: Point) -> bool` (missing `:`)
     - `out a.x == b.x and a.y == b.y` (uses bitwise `and` instead of logical `&`)
3. **§22.6 (`stop` keyword):**
   - `VIR-SPC-0017` L3660 and `VIR-SPC-0018` L3657 write `stop` inside `if i >= items.len do ... end` instead of `break`.
4. **§§22.6, 23.3, 23.4 (`loop:` vs `loop`):**
   - `VIR-SPC-0017` L3658, L3810, L3823, L3839 and `VIR-SPC-0018` L3655, L3807, L3820, L3836 write `loop:` for infinite loops, whereas §4.6 (`VIR-SPC-0017` L859) and §9.4 (`VIR-SPC-0017` L1870) specify `loop` without `:`.

## 5. Reproduction

Inspect the cited line ranges directly in `VIR-SPC-0017` and `VIR-SPC-0018`:

```sh
nl -ba papers/VIR/specs/VIR-SPC-0017_language_specification_english.md | sed -n '231,241p;3383,3405p;3655,3666p;3808,3845p'
nl -ba papers/VIR/specs/VIR-SPC-0018_language_specification_vietnamese.md | sed -n '228,238p;3383,3405p;3652,3665p;3805,3848p'
```

## 6. Evidence

- `papers/VIR/specs/VIR-SPC-0017_language_specification_english.md` (v3.11.0):
  - L108–109: normative rule (`func`/`entity`/`enum`/`register`/`mold` → `end.`; `method`/`if`/`when`/`for`/`loop`/`case`/`try`/`arena`/`map`/`select`/`isolate` → `end`)
  - L231–241: `try:` example ends with `end.` directly above the rule stating `try` closes with `end`
  - L859, L1870–1893: infinite `loop` has no `:`; counted `loop N:` has `:`
  - L1900: `break` exits the innermost loop (`stop` is absent from §9.6 and §29)
  - L3387–3404: `method hash -> u64`, `method equals(...) -> bool`, `operator ==(...) -> bool` omit `:` and use `and` on `==` results (contradicting v3.11.0 `VIR-ISS-0027` where `and` is bitwise level 12 above `==` and `&` is logical level 3 below `==`)
  - L3658–3660, L3810, L3823, L3839: `loop:` and `stop`
- `papers/VIR/specs/VIR-SPC-0018_language_specification_vietnamese.md` (v3.11.0):
  - L109–110, L228–238, L3387–3404, L3655–3657, L3807, L3820, L3836 (identical defects in Vietnamese counterpart)

## 7. Scope

### Affected

- `papers/VIR/specs/VIR-SPC-0017_language_specification_english.md` (v3.11.0)
- `papers/VIR/specs/VIR-SPC-0018_language_specification_vietnamese.md` (v3.11.0)

### Not affected / Unknown

- Other active `papers/*/specs/*.md` specs were scanned with the same block-closer/operator check and showed no matching defects (note: `VIR-SPC-0022` L100–112 intentionally shows `# Invalid:` negative examples).
- Compiler parser acceptance of `loop:` (compatibility vs strict grammar) was not tested in this issue and should be checked if `loop:` is ever considered an intentional alias.

## 8. Impact

Readers, contributors, and AI code generators consulting `VIR-SPC-0017` / `VIR-SPC-0018` (including via `dev.virgori.com/spec/language`) can copy invalid block closers (`try: ... end.`), wrong boolean operators (`== ... and ... ==`, which now mis-binds under `v3.11.0` precedence), obsolete keywords (`stop`), or inconsistent `loop:` openers.

## 9. Preliminary Analysis

- **CONFIRMED:** All four defects exist verbatim at the cited line numbers in both `VIR-SPC-0017 v3.11.0` and `VIR-SPC-0018 v3.11.0` and contradict normative sections of the same documents (§1, §9.4–9.6, §10.3–10.4, §30).
- **OBSERVED:** Both EN and VI files carry identical copy-derived examples, so an editorial patch should update both together and bump their patch versions in lockstep.
- **NOT_VERIFIED:** Whether `compiler/src/frontend/parser/stmt_control.vri` currently accepts `loop:` in addition to `loop`, or whether any other non-`vir`-fenced inline examples outside §§1.1, 20.1.4, 22.6, 23.3–23.4 contain similar typos.

## 10. Acceptance Criteria

- [ ] `VIR-SPC-0017` and `VIR-SPC-0018` §1.1 `try:` example closes with `end` (matching §1 and the explanatory note).
- [ ] `VIR-SPC-0017` and `VIR-SPC-0018` §20.1.4 `Hashable` examples add `:` openers on `method`/`operator` definitions and replace boolean `and` with logical `&`.
- [ ] `VIR-SPC-0017` and `VIR-SPC-0018` §22.6 replaces `stop` with `break`.
- [ ] `VIR-SPC-0017` and `VIR-SPC-0018` §§22.6, 23.3, 23.4 align infinite `loop` examples with §9.4 (`loop` without `:`), or §9.4 explicitly documents `loop:`.
- [ ] Both specs bump semantic version + Revision History in sync, and `./paper validate` + `./paper registry --check` pass cleanly.

## 11. Related Papers

### Issues

- `VIR-ISS-0027`

### Plans

- None yet

### Reports

- None yet

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-17 | Initial issue created from Vir spec example conformance audit |
