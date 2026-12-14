---
id: "STLB-ISS-0054"
type: "ISSUE"
domain: "STLB"
title: "Standard library crypto JWT module has empty stubs and lacks claims verification"
status: "CLOSED"
severity: "S3"
priority: "P1"
created: "2026-10-28"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "crypto"
  - "jwt"
  - "auth"
  - "security"
related:
  issues: []
  plans:
    - "STLB-PLN-0045"
  reports:
    - "STLB-RPT-0045"
supersedes: null
superseded_by: null
tags:
  - "crypto"
  - "jwt"
  - "security"
---

# STLB-ISS-0054 — Standard library crypto JWT module has empty stubs and lacks claims verification

## 1. Summary

The standard library JSON Web Token module (`stdlib/vir/crypto/jwt.vri`) is incomplete: it retains unimplemented setter stubs, lacks algorithm allowlist enforcement, does not validate standard claims (`exp`, `nbf`, `iss`, `aud`), and limits tokens to a hardcoded 4096-byte fixed buffer.

## 2. Context

RFC 7519 (JSON Web Token) and RFC 7515 (JSON Web Signature) require cryptographic verification of the header algorithm and semantic validation of payload claims (such as expiration, issuer, audience, and not-before). In auditing `quizzman-personal`, the existing `stdlib/vir/crypto/jwt.vri` was found insufficient for production authentication, requiring project-level reimplementation.

## 3. Expected Behavior

A production-grade `vir.crypto.jwt` module should:
- Implement complete claims building and mutation methods.
- Enforce strict algorithm allowlists (rejecting `alg: none` and unrecognized algorithms).
- Provide fail-closed claims verification: validate that `exp` is present and unexpired, `nbf` is not in the future, and `iss`/`aud` match expected targets.
- Fail closed when supplied with an empty secret or key.
- Dynamically allocate and decode token segments without fixed 4096-byte buffer limits.

## 4. Actual Behavior

In `stdlib/vir/crypto/jwt.vri`:
- Lines 149-155 declare functions without bodies:
  ```vir
  func jwt_set_sub(c: JwtClaims, v: string):
  func jwt_set_iss(c: JwtClaims, v: string):
  func jwt_set_aud(c: JwtClaims, v: string):
  func jwt_set_exp(c: JwtClaims, v: int):
  func jwt_set_iat(c: JwtClaims, v: int):
  func jwt_set_nbf(c: JwtClaims, v: int):
  func jwt_set_jti(c: JwtClaims, v: string):
  ```
- `jwt_verify` only verifies that the signature bytes match `expected_sig`; it does not parse or validate `exp`, `nbf`, `iss`, or `aud`.
- `jwt_decode_payload` returns a raw unvalidated string.
- A fixed `var input_bytes: [int; 4096]` truncates or fails on tokens exceeding 4 KB.

## 5. Reproduction

Inspect `stdlib/vir/crypto/jwt.vri` and attempt to set claims via `jwt_set_sub(claims, "usr_1")` or verify an expired token using `jwt_verify(expired_token, secret, sec_len)`. The expired token returns `true` because expiration is never checked.

## 6. Evidence

- `stdlib/vir/crypto/jwt.vri:149-155` (empty stubs).
- `stdlib/vir/crypto/jwt.vri:279-289` (4096-byte bound).
- `stdlib/vir/crypto/jwt.vri:305-357` (`jwt_verify` omits claim checks).

## 7. Scope

### Affected
- `stdlib/vir/crypto/jwt.vri`
- All applications importing `crypto.jwt`

### Not affected
- Low-level HMAC-SHA256 (`crypto.crypto`, `crypto.hmac`)

## 8. Impact

Applications relying on `crypto.jwt` are exposed to token spoofing, acceptance of expired/future tokens, and algorithm confusion attacks unless they write proprietary JWT parsers.

## 9. Preliminary Analysis

- CONFIRMED: Setter stubs have no implementation.
- CONFIRMED: Claim semantics are entirely unverified in `jwt_verify`.
- HYPOTHESIS: Upgrading `crypto.jwt` to use length-prefixed strings and integrating standard JSON claim validation will bring the module to full RFC 7519 conformance.

## 10. Acceptance Criteria

- [x] Implement or remove unimplemented stubs in `vir/crypto/jwt.vri`.
- [x] Enforce algorithm allowlist check in verification.
- [x] Implement `exp` (mandatory expiration), `nbf` (not-before), and `iss`/`aud` validation.
- [x] Fail closed when secret is empty or invalid.
- [x] Remove 4096-byte fixed buffer restriction in favor of dynamic buffers.
- [x] Provide unit test coverage demonstrating rejection of expired, forged, and malformed tokens.
- [x] Strictly conform to Vir Clean Code: PascalCase types, camelCase functions, methods, and parameters.

## 11. Related Papers

### Issues
- `STLB-ISS-0036`
- `STLB-ISS-0040`

### Plans
- `STLB-PLN-0045`

### Reports
- `STLB-RPT-0045`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-28 | Initial issue for crypto JWT module. |
| 2026-10-28 | Implemented RFC 7519 / RFC 7515 HS256 engine with full claims validation and clean camelCase API. Verified with unit tests. Marked RESOLVED. |
| 2026-11-03 | Linked STLB-PLN-0045 and STLB-RPT-0045 |
| 2026-11-03 | Formally closed after verification in STLB-RPT-0045 |
