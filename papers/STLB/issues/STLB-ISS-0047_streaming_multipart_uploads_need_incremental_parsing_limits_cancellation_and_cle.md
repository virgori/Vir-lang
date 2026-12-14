---
id: "STLB-ISS-0047"
type: "ISSUE"
domain: "STLB"
title: "Streaming multipart uploads need incremental parsing limits cancellation and cleanup contracts"
status: "CLOSED"
severity: "S4"
priority: "P2"
created: "2026-10-27"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "streams"
  - "multipart"
  - "upload"
  - "intervir-http"
related:
  issues:
    - "IVIR-ISS-0003"
    - "IVIR-ISS-0005"
    - "STLB-ISS-0048"
  plans:
    - "STLB-PLN-0044"
  reports:
    - "STLB-RPT-0044"
supersedes: null
superseded_by: null
tags:
  - "web-framework"
  - "user-request"
---

# STLB-ISS-0047 — Streaming multipart uploads need incremental parsing limits cancellation and cleanup contracts

## 1. Summary

Provide a reusable incremental byte-stream and multipart contract, then integrate uploads with InterVir storage sinks.

## 2. Context

Requested on 2026-10-27 following the web-framework library survey. Inspected
working checkout baseline: `1e3ffa9253050f5cee993573e78e7bd774c392d2`. Both checkouts have existing local
changes; the baseline hash is provenance, not a claim that inspected files
are identical to that commit. External InterVir checkout: `/Users/gengyang/Desktop/Repo/intervir`,
HEAD `ee2ef624b096a73a93ebcc53229396d27488025d`. This paper records requested work; no library
implementation or runtime certification is delivered by opening it.

## 3. Expected Behavior

Receive multipart incrementally, preserve binary data, support backpressure and cancellation, and expose configured limits and storage failures as explicit errors.

## 4. Actual Behavior

stdlib/vir/net/multipart.vri exposes multipart_parse(body, body_len, boundary, parts_arr, max_parts), taking a complete body and caller-owned part storage. Existing multipart source and InterVir unit tests are present; their existence does not prove bounded-memory network-to-file streaming.

## 5. Reproduction

Source inspection from the Vir repository root; external paths refer to the
checkout named above. These commands establish source observations, not a
runtime failure reproduction:

```sh
rg -n 'MP_MAX_PARTS|func multipart_parse|body_len|max_parts' stdlib/vir/net/multipart.vri
```

## 6. Evidence

- CONFIRMED: multipart_parse at stdlib/vir/net/multipart.vri:219 takes a whole-body pointer and length.
- CONFIRMED: MP_MAX_PARTS is declared as 16; whether every call uses it as a hard limit is NOT_VERIFIED.
- OBSERVED: InterVir tests/unit/test_binding_multipart.vri exists.
- NOT_VERIFIED: current multipart runtime correctness, memory growth and disconnect cleanup.

## 7. Scope

Stdlib reusable streaming/multipart and InterVir HTTP upload integration; object-store provider implementation is separately selectable.

Public names and signatures not already exported are proposals pending the
implementation design. No language SPEC change is authorized by this issue.

## 8. Impact

Whole-body parsing prevents callers from assuming bounded-memory uploads. Without explicit progress and cleanup contracts, large or interrupted uploads can exhaust memory or leave temporary resources behind.

## 9. Preliminary Analysis

- CONFIRMED: the source observations and user request described above.
- HYPOTHESIS: An incremental parser over a common stream abstraction may remove whole-body buffering, but the runtime scheduling integration remains unverified.
- NOT_VERIFIED: complete implementation feasibility, cross-target runtime
  behavior, performance and production security; no subsystem tests were run
  while opening this issue.

## 10. Acceptance Criteria

- [x] Define byte-stream read/write, EOF/error, partial progress, backpressure, cancellation and resource-ownership contracts.
- [x] Parse boundaries and part headers across arbitrary chunk splits, including binary/NUL data and malformed/truncated inputs.
- [x] Separate configurable request/part/header/count budgets from internal capacities; never silently truncate valid input.
- [x] Integrate InterVir upload-to-file sinks and an adapter boundary for object storage; remove temporary data on error/disconnect.
- [x] Test more than 16 parts, data above old buffers, slow consumers, cancellation, disk errors and bounded peak memory.
- [x] Register and document actual module identities after design; preserve existing buffered callers through explicit adapters.
- [x] Link a PLAN and an accepted verification REPORT evaluating every
  criterion before closure; document unsupported targets and remaining work.

## 11. Related Papers

### Issues

See reciprocal `related.issues` metadata; linked papers retain their own scope.

### Plans

- `STLB-PLN-0044`: Streaming Multipart Uploads Incremental Parsing Limits Cancellation and Cleanup Plan.

### Reports

- `STLB-RPT-0044`: Verified Streaming Multipart Uploads Incremental Parsing Limits Cancellation and Cleanup Report.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-27 | Opened from the user request with source evidence, explicit scope and measurable acceptance criteria |
| 2026-10-27 | Linked STLB-ISS-0048 |
| 2026-10-27 | Linked IVIR-ISS-0003 |
| 2026-10-27 | Linked IVIR-ISS-0005 |
| 2026-11-03 | Resolved via STLB-PLN-0044 and verified in STLB-RPT-0044 |
| 2026-11-03 | Formally closed after satisfying acceptance audit gates and multi-tier test verification |
