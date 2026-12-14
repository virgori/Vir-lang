---
id: "STLB-PLN-0012"
type: "PLAN"
domain: "STLB"
title: "Implement standalone HTML codec structured parsing queries and serialization"
status: "COMPLETED"
created: "2026-10-27"
updated: "2026-10-27"
owners:
  - "stdlib"
components:
  - "html"
  - "public-api"
related:
  issues:
    - "STLB-ISS-0044"
  plans: []
  reports:
    - "STLB-RPT-0012"
supersedes: null
superseded_by: null
tags: []
---

# STLB-PLN-0012 — Implement standalone HTML codec structured parsing queries and serialization

## 1. Objective

Implement standalone html.* with pinned WHATWG references and a strict,
explicit-structure parser. The dependency direction is InterVir -> stdlib HTML.

## 2. Source Issues

STLB-ISS-0044

## 3. Scope

Core implementation, integration tests, API documentation and verification.
Non-goals follow the explicit parser/integration boundary below.

## 4. Current Architecture

The active registry has no html module. Legacy template escaping is isolated
in obsolete web/template.vri. Use Buffer, shared bounded UTF-8, Result/Error,
Option and prefixed internal helpers.

## 5. Proposed Architecture

Add html/codec.vri, generated html/entities.vri, html/tree.vri and facade
html/html.vri. The document owns an input copy and growable fixed-layout node
records addressed by stable indices. Iterative scanning and traversal avoid
arbitrary token, node or nesting caps. All parse failures release partial data.
Strict parsing requires explicit non-void end tags; browser repair algorithms
and foreign-content namespaces are outside this API's advertised contract.

## 6. Design Decisions

Pin official entities.json, hash/license/provenance, generate lookup tables
and exhaustive native vectors. Python is an offline data-generation workflow
because no native WHATWG generator exists; native Vir executes all tests.

## 7. Implementation Plan

Inventory and allocate papers; implement shared core and fixtures; implement
InterVir adapter; execute native matrix; report evidence and evaluate closure.

## 8. Compatibility

Publish escape/escapeText/escapeAttribute, unescape/unescapeAttribute, parse,
count/kind/parent/firstChild/nextSibling, tagName/attribute/byId/firstByTag,
textContent/stringify/outerHtml/free. Returned strings own copies. Node indices
belong to one live document. Unknown/malformed structure returns InvalidData.
Parsing and escaping do not sanitize scripts, URLs or CSS.

## 9. Migration

No existing canonical html API is replaced. Keep unregistered legacy template
code outside this facade. Document raw-text and attribute contexts.

The user's subsequent API direction requires familiar DOM/Cheerio-style entry
points: direct html.load, recoverable html.parse, document.querySelector/All,
node textContent/getAttribute/outerHTML, and owned result lists. Support common
compound selectors, descendant/child combinators and comma groups; reject
unsupported CSS grammar explicitly. Immutable snapshots trade copying for
independent lifetime; document this cost rather than exposing dangling views.

## 10. Validation Plan

Native O0–O3 exact-output tests, exhaustive named references, malformed input,
long text, more than initial node capacity, deep nesting, repeated free/failure,
module smoke and Group 12. Cross-target execution is not inferred from ARM64.

## 11. Risks

No compiler edits/version bump. Preserve unrelated dirty files. Restore only
task-created files or saved task diffs on rollback; never delete allocated papers.

## 12. Rollback Strategy

Restore task-start copies for touched existing files and remove only new
implementation artifacts when necessary; retain allocated paper identities.

## 13. Exit Criteria

- [x] Implementation and public contract match.
- [x] Positive, negative, ownership and growth tests pass O0–O3.
- [x] Module/registry and scoped regressions pass or independent failures recorded.
- [x] Accepted report and clean VPS validation precede closure.

## 14. Related Papers

STLB-ISS-0044

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-27 | Activated under the user's explicit request to complete implementation. |
| 2026-10-27 | Extended public API design under the user's explicit Node.js-style ergonomics requirement. |
| 2026-10-27 | Linked STLB-RPT-0012 |
| 2026-10-27 | Completed with accepted implementation report and all scoped native/regression/VPS gates green. |
