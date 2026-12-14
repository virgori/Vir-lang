# Standard-Library Security Classification & Fail-Closed Policy

This document defines the enforceable security-tier classification, threat
models, secret-handling requirements, and maturity promotion gates referenced
by `stdlib/conformance/modules.tsv`, `stdlib/registry/SCHEMA.md`, and the
native verifier `bin/vir-stdlib-check` (`STLB-ISS-0036`, `STLB-PLN-0005`).

## 1. Security Tiers

| Tier | Meaning | `stable` Allowed? | Promotion Requirements |
|---|---|---|---|
| `none` | Pure computation / data structures with no cryptographic, network, OS-credential, or raw-memory trust boundary | Yes (when compile + contract tests pass) | Compile clean + mapped `required_tests` pass |
| `sensitive` | Cryptography, TLS/X.509, OAuth2/PKCE, session/cookie, password hashing, untrusted protocol/URL/SQL/upload parsers, OS/process/env/fs boundaries | **No — blocked by `bin/vir-stdlib-check`** | Threat model + fail-closed defaults + negative & KAT suites + secret-handling/zeroization check + accepted security verification REPORT promoting tier to `reviewed` |
| `unsafe` | Raw memory allocators (`alloc`, `rt.alloc`, `mem.arena`), raw syscalls (`syscall`, `rt.syscall`), untyped dynamic FFI (`ffi`), raw GPU bindings | **No — blocked by `bin/vir-stdlib-check`** | Explicit unsafe boundary documentation + memory/borrow negative tests + concurrency contract (`STLB-SPC-0002`) + accepted security verification REPORT |
| `reviewed` | Previously `sensitive` or `unsafe` surface that passed all required gates and an accepted security verification REPORT | Yes (subject to target coverage & ongoing regression gates) | Maintain all negative/KAT/FFI/constant-time regression gates on every release |

## 2. Named Threat Models & Enforced Controls

### 2.1 TLS & X.509 (`tls`, `tls.cert`, `tls.policy`, `crypto.x509`)
- **Threats:** MITM via disabled certificate validation, hostname/SAN spoofing,
  wildcard over-matching (`*.com`, multi-label wildcards, CN fallback when SANs
  are present), protocol downgrade below TLS 1.2, silent fallback to cleartext
  TCP when no native TLS backend is linked.
- **Enforced controls:**
  - `tls_config_client` enables `verify_peer = true`, `require_hostname = true`,
    `min_version = 0x0303` (TLS 1.2), checks return codes of
    `native_tls_ctx_set_min_version` and `native_tls_ctx_set_verify`, and frees
    the context fail-closed on any rejection.
  - Missing `native_tls_*` symbols fail closed at dynamic link/load time
    (`SEC-TLS-MISSING-BACKEND`) and never downgrade to cleartext.
  - Pure-Vir `crypto.x509.x509_validate` always returns `valid = false` until
    full cryptographic DER signature, validity-window, and CA path verification
    is implemented and reviewed (`SEC-004`).
  - `x509_matches_hostname` enforces RFC 6125 leftmost single-label wildcards
    with at least 3 labels and prohibits CN fallback when SAN DNS names exist.

### 2.2 Web Sessions & Cookies (`web.session`)
- **Threats:** Predictable session IDs, session fixation across privilege
  transitions, expired-session reuse, CRLF HTTP response splitting, attribute
  injection (`; Domain=...`), `SameSite=None` over cleartext HTTP.
- **Enforced controls:**
  - `generate_session_id` draws 128 bits (16 bytes -> `sid_` + 32 hex chars)
    directly from `crypto.rng.fillBytes`, propagates RNG failures via
    `Result.Failure`, and zeroizes scratch entropy via
    `crypto.subtle.zeroizeBytes`.
  - `store_rotate` mints a fresh CSPRNG ID and immediately invalidates the old
    ID (`SEC-001`).
  - `cookie_to_header_checked` and `parse_cookies_checked` fail closed on CR/LF,
    NUL, control bytes, `;`, `=`, invalid `SameSite`, and `SameSite=None`
    without `Secure`.

### 2.3 OAuth 2.0 & RFC 7636 PKCE (`auth`)
- **Threats:** Silent continuation after entropy failure, weak/short PKCE
  verifiers, query/form delimiter injection (`&`, `=`, `#`, `%`, CRLF),
  unauthenticated client-credentials requests, HTTP header injection via
  `Authorization: Bearer`.
- **Enforced controls:**
  - `oauth2_pkce_generate` draws 256 bits from `crypto.rng.fillBytes`,
    propagates `Result.Failure`, zeroizes raw entropy and SHA-256 digest
    buffers, and computes exact RFC 7636 S256 challenges (`SEC-002`).
  - All query and `application/x-www-form-urlencoded` values pass through RFC
    3986 `encode.url_encode`.
  - `oauth2_build_client_credentials_body` fails closed on empty
    `client_secret`; `oauth2_bearer_header` rejects empty/whitespace/CRLF
    tokens.

### 2.4 Symmetric Cryptography & Subtle Helpers (`crypto.aes`, `crypto.subtle`, `crypto.rng`, `crypto.hash`)
- **Threats:** Unauthenticated ECB/CTR ciphertext tampering, plaintext leakage
  on failed authentication, timing side channels on tag verification, stale
  key/secret material left in heap buffers.
- **Enforced controls:**
  - Public encryption API is authenticated AES-128/256-GCM (`aes_gcm_encrypt`,
    `aes_gcm_decrypt`) verified against NIST FIPS 197 and NIST SP 800-38D
    known-answer vectors (`SEC-003`).
  - `aes_gcm_decrypt` verifies tags with `crypto.subtle.constantTimeEqualPtr`
    and zeroizes `outPlaintext` via `volatile_write8`-backed
    `crypto.subtle.zeroizeBytes` on any authentication mismatch.
  - Raw unauthenticated AES block encryption is isolated behind the explicit
    `unsafe_aes_encrypt_block` symbol; ECB convenience APIs are removed.
  - Software pure-Vir AES remains `security_tier=sensitive` /
    `maturity=experimental` because pure-Vir execution has not yet undergone
    multi-target constant-time codegen audit.

### 2.5 Secret Ownership, Zeroization & Allocator Concurrency (`STLB-SPC-0002`)
- **Secret ownership:** Secret-bearing entities (`Cookie`, `Session`, `AesKey`,
  `OAuth2Token`, `PkceChallenge`) follow Vir linear move ownership; use-after-move
  is statically rejected with `[E5001]` (`SEC-005`). Callers must invoke
  explicit cleanup (`aes_key_free`, `aes_gcm_result_free`, `store_free`,
  `zeroizeBytes`) before releasing heap buffers.
- **Allocator concurrency (`STLB-SPC-0002`):** The global TLSF heap in
  `stdlib/vir/rt/alloc.vri` is explicitly **not thread-safe**
  (`HEAP_THREAD_SAFE == false`, `heap_is_thread_safe() == false`, asserted in
  `SEC-004`). Concurrent threads must either allocate solely inside
  thread-local `arena:` blocks or guard `heap_alloc`/`heap_free` with an
  external OS mutex until Phase 3 lock-free allocation lands.
