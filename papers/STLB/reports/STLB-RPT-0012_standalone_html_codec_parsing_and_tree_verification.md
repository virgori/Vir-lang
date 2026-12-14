---
id: "STLB-RPT-0012"
type: "REPORT"
domain: "STLB"
title: "Standalone HTML codec parsing and tree verification"
status: "ACCEPTED"
created: "2026-10-27"
updated: "2026-10-27"
owners:
  - "stdlib"
components:
  - "html"
  - "conformance"
  - "public-api"
related:
  issues:
    - "IVIR-ISS-0001"
    - "STLB-ISS-0044"
  plans:
    - "STLB-PLN-0012"
  reports:
    - "IVIR-RPT-0001"
supersedes: null
superseded_by: null
tags: []
---

# STLB-RPT-0012 — Standalone HTML codec parsing and tree verification

## 1. Executive Summary

Implemented standalone html.* with DOM-style document/query/node APIs under the
user's request. Native codecs cover every named reference in the pinned WHATWG
dataset. The strict structural parser is complete for its documented explicit-
end-tag contract; this does not claim the browser tree-recovery algorithm.
InterVir integration is verified separately in IVIR-RPT-0001.

## 2. Source Issues

STLB-ISS-0044

## 3. Source Plans

STLB-PLN-0012

## 4. Implementation Summary

stdlib/vir/html/html.vri publishes html.load (direct document), recoverable
html.parse, text/attribute codecs and indexed advanced operations. HtmlDocument
offers querySelector, querySelectorAll, getElementById, textContent, serialize and
free. HtmlNode offers tagName, textContent, innerHTML, outerHTML, getAttribute,
hasAttribute and free; HtmlNodeList offers length, item and free.

html/codec.vri implements context-specific escaping, single-pass named/numeric
decoding, longest-match historical aliases, attribute ambiguity, scalar
replacement and HTML Windows-1252 numeric mappings. All processing uses byte
lengths and shared UTF-8 validation.

html/tree.vri owns a source copy and growable 88-byte node records addressed by
indices. Iterative parsing supports explicit tags, void elements, attributes,
comments, doctypes, raw text and RCDATA. Errors return InvalidData with byte
offset and release the partial document. Iterative serialization preserves raw
script/style text and canonicalizes ordinary text references safely.

html/dom.vri supports tag/*/id/class/presence/equality attributes, compounds,
descendant/child combinators and comma groups. Unsupported selectors panic
explicitly. Ancestor matching uses iterative dynamic programming so a nearer
ancestor does not hide a valid earlier descendant/child chain. Node/list
snapshots retain shared immutable backing and remain alive independently of the
source owner. Explicit counts release data only on the final owner's free.

tools/generate_html_entities.py generates native lookup and exhaustive vector
sources from the verbatim official entities.json snapshot. Hash:
d741d877ac77c4194c4ad526b5b4a19aef8dfe411ab840a466891cdbb9f362e6.
The input, attribution and reproduction instructions are vendored under
stdlib/html-data/2026-10-27/. Python is offline data generation only, not a test
runner. Table/name sizes derive from data; no names are omitted.

stdlib/registry/html.md documents API, strict scope, selectors, lifetime and
snapshot ownership cost. The stdlib registry registers five html modules at its
end, preserving existing diagnostic line numbers. Group 12 and module smoke
include the new core fixtures. No compiler code or version metadata changed.

## 5. Changes by Component

Components, exact files and ownership boundaries are listed in section 4;
no compiler or normative language SPEC was changed.

## 6. Deviations from Plan

The user added Node.js-style ergonomics after initial implementation. Added the
direct load factory, DOM-style selectors/nodes/lists and a canonical InterVir
template namespace. The intended low-level indexed API remains available for
advanced consumers. Initial snapshot copies were replaced after review with
explicit shared ownership of immutable backing, retaining lifetime safety with
O(1) handle creation. Counts are local-thread and non-atomic; this scope is
documented and no concurrent cross-worker ownership is claimed. No full browser
parser is claimed.

## 7. Verification

Native target macOS ARM64, bin/virc 2026.2.27, SHA-256
ac927d9f7d277cdfba8405070c977ad504e95b604f5608e69f0f728399f47aac.
Task-start HEAD 1e3ffa9253050f5cee993573e78e7bd774c392d2; pre-existing dirty
compiler/library work was preserved. No compiler build/version claim belongs
to this standard-library task.

Commands:
- HTML_TEST_LOG_DIR=/private/tmp/vir-html-final-matrix
  INTERVIR_ROOT=/Users/gengyang/Desktop/Repo/intervir bash tests/test_html.sh
- ./run_tests.sh 12
- bash tests/test_stdlib_modules.sh
- ./run_tests.sh 3
- ./paper registry --check; ./paper validate

The HTML script executes 6 core fixtures plus 3 actual InterVir fixtures at each
O0–O3 level: 36/36 PASS, exact stdout or required panic exit. Core fixtures:
html_processing_e2e, html_dom_api_e2e, html_growth_e2e,
html_entities_corpus_e2e, html_node_bounds_trap_e2e,
html_selector_syntax_trap_e2e. Logs: /private/tmp/vir-html-final-matrix.log and
/private/tmp/vir-html-final-matrix/. After adding innerHTML/getElementById,
html_dom_api_e2e was re-run O0–O3: 4/4 PASS; logs
/private/tmp/vir-html-dom-final-O0..O3.compile.log and .run.log.
The public module and InterVir integration also pass frontend checks from an
alternate /private/tmp CWD through explicit source/sysroot paths.

Official corpus: all 2231 named references, including semicolon-less aliases and
two-scalar values. Additional tests cover unknown names, numeric overflow,
surrogates, U+0000 replacement, C1 replacements, attribute ambiguity and
single-pass decoding. Structural tests cover tree navigation/query, attributes,
raw text/RCDATA, Unicode, serialization, empty input and malformed closures.
Growth tests cover 512 nesting levels, 2048 siblings and long escape-heavy text.
Snapshots are tested after original document/list release. Repeated document
free and expected node-bounds/selector-syntax panic paths are covered.

Group 12 at the recorded verification point: 39/39 PASS; log
/private/tmp/vir-html-group12-final.log. Module smoke: 20/20 PASS plus executable
Result consumer; log /private/tmp/vir-html-modules.log. Full Group 3 result is
recorded in the final verification addendum below.

Regeneration was repeated and compared by SHA-256 for entities.vri, exhaustive
fixture and input manifest: byte-identical. Comparison files:
/private/tmp/vir-html-data-before.sha256 and -after.sha256.

## 8. Acceptance Criteria

1. Canonical module/registry and pure dependency boundary: implemented and checked.
2. All official named references plus numeric/attribute cases: native corpus PASS.
3. Parse/tree/navigation/query/stringify and failures: executable fixtures PASS.
4. Owned source, snapshots and growable storage: growth/lifetime/free tests PASS.
5. Native O0–O3 consumers and owning regressions: evidence above; Group 3 addendum.
6. Provenance, migration, limitations and this report: recorded explicitly.

## 9. Known Limitations

This is a strict structural processor, not a complete HTML browser tree builder.
No implied html/head/body, optional-tag closure, adoption-agency/foster-parenting,
foreign-content namespace integration, CSS layout, script execution or sanitizer
is implemented. Selector grammar excludes pseudo classes, sibling combinators,
CSS escapes and additional attribute operators; unsupported syntax fails loudly.
Snapshots share immutable backing with explicit local-thread ownership. Public
objects require explicit free and must not be used afterward. Other targets and
full repository/performance certification were not executed by this task.

## 10. Remaining Work

No work remains for the documented strict core contract after final gates.
Full browser recovery, broader CSS grammar, mutable/live DOM and concurrent
cross-worker shared ownership are distinct future extensions, not certified here.
InterVir integration ownership and its API limitations are in IVIR-RPT-0001.

## 11. Conclusion

READY_FOR_CLOSE

Final gates completed on 2026-10-27: HTML/InterVir O0–O3 matrix 36/36 PASS;
Group 12 39/39 PASS; Group 3 102/102 PASS, including backend convergence and
native compiler project ingestion. Standalone module smoke is 20/20 PASS;
direct resolver contracts 20/20 PASS and architecture gate is clean across
3 orchestrators and 331 dependencies. Registry naming check passes for html.md;
data regeneration is deterministic; VPS validation is clean (423 production,
3 example papers). Every invoked command above exits 0.

Final module-suite evidence: /private/tmp/vir-html-group3.log. HTML evidence:
/private/tmp/vir-html-final-matrix.log; direct resolver and architecture evidence:
/private/tmp/vir-html-resolver.log and /private/tmp/vir-html-pass-check.log.
The fixed strict-parser/selector/context contracts and explicit limitations
remain as documented; this acceptance does not certify unimplemented browser
recovery, sanitization or unexecuted runtime targets.

## 12. Related Papers

STLB-ISS-0044; STLB-PLN-0012; STLB-RPT-0012 / IVIR-RPT-0001 (shared integration evidence).

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-27 | Recorded implemented API, pinned data, native tests, integration paths and explicit limitations; final closure gates pending. |
| 2026-10-27 | Accepted with READY_FOR_CLOSE after completed O0–O3, module/backend, ownership, growth, registry and VPS gates. |
| 2026-10-27 | Linked IVIR-ISS-0001 |
