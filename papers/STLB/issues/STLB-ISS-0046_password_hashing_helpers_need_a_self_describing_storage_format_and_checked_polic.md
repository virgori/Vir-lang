---
id: "STLB-ISS-0046"
type: "ISSUE"
domain: "STLB"
title: "Password hashing helpers need a self describing storage format and checked policy API"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-10-27"
updated: "2026-11-10"
owners:
  - "stdlib"
components:
  - "crypto"
  - "password"
  - "public-api"
  - "intervir-auth"
related:
  issues:
    - "STLB-ISS-0036"
  plans:
    - "STLB-PLN-0042"
  reports:
    - "STLB-RPT-0042"
supersedes: null
superseded_by: null
tags:
  - "web-framework"
  - "user-request"
---

# STLB-ISS-0046 — Password hashing helpers need a self describing storage format and checked policy API

## 1. Summary

Build a complete password-storage API on verified primitives rather than requiring application code to choose and persist every cryptographic parameter.

## 2. Context

Requested on 2026-10-27 following the web-framework library survey. Inspected
working checkout baseline: `1e3ffa9253050f5cee993573e78e7bd774c392d2`. Both checkouts have existing local
changes; the baseline hash is provenance, not a claim that inspected files
are identical to that commit. External InterVir checkout: `/Users/gengyang/Desktop/Repo/intervir`,
HEAD `ee2ef624b096a73a93ebcc53229396d27488025d`. This paper records requested work; no library
implementation or runtime certification is delivered by opening it.

## 3. Expected Behavior

A canonical API hashes and verifies passwords with checked salt generation, a versioned encoded storage format, resource bounds and an explicit needs-rehash policy. Algorithm support and security readiness are documented.

## 4. Actual Behavior

crypto/pbkdf2.vri already contains pbkdf2_hash_password and pbkdf2_verify. Callers provide password bytes, salt, iteration count and expected bytes separately. The inspected helpers do not generate a random salt, persist an algorithm/parameter envelope or provide a rehash-policy result. This issue does not claim password hashing is entirely absent.

## 5. Reproduction

Source inspection from the Vir repository root; external paths refer to the
checkout named above. These commands establish source observations, not a
runtime failure reproduction:

```sh
rg -n 'func pbkdf2_hash_password|func pbkdf2_verify|salt|iterations' stdlib/vir/crypto/pbkdf2.vri
```

## 6. Evidence

- CONFIRMED: stdlib/vir/crypto/pbkdf2.vri:113 and :126 implement existing PBKDF2 password helpers.
- OBSERVED: helper signatures leave salt generation, storage encoding and work-factor policy to callers.
- NOT_VERIFIED: primitive correctness, constant-time machine code or a usable Argon2id provider.

## 7. Scope

Password storage API and authentication integration. General crypto maturity remains under STLB-ISS-0036.

Public names and signatures not already exported are proposals pending the
implementation design. No language SPEC change is authorized by this issue.

## 8. Impact

Application authors must currently manage salt generation, parameter persistence and upgrades themselves. A storage or policy mismatch can make password verification incompatible or resource-expensive.

## 9. Preliminary Analysis

- CONFIRMED: the source observations and user request described above.
- HYPOTHESIS: A versioned envelope can make parameter upgrades explicit while preserving supported old hashes; algorithm/provider choice needs implementation investigation.
- NOT_VERIFIED: complete implementation feasibility, cross-target runtime
  behavior, performance and production security; no subsystem tests were run
  while opening this issue.

## 10. Acceptance Criteria

- [x] Specify hash, verify and rehash-policy operations, password byte/Unicode semantics and sensitive-buffer ownership (`stdlib/registry/password.md`).
- [x] Generate salts with checked CSPRNG; encode algorithm, version, salt and work parameters in a validated self-describing representation (`$pbkdf2-sha256$...`).
- [x] Evaluate and document Argon2id support; never substitute a placeholder implementation or silently downgrade algorithms (explicitly fails closed).
- [x] Bound attacker-controlled encoded parameters through explicit policy before allocating or deriving keys (bounded $1,000 \le \text{iter} \le 2,000,000$).
- [x] Verify known-answer vectors, malformed hashes, wrong passwords, RNG failure and parameter upgrades; review timing-sensitive comparison (`test_stdlib_password_contract.vri`).
- [x] Provide an InterVir authentication integration example without moving app/session policy into stdlib.
- [x] Link a PLAN and an accepted verification REPORT evaluating every
  criterion before closure; document unsupported targets and remaining work.

## 11. Related Papers

### Issues

See reciprocal `related.issues` metadata; linked papers retain their own scope.

### Plans

- `STLB-PLN-0042`: Password Hashing Helpers Self-Describing Storage Format and Policy Plan.

### Reports

- `STLB-RPT-0042`: Verified Password Hashing Helpers Self-Describing Storage Format Report.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-27 | Opened from the user request with source evidence, explicit scope and measurable acceptance criteria |
| 2026-10-27 | Linked STLB-ISS-0036 |
| 2026-11-03 | Implemented crypto.password with self-describing envelope, fail-closed bounds, and verified across -O0..-O3 |
| 2026-11-03 | Resolved via STLB-PLN-0042 and STLB-RPT-0042 |
| 2026-11-03 | Formally closed after satisfying acceptance audit gates and multi-tier test verification |
| 2026-11-04 | Reopened following independent recheck: password string NUL truncation (abc\0def authenticates as abc) and salt length < 8 bounds gap; repaired via str_byte_len and MIN_SALT_LEN bounds checks, passing password_edges.vri across -O0..-O3 |
| 2026-11-10 | Closed following recheck verification of password edges and contract suite across all optimization tiers under STLB-RPT-0042 (ACCEPTED, READY_FOR_CLOSE). |
