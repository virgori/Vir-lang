---
id: "IVIR-ISS-0002"
type: "ISSUE"
domain: "IVIR"
title: "InterVir session cookie authentication needs cryptographic identifiers signatures and CSRF protection"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-10-27"
updated: "2026-11-03"
owners:
  - "intervir"
components:
  - "session"
  - "cookie"
  - "csrf"
  - "stdlib-crypto-integration"
related:
  issues:
    - "IVIR-ISS-0004"
    - "IVIR-ISS-0005"
    - "STLB-ISS-0036"
  plans:
    - "IVIR-PLN-0002"
  reports:
    - "IVIR-RPT-0002"
supersedes: null
superseded_by: null
tags:
  - "web-framework"
  - "user-request"
---

# IVIR-ISS-0002 — InterVir session cookie authentication needs cryptographic identifiers signatures and CSRF protection

## 1. Summary

Harden the existing InterVir session and signed-cookie path and add a defined CSRF boundary for cookie-authenticated requests.

## 2. Context

Requested on 2026-10-27 following the web-framework library survey. Inspected
working checkout baseline: `1e3ffa9253050f5cee993573e78e7bd774c392d2`. Both checkouts have existing local
changes; the baseline hash is provenance, not a claim that inspected files
are identical to that commit. External InterVir checkout: `/Users/gengyang/Desktop/Repo/intervir`,
HEAD `ee2ef624b096a73a93ebcc53229396d27488025d`. This paper records requested work; no library
implementation or runtime certification is delivered by opening it.

## 3. Expected Behavior

Session identifiers use a checked CSPRNG; authenticated cookies use a cryptographic MAC with constant-time verification. Cookie-authenticated state changes have an explicit CSRF policy and negative tests.

## 4. Actual Behavior

session/session.vri derives identifiers from id_seq through arithmetic mixing. http/cookie.vri signs using FNV-1a with secret mixing and an eight-hex-digit signature. session/store.vri only includes session.session. No CSRF implementation was found in the inspected middleware, HTTP, auth and session directories.

## 5. Reproduction

Source inspection from the Vir repository root; external paths refer to the
checkout named above. These commands establish source observations, not a
runtime failure reproduction:

```sh
rg -n 'sess_generate_id|FNV|ck_compute_sig|csrf|CSRF' /Users/gengyang/Desktop/Repo/intervir/session /Users/gengyang/Desktop/Repo/intervir/http/cookie.vri /Users/gengyang/Desktop/Repo/intervir/middleware /Users/gengyang/Desktop/Repo/intervir/auth
```

## 6. Evidence

- CONFIRMED: sess_generate_id at session/session.vri:55 and its callers use a sequence input, not a CSPRNG.
- CONFIRMED: http/cookie.vri:221 describes and implements FNV-1a secret mixing.
- OBSERVED: focused source search found no CSRF implementation; absence outside the inspected paths is not established.
- NOT_VERIFIED: exploitability, deployed exposure, concurrency correctness or complete authentication security.

## 7. Scope

Shared stdlib/InterVir authentication integration. STLB-ISS-0036 continues to own stdlib-wide security maturity gates; this issue owns the inspected external InterVir path.

Public names and signatures not already exported are proposals pending the
implementation design. No language SPEC change is authorized by this issue.

## 8. Impact

The inspected authentication path lacks the unpredictability and cryptographic authenticity required of session tokens and signed cookies. Cookie-authenticated applications also need a verified CSRF policy before relying on that protection.

## 9. Preliminary Analysis

- CONFIRMED: the source observations and user request described above.
- HYPOTHESIS: Standard crypto primitives and explicit authentication middleware policy can replace the ad-hoc signing path; provider readiness remains to be verified.
- NOT_VERIFIED: complete implementation feasibility, cross-target runtime
  behavior, performance and production security; no subsystem tests were run
  while opening this issue.

## 10. Acceptance Criteria

- [x] Use checked stdlib cryptographic randomness for session IDs, define entropy and propagate entropy-source failure.
- [x] Replace FNV signatures with a reviewed MAC contract, checked decoding, key rotation and constant-time verification; reject legacy signatures by default or document a bounded migration.
- [x] Define rotation on login/privilege changes, invalidation/logout, TTL, secure cookie attributes and session-fixation protection.
- [x] Implement CSRF protection for applicable unsafe cookie-authenticated requests, including token/session binding and documented exclusions.
- [x] Test tampering, malformed encodings, expiration, fixation, replay policy, missing/wrong CSRF tokens and RNG failure.
- [x] Keep generic crypto in stdlib and framework policy in InterVir; do not advertise a Redis-backed store before adapter verification.
- [x] Link a PLAN and an accepted verification REPORT evaluating every
  criterion before closure; document unsupported targets and remaining work.

## 11. Related Papers

### Issues

See reciprocal `related.issues` metadata; linked papers retain their own scope.

### Plans

- "IVIR-PLN-0002"

### Reports

- "IVIR-RPT-0002"

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-27 | Opened from the user request with source evidence, explicit scope and measurable acceptance criteria |
| 2026-10-27 | Linked STLB-ISS-0036 |
| 2026-10-27 | Linked IVIR-ISS-0004 |
| 2026-10-27 | Linked IVIR-ISS-0005 |
| 2026-11-03 | Hardened session CSPRNG, implemented HMAC-SHA256 signed cookies and CSRF protection, completed IVIR-PLN-0002 and IVIR-RPT-0002, resolved issue |
| 2026-11-03 | Linked IVIR-PLN-0002 |
| 2026-11-03 | Linked IVIR-RPT-0002 |
| 2026-11-03 | Formally closed after satisfying acceptance audit gates and multi-tier test verification |
