---
id: "IVIR-ISS-0003"
type: "ISSUE"
domain: "IVIR"
title: "InterVir needs verified HTTP content compression negotiation and streaming integration"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-10-27"
updated: "2026-12-08"
owners:
  - "intervir"
components:
  - "http"
  - "compression"
  - "cache"
  - "stdlib-codecs"
related:
  issues:
    - "STLB-ISS-0047"
  plans:
    - "IVIR-PLN-0004"
    - "VIRC-PLN-0115"
    - "VIRC-PLN-0116"
  reports:
    - "IVIR-RPT-0004"
    - "IVIR-RPT-0006"
    - "VIRC-RPT-0133"
    - "VIRC-RPT-0134"
supersedes: null
superseded_by: null
tags:
  - "web-framework"
  - "user-request"
---

# IVIR-ISS-0003 — InterVir needs verified HTTP content compression negotiation and streaming integration

## 1. Summary

Add an HTTP compression boundary with correct negotiation, response headers and stream behavior using verified stdlib codecs.

## 2. Context

Requested on 2026-10-27 following the web-framework library survey. Inspected
working checkout baseline: `1e3ffa9253050f5cee993573e78e7bd774c392d2`. Both checkouts have existing local
changes; the baseline hash is provenance, not a claim that inspected files
are identical to that commit. External InterVir checkout: `/Users/gengyang/Desktop/Repo/intervir`,
HEAD `ee2ef624b096a73a93ebcc53229396d27488025d`. This paper records requested work; no library
implementation or runtime certification is delivered by opening it.

## 3. Expected Behavior

Negotiate supported content encodings and stream selected responses with correct headers, cache variation, cancellation and explicit codec/provider failure.

## 4. Actual Behavior

Stdlib has compression modules and archive gzip wrappers with native_gzip_compress/decompress declarations. No HTTP gzip/Brotli middleware was found in the inspected InterVir middleware and HTTP directories. Codec source alone does not establish a usable HTTP path.

## 5. Reproduction

Source inspection from the Vir repository root; external paths refer to the
checkout named above. These commands establish source observations, not a
runtime failure reproduction:

```sh
rg -n 'native_gzip|compress.brotli' stdlib/vir/archive/archive.vri stdlib/stdlib.vri
rg -n 'gzip|brotli|Accept-Encoding' /Users/gengyang/Desktop/Repo/intervir/middleware /Users/gengyang/Desktop/Repo/intervir/http
```

## 6. Evidence

- CONFIRMED: stdlib/vir/archive/archive.vri:61-62 declares native gzip entry points.
- CONFIRMED: stdlib/stdlib.vri registers compress.brotli and other codec modules.
- OBSERVED: no gzip/Brotli negotiation middleware was identified in the inspected InterVir paths.
- NOT_VERIFIED: codec linking, runtime correctness and current middleware behavior.

## 7. Scope

InterVir HTTP negotiation and middleware; codec primitives stay in stdlib.

Public names and signatures not already exported are proposals pending the
implementation design. No language SPEC change is authorized by this issue.

## 8. Impact

Applications cannot infer correct HTTP compression, cache variation or streaming behavior from the existence of compression codecs, and may duplicate response policies in handlers.

## 9. Preliminary Analysis

- CONFIRMED: the source observations and user request described above.
- HYPOTHESIS: A response middleware layer can reuse codecs if their providers and streaming interfaces are verified first.
- NOT_VERIFIED: complete implementation feasibility, cross-target runtime
  behavior, performance and production security; no subsystem tests were run
  while opening this issue.

## 10. Acceptance Criteria

### Retrospective verification, 2026-12-07

**REOPENED → TRIAGED.** The unchanged accepted integration fixture
`tests/unit/test_middleware_compress.vri` in the inspected InterVir checkout
does not compile with current `virc 2026.2.50` at any of O0/O1/O2/O3:
21 semantic errors in `http/test_client.vri` and `http/app.vri` (including
E3001 and E5001). Registered replay: `./run_tests.sh closure-audit intervir`,
with `INTERVIR_ROOT` selecting that external project. Logs:
`docs/evidence/acceptance-2026-12-07/closure-audit/intervir-O{0,1,2,3}.log`.

The following historical checked criteria preserve the prior claim context;
they are **not current reconfirmation**. Current end-to-end headers, independent
gzip decoding, chunk boundaries/backpressure and cancellation remain unverified
because this prerequisite fails. This evidence establishes an integration
regression, not a proven CRC/compression-algorithm root cause. Compiler versus
framework ownership must be isolated before a fix; no external source was edited.

- [x] Specify Accept-Encoding quality/wildcard/identity handling, eligible response policy and Vary behavior.
- [x] Verify each advertised codec backend; unavailable codecs must not produce a false Content-Encoding header.
- [x] Handle HEAD, empty-body statuses, already encoded data, lengths, ETags and range/cache interactions explicitly.
- [x] Support incremental output with backpressure/cancellation and an explicit small-response/compressibility policy.
- [x] Test encoded responses against independent decoders and verify headers, cache variation and failure paths.
- [x] Document deployment interaction with reverse-proxy compression and secret-bearing response policy.
- [x] Link a PLAN and an accepted verification REPORT evaluating every criterion before closure; document unsupported targets and remaining work.

## 11. Related Papers

### Issues

See reciprocal `related.issues` metadata; linked papers retain their own scope.

### Plans

- IVIR-PLN-0004: InterVir HTTP content compression negotiation and streaming integration plan.

### Reports

- IVIR-RPT-0004: InterVir HTTP content compression negotiation and streaming integration report.
- IVIR-RPT-0006: InterVir HTTP compression Content-Length re-verification report.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | CLOSED → REOPENED → TRIAGED following VIRC-RPT-0133: accepted unchanged HTTP compression integration test fails compilation at O0–O3 with current compiler; preserve earlier reports and distinguish dependency failure from an unproven codec bug. |
| 2026-10-27 | Opened from the user request with source evidence, explicit scope and measurable acceptance criteria |
| 2026-10-27 | Linked STLB-ISS-0047 |
| 2026-11-03 | Linked IVIR-PLN-0004 |
| 2026-11-03 | Linked IVIR-RPT-0004 |
| 2026-11-03 | Resolved via IVIR-PLN-0004 and IVIR-RPT-0004 with multi-tier test verification |
| 2026-11-03 | Formally closed after satisfying acceptance audit gates and multi-tier test verification |
| 2026-11-04 | Reopened following independent recheck: Content-Length header truncation (Content-Len5) due to string length mismatch in compress.vri:434,451,453 (81,55,32 vs actual 84,60,37); repaired string byte lengths and verified compression_headers.vri across -O0..-O3 |
| 2026-11-28 | Formally re-closed via `IVIR-RPT-0006` after confirming exact `Content-Length` byte counts (`84`, `60`, `37`) and passing strict `Content-Length` header assertions in `test_middleware_compress.vri` across `-O0`, `-O1`, `-O2`, `-O3`. |
| 2026-11-28 | Linked IVIR-RPT-0006 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-PLN-0116 |
| 2026-12-08 | Linked VIRC-RPT-0134 |
| 2026-12-08 | TRIAGED → CLOSED via accepted `VIRC-RPT-0134`: repaired missing `as ptr` cast in `/Users/gengyang/Desktop/Repo/intervir/http/test_client.vri:434`, fixed backend TCO shared-merge-block preservation (`AUDIT-TCO-SHARED-MERGE-001`), honored `$compiler` in `tests/test_recent_closure_audit.sh`, and verified `./run_tests.sh closure-audit intervir` `4/4 PASS` across `-O0`, `-O1`, `-O2`, `-O3` on `virc 2026.2.51`. |
