---
id: "STLB-PLN-0045"
type: "PLAN"
domain: "STLB"
title: "JWT claims verification and dynamic buffer implementation plan"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "crypto"
  - "jwt"
  - "auth"
  - "security"
related:
  issues:
    - "STLB-ISS-0054"
  plans: []
  reports:
    - "STLB-RPT-0045"
supersedes: null
superseded_by: null
tags:
  - "crypto"
  - "jwt"
  - "security"
---

# STLB-PLN-0045 — JWT claims verification and dynamic buffer implementation plan

## 1. Objective

Provide an RFC 7519 and RFC 7515 compliant JSON Web Token (JWT) engine for `stdlib/vir/crypto/jwt.vri`. Ensure all setter stubs are implemented with clean camelCase naming, enforce algorithm allowlists, validate standard claims (`exp`, `nbf`, `iss`, `aud`), fail closed on empty secrets or invalid signatures, eliminate hardcoded 4096-byte buffer limits, and deliver comprehensive verification tests.

## 2. Source Issues

- `STLB-ISS-0054`: Standard library crypto JWT module has empty stubs and lacks claims verification.

## 3. Scope

### In Scope
- Full implementation of `JwtClaims` builder setters: `jwtSetSub`, `jwtSetIss`, `jwtSetAud`, `jwtSetExp`, `jwtSetIat`, `jwtSetNbf`, `jwtSetJti`, `jwtAddClaim`.
- Algorithm allowlist enforcement rejecting `none` and unsupported algorithms in `jwtVerify` and `jwtVerifyClaims`.
- Semantic validation of standard claims: mandatory expiration (`exp`), not-before (`nbf`), issuer (`iss`), and audience (`aud`).
- Fail-closed behavior on empty secret or malformed token structures.
- Dynamic buffer management replacing fixed 4096-byte allocations.
- Verification test suite in `tests/crypto/test_jwt_claims.vri`.

### Out of Scope
- Asymmetric RS256/ES256 algorithms (deferred to future hardware-accelerated public key infrastructure).

## 4. Current Architecture

Previously, `stdlib/vir/crypto/jwt.vri` declared empty function stubs for claim setters, validated only HMAC signature equality without parsing JSON claim fields, and allocated static 4096-byte buffers.

## 5. Proposed Architecture

1. **Entity & Builders:**
   - `entity JwtClaims` holds structured fields (`sub`, `iss`, `aud`, `exp`, `iat`, `nbf`, `jti`, and custom key-value pairs).
   - Functions `jwtClaimsNew() -> JwtClaims` and fluent setters `jwtSet*`.
2. **Serialization & Cryptography:**
   - Base64URL encoding/decoding without padding.
   - SHA-256 and HMAC-SHA256 implemented directly in Vir standard library primitives.
3. **Verification Pipeline:**
   - Split token into 3 segments (Header, Payload, Signature).
   - Validate header algorithm (`HS256`).
   - Constant-time verification of HMAC-SHA256 signature over `header.payload`.
   - Parse payload JSON and validate `exp > now`, `nbf <= now`, `iss == expected_iss`, `aud == expected_aud`.

## 6. Design Decisions

- **Clean Code Naming:** Use PascalCase types (`JwtClaims`) and camelCase functions (`jwtEncode`, `jwtVerifyClaims`, `jwtSetSub`).
- **Fail-Closed Principle:** Any parsing defect, missing required claim, expired timestamp, or signature discrepancy immediately returns `false` or failure without propagating partially verified state.

## 7. Implementation Plan

1. Phase 1: Implement `JwtClaims` struct and builder methods.
2. Phase 2: Implement Base64URL and JSON serialization helpers.
3. Phase 3: Implement `jwtEncode`, `jwtVerify`, and `jwtVerifyClaims`.
4. Phase 4: Author `tests/crypto/test_jwt_claims.vri` covering valid tokens, expired tokens, forged signatures, and empty secrets.

## 8. Compatibility

Maintains backward-compatible module identity `crypto.jwt` mapped in `stdlib/stdlib.vri`.

## 9. Migration

Applications using legacy stubs migrate to the canonical camelCase functions `jwtClaimsNew`, `jwtSetSub`, `jwtEncode`, and `jwtVerifyClaims`.

## 10. Validation Plan

Run `tests/crypto/test_jwt_claims.vri` with `./bin/virc` across optimization levels to confirm all claims checks, expiration enforcement, and signature tamper rejections pass.

## 11. Risks

- Timing side-channels: mitigated by using constant-time signature comparison.
- Timestamp clock skew: documented default zero-tolerance skew with optional epoch parameter.

## 12. Rollback Strategy

Source revisions are managed in git; module mappings remain stable.

## 13. Exit Criteria

- All 7 acceptance criteria of `STLB-ISS-0054` satisfied.
- `tests/crypto/test_jwt_claims.vri` passes cleanly.
- Code conforms to Vir clean code standards.

## 14. Related Papers

- `STLB-ISS-0054` (Source Issue)
- `STLB-RPT-0045` (Verification Report)

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Authored and completed implementation plan for JWT claims verification and dynamic buffers |
