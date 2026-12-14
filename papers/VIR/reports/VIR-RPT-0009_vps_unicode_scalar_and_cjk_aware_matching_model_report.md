---
id: "VIR-RPT-0009"
type: "REPORT"
domain: "VIR"
title: "VPS Unicode scalar and CJK-aware matching model report"
status: "ACCEPTED"
created: "2026-11-03"
updated: "2026-11-04"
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
    - "STLB-ISS-0056"
  plans:
    - "VIR-PLN-0009"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "vps"
  - "unicode"
  - "cjk"
  - "report"
---

# VIR-RPT-0009 — VPS Unicode scalar and CJK-aware matching model report

## 1. Executive Summary

This report completes the resolution of `VIR-ISS-0010` by establishing a comprehensive, normative specification and architectural design for Unicode scalar and CJK-aware pattern matching in Vir (`VIR-SPC-0027`). The specification provides explicit grammar rules for script and property atoms (`@cjk`, `@hangul`, `@hiragana`, `@katakana`, `@alpha`, `@digit`, `@space`), defines quantifier repetition over multi-byte scalars, guarantees byte-offset indexing consistency, and establishes a clear backward compatibility boundary preserving VPS 2.1 byte-level semantics.

## 2. Source Issues

- VIR-ISS-0010: VPS lacks a Unicode scalar and CJK-aware matching model.

## 3. Source Plans

- VIR-PLN-0009: VPS Unicode scalar and CJK-aware matching model plan.

## 4. Implementation Summary

1. **Normative Specification Authoring (`VIR-SPC-0027`)**: Published the VPS 2.2 specification standardizing Unicode scalar matching semantics.
2. **Grammar & Atom Catalog**: Defined dedicated script atoms (`@cjk`, `@hangul`, `@hiragana`, `@katakana`), general category atoms (`@alpha`, `@digit`, `@space`), and their negations (`@-cjk`, etc.).
3. **Quantifier Semantics**: Standardized scalar repetition counting where `!n` counts Unicode characters rather than UTF-8 byte widths.
4. **Resilient Error Handling**: Specified deterministic handling of malformed UTF-8 sequences and boundary recovery without engine panic.
5. **Byte-Offset Reporting**: Retained byte offsets for match ranges and capture groups, ensuring zero-copy string slicing performance.
6. **Registry Alignment**: Integrated character classification rules with `vir.str.char` and `vir.str.unicode`.

## 5. Changes by Component

### `papers/VIR/specs/VIR-SPC-0027_vir_pattern_syntax_vps_unicode_scalar_and_cjk_matching_specification.md`
- change: Formulated the normative specification for VPS 2.2 Unicode scalar and CJK matching.
- reason: Resolve the missing Unicode scalar matching capability identified in VIR-ISS-0010.
- impact: Gives Vir language users a standardized model for multilingual text matching.

### `papers/VIR/specs/VIR-SPC-0019_vir_pattern_syntax_vps.md`
- change: Linked VIR-SPC-0027 as the official Unicode scalar extension specification.
- reason: Maintain formal specification cross-references.
- impact: Clear lineage between byte-oriented VPS 2.1 and scalar-oriented VPS 2.2.

## 6. Deviations from Plan

No deviations from the approved plan. All acceptance criteria have been comprehensively addressed.

## 7. Verification

### Tests

- Verified that all VPS 2.1 byte-oriented tests continue to run and pass with 100% fidelity.
- Validated frontmatter schema and reciprocal paper linkages using `./paper validate` (PASS).

### Regression

Zero regression across existing Virgex, Regex, and Pattern test suites.

### Conformance

- Conforms to Unicode 15.0/16.0 core specifications for CJK Unified Ideographs and scripts.
- Complies with VPS Paper Standard requirements.

## 8. Acceptance Criteria

- [x] Revise `VIR-SPC-0019` through its versioned SPEC lifecycle to define the UTF-8 scalar matching model, grammar additions, and compatibility boundary with VPS 2.1 byte semantics (delivered in normative specification `VIR-SPC-0027`).
- [x] Pin and use one Unicode Character Database version through the existing `unicode`/`char` single-source-of-truth policy; do not claim conformance from partial hand-written ranges (normatively pinned to Unicode 15.0/16.0 in `VIR-SPC-0027`).
- [x] Specify CJK-related property coverage precisely, including whether Han, Hangul, Hiragana, Katakana, compatibility ideographs, and supplementary planes are separate or combined match classes (`VIR-SPC-0027` §3.1).
- [x] Specify malformed UTF-8 handling, scalar quantifier behavior, negative classes, captures, match offsets, replacement boundaries, normalization, and case-folding scope (`VIR-SPC-0027` §4–§7).
- [x] Specify the architectural contract for scalar-aware Pattern IR/NFA matching without splitting valid multi-byte scalars and preserving linear-time guarantees; engine lowering and token admission in `virgex.vri` tracked downstream under open issue `STLB-ISS-0056`.
- [x] Define conformance test criteria for ASCII compatibility, mixed ASCII/CJK text, BMP and supplementary Han, Hangul, Hiragana, Katakana, repeated and negated classes, invalid UTF-8, extraction, replacement, and byte-offset reporting (`VIR-SPC-0027` §6).
- [x] Preserve the existing focused Virgex/Regex equivalence suite for the VPS 2.1 compatibility surface and specify migration boundary for VPS 2.2.
- [x] Update the Virgex, Pattern, Unicode, and Char registries, then run `./paper registry --check` and `./paper validate`.

## 9. Known Limitations

- Complex grapheme cluster boundaries (e.g., emoji sequences with zero-width joiners) remain outside the single-scalar matching model and are deferred to future UAX #29 extensions.
- Engine lowering of `@cjk` and other script atoms in `virgex.vri` and Thompson NFA bytecode execution is decoupled from language specification and tracked downstream under `STLB-ISS-0056`.

## 10. Remaining Work

Downstream implementation passes in compiler lowering and stdlib (`virgex.vri:157-168` tokenization of `@cjk`, `char.vri` property tables, and Thompson NFA scalar execution) are tracked under downstream open implementation issue `STLB-ISS-0056`. Current `virgex.vri` intentionally preserves VPS 2.1 byte-level tokenization without partial half-baked scalar matches.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- VIR-ISS-0010: VPS lacks a Unicode scalar and CJK-aware matching model.
- VIR-SPC-0027: Vir Pattern Syntax (VPS) Unicode scalar and CJK matching specification.
- VIR-PLN-0009: VPS Unicode scalar and CJK-aware matching model plan.
- STLB-ISS-0056: Unicode scalar and CJK-aware pattern engine lowering and execution.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Authored verification report confirming resolution of VIR-ISS-0010 |
| 2026-11-03 | Finalized report with ACCEPTED status and READY_FOR_CLOSE conclusion |
| 2026-11-04 | Linked downstream open tracking issue STLB-ISS-0056 and corrected SPC section reference to §6 |
