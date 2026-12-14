---
id: "IVIR-PLN-0001"
type: "PLAN"
domain: "IVIR"
title: "Integrate shared stdlib HTML escaping into InterVir templates"
status: "COMPLETED"
created: "2026-10-27"
updated: "2026-10-27"
owners:
  - "intervir"
components:
  - "template"
  - "html"
related:
  issues:
    - "IVIR-ISS-0001"
    - "STLB-ISS-0044"
  plans: []
  reports:
    - "IVIR-RPT-0001"
supersedes: null
superseded_by: null
tags: []
---

# IVIR-PLN-0001 — Integrate shared stdlib HTML escaping into InterVir templates

## 1. Objective

Delegate InterVir template escaping to html.escapeAttribute and eliminate
silent clipping in the existing rendering path.

## 2. Source Issues

IVIR-ISS-0001; STLB-ISS-0044

## 3. Scope

Core implementation, integration tests, API documentation and verification.
Non-goals follow the explicit parser/integration boundary below.

## 4. Current Architecture

InterVir template.engine uses pointer-based C strings, manual capacity checks,
a fixed 1024-byte escape scratch and fixed-capacity context. Context.html
already owns response headers; HTML codec ownership belongs to stdlib.

## 5. Proposed Architecture

Add a dynamic string-returning render entry using Buffer and canonical HTML;
keep legacy pointer/buffer functions as checked adapters. A bounded adapter
copies only if the complete encoded output plus terminator fits, else returns
-1 and writes an empty destination when possible. Context storage grows.

## 6. Design Decisions

Stage exact edits locally, then apply to the authorized InterVir checkout
through filesystem escalation if required by the sandbox. External edits are
limited to template engine, tests and documentation. No deployments.

## 7. Implementation Plan

Inventory and allocate papers; implement shared core and fixtures; implement
InterVir adapter; execute native matrix; report evidence and evaluate closure.

## 8. Compatibility

Preserve {{ escaped }} and explicit {{{ raw }}} behavior and missing-variable
empty substitution. Document escaped insertion for HTML text/quoted attributes
only; raw output is trusted markup. Do not claim protection for JS/CSS/URLs.

## 9. Migration

Existing successful signatures remain; insufficient buffers now fail explicitly
instead of returning clipped success. Dynamic entry avoids caller size guessing.

Under the user's subsequent Node.js-style API requirement, add canonical
template.createContext, context.set/get/free, and template.render returning a
string. Canonical contexts own copied names/values; raw pointer entry points
remain compatibility adapters only. Document NUL rejection at that legacy
interoperability boundary and context-specific escaping.

## 10. Validation Plan

Run existing InterVir template unit test and new long/Unicode/exact-capacity,
empty/missing/raw/escaped, context-growth fixtures O0–O3 through real module.list.
Verify context.vri frontend and unchanged HTML Content-Type ownership.

## 11. Risks

Record this checkout's cross-domain integration in IVIR papers and link the
external source paths. No stdlib -> InterVir dependency, server launch or deploy.
Rollback restores only edited integration files and preserves other changes.

## 12. Rollback Strategy

Restore task-start copies for touched existing files and remove only new
implementation artifacts when necessary; retain allocated paper identities.

## 13. Exit Criteria

- [x] Implementation and public contract match.
- [x] Positive, negative, ownership and growth tests pass O0–O3.
- [x] Module/registry and scoped regressions pass or independent failures recorded.
- [x] Accepted report and clean VPS validation precede closure.

## 14. Related Papers

IVIR-ISS-0001; STLB-ISS-0044

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-27 | Activated under the user's explicit request to complete implementation. |
| 2026-10-27 | Extended the canonical template namespace and owned context API under the user's ergonomics requirement. |
| 2026-10-27 | Linked IVIR-RPT-0001 |
| 2026-10-27 | Linked STLB-ISS-0044 |
| 2026-10-27 | Completed with accepted implementation report and all scoped native/regression/VPS gates green. |
