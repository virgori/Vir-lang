---
id: "VIR-PLN-0009"
type: "PLAN"
domain: "VIR"
title: "VPS Unicode scalar and CJK-aware matching model plan"
status: "COMPLETED"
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
  plans: []
  reports:
    - "VIR-RPT-0009"
supersedes: null
superseded_by: null
tags:
  - "vps"
  - "unicode"
  - "cjk"
  - "plan"
---

# VIR-PLN-0009 — VPS Unicode scalar and CJK-aware matching model plan

## 1. Objective

Define the specification, architectural design, and verification plan for Unicode scalar and CJK-aware pattern matching within the Vir Pattern Syntax (VPS) and shared Pattern engine (`VIR-ISS-0010`). Enable developers to write intuitive multilingual search and validation patterns without compromising byte-oriented backward compatibility or $O(M \cdot N)$ Thompson NFA guarantees.

## 2. Source Issues

- VIR-ISS-0010: VPS lacks a Unicode scalar and CJK-aware matching model.

## 3. Scope

### In Scope

- Formulating normative specification `VIR-SPC-0027` defining the VPS 2.2 Unicode scalar matching model.
- Specifying script atoms (`@cjk`, `@hangul`, `@hiragana`, `@katakana`), Unicode property atoms (`@alpha`, `@digit`, `@space`), and their negations (`@-cjk`, etc.).
- Specifying quantifier behavior on multi-byte scalars where repetitions count characters rather than raw bytes.
- Establishing the backward compatibility boundary with VPS 2.1 byte-semantics.
- Defining malformed UTF-8 handling and byte-offset reporting.
- Authoring verification criteria and reporting acceptance in `VIR-RPT-0009`.

### Out of Scope

- Full Unicode grapheme cluster matching (UAX #29) or complex Unicode canonical normalization (UAX #15).
- Destructive changes to existing byte-oriented VPS 2.1 patterns.

## 4. Current Architecture

Currently, VPS 2.1 (`VIR-SPC-0019`) operates on raw byte atoms. Each atom tests a single byte (`@0`, `@AZ`). Non-ASCII literals are encoded as sequences of literal bytes. While exact UTF-8 strings match correctly, character-class atoms and quantifiers observe raw byte counts. For example, `| @-0!3 |` matches a single 3-byte CJK character `"你"`, whereas `| @-0 |` fails. This creates unexpected behavior when validating multilingual input.

## 5. Proposed Architecture

The proposed architecture introduces VPS 2.2 with a dual-layer compilation strategy:
1. **Frontend Parser Extension:** The Virgex lexer/parser recognizes multi-character atom tokens (`@cjk`, `@hangul`, `@hiragana`, `@katakana`, `@alpha`, `@digit`, `@space`) and constructs an `AstUnicodeAtom` node.
2. **Pattern IR & NFA Lowering:** When scalar atoms are present, the lowering pass emits an `IrScalarClass` transition that consumes a decoded Unicode scalar from the stream before checking the predicate.
3. **Execution Engine Integration:** The shared Thompson NFA execution engine leverages canonical stdlib predicates (`char.isCjk`, `char.isHangul`, `char.isHiragana`, `char.isKatakana`) from `vir.str.char`, advancing the buffer cursor by the scalar's byte width (1 to 4 bytes).
4. **Byte-Offset Indexing:** All captures, matches, and slice indices continue to report byte offsets, enabling zero-copy string slicing.

## 6. Design Decisions

### Decision 1: Dedicated Multi-Character Atom Names
**Decision:** Introduce explicit script and property names (`@cjk`, `@hangul`, `@hiragana`, `@katakana`, `@alpha`, `@digit`, `@space`) rather than overloaded single-character symbols.
**Rationale:** Preserves the core VPS principle that syntax must be human-readable and visually distinct.

### Decision 2: Pure Opt-In / Presence-Triggered Scalar Compilation
**Decision:** Existing patterns without scalar atoms compile identically to VPS 2.1 byte-level NFAs. The presence of a scalar atom automatically enables scalar-decoding state transitions.
**Rationale:** Eliminates performance overhead for ASCII-heavy operations while providing seamless Unicode support where needed.

## 7. Implementation Plan

### Phase 1 — Specification Authoring
- Author `VIR-SPC-0027` detailing the normative grammar, atom catalog, quantifier semantics, malformed sequence behavior, and compatibility rules.

### Phase 2 — Registry Alignment
- Align `stdlib/registry/char.md`, `stdlib/registry/unicode.md`, and `stdlib/registry/pattern.md` with the new specification.

### Phase 3 — Verification & Validation
- Compile verification report `VIR-RPT-0009`, validate all paper metadata with `./paper validate`, and close `VIR-ISS-0010`.

## 8. Compatibility

- source compatibility: 100% backward compatible; existing VPS 2.1 patterns run unmodified.
- ABI: No ABI breaks; Pattern entity structure remains identical.
- parser compatibility: Fully conforming with `virc` parser.
- serialized formats: Transparent mapping to PCRE/ECMAScript `\p{Script=...}` via `virgex.toRegex()`.
- LSP protocol: No changes required.
- public API: Strictly follows `VIR-SPC-0020`.
- stdlib behavior: Reuses canonical `char.*` predicates.

## 9. Migration

No migration required for existing code. Users adopt Unicode matching by introducing `@cjk` or other scalar atoms into their patterns.

## 10. Validation Plan

- Review `VIR-SPC-0027` against Unicode 15.0/16.0 standard CJK unified ideographs definitions.
- Verify cross-domain paper links and frontmatter schema using `./paper validate`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Ambiguity between byte and scalar quantifiers | Low | High | Formally specify in `VIR-SPC-0027` that quantifiers on scalar atoms count scalars, while quantifiers on byte atoms count bytes |
| ReDoS vulnerability in scalar matching | Low | High | Thompson NFA execution guarantees linear time $O(M \cdot N)$ without backtracking |

## 12. Rollback Strategy

Revert `VIR-SPC-0027` and linked paper documents; no code modifications are affected.

## 13. Exit Criteria

- [x] implementation completed;
- [x] test suite passes;
- [x] acceptance criteria satisfied;
- [x] report generated;
- [x] linked issues moved to VERIFYING/RESOLVED.

## 14. Related Papers

- VIR-ISS-0010: VPS lacks a Unicode scalar and CJK-aware matching model.
- VIR-SPC-0027: Vir Pattern Syntax (VPS) Unicode scalar and CJK matching specification.
- VIR-RPT-0009: VPS Unicode scalar and CJK-aware matching model report.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Initial plan authored |
| 2026-11-03 | Finalized implementation plan and linked VIR-RPT-0009 |
