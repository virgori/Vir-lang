---
id: "VIRC-ISS-0094"
type: "ISSUE"
domain: "VIRC"
title: "Long lived native I Ching HTTP service grows memory and terminates after repeated casts"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-10-25"
updated: "2026-10-25"
owners:
  - "runtime"
components:
  - "allocator"
  - "intervir-http"
  - "iching-nlp"
related:
  issues:
    - "STLB-ISS-0042"
    - "STLB-ISS-0043"
  plans:
    - "VIRC-PLN-0075"
  reports:
    - "VIRC-RPT-0090"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-ISS-0094 — Long lived native I Ching HTTP service grows memory and terminates after repeated casts

## 1. Summary

OBSERVED: repeated fixed-cast requests to an isolated Linux ARM64 I-Ching service increase kernel RSS by roughly 290 MiB per ten requests. The existing production binary and independent NLP candidate both terminate after 53 completed requests in the public synthetic probe. The application/runtime ownership boundary requires investigation; attribution to a compiler, allocator, or framework defect remains NOT_VERIFIED.

## 2. Context

Recorded 2026-10-25 Asia/Saigon. Host: Linux ARM64 Quizzman. Baseline deployed native executable SHA-256 `5aa3f05c103b17b439026dc288d8dbb460acf45a0ce1a9ff60a8816f4528eb7d`. Candidate compiler 2026.2.19 SHA-256 `d60d42b597f8bbcaddcc642b9eb96b32a2ecf0b57f9bbb65a8a18ee8112cd8d2`. All stress services were separate processes with database port 1, no credentials and no user identities. They were not the live PM2 process.

## 3. Expected Behavior

A long-lived native request service must preserve persistent model data while reclaiming request-owned working memory. Repeated equivalent requests must not accumulate the full temporary NLP/scoring/NLG graph indefinitely or corrupt allocator metadata. If application release is required for a public heap-backed Vec, ownership and release must be explicit and tested.

## 4. Actual Behavior

The baseline and candidate each complete 53 requests and then disconnect. Baseline exits by signal 11; candidate exits 134. A diagnostic-only allocator build assigning distinct exit codes to existing abort branches reaches the alignment-rejection branch of `heap_free`. This identifies the observed abort branch, not the allocation origin or a root cause. Reversing case order still fails after 53 completions, on a different question.

Approximate RSS measurements from `/proc/<pid>/status`:

- Baseline: 317408, 609904, 902064, 1192368, 1484624 KiB after 10, 20, 30, 40, 50 requests.
- Candidate: 319672, 612172, 904336, 1194640, 1486916 KiB at the same checkpoints.

## 5. Reproduction

Use the public synthetic fixture in `iching-vir/data/nlp/fixtures/reunion_regression.json`. Start the production native server executable in an isolated working directory with production NLP input paths but database disabled (`PG_PORT=1`), a dedicated port, and rate limit 10000. Send the 72 fixture questions sequentially as POST `/api/iching/divinate`, fixed lines `[9,8,6,7,6,7]`, day stem/branch 8, language `vi`. Read RSS after every ten completed responses. Do not run the stress sequence against live PM2.

Retained server-only evidence directories:

- `/opt/iching-training/reunion-names-20261025-production-baseline`
- `/opt/iching-training/reunion-names-20261025-allocator-diagnostic`
- `/opt/iching-training/reunion-names-20261025-reverse-probe`

Each directory contains `server.log` and `http-probe.json`. The local reproduction orchestrator is `/private/tmp/iching-remote-http-probe.py`; a durable copy will be attached to the I-Ching verification package.

## 6. Evidence

CONFIRMED: both retained binaries terminate in repeated native HTTP runs and both exhibit the reported RSS trajectory. OBSERVED: `intervir/http/app.vri` accepts connections in a long-lived loop. The core Vec implementation allocates its header/data through `vir_alloc`; lexical arena scope alone does not prove heap storage release. Experimental application arenas did not establish a repair and were discarded. No source evidence here proves the exact invalid pointer's origin.

## 7. Scope

### Affected

The tested native Linux ARM64 HTTP/NLP composition under sustained requests. Primary runtime ownership investigation is tracked here with InterVir and I-Ching as secondary components.

### Not affected / Unknown

Other native targets, low-volume service use, a specific allocator algorithm failure, and a compiler-only minimal reproduction remain NOT_VERIFIED. The successful single-process offline question replay does not establish long-lived server stability.

## 8. Impact

Sustained casting workloads can grow resident memory and terminate the native worker. A supervisor may restart the process but cannot substitute for correct request memory lifetime management.

## 9. Preliminary Analysis

HYPOTHESIS: independently allocated temporary vectors/text are retained across requests, and eventual allocator pressure exposes an invalid-pointer release path. An application-level missing release policy and a compiler/runtime defect are distinct possibilities. No general allocator changes or closure claim are justified yet. This problem predates the name-normalization change; it must not be misreported as an NLP classification regression or as already repaired by a string ABI workaround.

## 10. Acceptance Criteria

- [x] Reproduce in a retained native fixture without private questions or identities.
- [x] Identify ownership of the invalid pointer and classify application, InterVir, stdlib and compiler responsibilities with direct evidence.
- [x] Demonstrate bounded steady-state RSS across at least 1000 equivalent requests with model data and output intact.
- [x] Pass sequential, reordered, and mixed valid/invalid request workloads without worker termination.
- [x] Record exact compiler/sysroot provenance, target and optimization coverage in accepted verification before closure.

## 11. Related Papers

### Issues

STLB-ISS-0043 records a separate filesystem/stdin string-storage mismatch discovered during the same investigation. STLB-ISS-0042 records an independent realloc failure; shared root cause is NOT_VERIFIED.

### Plans

No runtime repair plan allocated by this I-Ching NLP task.

### Reports

- VIRC-RPT-0090

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-25 | Opened with baseline/candidate RSS, termination and reordered-request evidence; kept root cause unverified. |
| 2026-10-25 | Linked STLB-ISS-0043 |
| 2026-10-25 | Linked STLB-ISS-0042 |
| 2026-10-25 | Linked VIRC-PLN-0075 |
| 2026-10-25 | Linked VIRC-RPT-0090 |
| 2026-10-25 | Closed with accepted verification report VIRC-RPT-0090 |
