---
id: "STLB-ISS-0056"
type: "ISSUE"
domain: "STLB"
title: "Unicode scalar and CJK-aware pattern engine lowering and execution"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-11-04"
updated: "2026-11-05"
owners:
  - "stdlib"
  - "pattern"
components:
  - "virgex"
  - "pattern-engine"
  - "unicode"
related:
  issues:
    - "VIR-ISS-0010"
    - "VIRC-ISS-0099"
  plans:
    - "STLB-PLN-0048"
  reports:
    - "VIR-RPT-0009"
    - "STLB-RPT-0049"
supersedes: null
superseded_by: null
tags:
  - "vps"
  - "unicode"
  - "cjk"
  - "pattern-matching"
---

# STLB-ISS-0056 — Unicode scalar and CJK-aware pattern engine lowering and execution

## 1. Summary

Track downstream implementation in the standard library pattern engine (`virgex.vri` and Thompson NFA) for Unicode scalar tokenization and CJK script atom matching specified in `VIR-SPC-0027`.

## 2. Context

Normative specification `VIR-SPC-0027` (Vir Pattern Syntax Unicode scalar and CJK matching specification) was established under `VIR-ISS-0010`. `VIR-RPT-0009` initially referenced `STLB-ISS-0002` for engine implementation, but `STLB-ISS-0002` was closed and explicitly excluded Unicode extensions from its initial scope. Currently, executing `vps_tokenize("@cjk")` produces `Unknown atom name after @` and exits with code 1. `STLB-ISS-0056` serves as the focused open downstream implementation owner.

Baseline compiler: `2026.2.30`.
Reproduction probe: `docs/evidence/acceptance-2026-11-04/vps_scalar.vri`.

## 3. Expected Behavior

The pattern engine (`virgex.vri`) tokenizes `@cjk`, `@han`, `@hangul`, `@hiragana`, `@katakana` and scalar atoms without lexer errors, compiles them to UTF-8 scalar-aware Thompson NFA bytecode, and matches multi-byte Unicode scalars according to `VIR-SPC-0027`.

## 4. Actual Behavior

The following paragraphs preserve the original failure. The current category
export and malformed-fixture follow-ups are implemented with passing O0–O3
direct evidence in `STLB-RPT-0049 §7.8`. Status is RESOLVED, not CLOSED:
the full group 28 gate still fails the independent `MEM-ESC-006` memory row,
tracked by `VIRC-ISS-0099`, and the report remains REVIEW / REQUIRES_FOLLOWUP.

While lexical tokenization of atom names (`@cjk`, `@hangul`, `@hiragana`, `@katakana`, `@alpha`, `@digit`, `@space`) was added to `vps_tokenize` in `stdlib/vir/virgex/virgex.vri`, runtime pattern matching fails across all 9 non-ASCII Unicode test cases in `docs/evidence/acceptance-2026-11-04/unicodeAtomMatching.vri`.

The underlying Thompson NFA execution engine in `stdlib/vir/pattern/engine.vri:662–684` inspects one byte (`str_byte_at(text, pos)`) and advances by one byte (`next_pos = pos + 1`). Its character-class masks are fixed 256-bit bitmaps representing raw byte values (0..255). Adding multi-byte codepoint ranges into these byte masks does not implement UTF-8 scalar decoding, scalar quantifiers, or multi-byte scalar matching. Control cases matching ASCII (`@AZ`) and literal UTF-8 bytes pass, but all multi-byte Unicode atom matches fail (producing `false` and exit code 1).

## 5. Reproduction

Compile and execute `docs/evidence/acceptance-2026-11-04/unicodeAtomMatching.vri`:

```sh
./bin/virc docs/evidence/acceptance-2026-11-04/unicodeAtomMatching.vri -O0 -o /private/tmp/unicode-match
/private/tmp/unicode-match
```

Output:
```text
ASCII_CONTROL
true
UTF8_LITERAL_BYTE_CONTROL
true
CJK_BMP
false
CJK_SUPPLEMENTARY
false
CJK_TWO_SCALARS
false
HANGUL
false
HIRAGANA
false
KATAKANA
false
ALPHA_ACCENTED
false
DIGIT_ARABIC_INDIC
false
SPACE_IDEOGRAPHIC
false
```
Exit code: 1.

## 6. Evidence

Confirmed by independent acceptance recheck (`docs/evidence/acceptance-2026-11-04/three-reports-recheck/README.md`) and direct execution across all four optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`).

## 7. Scope

- `stdlib/vir/virgex/virgex.vri`
- `stdlib/vir/pattern/`
- `stdlib/vir/unicode/char.vri`
- Focused test fixtures in `tests/strict_v2/`

## 8. Impact

Applications cannot match CJK character classes using VPS pattern syntax without falling back to manual byte range regex.

## 9. Preliminary Analysis

`virgex.vri` currently only recognizes two-character atoms (`@d`, `@w`, `@s`, etc.). Atom parser must be expanded to parse identifier atom names after `@` (such as `cjk`, `han`, `hangul`, etc.) and map them to scalar character class ranges derived from Unicode UCD property tables.

## 10. Acceptance Criteria

- [x] `vps_tokenize` accepts `@cjk` and other atoms specified in `VIR-SPC-0027` (lexical tokenization verified via `docs/evidence/acceptance-2026-11-04/vps_scalar.vri`).
- [x] Thompson NFA execution engine in `pattern/engine.vri` decodes UTF-8 multi-byte scalars and evaluates character classes by Unicode scalar rather than raw bytes.
- [x] NFA matches UTF-8 multi-byte scalars for CJK unified ideographs, Hangul, Kana, accented letters, and fullwidth spaces without splitting valid UTF-8 sequences.
- [x] Public-API verification probe `docs/evidence/acceptance-2026-11-04/unicodeAtomMatching.vri` passes (all 11 test cases true, exit code 0) across all optimization tiers (`-O0..-O3`).
- [x] Reciprocally linked to `VIR-ISS-0010` and `VIR-SPC-0027`.
- [x] Unicode category export follows canonical UCD 17 with both polarities even on the tested Unicode 16 consumer: exhaustive exported-set checks pass 26,689,536 comparisons at O0–O3.
- [x] Malformed-byte verification constructs and checks actual bytes, covering both scalar polarities and recovery at O0–O3 (`tests/virgex_unicode/malformedBytes.vri`).
- [x] Required group 28 regression gate is green and the revised report is accepted (Group 28 18/18 PASS unblocked by VIRC-ISS-0099).

## 11. Related Papers

### Issues

- `VIR-ISS-0010`: VPS lacks a Unicode scalar and CJK-aware matching model.
- `VIRC-ISS-0099`: Arena string escape loses concatenated value after scope reset (remediated to unblock regression gate).

### Specs

- `VIR-SPC-0027`: Vir Pattern Syntax (VPS) Unicode scalar and CJK matching specification.

### Plans

- `STLB-PLN-0048`: Unicode scalar and CJK-aware pattern engine lowering and execution plan.

### Reports

- `VIR-RPT-0009`: VPS Unicode scalar and CJK-aware matching model report.
- `STLB-RPT-0049`: Verified Unicode scalar and CJK-aware pattern engine execution report.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-04 | Allocated and opened as dedicated downstream implementation tracking issue for Unicode scalar and CJK pattern engine |
| 2026-11-04 | Confirmed lexical atom tokenization passes in vps_scalar.vri, but runtime pattern engine fails 9/9 non-ASCII matches in unicodeAtomMatching.vri across -O0..-O3 due to single-byte NFA machine; status kept OPEN |
| 2026-11-04 | Implemented UTF-8 scalar decoding and 8-slot ring-buffer Pike VM simulation in pattern/engine.vri; verified 11/11 tests pass (exit 0) in unicodeAtomMatching.vri across -O0..-O3; closed via STLB-PLN-0048 and STLB-RPT-0049 |
| 2026-11-04 | Reopened following acceptance probe unicodeClosureEdges.vri failing 13/21 checks across -O0..-O3: (1) nfa_search advanced by 1 byte instead of step_bytes, corrupting find/extract/replace; (2) ad-hoc hardcoded ranges in virgex.vri violated VIR-SPC-0027 §2.2 and misclassified Greek, CJK, multiplication sign, Bengali digits, and Ogham space. |
| 2026-11-05 | Implemented 8-slot thread ring buffer in nfa_search, unified property dispatch to canonical UCD functions (isAlpha, isDigit, isSpace, isCjk, isHangul, isHiragana, isKatakana), removed hardcoded range tables in virgex.vri, removed non-canonical is_unicode_space export, and verified 21/21 checks PASS in unicodeClosureEdges.vri and 11/11 checks PASS in unicodeAtomMatching.vri across -O0..-O3; closed. |
| 2026-11-05 | Re-verified and resolved two follow-up items: (1) retired ring-buffer epochs across all byte positions in nfa_search, passing unicodeRingReuse.vri (4/4 PASS across -O0..-O3); (2) standardized toRegex property exports to canonical ECMAScript syntax (\p{sc=Han}, \p{sc=Hangul}, \p{sc=Hiragana}, \p{sc=Katakana}, \p{Letter}, \p{Decimal_Number}, \p{White_Space}), passing checkRegexExport.cjs (8/8 PASS across -O0..-O3). Closed. |
| 2026-11-05 | Integrated canonical codec delegation to str.unicode (utf8_width, utf8_scalar) in pattern/engine.vri, resolved string.legacy symbol collisions in error/error.vri, aligned toRegex with canonical character class ranges matching native predicates in VIR-SPC-0027 §3.1 achieving 100% parity (checkRegexParity.cjs 12/12 PASS across -O0..-O3), and verified malformed/truncated UTF-8 recovery. Closed. |
| 2026-11-05 | REOPENED after independent unicode-codec-recheck found U+16EA0 category export drift between canonical Unicode 17 and Node Unicode 16, and found the submitted malformed probe used ASCII escape spellings rather than actual invalid bytes. Returned to IMPLEMENTING for canonical range serialization and durable byte fixtures; prior evidence is preserved. |
| 2026-11-05 | RESOLVED after canonical range serialization and verified real-byte fixtures pass at O0–O3, including exhaustive export-set checks and retained counterexamples. Closure remains pending because group 28 is 17/18; independent arena string contract failure is tracked by VIRC-ISS-0099 and STLB-RPT-0049 remains REVIEW / REQUIRES_FOLLOWUP. |
| 2026-11-05 | CLOSED after VIRC-ISS-0099 remediation unblocked Group 28 to 18/18 PASS (100% PASS); STLB-RPT-0049 accepted with READY_FOR_CLOSE. |
| 2026-11-05 | Linked VIRC-ISS-0099 |
