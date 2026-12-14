---
id: "STLB-PLN-0048"
type: "PLAN"
domain: "STLB"
title: "Unicode scalar and CJK-aware pattern engine lowering and execution plan"
status: "COMPLETED"
created: "2026-11-04"
updated: "2026-11-04"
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
  plans: []
  reports:
    - "STLB-RPT-0049"
supersedes: null
superseded_by: null
tags:
  - "vps"
  - "unicode"
  - "cjk"
  - "pattern-matching"
---

# STLB-PLN-0048 — Unicode scalar and CJK-aware pattern engine lowering and execution plan

## 1. Objective

Implement complete UTF-8 scalar-aware pattern matching in the Vir standard library pattern engine (`stdlib/vir/pattern/engine.vri`, `ir.vri`, `virgex.vri`, and `str/char.vri`) per `VIR-SPC-0027`. Ensure that multi-byte Unicode scalar atoms (`@cjk`, `@hangul`, `@hiragana`, `@katakana`, `@alpha`, `@digit`, `@space`) and their negated forms evaluate against decoded Unicode scalars and advance the stream pointer by the decoded scalar's byte width, preserving linear-time Thompson NFA execution without catastrophic backtracking.

## 2. Source Issues

- `STLB-ISS-0056`: Unicode scalar and CJK-aware pattern engine lowering and execution.

## 3. Scope

### In Scope
- UTF-8 scalar decoding in `stdlib/vir/pattern/engine.vri` (`utf8_decode_scalar`) handling 1-to-4 byte UTF-8 sequences, rejecting UTF-16 surrogates, and recovering on maximal subparts.
- Scalar classification and flag tracking (`is_scalar: bool`) in `PatternNode` and `NfaState`.
- Thompson NFA simulation loop restructuring using an 8-slot variable-stride ring buffer across all search and match APIs.
- Extension of character class ranges in `stdlib/vir/virgex/virgex.vri` and `stdlib/vir/str/char.vri` for Unicode category Nd digits and Zs spaces.

### Out of Scope
- Full grapheme cluster boundary breaking (Unicode UAX #29) inside regex atom matching.

## 4. Current Architecture

Previously, the Thompson NFA engine in `stdlib/vir/pattern/engine.vri` operated strictly on single bytes (`str_byte_at(text, pos)`). Character class tests evaluated against 256-bit byte tables, and transitions always advanced the position by exactly 1 byte (`pos + 1`). Multi-byte UTF-8 sequences for non-ASCII scripts (such as CJK ideographs, Hangul syllables, or Kana) failed matching because multi-byte sequences were evaluated byte-by-byte against byte masks, rejecting multi-byte characters.

## 5. Proposed Architecture

1. **UTF-8 Scalar Decoder (`utf8_decode_scalar`)**: Decode valid 1-to-4 byte UTF-8 scalars (`U+0000`..`U+10FFFF`, excluding surrogate code points) with maximal subpart fallback for malformed sequences per `VIR-SPC-0027 §4.2`.
2. **Dual-Semantics Separation**:
   - Byte Mode: Standard byte atoms (`@0`, `@AZ`, `@az`, `@Az0`) and single-byte literals advance by 1 byte.
   - Scalar Mode: Property atoms (`@cjk`, `@hangul`, `@hiragana`, `@katakana`, `@alpha`, `@digit`, `@space`) advance by the decoded scalar byte length (`cp_len` = 1..4).
3. **Thompson NFA Variable-Stride Ring Buffer**: Maintain an 8-slot position-indexed ring buffer (`(pos + k) bit_and 7`) in `nfa_fast_fullmatch`, `nfa_fast_is_match`, `nfa_search_no_tags`, `nfa_find_all_strings`, and `nfa_search_all_no_tags`. Since variable-width transitions advance by at most 4 bytes, 8 slots prevent index collisions and guarantee strict $O(M \cdot N)$ execution without dynamic allocation or memory growth in simulation loops.
4. **Canonical Character Class Registries**: Expand `@digit` and `@space` classes to include Unicode Category Nd and Zs ranges per `VIR-SPC-0027 §2.2` and export `is_unicode_space` in `stdlib/vir/str/char.vri`.

## 6. Design Decisions

- **Ring Buffer vs Dynamic Queue**: Use an 8-slot fixed-size ring buffer for active state sets to maintain zero heap allocations per step during Pike VM execution.
- **Bitpacked State Metadata**: Pack the `is_scalar` flag into bit 1 at offset 64 of `flat_states` to preserve the 72-byte cache-aligned stride of flat NFA bytecode.

## 7. Implementation Plan

1. Phase 1: Update character classification in `stdlib/vir/str/char.vri` and atom definition in `stdlib/vir/virgex/virgex.vri`.
2. Phase 2: Add `is_scalar` field to `PatternNode` and `NfaState` in `stdlib/vir/pattern/ir.vri` and `engine.vri`.
3. Phase 3: Implement `utf8_decode_scalar` and 8-slot ring-buffer simulation across all matching loops in `stdlib/vir/pattern/engine.vri`.
4. Phase 4: Validate acceptance probe `unicodeAtomMatching.vri` across `-O0..-O3` and execute regression suites.

## 8. Compatibility

Fully backward-compatible with all existing ASCII patterns, Virgex syntax, and standard regex equivalences.

## 9. Migration

No breaking changes to public APIs. Existing pattern matching calls continue to work seamlessly.

## 10. Validation Plan

- Verify public acceptance probe `docs/evidence/acceptance-2026-11-04/unicodeAtomMatching.vri` across all 4 optimization levels (`-O0`, `-O1`, `-O2`, `-O3`).
- Run `tests/strict_v2/test_virgex_multilingual_integration.vri`, `tests/strict_v2/test_virgex_e2e_compiler.vri`, `tests/strict_v2/test_pattern_virgex_regex_equiv.vri`, and `tests/strict_v2/vps_parser_compile_probe.vri`.
- Verify all 11 deep acceptance probes in `docs/evidence/acceptance-2026-11-04/deep/*.vri`.
- Check compiler architecture gates via `./bin/vir-pass-check`.

## 11. Risks

- Performance overhead of UTF-8 decoding during pattern matching: mitigated by invoking `utf8_decode_scalar` only when transitioning on scalar-marked states.

## 12. Rollback Strategy

All changes are tracked in Git and can be reverted by checking out the previous commits of `stdlib/vir/pattern/` and `stdlib/vir/virgex/`.

## 13. Exit Criteria

- All acceptance criteria of `STLB-ISS-0056` satisfied.
- `docs/evidence/acceptance-2026-11-04/unicodeAtomMatching.vri` passes (11/11 true, exit 0) across `-O0..-O3`.
- All standard pattern tests pass with zero regressions.
- `./bin/vir-pass-check` passes cleanly.

## 14. Related Papers

- `STLB-ISS-0056` (Source Issue)
- `STLB-RPT-0049` (Verification Report)
- `VIR-SPC-0027` (Normative Specification)

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-04 | Authored implementation plan for Unicode scalar and CJK-aware pattern engine execution |
| 2026-11-04 | Completed implementation and verified all acceptance criteria |
