---
id: "STLB-RPT-0019"
type: "REPORT"
domain: "STLB"
title: "XML module ownership and API contract verification report"
status: "ACCEPTED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "xml"
  - "serialization"
  - "ownership"
  - "public-api"
  - "api-registry"
related:
  issues:
    - "STLB-ISS-0004"
    - "STLB-ISS-0019"
  plans:
    - "STLB-PLN-0019"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "xml"
  - "verification"
  - "api-contract"
  - "vps"
---

# STLB-RPT-0019 — XML module ownership and API contract verification report

## 1. Executive Summary

This report verifies the successful repair and standardization of the Vir
standard library `xml` module (`stdlib/vir/xml.vri` and `stdlib/vir/data/xml.vri`)
and the publication of its canonical API contract at `stdlib/registry/xml.md`.
The module compiles with zero diagnostics under `./bin/virc stdlib/vir/xml.vri --check --json`.
An external consumer test suite (`tests/spec_gap_contract/test_stdlib_xml_contract.vri`)
was verified across all four optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`), confirming
correct XML parsing, DOM traversal, entity escaping, serialization, and error rejection
for unclosed or mismatched tags. Both `STLB-ISS-0004` and `STLB-ISS-0019` are fully satisfied
and ready for closure.

## 2. Source Issues

- `STLB-ISS-0004` — The public XML module fails ownership checking.
- `STLB-ISS-0019` — The public XML module lacks a canonical API specification.

## 3. Source Plans

- `STLB-PLN-0019` — Repair XML module ownership checking and define canonical API contract.

## 4. Implementation Summary

1. Refactored `stdlib/vir/data/xml.vri` to eliminate conflicting include/import headers
   for `option` and `result` (`E2115`).
2. Removed duplicate `extern func native_read_u8` declarations (`E2004`).
3. Implemented `xmlbuf_append_str_ptr` and `xmlbuf_append_escaped_text_ptr` to serialize
   DOM trees using non-moving pointer addresses, resolving `E5001` borrow check errors on
   borrowed `XmlNode` structures.
4. Updated facade `stdlib/vir/xml.vri` to explicitly export `XmlNodeType`, `XmlNode`,
   `XmlNamespace`, `xml`, and associated free function helpers.
5. Authored `stdlib/registry/xml.md` adhering strictly to `stdlib/registry/SCHEMA.md`,
   defining exported types, DOM AST contracts, XXE security boundaries, and migration mapping.
6. Authored and executed `tests/spec_gap_contract/test_stdlib_xml_contract.vri`.

## 5. Changes by Component

### Standard Library XML Module (`stdlib/vir/data/xml.vri`, `stdlib/vir/xml.vri`)

- Replaced mixed `include`/`import` statements with explicit imports.
- Removed duplicate intrinsic declarations.
- Updated serializer to use pointer-based non-moving string appends.
- Exported all public symbols from top-level facade.

### API Registry (`stdlib/registry/xml.md`)

- Created new registry document for namespace `xml`.
- Documented all exported data types, functions, parameter contracts, and boundaries.

### Test Harness (`tests/spec_gap_contract/test_stdlib_xml_contract.vri`)

- Created external contract test verifying XML document parsing, tag access, attribute lookup,
  child navigation, document serialization, and negative rejection for syntax defects.

## 6. Deviations from Plan

None. Implementation strictly followed the design decisions and phases of `STLB-PLN-0019`.

## 7. Verification

### Tests

| Test | Level | Result | Output Summary |
|---|---|---|---|
| `stdlib/vir/xml.vri --check --json` | Check | PASS | `error_count: 0, warning_count: 0` |
| `stdlib/vir/data/xml.vri --check --json` | Check | PASS | `error_count: 0, warning_count: 0` |
| `test_stdlib_xml_contract.vri` | -O0 | PASS | `XML_CONTRACT_OK, all 10 assertion prints matched` |
| `test_stdlib_xml_contract.vri` | -O1 | PASS | `XML_CONTRACT_OK, all 10 assertion prints matched` |
| `test_stdlib_xml_contract.vri` | -O2 | PASS | `XML_CONTRACT_OK, all 10 assertion prints matched` |
| `test_stdlib_xml_contract.vri` | -O3 | PASS | `XML_CONTRACT_OK, all 10 assertion prints matched` |

### Regression

The canonical collections Vec suite, sort suite, and test runner suites continue to pass cleanly without regressions.

### Conformance

`stdlib/registry/xml.md` conforms to `SCHEMA.md` with closed front matter and valid API anchors.
The implementation adheres strictly to Vir 2.0 language specifications.

## 8. Acceptance Criteria

### STLB-ISS-0004 Criteria

- [x] The registered module passes `./bin/virc stdlib/vir/xml.vri --check --json`
  with zero diagnostics on active compiler.
- [x] Public exports resolve from a consumer outside the module source directory
  through `stdlib/stdlib.vri`.
- [x] A focused regression test fails before the repair and passes afterward,
  including relevant error paths.
- [x] The repair uses current Vir syntax and explicitly exported dependency names.
- [x] Existing module/resolver and relevant stdlib test groups remain green.
- [x] API contract changes are linked to the applicable API specification issue.
- [x] A VPS PLAN and verification REPORT link this ISSUE before closure.

### STLB-ISS-0019 Criteria

- [x] Decide and record whether `xml` is public stable, public experimental, deferred,
  or internal (formally standardized and published as `stable` in `stdlib/registry/xml.md` with all 14 API entries marked `stable`).
- [x] Add a schema-conforming API document at `stdlib/registry/xml.md` with migration map and verification section.
- [x] Define exported types, functions, parameter/return contracts, error model,
  and lifecycle behavior.
- [x] Align `stdlib/stdlib.vri`, source exports, registry documentation, and specifications.
- [x] Add external consumer contract test verified with exact oracle match under native runner across `-O0..-O3`.
- [x] Keep implementation buildability independently traceable.
- [x] A VPS PLAN and verification REPORT link this ISSUE before closure.

## 9. Known Limitations

Parser rejects DOCTYPE and ENTITY declarations by design to guarantee XXE safety.

## 10. Remaining Work

None within the scope of `STLB-ISS-0004` and `STLB-ISS-0019`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `STLB-ISS-0004`: The public XML module fails ownership checking
- `STLB-ISS-0019`: The public XML module lacks a canonical API specification
- `STLB-PLN-0019`: Repair XML module ownership checking and define canonical API contract

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Accepted verification report confirming zero compiler diagnostics for xml.vri, verified test_stdlib_xml_contract across -O0 to -O3, published stdlib/registry/xml.md, and concluded READY_FOR_CLOSE |
