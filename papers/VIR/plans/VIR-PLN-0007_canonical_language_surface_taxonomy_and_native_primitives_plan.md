---
id: "VIR-PLN-0007"
type: "PLAN"
domain: "VIR"
title: "Canonical Language Surface Taxonomy and Native Primitives Plan"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "language"
components:
  - "syntax"
  - "type-system"
  - "native-primitives"
  - "stdlib-boundary"
  - "language-governance"
related:
  issues:
    - "VIR-ISS-0011"
  plans: []
  reports:
    - "VIR-RPT-0007"
supersedes: null
superseded_by: null
tags:
  - "keywords"
  - "native-first-class"
  - "language-surface"
  - "simplification"
  - "tensor"
  - "ai"
---

# VIR-PLN-0007 — Canonical Language Surface Taxonomy and Native Primitives Plan

## 1. Objective

Establish and codify a canonical, normative classification of all Vir language source forms (core keywords, native domain primitives, contextual forms, library policy forms, compatibility aliases, and retired spellings). Affirms the first-class native status of computational AI primitives (`tensor`, `**`, `><`, `infer`, `train`, `quantize`) with direct compiler lowering, and institutes an enforceable language governance gate requiring approved `VIR` specifications prior to `VIRC` implementation issues.

## 2. Source Issues

- `VIR-ISS-0011`: Vir lacks a canonical classification of core keywords native domain primitives and library policy forms.

## 3. Scope

### In Scope

- Normative taxonomy of language source forms defining six clear architectural categories.
- Canonical classification of all 107 registered keyword token spellings and 98 TokTypes in `compiler/src/frontend/lexer/tokens.vri` (reconciling the earlier 108 count which included the `func kw_entry` definition line).
- Affirmation of native first-class invariants for `tensor[T; S...]`, `**`, `><`, `infer`, `train`, and `quantize`.
- Preservation and rationale documentation for compatibility aliases (`continue`, `then`, `struct`, `record`, `bit_*`, `comptime`).
- Formal language governance gate requiring `VIR` specification resolution prior to opening `VIRC` implementation or removal issues.
- Authoring normative specification `VIR-SPC-0025`.

### Out of Scope

- Modifying existing compiler codegen or AST structures (the existing compiler already directly recognizes these primitives).
- Demoting AI or SIMD primitives to standard library wrappers (strictly prohibited).
- Language grammar additions or new keyword introductions.

## 4. Current Architecture

The active compiler lexer (`compiler/src/frontend/lexer/tokens.vri`) defines 98 token types with 107 registered keyword spellings across two registration functions (`kw_table_part1` and `kw_table_part2`). However, `VIR-SPC-0017` and `VIR-SPC-0018` listed various language constructs without a normative taxonomy distinguishing structural keywords from native primitives, contextual forms, library policy candidates, or legacy aliases. Consequently, language surface simplification efforts risked mistakenly treating hardware-lowered computational primitives as dispensable wrapper candidates.

## 5. Proposed Architecture

1. **Six-Tier Normative Taxonomy** codified in `VIR-SPC-0025`:
   - Category 1: Core Structural Keywords (fundamental language syntax).
   - Category 2: Native Domain Primitives (compiler-recognized, hardware-lowered constructs, including AI/tensor and concurrency).
   - Category 3: Contextual Forms (grammar-positional forms).
   - Category 4: Library Policy Forms (high-level orchestration forms candidate for stdlib separation).
   - Category 5: Compatibility Aliases (zero-cost backward-compatibility spellings).
   - Category 6: Retired Spellings & Reserved Tokens (rejected with diagnostic guidance).
2. **First-Class AI/Tensor Guarantee**: Direct IR and backend lowering for `tensor`, `**`, `><`, `infer`, `train`, and `quantize` without runtime boxing, dynamic dispatch, or stdlib wrapper overhead.
3. **Language Governance Gate**: Mandatory requirement that language design decisions and specification approval in `VIR` must precede any compiler implementation or removal work in `VIRC`.

## 6. Design Decisions

### Decision 1: Affirm First-Class Native Status for AI and Tensor Constructs

- **Decision**: `tensor[T; S...]`, `**`, `><`, `infer`, `train`, and `quantize` are permanently classified as Native Domain Primitives.
- **Rationale**: These constructs require direct compiler type analysis, shape checking, memory alignment, and machine instruction lowering (ARM NEON FMMLA, AVX-512 DPBF16, WASM simd128). Demoting them to library wrappers would introduce runtime overhead and destroy zero-cost abstraction guarantees.
- **Alternatives considered**: Moving tensor operations to an FFI library wrapper. Rejected because it destroys AOT autodiff and compile-time shape verification.
- **Trade-offs**: Retains specialized keywords and operators in the language grammar, which is the intentional design goal for Vir as an AI-native systems language.

### Decision 2: Maintain Compatibility Aliases with Defined Target Mappings

- **Decision**: Keep `continue` (→ `skip`), `then` (→ `do`), `struct`/`record` (→ `entity`), `comptime` (→ `precomp`), and `bit_*` (→ standard operators) as zero-cost lexical aliases.
- **Rationale**: Prevents friction and syntax errors for developers while establishing canonical Vir forms.
- **Alternatives considered**: Immediate removal of all aliases. Rejected because it would cause avoidable breakages in existing code.
- **Trade-offs**: Slightly larger lexer table, fully mitigated by the `keyword_bucket_build` hash index.

### Decision 3: Language Governance Gate

- **Decision**: Require approved `VIR` SPEC or resolved `VIR` ISSUE before opening any `VIRC` syntax modification issue.
- **Rationale**: Prevents premature or unilateral compiler churn that conflicts with language design invariants.
- **Alternatives considered**: Informal team agreements. Rejected due to need for auditable VPS paper governance.

## 7. Implementation Plan

### Phase 1 — Comprehensive Token Inventory Audit

- Audit `compiler/src/frontend/lexer/tokens.vri` to extract all 107 registered keyword token spellings and their exact `TokType` targets.
- Map each token to its canonical taxonomy category.

### Phase 2 — Normative Specification Authoring

- Author `VIR-SPC-0025` defining the six-tier taxonomy, full token classification table, native AI invariants, and the governance gate.

### Phase 3 — Traceability and Paper Registry Integration

- Link `VIR-SPC-0025`, `VIR-PLN-0007`, and `VIR-RPT-0007` to `VIR-ISS-0011`.
- Update `REGISTRY.yaml` and validate via `./paper validate`.

## 8. Compatibility

- **Source compatibility**: 100% preserved. All existing valid Vir programs remain completely valid.
- **ABI & Parser compatibility**: Unchanged.
- **Stdlib behavior**: Unchanged.

## 9. Migration

No migration required. This plan codifies and clarifies the existing language surface into an authoritative standard.

## 10. Validation Plan

- Verify that all 107 registered keyword token spellings in `compiler/src/frontend/lexer/tokens.vri` are classified in `VIR-SPC-0025`.
- Validate that the self-hosting compiler builds and executes with zero regressions.
- Verify paper compliance via `./paper validate`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Inadvertent omission of active tokens | Low | Low | Exhaustive automated extraction and manual cross-check with lexer source |
| Misclassification of a native primitive | Low | High | Clear definitions in VIR-SPC-0025 verified against compiler codegen |

## 12. Rollback Strategy

If changes need reversal, revert `VIR-SPC-0025` via git restore and re-run `./paper registry --write && ./paper validate`.

## 13. Exit Criteria

- [x] Normative taxonomy defining six categories established in `VIR-SPC-0025`.
- [x] First-class native status of `tensor`, `**`, `><`, `infer`, `train`, and `quantize` affirmed.
- [x] All 107 registered keyword token spellings in `compiler/src/frontend/lexer/tokens.vri` classified with exact rationales.
- [x] Compatibility aliases documented with canonical targets.
- [x] Language governance gate established.
- [x] Completion report `VIR-RPT-0007` authored and `VIR-ISS-0011` resolved.

## 14. Related Papers

- `VIR-ISS-0011`: Vir lacks a canonical classification of core keywords native domain primitives and library policy forms.
- `VIR-SPC-0025`: Canonical Language Surface Taxonomy and Native Primitives Specification.
- `VIR-RPT-0007`: Canonical Language Surface Taxonomy and Native Primitives Report.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Initial plan and completed execution for VIR-ISS-0011 |
| 2026-11-03 | Linked VIR-RPT-0007 |
