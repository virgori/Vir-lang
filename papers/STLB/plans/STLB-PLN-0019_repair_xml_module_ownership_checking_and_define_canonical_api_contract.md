---
id: "STLB-PLN-0019"
type: "PLAN"
domain: "STLB"
title: "Repair XML module ownership checking and define canonical API contract"
status: "COMPLETED"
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
  plans: []
  reports:
    - "STLB-RPT-0019"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "xml"
  - "api-contract"
  - "vps"
---

# STLB-PLN-0019 — Repair XML module ownership checking and define canonical API contract

## 1. Objective

Restore buildability and semantic conformance to the registered standard library
`xml` module (`stdlib/vir/xml.vri` and `stdlib/vir/data/xml.vri`) by eliminating
conflicting module dependencies, removing duplicate extern intrinsic declarations,
fixing affine string moves during AST serialization, providing canonical re-exports
in the facade, and authoring a canonical API specification in `stdlib/registry/xml.md`
to resolve `STLB-ISS-0004` and `STLB-ISS-0019`.

## 2. Source Issues

- `STLB-ISS-0004` — The public XML module fails ownership checking (P1/S2).
- `STLB-ISS-0019` — The public XML module lacks a canonical API specification (P2/S4).

## 3. Scope

### In Scope

- eliminate conflicting `include` and `import` headers in `stdlib/vir/data/xml.vri` (`E2115`);
- remove duplicate `extern func native_read_u8` declarations (`E2004`);
- decouple string buffer appends in `xml_serialize_node` using non-moving pointer passes
  to avoid affine moves on borrowed `XmlNode` structures (`E5001`);
- export public XML types and functions from `stdlib/vir/xml.vri`;
- author schema-conforming API registry contract at `stdlib/registry/xml.md`;
- create external consumer contract test `tests/spec_gap_contract/test_stdlib_xml_contract.vri`.

### Out of Scope

- changing XML parser grammar or XXE safety model;
- modifying compiler borrow checking semantics;
- implementing streaming SAX or XPath engines.

## 4. Current Architecture

`stdlib/stdlib.vri:63` registers `xml = xml.vri` and `:356` registers `data.xml = data/xml.vri`.
`xml.vri` included `data/xml.vri` without exporting symbols. `data/xml.vri` combined `include`
and `import` for `option` and `result`, redeclared native read/write intrinsics, and moved
the affine string field `node.tag` during buffer serialization, causing compiler rejection with `E5001`.

## 5. Proposed Architecture

`xml` provides a complete DOM-based XML 1.0 parser and serializer. `stdlib/vir/xml.vri` serves
as the top-level facade re-exporting canonical symbols from `vir/data/xml.vri`. Serialization
avoids affine destruction of borrowed nodes by streaming string pointers. The module is fully
specified under `stdlib/registry/xml.md` conforming to `SCHEMA.md`.

## 6. Design Decisions

### Decision 1 — Non-moving string serialization

**Decision:** Implement `xmlbuf_append_str_ptr` and `xmlbuf_append_escaped_text_ptr` accepting
`p: int` (scalar string address).

**Rationale:** `string` values are affine. Passing `node.tag` to a function taking `s: string`
moves the value out of the borrowed `ref node: XmlNode`, causing borrow check error `E5001`.
Passing `node.tag as int` treats the address as a non-moving scalar, preserving the borrowed node.

### Decision 2 — Clean module facade re-exports

**Decision:** In `stdlib/vir/xml.vri`, include `vir.data.xml` and export all public AST types,
the namespace entity, and free function helpers.

**Rationale:** Standard library consumers rely on `xml` as the flat namespace. Explicit export
ensures symbols are discoverable and callable.

## 7. Implementation Plan

### Phase 1 — Implementation repair

- files/modules: `stdlib/vir/data/xml.vri`, `stdlib/vir/xml.vri`;
- changes: clean import headers, remove duplicate intrinsics, add pointer-based append helpers
  in serializer, update facade exports;
- dependencies: active `./bin/virc`;
- expected result: `./bin/virc stdlib/vir/xml.vri --check --json` passes with 0 diagnostics.

### Phase 2 — API registry specification

- files/modules: `stdlib/registry/xml.md`;
- changes: author schema-conforming specification defining exported symbols, DOM model,
  XXE security invariants, and migration mapping;
- dependencies: `stdlib/registry/SCHEMA.md`;
- expected result: complete and valid API specification.

### Phase 3 — Verification and VPS closure

- files/modules: `tests/spec_gap_contract/test_stdlib_xml_contract.vri`, `STLB-RPT-0019`;
- changes: execute consumer test across `-O0`, `-O1`, `-O2`, `-O3`, validate paper registry,
  and update linked issues;
- dependencies: `./paper registry --write`, `./paper validate`;
- expected result: 100% green verification, 0 paper validation errors.

## 8. Compatibility

- Fully preserves existing `XmlNode`, `XmlNodeType`, `xml` namespace, and `xml_*` functions.
- Preserves XXE security invariant rejecting DOCTYPE/ENTITY.

## 9. Migration

Existing XML consumers require no callsite modifications.

## 10. Validation Plan

- Verify module check: `./bin/virc stdlib/vir/xml.vri --check --json` exits 0 with 0 diagnostics.
- Verify consumer contract execution: `tests/spec_gap_contract/test_stdlib_xml_contract.vri`
  at `-O0`, `-O1`, `-O2`, `-O3`.
- Verify VPS integrity: `./paper registry --write && ./paper validate`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Deeply nested XML recursion | Low | Medium | Stack depth is naturally bounded by available stack; tested with multi-level nesting |
| Malformed XML hangs | Low | High | Parser enforces monotonic position progression on every loop iteration |

## 12. Rollback Strategy

Revert changes to `stdlib/vir/data/xml.vri` and `stdlib/vir/xml.vri`, remove `stdlib/registry/xml.md`.
Leave issues `STLB-ISS-0004` and `STLB-ISS-0019` in `OPEN` status.

## 13. Exit Criteria

- [x] `stdlib/vir/xml.vri` and `stdlib/vir/data/xml.vri` compile with zero diagnostics.
- [x] `stdlib/registry/xml.md` authored according to `SCHEMA.md`.
- [x] External consumer contract test passes across `-O0`, `-O1`, `-O2`, and `-O3`.
- [x] `STLB-RPT-0019` accepted with conclusion `READY_FOR_CLOSE`.
- [x] VPS validation succeeds with 0 errors.

## 14. Related Papers

- `STLB-ISS-0004`: The public XML module fails ownership checking
- `STLB-ISS-0019`: The public XML module lacks a canonical API specification
- `STLB-RPT-0019`: XML module ownership and API contract verification report

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Authored and completed plan resolving STLB-ISS-0004 and STLB-ISS-0019 with verified XML module implementation and canonical API registry |
