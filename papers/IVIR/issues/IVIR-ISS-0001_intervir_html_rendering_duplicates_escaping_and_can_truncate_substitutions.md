---
id: "IVIR-ISS-0001"
type: "ISSUE"
domain: "IVIR"
title: "InterVir HTML rendering duplicates escaping and can truncate substitutions"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-10-27"
updated: "2026-10-27"
owners:
  - "intervir"
components:
  - "template"
  - "html"
  - "stdlib-integration"
related:
  issues:
    - "STLB-ISS-0044"
  plans:
    - "IVIR-PLN-0001"
  reports:
    - "IVIR-RPT-0001"
    - "STLB-RPT-0012"
supersedes: null
superseded_by: null
tags: []
---

# IVIR-ISS-0001 — InterVir HTML rendering duplicates escaping and can truncate substitutions

## 1. Summary

Resolution (2026-10-27): implemented and verified under the accepted IVIR-RPT-0001.
All scoped acceptance criteria pass. The opening observations below are
historical; implementation scope and remaining non-goals are in the REPORT.

CONFIRMED: InterVir template rendering duplicates generic HTML escaping and
uses a fixed 1024-byte temporary for escaped variables, silently clipping output.

## 2. Context

Integration source: /Users/gengyang/Desktop/Repo/intervir/template/engine.vri.
The user requested reusable HTML in stdlib and InterVir integration. HTTP
AppHttpResponse.html already emits text/html; it need not own parsing/escaping.
InterVir has its own INV paper domain; this IVIR paper records the shared
cross-repository integration boundary authorized in this Vir conversation.

## 3. Expected Behavior

InterVir calls the stdlib codec and preserves complete substitutions. Legacy
bounded-output APIs explicitly signal insufficient capacity and do not report
clipped data as success. Pure HTML code does not import InterVir.

## 4. Actual Behavior

The handwritten template_escape_html omits replacement bytes when capacity is
insufficient; template_render uses alloc(1024) for every escaped substitution
and silently truncates final output. Context capacity is also fixed.

## 5. Reproduction

Inspect template/engine.vri: template_escape_html at line 48; escaped-variable
branch near line 324. Use a variable containing more than 1023 escape-expanded
bytes. The old branch copies only the clipped temporary result.

## 6. Evidence

CONFIRMED source inspection on 2026-10-27. Existing unit fixture covers only
short values and large-enough buffers. Runtime reproduction and repaired tests
belong in the implementation report.

## 7. Scope

Template escape delegation, growable rendering/context storage, checked bounded
compatibility adapter, tests and HTTP HTML response ownership documentation.
No unrelated routing, transport, TLS, deployment or template-language features.

## 8. Impact

Long template values lose data without an error. Duplicate encoders drift from
the stdlib contract. Context-specific HTML output semantics need one owner.

## 9. Preliminary Analysis

CONFIRMED: fixed temporary and silent capacity checks. HYPOTHESIS: delegate to
stdlib plus dynamic rendering and all-or-failure bounded output. NOT_VERIFIED:
other InterVir runtime modules and deployment compatibility.

## 10. Acceptance Criteria

- [x] Template encoder delegates to canonical stdlib HTML.
- [x] No internal fixed substitution/context cap causes silent truncation.
- [x] Bounded output signals insufficient space, including exact boundary cases.
- [x] Existing template examples and raw/escaped behavior remain tested.
- [x] Long Unicode/escape-heavy values and ownership paths pass O0–O3.
- [x] HTTP response ownership and integration limitations are documented.

## 11. Related Papers

STLB-ISS-0044 / STLB-PLN-0012; IVIR-PLN-0001.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-27 | Opened from verified InterVir duplication and fixed-buffer source evidence. |
| 2026-10-27 | Linked IVIR-RPT-0001 |
| 2026-10-27 | Linked STLB-RPT-0012 |
| 2026-10-27 | RESOLVED after all acceptance criteria passed with accepted IVIR-RPT-0001; preserved original opening evidence above. |
| 2026-10-27 | CLOSED after accepted IVIR-RPT-0001, completed plans, native O0–O3 and regression evidence, and clean VPS validation. |
