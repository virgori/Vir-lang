---
id: "VIR-SPC-0027"
type: "SPEC"
domain: "VIR"
title: "Vir Pattern Syntax (VPS) Unicode scalar and CJK matching specification"
status: "ACTIVE"
version: "2.2.0"
language: "en"
spec_class: "SPECIFICATION"
aliases: []
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "language"
components:
  - "virgex"
  - "pattern-engine"
  - "unicode"
  - "cjk"
related:
  issues:
    - "VIR-ISS-0010"
  plans:
    - "VIR-PLN-0009"
  reports:
    - "VIR-RPT-0009"
supersedes: null
superseded_by: null
tags:
  - "vps"
  - "unicode"
  - "cjk"
  - "specification"
---

# VIR-SPC-0027 — Vir Pattern Syntax (VPS) Unicode scalar and CJK matching specification

**Technical Specification v2.2**

---

## 1. Overview & Purpose

This specification defines the Unicode Scalar and Script Matching extensions for Vir Pattern Syntax (VPS v2.2), extending the byte-oriented foundational model established in `VIR-SPC-0019`. VPS 2.2 introduces text-oriented matching semantics that operate on decoded Unicode scalar values (`U+0000` through `U+10FFFF`, excluding surrogate code points) while preserving byte-offset indexing, linear-time Thompson NFA execution, and 100% backward compatibility with VPS 2.1 patterns.

---

## 2. Normative Architecture

### 2.1. Dual-Semantics Model

VPS defines two distinct operational modes:
1. **VPS 2.1 Byte Mode (Default):** Every standard atom (`@0`, `@AZ`, `@az`, `@Az0`) and literal character consumes exactly one byte. Multi-byte UTF-8 literals are treated as concatenated sequences of literal bytes.
2. **VPS 2.2 Unicode Scalar Mode (Opt-in or Extension Atoms):** Atoms representing Unicode properties or scripts (`@cjk`, `@hangul`, `@hiragana`, `@katakana`, `@alpha`, `@digit`, `@space`) decode a complete Unicode scalar from the UTF-8 input stream before evaluating the predicate, advancing the stream pointer by the decoded scalar's byte length (1 to 4 bytes).

### 2.2. Single Source of Truth

All Unicode scalar properties and script classifications are normatively bound to the standard library's canonical registries:
- `vir.str.unicode` (codec, UTF-8 validation, scalar decoding).
- `vir.str.char` (scalar classification predicates: `char.isCjk`, `char.isHangul`, `char.isHiragana`, `char.isKatakana`, `char.isAlpha`, `char.isDigit`, `char.isSpace`).

Ad-hoc, hardcoded character range tables within pattern matchers are prohibited.

---

## 3. Syntax & Grammar Extensions

### 3.1. Unicode Script & Property Atoms

VPS 2.2 extends the atom production `@<name>` with reserved multi-character property identifiers:

| Atom Syntax | Negated Form | Matching Category | Canonical Predicate | Unicode Range Scope |
|---|---|---|---|---|
| `@cjk` | `@-cjk` | CJK Unified Ideographs & Extension Blocks | `char.isCjk(cp)` | U+4E00..U+9FFF, U+3400..U+4DBF, U+20000..U+2A6DF |
| `@hangul` | `@-hangul` | Hangul Syllables and Jamo | `char.isHangul(cp)` | U+AC00..U+D7AF, U+1100..U+11FF, U+3130..U+318F |
| `@hiragana` | `@-hiragana` | Japanese Hiragana Script | `char.isHiragana(cp)` | U+3040..U+309F |
| `@katakana` | `@-katakana` | Japanese Katakana Script | `char.isKatakana(cp)` | U+30A0..U+30FF, U+31F0..U+31FF |
| `@alpha` | `@-alpha` | Unicode General Category L (Letter) | `char.isAlpha(cp)` | All Unicode scripts including accented/Latin-extended |
| `@digit` | `@-digit` | Unicode General Category Nd (Decimal Digit) | `char.isDigit(cp)` | All Unicode decimal number digits |
| `@space` | `@-space` | Unicode Whitespace | `char.isSpace(cp)` | Unicode Space Separators (Zs), Tab, LF, CR, FF |

### 3.2. Atom Negation (`@-`)

In accordance with `VIR-SPC-0019` §5.3, the `-` modifier in `@-<name>` strictly inverts the predicate evaluation on the decoded scalar:
- `@-cjk` consumes exactly one valid Unicode scalar that does **not** satisfy `char.isCjk(cp)`.
- It consumes the full variable width (1 to 4 bytes) of that non-CJK scalar.

---

## 4. Operational Semantics

### 4.1. Quantifier Semantics on Scalars

When a quantifier (`!n`, `!n~m`, `!n~`, `!~`) is applied to a scalar atom:
- The repetition counter counts **Unicode scalar values**, NOT raw bytes.
- For example, `@cjk!3` matches exactly three CJK characters. In UTF-8, this consumes between 9 and 12 bytes depending on whether plane 0 (BMP, 3 bytes) or plane 2 (SIP, 4 bytes) ideographs are present.
- In contrast, VPS 2.1 `@-0!3` matches exactly 3 bytes.

### 4.2. Malformed UTF-8 Handling

If the input stream contains an invalid UTF-8 byte sequence (e.g., an unexpected continuation byte, an overlong sequence, or a truncated sequence):
- The scalar decoder does not throw a panic or crash.
- A malformed byte is treated as an isolated invalid byte matching only raw byte atoms or failing scalar predicates.
- Subsequent decoding resumes at the next valid UTF-8 boundary according to the Unicode standard "maximal subpart" rule.

### 4.3. Byte Offset Reporting

All match results, captures, and replacement indices returned by `virgex` and `pattern.Pattern`:
- Report indices as **byte offsets** relative to the beginning of the UTF-8 input string.
- This guarantees $O(1)$ substring slicing via `str_slice(s, start, end)` without requiring $O(N)$ scalar index translation.

---

## 5. Compatibility & Migration Boundary

1. Existing patterns using ASCII atoms (`@0`, `@AZ`, `@az`, `@Az0`, and two-digit ranges) retain exact byte-oriented execution.
2. The presence of any extended scalar atom (`@cjk`, `@hangul`, `@hiragana`, `@katakana`, `@alpha`, `@digit`, `@space`) in a VPS pattern automatically signals scalar-aware compilation in the pattern lowering pass.
3. Serialization via `virgex.toRegex()` translates scalar atoms to the standard PCRE / ECMAScript Unicode property equivalents (e.g. `\p{Script=Han}`).

---

## 6. Conformance Requirements

An implementation conforms to VIR-SPC-0027 if and only if:
1. It rejects attempts to split a valid multi-byte Unicode scalar across quantifier repetitions.
2. It correctly distinguishes BMP ideographs (`U+4E00`..`U+9FFF`) and supplementary plane ideographs (`U+20000`..`U+2A6DF`).
3. It preserves linear-time $O(M \cdot N)$ matching complexity on the Thompson NFA engine without backtracking explosion.

---

## 7. Revision History

| Date | Version | Change |
|---|---|---|
| 2026-11-03 | 2.2.0 | Canonical release of VPS Unicode Scalar and CJK matching specification resolving VIR-ISS-0010 |
