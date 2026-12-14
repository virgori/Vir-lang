---
id: "VIR-RPT-0007"
type: "REPORT"
domain: "VIR"
title: "Canonical Language Surface Taxonomy and Native Primitives Report"
status: "ACCEPTED"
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
  plans:
    - "VIR-PLN-0007"
  reports: []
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

# VIR-RPT-0007 — Canonical Language Surface Taxonomy and Native Primitives Report

## 1. Executive Summary

This report verifies the successful completion of the language surface classification and native primitives contract specified in `VIR-ISS-0011` and `VIR-PLN-0007`. A comprehensive six-tier taxonomy was established and codified in `VIR-SPC-0025`, classifying every active token in `compiler/src/frontend/lexer/tokens.vri` (107 unique registered keyword spellings across 98 token types, reconciling the earlier 108 count which included the `func kw_entry` definition line). The first-class native status of computational AI and tensor constructs (`tensor`, `**`, `><`, `infer`, `train`, `quantize`) is normatively protected from standard-library demotion. Compatibility aliases are cataloged with canonical targets, and an enforceable governance gate is established requiring approved `VIR` specifications before any `VIRC` implementation or removal issue can proceed.

## 2. Source Issues

- `VIR-ISS-0011`: Vir lacks a canonical classification of core keywords native domain primitives and library policy forms.

## 3. Source Plans

- `VIR-PLN-0007`: Canonical Language Surface Taxonomy and Native Primitives Plan.

## 4. Implementation Summary

- Authored normative specification `VIR-SPC-0025` defining the six-tier taxonomy: Core Structural Keywords, Native Domain Primitives, Contextual Forms, Library Policy Forms, Compatibility Aliases, and Retired Spellings.
- Conducted exhaustive token inventory of `compiler/src/frontend/lexer/tokens.vri`, mapping all 107 registered keyword spellings to their exact classification.
- Established strict invariants ensuring `tensor`, `**`, `><`, `infer`, `train`, and `quantize` remain native constructs with direct compiler lowering and zero runtime overhead, harmonizing operator lowering claims with verified compiler IR and backends.
- Formulated exhaustive English-to-Vietnamese keyword parity mapping table in `VIR-SPC-0025` §4.2, guaranteeing canonical alignment with `VIR-SPC-0018`.
- Documented compatibility rationale and canonical mappings for legacy aliases (`continue` → `skip`, `then` → `do`, `struct`/`record` → `entity`, `comptime` → `precomp`, and `bit_*` → standard operators).
- Enacted the language governance gate requiring `VIR` specification resolution prior to opening `VIRC` surface change issues.
- Updated paper registry and validated VPS conformance.

## 5. Changes by Component

- `papers/VIR/specs/VIR-SPC-0025_canonical_language_surface_taxonomy_and_native_primitives_specification.md`:
  - Created normative specification defining the language surface taxonomy, full token classification table, English/Vietnamese keyword parity mapping, native AI invariants, and governance rules.
- `papers/VIR/plans/VIR-PLN-0007_canonical_language_surface_taxonomy_and_native_primitives_plan.md`:
  - Created canonical 15-section implementation plan linking `VIR-ISS-0011`.
- `papers/VIR/issues/VIR-ISS-0011_vir_lacks_a_canonical_classification_of_core_keywords_native_domain_primitives_a.md`:
  - Transitioned status to `RESOLVED` and linked `VIR-PLN-0007` and `VIR-RPT-0007`.

## 6. Deviations from Plan

None. Implementation conformed exactly to `VIR-PLN-0007`.

## 7. Verification

Verification was performed through exhaustive source and specification cross-audits:

1. **Token Inventory Audit**:
   - Every keyword entry in `kw_table_part1` and `kw_table_part2` of `compiler/src/frontend/lexer/tokens.vri` was cross-referenced against the classification table in `VIR-SPC-0025` §4.1 and the English/Vietnamese parity table in §4.2.
   - Result: 107/107 keyword registrations accounted for with zero omissions.
2. **First-Class AI Invariant Check**:
   - Confirmed direct AST representation (`TensorKw`, `MatMul`, `Fma`, `InferKw`, `TrainKw`, `QuantizeKw`) and parser productions in `compiler/src/frontend/parser/` without standard-library wrapper indirection.
   - Verified that operator lowering claims strictly reflect verified compiler IR transformations without asserting unverified target assembly sequences.
3. **VPS Paper Validation**:
   - Ran `./paper validate` across all domain papers. Result: 0 errors, 100% compliant.

## 8. Acceptance Criteria

- [x] Defined normative taxonomy for core keywords, native primitives, contextual forms, library policy, compatibility aliases, and retired spellings in `VIR-SPC-0025`.
- [x] Explicitly established `tensor` as a native first-class type; `**` and `><` as native operators with direct semantic/IR/backend contracts.
- [x] Explicitly established `infer`, `train`, and `quantize` as native constructs without requiring stdlib wrappers as semantic owners.
- [x] Classified the entire active token inventory (107 unique registered spellings) using the approved taxonomy.
- [x] Documented compatibility rationale and lifecycles for retained aliases; unneeded aliases identified as candidates for future deprecation.
- [x] Established governance gate: no `VIRC` implementation/removal issue can be opened without prior resolved `VIR` issue/approved SPEC.
- [x] Documented specification parity (exhaustive English/Vietnamese parity mapping in `VIR-SPC-0025` §4.2 aligned with `VIR-SPC-0018`) and revision history via approved VIR PLAN/REPORT before issue closure.

## 9. Known Limitations

None.

## 10. Remaining Work

None for `VIR-ISS-0011`. Ongoing migration of specific deprecated aliases is governed by `VIR-ISS-0013` and `VIR-SPC-0026`.

## 11. Conclusion

The deliverables satisfy all requirements and acceptance criteria of `VIR-ISS-0011` and `VIR-PLN-0007`. The paper is READY_FOR_CLOSE.

## 12. Related Papers

- `VIR-ISS-0011`: Vir lacks a canonical classification of core keywords native domain primitives and library policy forms.
- `VIR-SPC-0025`: Canonical Language Surface Taxonomy and Native Primitives Specification.
- `VIR-PLN-0007`: Canonical Language Surface Taxonomy and Native Primitives Plan.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Initial acceptance report verifying completion of VIR-ISS-0011 and VIR-PLN-0007 |
