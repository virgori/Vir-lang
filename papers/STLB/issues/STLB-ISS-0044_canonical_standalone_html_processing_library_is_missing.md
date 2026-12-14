---
id: "STLB-ISS-0044"
type: "ISSUE"
domain: "STLB"
title: "Canonical standalone HTML processing library is missing"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-10-27"
updated: "2026-10-27"
owners:
  - "stdlib"
components:
  - "html"
  - "public-api"
  - "encoding"
  - "parsing"
related:
  issues:
    - "IVIR-ISS-0001"
  plans:
    - "IVIR-PLN-0001"
    - "STLB-PLN-0012"
  reports:
    - "IVIR-RPT-0001"
    - "STLB-RPT-0012"
supersedes: null
superseded_by: null
tags: []
---

# STLB-ISS-0044 — Canonical standalone HTML processing library is missing

## 1. Summary

Resolution (2026-10-27): implemented and verified under the accepted STLB-RPT-0012.
All scoped acceptance criteria pass. The opening observations below are
historical; implementation scope and remaining non-goals are in the REPORT.

CONFIRMED at task start: no registered standalone html module or public HTML API
registry exists. Generic HTML processing cannot be reused by CLI and InterVir.

## 2. Context

The user approved stdlib ownership of reusable HTML processing and InterVir
ownership of response/template integration, then requested implementation to
completion. Native compiler at start is 2026.2.27 on macOS ARM64; working tree
contains unrelated changes. Existing web/template.vri contains a local five
character escape helper with obsolete dependencies; it is not a public HTML API.

## 3. Expected Behavior

Public html.* provides context-specific escaping, named/numeric references,
strict structural parsing, navigable document data, queries and serialization.
The core works without HTTP, InterVir, networking or file I/O.

## 4. Actual Behavior

No html entry is registered at task start. InterVir template/engine.vri duplicates
escaping and clips substitutions through an internal 1024-byte buffer.

## 5. Reproduction

Inspect stdlib/stdlib.vri, stdlib/registry/, and the HTML helper near the end of
stdlib/vir/web/template.vri. Inspect InterVir template/engine.vri lines 48 and
324. No general html import is available before the implementation.

## 6. Evidence

CONFIRMED by registry/source inspection on 2026-10-27. The source tree has no
standalone HTML parser/query API. Existing template code is not proof of HTML
parser conformance. Official WHATWG syntax/parsing and entities.json are the
source for reference decoding and documented syntax decisions.

## 7. Scope

Reusable codecs and a strict structural parser with explicit closing tags,
void elements, raw text/RCDATA, comments, doctype, attributes, stable node IDs,
queries and serialization. Browser document repair (implied elements, adoption
agency, table foster parenting), CSS selectors, SVG/MathML integration and
sanitization are separate algorithms, not claimed by this strict API.

## 8. Impact

Applications duplicate HTML handling, mix output contexts and lack portable
processing. InterVir-only ownership would prevent non-server reuse.

## 9. Preliminary Analysis

CONFIRMED: missing core API and duplicate template escape implementation.
HYPOTHESIS: a shared native codec plus strict document model removes duplication.
NOT_VERIFIED at opening: runtime, ownership, corpus and cross-target behavior.

## 10. Acceptance Criteria

- [x] Canonical html module/registry and pure dependency boundary exist.
- [x] Escaping and all official named references plus numeric/attribute cases pass.
- [x] Parse/tree/navigation/query/stringify handle explicit structure and failures.
- [x] Owned source and growable node storage survive growth and release.
- [x] Native O0–O3 consumers, negative cases and owning regression group pass.
- [x] Provenance, limitations, migration and accepted report are recorded.

## 11. Related Papers

STLB-PLN-0012; IVIR-ISS-0001 / IVIR-PLN-0001 for InterVir integration.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-27 | Opened and entered implementation under explicit user authorization after source inventory. |
| 2026-10-27 | Linked STLB-RPT-0012 |
| 2026-10-27 | Linked IVIR-PLN-0001 |
| 2026-10-27 | Linked IVIR-RPT-0001 |
| 2026-10-27 | RESOLVED after all acceptance criteria passed with accepted STLB-RPT-0012; preserved original opening evidence above. |
| 2026-10-27 | CLOSED after accepted STLB-RPT-0012, completed plans, native O0–O3 and regression evidence, and clean VPS validation. |
