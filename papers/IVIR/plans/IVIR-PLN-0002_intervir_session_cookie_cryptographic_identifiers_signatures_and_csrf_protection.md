---
id: "IVIR-PLN-0002"
type: "PLAN"
domain: "IVIR"
title: "InterVir session cookie cryptographic identifiers signatures and CSRF protection plan"
status: "COMPLETED"
created: "2026-11-03"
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
    - "IVIR-ISS-0002"
  plans: []
  reports:
    - "IVIR-RPT-0002"
supersedes: null
superseded_by: null
tags:
  - "web-framework"
  - "user-request"
  - "session"
  - "csrf"
---

# IVIR-PLN-0002 — InterVir session cookie cryptographic identifiers signatures and CSRF protection plan

## 1. Objective

Harden the InterVir session and signed-cookie paths with cryptographic CSPRNG randomness, replace ad-hoc FNV-1a cookie signatures with standard RFC 2104 HMAC-SHA256 and constant-time verification, enforce session rotation and anti-fixation protection, and implement OWASP-compliant CSRF protection for cookie-authenticated requests.

## 2. Source Issues

- `IVIR-ISS-0002`: InterVir session cookie authentication needs cryptographic identifiers signatures and CSRF protection.

## 3. Scope

### In Scope

- Cryptographic engine in `core/crypto.vri` providing checked `/dev/urandom` CSPRNG, FIPS 180-4 SHA-256, RFC 2104 HMAC-SHA256, and constant-time equality comparisons.
- Session identifier hardening in `session/session.vri` using CSPRNG with fail-closed error propagation and preserved anti-fixation rotation (`session_regenerate_id`).
- Signed cookie hardening in `http/cookie.vri` using HMAC-SHA256 (`.<val>.s_<64hex>`), constant-time verification, secret key rotation support (`cookie_verify_signed_with_rotation`), and rejection of legacy 8-hex FNV signatures.
- CSRF protection engine in `middleware/csrf.vri` with session-bound HMAC-SHA256 tokens, safe method exemption (`GET`, `HEAD`, `OPTIONS`), and unsafe method enforcement (`POST`, `PUT`, `DELETE`, `PATCH`).
- Comprehensive regression test suites in `tests/unit/test_session.vri`, `tests/unit/test_http_cookie.vri`, and `tests/unit/test_middleware_csrf.vri`.
- Multi-tier optimization verification (`-O0`, `-O1`, `-O2`, `-O3`).

### Out of Scope

- Remote distributed session backends (such as Redis cluster adapter).
- Non-cookie authentication protocols (Bearer JWT is governed separately by `auth/jwt.vri`).

## 4. Current Architecture

Previously, `session/session.vri` derived session IDs through arithmetic mixing of sequential integers (`seq + 987654321`), which lacked unpredictable entropy. `http/cookie.vri` implemented signed cookies using 32-bit FNV-1a truncated to 8 hex characters, making signatures vulnerable to forgery and timing attacks. Furthermore, no CSRF validation middleware was present to defend unsafe cookie-authenticated state changes.

## 5. Proposed Architecture

1. **Cryptographic Core (`core/crypto.vri`)**:
   - `crypto_random_bytes(buf, len)`: Reads from `/dev/urandom` using direct POSIX syscalls (`sys_open_raw`, `sys_read`, `sys_close`), returning 1 on success or 0 on entropy failure (fail-closed).
   - `crypto_random_hex(dst, num_bytes)`: Formats random bytes as lowercase hex.
   - `crypto_sha256(data, data_len, out_hash)`: Standard FIPS 180-4 implementation.
   - `crypto_hmac_sha256_hex(key, key_len, data, data_len, out_hex)`: Full 256-bit HMAC digest emitted as 64 hex characters.
   - `crypto_constant_time_eq(a, b, len)`: Bitwise XOR difference accumulator preventing timing side-channels.
2. **Session Engine (`session/session.vri`)**:
   - `sess_generate_crypto_id(dst, max_len)`: Generates `"sess_" + 32 random hex chars` (128 bits entropy).
   - `session_create`: Generates cryptographic ID, records user attributes, and sets TTL.
   - `session_regenerate_id`: Issues fresh cryptographic ID, transfers session attributes, and invalidates previous ID for anti-fixation defense.
3. **Signed Cookie Engine (`http/cookie.vri`)**:
   - `cookie_sign`: Emits `<val>.s_<64hex>` HMAC-SHA256 tag.
   - `cookie_verify_signed`: Parses `.s_` delimiter, enforces 64-hex tag length, computes expected tag, and compares via `crypto_constant_time_eq`. Rejects legacy 8-hex FNV signatures.
   - `cookie_verify_signed_with_rotation`: Validates against primary secret; falls back to secondary secret during rotation windows.
4. **CSRF Protection Middleware (`middleware/csrf.vri`)**:
   - `csrf_generate_token(session_id, secret, out_buf, max_len)`: HMAC-SHA256 token binding session ID to application secret.
   - `csrf_verify_token(token, session_id, secret)`: Constant-time token match.
   - `csrf_validate_request(method, submitted_token, session_id, secret)`: Grants pass for `GET`, `HEAD`, `OPTIONS`; enforces valid token for `POST`, `PUT`, `DELETE`, `PATCH`.

## 6. Design Decisions

### Decision 1: Direct Kernel Entropy via `/dev/urandom`

- **Decision**: Read random bytes from `/dev/urandom` with fail-closed error handling.
- **Rationale**: Provides high-entropy cryptographic randomness without external runtime dependencies.
- **Alternatives considered**: User-space PRNG seeds. Rejected due to vulnerability to predictability attacks.

### Decision 2: Standard RFC 2104 HMAC-SHA256 Tag

- **Decision**: Use full 64-character hex HMAC-SHA256 tags for signed cookies and CSRF tokens.
- **Rationale**: Eliminates the 32-bit collision and forgery vulnerabilities of FNV-1a.
- **Alternatives considered**: Retaining 8-hex truncated signatures. Rejected as fundamentally insecure.

### Decision 3: Constant-Time String Verification

- **Decision**: Verify all signatures and CSRF tokens using `crypto_constant_time_eq`.
- **Rationale**: Mitigates timing side-channel attacks by accumulating differences across all bytes.

## 7. Implementation Plan

### Phase 1 — Cryptographic Engine Implementation

- Implement `core/crypto.vri` with CSPRNG, SHA-256, HMAC-SHA256, and constant-time equality.

### Phase 2 — Session Engine Hardening

- Update `session/session.vri` to use CSPRNG session IDs, fail-closed entropy verification, and anti-fixation regeneration.

### Phase 3 — Cookie Signing & Key Rotation

- Upgrade `http/cookie.vri` to HMAC-SHA256 signatures, constant-time verification, and rotation support.

### Phase 4 — CSRF Middleware Implementation

- Implement `middleware/csrf.vri` supporting session binding, safe method exemption, and request validation.

### Phase 5 — Comprehensive Test Matrix

- Verify `test_session.vri`, `test_http_cookie.vri`, and `test_middleware_csrf.vri` across `-O0`, `-O1`, `-O2`, and `-O3`.

## 8. Compatibility

- **Session API**: Fully backward-compatible function signatures.
- **Signed Cookies**: Breaking format upgrade (`.s_<8hex>` → `.s_<64hex>`). Legacy FNV signatures are rejected by default. Applications transition smoothly by re-authenticating or deploying during secret rotation windows.

## 9. Migration

Applications using signed cookies must configure secrets with sufficient entropy (minimum 32 bytes recommended). During key updates, supply previous secret to `cookie_verify_signed_with_rotation`.

## 10. Validation Plan

- Execute unit tests verifying cryptographic session uniqueness, TTL expiration, logout destruction, and anti-fixation regeneration.
- Execute unit tests verifying cookie signature generation, tamper detection, wrong secret rejection, key rotation, and legacy signature rejection.
- Execute unit tests verifying CSRF token generation, safe method exemption, unsafe method enforcement, and token mismatch rejection.
- Run all tests across `-O0`, `-O1`, `-O2`, and `-O3`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| OS entropy starvation | Low | Medium | Direct kernel `/dev/urandom` never blocks on modern POSIX kernels; fail-closed check prevents silent failure |
| Cookie payload size increase | Low | Low | Signature adds 67 bytes, well within 4096-byte browser cookie limit |

## 12. Rollback Strategy

Revert changes in `core/crypto.vri`, `session/session.vri`, `http/cookie.vri`, and `middleware/csrf.vri` via git restore.

## 13. Exit Criteria

- [x] Cryptographic randomness implemented for session IDs with fail-closed error handling.
- [x] HMAC-SHA256 signed cookies implemented with constant-time verification and key rotation.
- [x] Session TTL, logout invalidation, and anti-fixation regeneration verified.
- [x] CSRF protection engine implemented with safe method exemption and session binding.
- [x] All unit tests passing across `-O0`, `-O1`, `-O2`, `-O3`.
- [x] Completion report `IVIR-RPT-0002` authored and `IVIR-ISS-0002` resolved.

## 14. Related Papers

- `IVIR-ISS-0002`: InterVir session cookie authentication needs cryptographic identifiers signatures and CSRF protection.
- `IVIR-RPT-0002`: InterVir session cookie cryptographic identifiers signatures and CSRF protection report.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Initial plan and completed implementation for IVIR-ISS-0002 |
| 2026-11-03 | Linked IVIR-RPT-0002 |
