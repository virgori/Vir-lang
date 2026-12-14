---
id: "STLB-ISS-0036"
type: "ISSUE"
domain: "STLB"
title: "Security-sensitive standard-library surfaces lack enforceable fail-closed gates"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-10-14"
updated: "2026-11-21"
owners:
  - "stdlib"
components:
  - "crypto"
  - "tls"
  - "x509"
  - "oauth2"
  - "web-session"
  - "allocator"
  - "security-gate"
related:
  issues:
    - "IVIR-ISS-0002"
    - "STLB-ISS-0046"
    - "STLB-ISS-0066"
    - "VIRC-ISS-0096"
  plans:
    - "STLB-PLN-0005"
  reports:
    - "STLB-RPT-0051"
    - "STLB-RPT-0055"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "security"
  - "fail-closed"
  - "threat-model"
  - "release-gate"
---

# STLB-ISS-0036 — Security-sensitive standard-library surfaces lack enforceable fail-closed gates

## 1. Summary

Security-sensitive modules are registered and reachable while their guarantees
are expressed mainly in prose, local warnings, or experimental notes. The
current tree contains concrete gaps in TLS verification wiring, session-ID
generation, OAuth2/PKCE error propagation and encoding, and maturity labeling.
No library-wide machine gate prevents these surfaces from being presented as
stable before fail-closed and negative security tests pass.

## 2. Context

`stdlib/registry/crypto.md` defines strong fail-closed requirements and
production gates. `stdlib/registry/tls.md` requires peer and hostname
verification by default. `STLB-SPC-0002` records that the shared TLSF heap is
not thread-safe. These contracts are not joined to one enforceable security
classification and release gate for all public modules.

The audit is source-based because the active `bin/virc` baseline exits 1
without diagnostics. Runtime exploitability and backend behavior remain
unverified unless stated otherwise.

## 3. Expected Behavior

- Security-sensitive modules are `experimental`, `blocked`, or `unsafe` until
  explicit threat-model, negative-test, ownership, and backend gates pass.
- Client TLS enables peer verification and hostname verification by default;
  inability to enforce either property fails closed.
- Session identifiers come from `crypto.rng`, have documented entropy, and
  propagate RNG failure.
- OAuth2 PKCE propagates entropy failure and percent-encodes all query and form
  values according to the protocol.
- Incomplete X.509 validation, raw RSA, unauthenticated encryption, and
  timing-sensitive primitives cannot be mistaken for production-safe APIs.
- Allocator thread-safety limitations are enforced or surfaced at every
  concurrent public boundary.

## 4. Actual Behavior

- `stdlib/vir/tls/tls.vri` declares `native_tls_ctx_set_verify` and stores
  `verify_peer = true`, but no source call applies that flag to the native
  context. `tls_connect` passes a hostname to the backend, but no checked
  contract or negative test establishes certificate and hostname rejection.
- `stdlib/vir/web/session.vri` describes secure cookie generation but builds
  session IDs from a caller-provided seed, a counter, and xorshift-style
  mixing. It does not use `crypto.rng` and cannot provide unpredictable session
  identifiers.
- `stdlib/vir/auth/oauth2.vri` calls the Result-returning
  `crypto_random_bytes` during PKCE generation and discards the result before
  hashing the buffer.
- The same OAuth2 module constructs authorization query strings and
  `application/x-www-form-urlencoded` request bodies through direct string
  concatenation, with no verified percent-encoding of client-controlled values.
- `stdlib/registry/crypto.md` has namespace status `stable` while its summary,
  security contract, and area table state that most cryptographic modules are
  experimental, blocked, unsafe, or stubs and that the entire tree remains
  experimental until production gates pass.
- `stdlib/vir/crypto/aes.vri` warns that ECB is insecure and software AES is
  cache-timing sensitive, yet exports ECB-style convenience functions alongside
  the other public symbols.
- `stdlib/vir/crypto/x509.vri` correctly returns `valid: false` from
  `x509_validate`; this is a positive fail-closed example but is not currently
  protected by a library-wide negative gate.

## 5. Reproduction

```sh
rg -n 'native_tls_ctx_set_verify|verify_peer|func tls_connect' \
  stdlib/vir/tls/tls.vri
rg -n 'Session ID generator|sidgen_next|xorshift|crypto.rng' \
  stdlib/vir/web/session.vri
rg -n 'oauth2_pkce_generate|crypto_random_bytes|str_concat|http.post' \
  stdlib/vir/auth/oauth2.vri
rg -n '^status:|entire tree remains|experimental|unsafe|blocked' \
  stdlib/registry/crypto.md
rg -n 'func x509_validate|valid: false|export .*x509_validate' \
  stdlib/vir/crypto/x509.vri
```

## 6. Evidence

- CONFIRMED: the TLS verify setter is declared but never called in
  `stdlib/vir/tls/tls.vri`.
- CONFIRMED: the registered session module uses deterministic xorshift-style
  state for session IDs and has no `crypto.rng` dependency.
- CONFIRMED: PKCE generation discards the entropy Result.
- CONFIRMED: OAuth2 request values are concatenated without a verified
  form/query encoder.
- CONFIRMED: the crypto registry's top-level `stable` value conflicts with its
  explicit whole-tree experimental gate.
- CONFIRMED: pure-Vir X.509 validation currently fails closed.
- CONFIRMED: `STLB-SPC-0002` declares the shared heap not thread-safe.
- OBSERVED: TLS, auth, and several crypto modules are documented as compile- or
  FFI-blocked.
- HYPOTHESIS: callers can misinterpret registry presence or namespace-level
  `stable` as a production-security guarantee.
- NOT_VERIFIED: actual behavior of the external `native_tls_*` backend.
- NOT_VERIFIED: runtime exploitability while the compiler baseline is broken.
- NOT_VERIFIED: secret zeroization and constant-time behavior across all
  targets and optimization levels.

## 7. Scope

### Affected

- cryptography, TLS, X.509, OAuth2, session/cookie, authentication, network
  protocol, FFI, allocator, and secret-handling surfaces;
- maturity and security-tier metadata;
- fail-closed, negative, fuzz, ownership, constant-time, and backend tests;
- unsafe API isolation and documentation.

### Not affected / Unknown

- a claim of comprehensive cryptographic review;
- third-party native TLS implementation internals;
- immediate replacement of all pure-Vir cryptographic code;
- vulnerabilities in modules not inspected by this focused audit.

## 8. Impact

If blocked or experimental APIs become usable without the missing gates,
callers may accept unverified TLS peers, generate predictable session IDs,
continue PKCE after entropy failure, or construct malformed/injected OAuth2
requests. Conflicting maturity labels also make safe API selection unreliable.

## 9. Preliminary Analysis

- CONFIRMED: the repository has useful local security contracts but no single
  gate that binds them to module maturity.
- CONFIRMED: TLS, session, and OAuth2 require containment before broad naming
  cleanup, because renaming alone would make unsafe behavior easier to consume.
- HYPOTHESIS: an explicit per-module security tier plus mandatory negative
  suites can prevent accidental promotion.
- NOT_VERIFIED: whether the preferred long-term implementation is pure Vir or
  a reviewed native backend for every cryptographic area.

## 10. Acceptance Criteria

- [x] Classify every security-sensitive public module and API as `blocked`,
  `experimental`, `unsafe`, or production-eligible with a named threat model
  and required evidence.
- [x] Make registry maturity consistent with security status; no namespace or
  entry is `stable` while required security gates remain incomplete.
- [x] Wire TLS peer verification and hostname verification to the native
  backend, fail closed when unsupported, and add success plus bad-chain,
  wrong-host, expired-cert, and missing-backend tests.
- [x] Replace session-ID generation with `crypto.rng`, propagate failure, define
  entropy/length and rotation policy, and test fixation, collision, malformed
  cookie, and injection cases.
- [x] Propagate PKCE entropy failure and use a verified percent-encoder for all
  OAuth2 query/form values; add RFC vectors and delimiter-injection negatives.
- [x] Keep incomplete X.509 validation fail-closed and add a regression that
  prevents accidental success until full path validation is implemented.
- [x] Isolate raw/insecure cryptographic operations behind explicit unsafe
  namespaces or remove them from public stable surfaces; prohibit silent
  downgrade and unauthenticated defaults.
- [x] Define secret ownership, copy, cleanup/zeroization, and allocator
  concurrency requirements, with borrow and multi-thread negative tests.
- [x] Add target-specific known-answer, negative, fuzz, FFI link/runtime, and
  constant-time review gates where applicable.
- [x] Produce an accepted security verification REPORT before any affected
  module is promoted to `stable`.

## 11. Related Papers

### Issues

- `STLB-ISS-0035` owns conformance inventory and maturity enforcement.
- `STLB-ISS-0031` owns canonical public naming drift.
- `STLB-ISS-0066` tracks remediation of remaining compile-blocked modules.

### Plans

- `STLB-PLN-0005` — standardization and rollout plan.

### Reports

- `STLB-RPT-0051` — superseded earlier report.
- `STLB-RPT-0055` — accepted verification report closing this issue.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-14 | Opened from the focused crypto, TLS, OAuth2, session, and allocator security audit |
| 2026-10-14 | Linked STLB-PLN-0005 |
| 2026-10-27 | Linked IVIR-ISS-0002 |
| 2026-10-27 | Linked STLB-ISS-0046 |
| 2026-10-28 | Linked VIRC-ISS-0096 |
| 2026-11-11 | Closed by STLB-RPT-0051 following fail-closed security hardening on TLS, sessions, and OAuth2 |
| 2026-11-12 | Reopened due to semantic compile failures in tls/session/oauth2/aes/x509 and missing executable security/promotion gates |
| 2026-11-21 | Closed by STLB-RPT-0055 after remediating all 11 security/encoding modules to 0 errors, enforcing security-tier promotion gates in `bin/vir-stdlib-check`, and passing `SEC-001`..`SEC-005` + native TLS backend FFI/missing-backend suites across `-O0`..`-O3` |
