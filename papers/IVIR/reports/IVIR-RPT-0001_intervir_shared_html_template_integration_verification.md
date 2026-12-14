---
id: "IVIR-RPT-0001"
type: "REPORT"
domain: "IVIR"
title: "InterVir shared HTML template integration verification"
status: "ACCEPTED"
created: "2026-10-27"
updated: "2026-10-27"
owners:
  - "intervir"
components:
  - "html"
  - "template"
  - "stdlib-integration"
related:
  issues:
    - "IVIR-ISS-0001"
    - "STLB-ISS-0044"
  plans:
    - "IVIR-PLN-0001"
  reports:
    - "STLB-RPT-0012"
supersedes: null
superseded_by: null
tags: []
---

# IVIR-RPT-0001 — InterVir shared HTML template integration verification

## 1. Executive Summary

InterVir templates now delegate generic escaping to stdlib html and support
dynamic output and growable contexts. Public template.createContext/render and
context.set/get/free provide string-based ergonomics. Legacy bounded adapters
return -1 on insufficient capacity instead of clipped success. HTTP response
framing remains owned by AppHttpResponse.html.

## 2. Source Issues

IVIR-ISS-0001; STLB-ISS-0044

## 3. Source Plans

IVIR-PLN-0001

## 4. Implementation Summary

Applied to /Users/gengyang/Desktop/Repo/intervir/:
- template/engine.vri: replace duplicate HTML encoder and fixed 1024-byte scratch;
  add growable Buffer rendering, context expansion, checked bounded adapters and
  context destruction; preserve escaped/raw/missing variable behavior.
- template/engine.vri: canonical template namespace and TemplateContext own copied
  names/values. Rendered output is an independent owned string. Raw legacy
  contexts continue borrowing caller key/value buffers.
- tests/unit/test_template_html_integration.vri: long Unicode/escape-heavy values,
  >32 variables, public namespace, raw/escaped/missing/unclosed delimiters,
  exact/undersized buffers and output after context release.
- template/README.md: canonical API, ownership, buffer return contract and output
  contexts. AppHttpResponse.html already emitted text/html; no change was needed.
- tests/unit/test_template_public_api.vri: durable selective-import test for
  template.createContext, context.set, template.render and context.free.

External edits were staged in /private/tmp, compiled/executed, then copied through
the sandbox escalation mechanism under the user's explicit authorization. Only
these four integration files were changed. No external service was started,
no deployment/publication was performed, and existing unrelated changes remain.
The existing module.list directory alias template already resolves engine.vri,
so no new project mapping or duplicate stdlib module entry was added.

## 5. Changes by Component

Components, exact files and ownership boundaries are listed in section 4;
no compiler or normative language SPEC was changed.

## 6. Deviations from Plan

The user subsequently requested Node.js-style public ergonomics. Added owned
TemplateContext and template.render string output while keeping pointer APIs as
compatibility. Canonical context names/values reject embedded NUL explicitly at
the old C-string interoperability boundary; malformed UTF-8 fails through the
shared HTML codec. The existing HTTP response method already had the correct
Content-Type and was verified rather than needlessly rewritten. This IVIR record
tracks cross-repository integration in the Vir governance registry; InterVir's
independent INV paper lifecycle was not silently modified.

## 7. Verification

Native macOS ARM64, virc 2026.2.27, SHA-256
ac927d9f7d277cdfba8405070c977ad504e95b604f5608e69f0f728399f47aac.

INTERVIR_ROOT=/Users/gengyang/Desktop/Repo/intervir bash tests/test_html.sh
executes the unchanged existing tests/unit/test_template_engine.vri, new
tests/unit/test_template_html_integration.vri and test_template_public_api.vri through the actual InterVir
module.list. All three pass O0–O3 (12/12 executions), within the shared 36/36 HTML
matrix. Logs: /private/tmp/vir-html-final-matrix.log and per-fixture files there.

The long variable is 2048 repetitions of &Việt; expected escaped output is 22528
bytes, verified byte-for-byte. Exact capacity (size+1) succeeds; size alone returns
-1 and empties the destination. The standalone escape adapter also checks 6 vs
5-byte buffers for &amp;, empty input and invalid destination. 100 distinct keys
exercise growth beyond initial context capacity. Raw/escaped/missing variables
and unfinished delimiters are preserved. The public render/context API is
exercised before and after raw compatibility tests.

Selective public import was separately compiled/executed with the actual engine:
 /private/tmp/vir-html-public-template-import.vri
output <h1>Vir &amp; HTML</h1>, exit 0. Frontend checks of actual engine and
http/context.vri succeed; alternate-CWD check from /private/tmp with absolute
source/sysroot also succeeds. Logs:
 /private/tmp/vir-html-intervir-actual-check.json
 /private/tmp/vir-html-intervir-context-check.json
 /private/tmp/vir-html-intervir-alternate-cwd.json.

The initial duplicate/fixed-buffer failure is source-confirmed. The previous
short existing test passed before/after; the new long and capacity tests cover
the old truncating branches. Full InterVir server/network/deployment suites and
other runtime targets were not run.

## 8. Acceptance Criteria

1. Delegation to canonical HTML: engine imports and calls html.escapeAttribute.
2. No internal fixed context/substitution cap: long output and 100-key test PASS.
3. Bounded output is all-or-failure: exact/undersized/empty/invalid tests PASS.
4. Existing escaped/raw/missing behavior: unchanged test passes O0–O3.
5. Long Unicode and lifetime paths: new test passes O0–O3; output survives free.
6. HTTP ownership and limitations: source/frontend checked and documented.

## 9. Known Limitations

Escaped substitution is for HTML text/quoted attributes. It is not an encoder for
unquoted attributes, JavaScript, CSS or URL policies. Triple braces deliberately
insert trusted raw markup; no sanitizer is claimed. Canonical context values
reject NUL while raw contexts retain their documented C-string semantics. Raw
context key/value buffers are borrowed; public contexts own copies. Explicit
capacity arguments of compatibility functions remain real caller buffer bounds.
This task does not certify the whole InterVir server or other runtime targets.

## 10. Remaining Work

No remaining work for the shared template integration contract after final
verification. Additional template syntax, context-aware JS/CSS/URL encoding,
sanitization and a length-bearing replacement of raw pointer context APIs are
separate extensions. HTTP response framing stays in InterVir.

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

IVIR-ISS-0001; STLB-ISS-0044; IVIR-PLN-0001; STLB-RPT-0012 / IVIR-RPT-0001 (shared integration evidence).

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-27 | Recorded implemented API, pinned data, native tests, integration paths and explicit limitations; final closure gates pending. |
| 2026-10-27 | Accepted with READY_FOR_CLOSE after completed O0–O3, module/backend, ownership, growth, registry and VPS gates. |
| 2026-10-27 | Linked STLB-ISS-0044 |
