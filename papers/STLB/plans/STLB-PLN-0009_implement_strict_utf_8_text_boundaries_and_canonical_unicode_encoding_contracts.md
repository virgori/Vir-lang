---
id: "STLB-PLN-0009"
type: "PLAN"
domain: "STLB"
title: "Implement strict UTF-8 text boundaries and canonical Unicode encoding contracts"
status: "COMPLETED"
created: "2026-10-23"
updated: "2026-10-23"
owners:
  - "stdlib"
components:
  - "string"
  - "unicode"
  - "encoding"
related:
  issues:
    - "STLB-ISS-0005"
    - "STLB-ISS-0006"
    - "STLB-ISS-0041"
    - "VIRC-ISS-0089"
  plans: []
  reports:
    - "STLB-RPT-0008"
supersedes: null
superseded_by: null
tags:
  - "utf8"
  - "conformance"
---

# STLB-PLN-0009 — Implement strict UTF-8 text boundaries and canonical Unicode encoding contracts

## 1. Objective

Implement the existing text/codec contracts without changing language SPECs.
Keep string.* canonical; distinguish library repairs from the compiler's
NUL-terminated ABI limitation.

## 2. Source Issues

STLB-ISS-0041; linked compiler equality and earlier Unicode compile issues
retain their own ownership.

## 3. Scope

### In Scope

Strict bounded UTF-8 codec, canonical Unicode facade, UTF-16LE/32LE bridges,
strict string construction and slicing, UCD-backed case/whitespace/category,
shared data provenance and focused native regression verification. Audit and
repair normalization/grapheme/collation integration against their contracts.

### Out of Scope

Changing language specifications or silently redefining string storage.
Compiler equality remains VIRC-ISS-0088. Compiler ABI changes require a
separate verified dependency; do not hide lost U+0000 with truncation.

## 4. Current Architecture

Public string facade re-exports StringNamespace from string.legacy. Its
implementation scans to NUL; compiler runtime emit_lir_rt_str_len_stub also
scans bytes to NUL. Unicode/encode have redundant dependencies and independent
unbounded decoders. Normalize/grapheme/collation contain subset tables.
No official UCD provenance exists at task start.

## 5. Proposed Architecture

One bounded UTF-8 codec in str.unicode, using Slice and Buffer at public
boundaries, shared by string and encoding operations. Unicode 17.0.0 inputs
and reproducible generated data provide category, case and whitespace facts.
Preserve the old free-function entry as compatibility. Avoid dependency cycles
by having the canonical StringNamespace own strict methods in string, while
legacy remains independent. Error results use the existing ErrorKind contract.

## 6. Design Decisions

Use official pinned UCD data, not host locale or invented Unicode subsets.
A deterministic Python data generator is permitted because this is a build/data
workflow with no existing native generator, not a replacement test harness.
Generated Vir sources are edited only through that generator. Preserve invalid
input diagnostics and no-write scalar behavior; never read beyond a Slice.
Until a length-aware compiler ABI exists, reject unrepresentable U+0000 with
an explicit recoverable failure rather than return a truncated success. Record
that remaining contract gap and retain ISSUE open.

## 7. Implementation Plan

1. Add pinned source data/generator and scalar/UTF-8 codec with external tests.
2. Repair UTF-16/32 bridges, strict malformed/length checks and public facade.
3. Implement strict string constructor/slicing and UCD case/whitespace paths.
4. Audit remaining Unicode algorithms, integrate feasible repairs and record
   independent compiler/conformance dependencies rather than fabricate closure.
5. Run O0–O3 positive/negative/native contract tests and paper validation.

## 8. Compatibility

Canonical fromBytes changes to Slice -> Result as already documented.
Raw pointer constructors remain explicitly in string.legacy. Encoding public
names keep their existing registered str.encode identity. No implicit aliases
or speculative namespace relocation. Runtime storage ABI is unchanged.

## 9. Migration

Canonical consumers match Result from string.fromBytes. Existing internal raw
constructors remain compatibility-only. Update executable fixtures and mapping
notes in the same change. Do not promote draft maturity based only on compile.

## 10. Validation Plan

Native O0–O3 consumer tests: UTF-8 invalid ranges, truncation, scalar bounds,
UTF-16/32 malformed lengths/surrogates, byte boundaries, Vietnamese/non-ASCII
case/trim, expansion mappings and binary NUL roundtrip in Buffer. Test positive
and panic/error paths, exact outputs, frontend module checks and relevant
native groups. Report external target/runtime gaps explicitly.

## 11. Risks

Compiler ownership and payload-type inference may affect new generic consumers;
reduce failures and preserve explicit types. ABI inability to represent NUL
must remain explicit. Large UCD data must not introduce source-program limits.
Full algorithm conformance requires official conformance vectors, not examples.

## 12. Rollback Strategy

Restore task-start snapshots of touched files only. Preserve unrelated dirty
changes, prior namespace migration and all allocated paper identities.

## 13. Exit Criteria

- [x] Strict codec and encoding external tests pass O0–O3.
- [x] Canonical constructor/slicing/case/trim repairs have positive/negative tests.
- [x] UCD data provenance and deterministic generation are verified.
- [x] Every ISSUE criterion is evaluated; unfulfilled dependencies stay open.
- [x] Implementation report and VPS validation complete.

## 14. Related Papers

STLB-ISS-0041; STLB-RPT-0007; VIRC-ISS-0088; STLB-ISS-0005/0006.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-23 | Activated implementation under the user's request; recorded inspected ABI constraint, strict failure policy and verification boundaries. |
| 2026-10-23 | Completed scoped library plan with accepted STLB-RPT-0008; VIRC-ISS-0089, VIRC-ISS-0088 and allocator STLB-ISS-0042 remain independently open, and source ISSUE 0041 remains VERIFYING. |
| 2026-10-23 | Linked STLB-RPT-0008 |
| 2026-10-23 | Linked VIRC-ISS-0089 |
| 2026-10-23 | Linked STLB-ISS-0005 |
| 2026-10-23 | Linked STLB-ISS-0006 |
