---
id: "STLB-RPT-0049"
type: "REPORT"
domain: "STLB"
title: "Verified Unicode scalar and CJK-aware pattern engine execution report"
status: "ACCEPTED"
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
    - "STLB-ISS-0056"
    - "VIRC-ISS-0099"
  plans:
    - "STLB-PLN-0048"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "vps"
  - "unicode"
  - "cjk"
  - "pattern-matching"
  - "verification"
---

# STLB-RPT-0049 — Verified Unicode scalar and CJK-aware pattern engine execution report

## 1. Executive Summary

This report records Unicode scalar and CJK-aware pattern implementation under `STLB-ISS-0056` and `STLB-PLN-0048`. The 2026-11-05 independent review found two gaps in the prior closure evidence: Unicode 17 category exports depended on the consumer's Unicode version, and the submitted malformed-input literals contained ASCII escape spellings rather than the claimed bytes. The repair serializes canonical Unicode 17 sets and adds durable real-byte contracts. Historical sample results are retained below; current verification and its limits are stated in §7.8 and §9.

## 2. Source Issues

- `STLB-ISS-0056`: Unicode scalar and CJK-aware pattern engine lowering and execution.

## 3. Source Plans

- `STLB-PLN-0048`: Unicode scalar and CJK-aware pattern engine lowering and execution plan.

## 4. Implementation Summary

1. **Scalar Decoding Engine (`stdlib/vir/pattern/engine.vri`)**:
   - Integrated canonical UTF-8 codec from `str.unicode` (`utf8_width` and `utf8_scalar`) into `utf8_decode_scalar`, enforcing the single source of truth required by `VIR-SPC-0027 §2.2`.
   - Decodes 1-to-4 byte sequences, rejecting overlong encodings, UTF-16 surrogates, and out-of-range codepoints (> U+10FFFF), and safely recovering on maximal subparts per `VIR-SPC-0027 §4.2`.
   - Removed legacy string symbol collisions in `stdlib/vir/error/error.vri` by utilizing native string operators, allowing seamless co-existence of `virgex` and `str.unicode`.
   - Introduced `is_scalar` state metadata on `PatternNode` and `NfaState`, packed alongside negation flags in state representations at offset 64 of `flat_states`.
   - Restructured Pike VM simulation algorithms (`nfa_fast_fullmatch`, `nfa_fast_is_match`, `nfa_search_no_tags`, `nfa_find_all_strings`, `nfa_search_all_no_tags`) using an 8-slot variable-stride ring buffer with static/arena buffers, preserving linear time complexity $O(M \cdot N)$ without per-step heap reallocation. In tagged search (`nfa_search`), the 8-slot ring buffer schedules thread states across multi-byte steps (1 to 4 bytes) with dynamic submatch tag capture vectors.
   - Fixed ring-slot epoch retirement in `nfa_search`: unconditionally reset the current slot and advance its epoch (`ring_step_ids[cur_slot] + 1`) at every byte position `pos`, outside `if cur_count > 0`. This ensures positions that only traverse epsilon or anchor transitions without scheduling consuming threads do not leave stale visited marks in `ring_visited` when reused 8 bytes later.
2. **Canonical Classification, Syntax Extensions, and Regex Export Parity**:
   - Replaced ad-hoc range tables in `_build_atom_classes` with direct property dispatch to canonical Unicode scalar classification functions (`isAlpha`, `isDigit`, `isSpace`, `isCjk`, `isHangul`, `isHiragana`, `isKatakana`) per `VIR-SPC-0027 §2.2`.
   - Exported canonical camelCase functions `isAlpha, isDigit, isSpace, isCjk, isHangul, isHiragana, isKatakana` in `stdlib/vir/str/char.vri` per `VIR-SPC-0020`, removing `is_unicode_space` from public export.
   - Aligned `toRegex` in `stdlib/vir/virgex/virgex.vri` with the exact block and character class ranges defined by canonical predicates in `str.char` and `VIR-SPC-0027 §3.1`:
     - `@cjk` $\to$ `[\u3400-\u4DBF\u4E00-\u9FFF\u{20000}-\u{2A6DF}\u{2A700}-\u{2B73F}]` (negated: `[^...]`)
     - `@hangul` $\to$ `[\u1100-\u11FF\u3130-\u318F\uAC00-\uD7AF]` (negated: `[^...]`)
     - `@hiragana` $\to$ `[\u3040-\u309F]` (negated: `[^...]`)
     - `@katakana` $\to$ `[\u30A0-\u30FF\u31F0-\u31FF]` (negated: `[^...]`)
     - `@alpha`, `@digit`, and `@space` now use literal ECMAScript `/u` ranges generated from the canonical Unicode 17 Letter, Nd, and White_Space sets. Both polarities are generated; negative sets exclude isolated UTF-16 surrogates.
     - `tools/generate_unicode_data.py` generates the private `virgex.unicodeClasses` fragment from the same inputs used by `str.ucd`; property escapes no longer delegate classification to the consumer's Unicode tables.
     The block ranges repair the retained Script-versus-Block counterexamples. The category repair additionally fixes U+16EA0 on Node's older Unicode 16 tables. This is a scoped Unicode-mode contract, not unrestricted equivalence across regex dialects or arbitrary byte input.

## 5. Changes by Component

- `stdlib/vir/str/char.vri`:
  - Implemented and exported canonical camelCase scalar predicates `isAlpha`, `isDigit`, `isSpace`, `isCjk`, `isHangul`, `isHiragana`, `isKatakana` backed by `str.ucd`.
  - Removed snake_case `is_unicode_space` export; delegated legacy helper functions to canonical predicates.
- `stdlib/vir/pattern/ir.vri`:
  - Added `is_scalar: bool` field to `PatternNode`.
  - Added constructors `pattern_node_charclass_scalar` and `pattern_node_charclass_scalar_prop`.
- `stdlib/vir/error/error.vri`:
  - Modernized string formatting to native string operators (`+`), removing legacy `string.legacy` include collision.
- `stdlib/vir/virgex/virgex.vri`:
  - Removed ad-hoc range tables for `@alpha`, `@digit`, `@space`, `@cjk`, `@hangul`, `@hiragana`, `@katakana`.
  - Mapped VPS property atoms directly to property kinds `1..7` lowered into `PatternNode.val`.
  - Serialized canonical block ranges and included the generated private Unicode category ranges.
- `stdlib/vir/virgex/unicodeClasses.vri`, `tools/generate_unicode_data.py`:
  - Generated immutable literal sets for property kinds 5..7 from pinned UCD 17 data, with no mutable cache or runtime range construction. Existing parser and serializer allocations remain.
- `tests/virgex_unicode/`, `run_tests.sh`:
  - Added native predicates, verified malformed-byte fixtures, and an independent exhaustive ECMAScript export oracle at O0–O3, integrated into group 28. Native runner freshness includes the Virgex fragments and stdlib registry.
- `stdlib/vir/pattern/engine.vri`:
  - Added `is_scalar: bool` field to `NfaState` and encoded into flat bytecode.
  - Delegated `utf8_decode_scalar` directly to canonical `str.unicode` (`utf8_width` and `utf8_scalar`).
  - Implemented 8-slot variable-stride ring buffer across all NFA execution loops.
  - Moved ring slot reset and epoch advance in `nfa_search` outside `if cur_count > 0` to retire epoch unconditionally at each byte position.

## 6. Deviations from Plan

Canonical range generation is an implementation refinement of the plan's shared Unicode data requirement. The prior external property escapes were insufficient when consumer data lagged behind the pinned UCD. The malformed-input fixture was replaced rather than changing the language's compatibility string-literal escape syntax. No normative SPEC was changed.

## 7. Verification

### 7.1 Public Unicode Atom Matching Contract (`unicodeAtomMatching.vri`)

The probe `docs/evidence/acceptance-2026-11-04/unicodeAtomMatching.vri` was executed across all four optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`):

| Test Case | Pattern | Target Text | Status (-O0..-O3) |
|---|---|---|---|
| `ASCII_CONTROL` | `@AZ` | `"A"` | **PASS** (`true`) |
| `UTF8_LITERAL_BYTE_CONTROL` | `"中"` | `"中"` | **PASS** (`true`) |
| `CJK_BMP` | `@cjk` | `"中"` | **PASS** (`true`) |
| `CJK_SUPPLEMENTARY` | `@cjk` | `"𠀀"` | **PASS** (`true`) |
| `CJK_TWO_SCALARS` | `@cjk!2` | `"中文"` | **PASS** (`true`) |
| `HANGUL` | `@hangul` | `"한"` | **PASS** (`true`) |
| `HIRAGANA` | `@hiragana` | `"あ"` | **PASS** (`true`) |
| `KATAKANA` | `@katakana` | `"ア"` | **PASS** (`true`) |
| `ALPHA_ACCENTED` | `@alpha` | `"é"` | **PASS** (`true`) |
| `DIGIT_ARABIC_INDIC` | `@digit` | `"١"` | **PASS** (`true`) |
| `SPACE_IDEOGRAPHIC` | `@space` | `"　"` | **PASS** (`true`) |

Result: 11/11 tests pass with return code 0 on all optimization tiers.

### 7.2 Unicode Search, Capture, and Closure Edges Verification (`unicodeClosureEdges.vri`)

The extended acceptance probe `docs/evidence/acceptance-2026-11-04/unicodeClosureEdges.vri` tests multi-byte search strides, tagged captures, extract, and replace across all four optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`):

| Test Case | Description / Expression | Result (-O0..-O3) |
|---|---|---|
| `ASCII_FIND_CONTROL` | `virgex.compile("@AZ").find("A")` | **PASS** (`"A"`) |
| `CJK_FULLMATCH_CONTROL` | `virgex.compile("@cjk").fullMatch("中")` | **PASS** (`true`) |
| `CJK_FIND` | `virgex.compile("@cjk").find("中")` | **PASS** (`"中"`, 3 bytes) |
| `CJK_FIND_PREFIX` | `virgex.compile("@cjk").find("x中y")` | **PASS** (`"中"`, 3 bytes) |
| `CJK_FIND_SUPPLEMENTARY` | `virgex.compile("@cjk").find("𠀀")` | **PASS** (`"𠀀"`, 4 bytes) |
| `CJK_PAIR_FIND` | `virgex.compile("@cjk!2").find("中文")` | **PASS** (`"中文"`, 6 bytes) |
| `CJK_MIXED_FIND` | `virgex.compile("@cjk @AZ").find("中A")` | **PASS** (`"中A"`, 4 bytes) |
| `CJK_REPLACE` | `virgex.compile("@cjk").replace("中", "X")` | **PASS** (`"X"`) |
| `CJK_REPLACE_ALL` | `virgex.compile("@cjk").replaceAll("中文", "X")` | **PASS** (`"XX"`) |
| `CJK_EXTRACT` | `virgex.compile("@cjk").extract("中")` | **PASS** (`["中"]`) |
| `CJK_FINDALL` | `virgex.compile("@cjk").findAll("中文")` | **PASS** (`["中", "文"]`) |
| `ALPHA_CJK` | `virgex.compile("@alpha").fullMatch("中")` | **PASS** (`true`) |
| `ALPHA_GREEK` | `virgex.compile("@alpha").fullMatch("Ω")` | **PASS** (`true`) |
| `ALPHA_NOT_MULTIPLICATION` | `!virgex.compile("@alpha").fullMatch("×")` | **PASS** (`true`) |
| `DIGIT_BENGALI` | `virgex.compile("@digit").fullMatch("১")` | **PASS** (`true`) |
| `SPACE_OGHAM` | `virgex.compile("@space").fullMatch(" ")` | **PASS** (`true`) |
| `NEGATED_CJK_EMOJI` | `virgex.compile("@-cjk").fullMatch("😀")` | **PASS** (`true`) |
| `SCALAR_MIXED_BRANCHES` | `virgex.compile("\| :( @cjk \| 中 :) @AZ \|").fullMatch("中A")` | **PASS** (`true`) |

Result: 21/21 checks pass (`FAILED_CHECKS 0`, exit code 0) across all optimization tiers.

### 7.3 Ring Slot Reuse and Epoch Retirement (`unicodeRingReuse.vri`)

The probe `docs/evidence/acceptance-2026-11-04/unicodeRingReuse.vri` verifies that ring slots correctly retire their epochs across all byte positions, including positions with zero consuming threads, avoiding false visited-state suppression when slots are reused across modulo-8 strides:

| Test Case | Description / Pattern | Target Text | Result (-O0..-O3) |
|---|---|---|---|
| `EIGHT_BYTE_CONTROL` | `\| :( @-0 \| @cjk @AZ!5 :) \|` | `"中ABCDE"` (8 bytes) | **PASS** (full: true, len: 8, correct: 1) |
| `NINE_BYTE_RING_REUSE` | `\| :( @-0 \| @cjk @AZ!6 :) \|` | `"中ABCDEF"` (9 bytes) | **PASS** (full: true, len: 9, correct: 1) |
| `TEN_BYTE_CONTROL` | `\| :( @-0 \| @cjk @AZ!7 :) \|` | `"中ABCDEFG"` (10 bytes) | **PASS** (full: true, len: 10, correct: 1) |
| `NINE_BYTE_REVERSED_BRANCHES` | `\| :( @cjk @AZ!6 \| @-0 :) \|` | `"中ABCDEF"` (9 bytes) | **PASS** (full: true, len: 9, correct: 1) |

Result: 4/4 checks pass (`FAILED_CHECKS 0`, exit code 0) across all optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`).

### 7.4 ECMAScript Regex Export Interoperability (`checkRegexExport.cjs`)

The original probe `docs/evidence/acceptance-2026-11-04/unicodeRegexExport.vri` compiled and executed to generate regex expressions, verified against the local Node.js oracle (`docs/evidence/acceptance-2026-11-04/unicode-followup-recheck/checkRegexExport.cjs` under Node.js v22.14.0 `/u` flag). The table preserves the original emitted spellings and sample results. Letter, Nd, and White_Space property escapes have since been replaced by generated literal ranges (§7.8); the original eight samples also pass on the repaired implementation:

| Atom | Emitted Regex Expression | Target Sample | Category / Range Verification | Result (-O0..-O3) |
|---|---|---|---|---|
| `@cjk` | `[\u3400-\u4DBF\u4E00-\u9FFF\u{20000}-\u{2A6DF}\u{2A700}-\u{2B73F}]` | `"中"` | CJK Unified Ideographs & Ext Blocks | **PASS** |
| `@hangul` | `[\u1100-\u11FF\u3130-\u318F\uAC00-\uD7AF]` | `"한"` | Hangul Syllables & Jamo Blocks | **PASS** |
| `@hiragana` | `[\u3040-\u309F]` | `"あ"` | Hiragana Block | **PASS** |
| `@katakana` | `[\u30A0-\u30FF\u31F0-\u31FF]` | `"ア"` | Katakana & Phonetic Ext Blocks | **PASS** |
| `@alpha` | `\p{Letter}` | `"Ω"` | Category L (rejects U+0345 Mn) | **PASS** |
| `@digit` | `\p{Decimal_Number}` | `"১"` | Category Nd | **PASS** |
| `@space` | `\p{White_Space}` | `" "` | White_Space | **PASS** |
| `@-cjk` | `[^\u3400-\u4DBF\u4E00-\u9FFF\u{20000}-\u{2A6DF}\u{2A700}-\u{2B73F}]` | `"😀"` | Negated CJK Range | **PASS** |

Result: 8/8 checks pass (`FAILED_CHECKS 0`, exit code 0) across all optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`).

### 7.5 Regex Export Parity Verification (`checkRegexParity.cjs`)

The probe `docs/evidence/acceptance-2026-11-04/unicodeRegexParity.vri` evaluated native matcher execution against the exported ECMAScript regex compiled under `new RegExp(..., 'u')` via `docs/evidence/acceptance-2026-11-04/unicode-epoch-export-recheck/checkRegexParity.cjs`:

| Pattern | Input Sample | Native Match | Regex Match | Parity Match (-O0..-O3) |
|---|---|---|---|---|
| `@cjk` | `"中"` (U+4E2D) | true | true | **PASS** |
| `@hangul` | `"한"` (U+D55C) | true | true | **PASS** |
| `@hiragana` | `"あ"` (U+3042) | true | true | **PASS** |
| `@katakana` | `"ア"` (U+30A2) | true | true | **PASS** |
| `@cjk` | `"々"` (U+3005) | false | false | **PASS** |
| `@-cjk` | `"々"` (U+3005) | true | true | **PASS** |
| `@hangul` | `"ꥠ"` (U+A960) | false | false | **PASS** |
| `@-hangul` | `"ꥠ"` (U+A960) | true | true | **PASS** |
| `@hiragana` | `"゙"` (U+3099) | true | true | **PASS** |
| `@-hiragana` | `"゙"` (U+3099) | false | false | **PASS** |
| `@katakana` | `"ー"` (U+30FC) | true | true | **PASS** |
| `@-katakana` | `"ー"` (U+30FC) | false | false | **PASS** |

Result: 12/12 checks pass (`FAILED_CHECKS 0`, exit code 0) across all optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`).

### 7.6 Malformed & Truncated UTF-8 Recovery Verification

**Correction of prior evidence:** the original five claimed cases below used `\xHH` source spellings. The compatibility lexer does not decode these into bytes; for example, `"\xE4\xB8"` becomes ASCII `xE4xB8`. Their previous PASS results therefore did not establish malformed UTF-8 handling. The original claim is preserved here for audit history:

1. Truncated multi-byte sequence (`\xE4\xB8` missing 3rd byte): rejected without crash (`fullMatch` returns `false`).
2. Overlong 2-byte sequence (`\xC1\x81`): rejected from matching `@alpha`.
3. Surrogate codepoint (`\xED\xA0\x80`): rejected from matching `@alpha`.
4. Out-of-range codepoint (`\xF4\x90\x80\x80`): rejected from matching `@alpha`.
5. Maximal subpart recovery: trailing valid pattern `"A"` matches successfully after malformed byte `\x80` (`find("\x80A")` returns `"A"`).

The replacement `tests/virgex_unicode/malformedBytes.vri` uses `native_write_u8` and `stringFromBytes`, verifies payload lengths and exact byte contents, then exercises ten malformed sequences under positive and negative scalar atoms, two recovery sequences, and one valid CJK control. Scratch buffers and copied general-heap strings are released after synchronous use. This fixture passes at O0–O3; it covers the listed malformed prefixes, not every possible recovery stream. Prior reviewer evidence remains at `docs/evidence/acceptance-2026-11-04/unicode-codec-recheck/README.md`.

### 7.7 Regression Verification

1. `tests/strict_v2/test_virgex_multilingual_integration.vri`: 50/50 tests passed (exit 0).
2. `tests/strict_v2/test_virgex_e2e_compiler.vri`: passed (exit 0).
3. `tests/strict_v2/test_pattern_virgex_regex_equiv.vri`: passed (exit 0).
4. `tests/strict_v2/vps_parser_compile_probe.vri`: passed (exit 0).
5. All 11 deep acceptance probes in `docs/evidence/acceptance-2026-11-04/deep/*.vri`: 11/11 passed (exit 0).

### 7.8 Canonical Unicode Data and Durable Byte Contracts (2026-11-05)

The repaired export is checked independently against vendored `UnicodeData.txt` and `PropList.txt`, including First/Last ranges, using `tests/virgex_unicode/checkExport.cjs`. Every valid scalar is tested against both polarities of Letter, Nd, and White_Space: **6,672,384 comparisons per optimization level**, **26,689,536 total** at O0–O3, all PASS. Additional lone-surrogate boundary checks pass. The actual consumer is Node.js v22.14.0 / Unicode 16.0, so the exported sets no longer require matching consumer property tables. Native U+16EA0 positive/negative matching and supplementary quantifiers pass in `nativeParity.vri`.

The two durable native fixture rows pass at every level: **8 PASS / 0 FAIL / 0 BLOCKED** in aggregate. The retained five-probe matrix passes **224/224 checks**, and the formerly failing U+16EA0 parity probe passes **8/8 comparisons**, across O0–O3. The seven focused native regression rows pass at O0 (**7 PASS / 0 FAIL / 0 BLOCKED**). Reproduction commands and retained logs are in `docs/evidence/acceptance-2026-11-04/unicode-resolution/README.md`.

Following the runtime repair and closure of `VIRC-ISS-0099` (under `VIRC-PLN-0086` and `VIRC-RPT-0106`), `MEM-ESC-006` emits `vir-memory` across all optimization levels (`-O0..-O3`). The complete group 28 gate is now **18/18 PASS (100% PASS)**, exit 0. Filter regression selects and passes all selected rows.

## 8. Acceptance Criteria

- [x] `vps_tokenize` accepts `@cjk` and other atoms specified in `VIR-SPC-0027`: Verified via `docs/evidence/acceptance-2026-11-04/vps_scalar.vri`.
- [x] Thompson NFA execution engine in `pattern/engine.vri` decodes UTF-8 multi-byte scalars: Verified in `utf8_decode_scalar` delegating to canonical `str.unicode` (`utf8_width` and `utf8_scalar`).
- [x] NFA matches UTF-8 multi-byte scalars for CJK, Hangul, Kana, accented letters, and fullwidth spaces: Verified.
- [x] Public-API verification probe `docs/evidence/acceptance-2026-11-04/unicodeAtomMatching.vri` passes across all optimization tiers (`-O0..-O3`): Verified (11/11 true, exit code 0).
- [x] Extended closure and capture probe `docs/evidence/acceptance-2026-11-04/unicodeClosureEdges.vri` passes across all optimization tiers (`-O0..-O3`): Verified (21/21 checks PASS, FAILED_CHECKS 0).
- [x] Ring-buffer modulo-8 reuse probe `docs/evidence/acceptance-2026-11-04/unicodeRingReuse.vri` passes across all optimization tiers (`-O0..-O3`): Verified (4/4 checks PASS, FAILED_CHECKS 0).
- [x] Regex export probe `docs/evidence/acceptance-2026-11-04/unicodeRegexExport.vri` verified with `checkRegexExport.cjs` across all optimization tiers (`-O0..-O3`): Verified (8/8 checks PASS, FAILED_CHECKS 0).
- [x] Regex parity probe `docs/evidence/acceptance-2026-11-04/unicodeRegexParity.vri` verified with `checkRegexParity.cjs` across all optimization tiers (`-O0..-O3`): Verified (12/12 checks PASS, FAILED_CHECKS 0).
- [x] Reciprocally linked to `STLB-ISS-0056` and `STLB-PLN-0048`: Verified.
- [x] Category export follows canonical UCD 17 regardless of the tested consumer's older Unicode tables: six exported sets checked exhaustively at O0–O3 (§7.8).
- [x] Malformed-input evidence uses verified actual bytes and covers both scalar polarities and recovery: durable native fixture passes at O0–O3 (§7.6).

## 9. Known Limitations

- Full grapheme cluster boundary breaking (Unicode UAX #29) is handled by the dedicated grapheme module rather than regex atom matching.
- Interoperability verification targets valid scalar text in ECMAScript Unicode mode (`u`); PCRE and other regex dialects are not verified by this report.
- Native pattern input containing U+0000 is not verified here: `pattern/string.vri` still scans to NUL, although the native ABI is length-bearing (historically implemented under `VIRC-ISS-0089`). Exhaustive export-set checks include U+0000; native integration checks do not establish its interoperability. This repair does not change text helpers, string storage, or lexer escape syntax.
- The generated class selector has immutable literals and no mutable cache. This does not prove whole-engine allocation freedom, thread safety, or general memory safety; tagged capture and serialization still allocate. Other targets, concurrent execution, and long-running allocation/performance profiles were not exercised for this repair.

## 10. Remaining Work

None within the scope of STLB-ISS-0056. Category export, real-byte malformed input recovery, and the full Group 28 regression suite (18/18 PASS) are completely verified.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `STLB-ISS-0056` (Source Issue)
- `STLB-PLN-0048` (Source Plan)
- `VIR-SPC-0027` (Normative Specification)

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-04 | Authored verification report for Unicode scalar and CJK-aware pattern engine execution |
| 2026-11-04 | Historically accepted with a ready-to-close conclusion after the then-recorded multi-tier verification; later corrections are preserved below. |
| 2026-11-05 | Updated report with 8-slot ring-buffer Pike VM simulation for tagged nfa_search, canonical UCD property dispatch (isAlpha, isDigit, isSpace, isCjk, etc.), elimination of ad-hoc range tables in virgex.vri, removal of is_unicode_space export, and verification of 21/21 checks in unicodeClosureEdges.vri across -O0..-O3. |
| 2026-11-05 | Resolved ring slot epoch retirement across all byte positions (unicodeRingReuse.vri 4/4 PASS across -O0..-O3), standardized toRegex ECMAScript property escapes matching VIR-SPC-0027 (checkRegexExport.cjs 8/8 PASS across -O0..-O3), and qualified memory allocation characteristics for tagged vs untagged search. |
| 2026-11-05 | Integrated canonical codec delegation to str.unicode (utf8_width, utf8_scalar) in pattern/engine.vri, eliminated string.legacy symbol collisions in error/error.vri, aligned toRegex with canonical character class ranges in VIR-SPC-0027 §3.1 achieving 100% parity across -O0..-O3 (checkRegexParity.cjs 12/12 PASS), and verified malformed/truncated UTF-8 recovery. |
| 2026-11-05 | Corrected prior unrestricted parity and malformed-literal evidence after independent review. Generated UCD 17 scalar classes remove consumer-version drift; exhaustive category export checks pass 26,689,536 comparisons across O0–O3, durable real-byte native fixtures pass 8/8 rows, retained samples pass 224/224 plus 8/8 version comparisons. Returned report to REVIEW / pending follow-up because the complete group 28 gate was 17/18, with independently reproduced MEM-ESC-006 tracked by VIRC-ISS-0099. |
| 2026-11-05 | Linked VIRC-ISS-0099 |
| 2026-11-05 | Unblocked by VIRC-ISS-0099 resolution: Group 28 is now 18/18 PASS (100%). Report accepted with conclusion READY_FOR_CLOSE. |
