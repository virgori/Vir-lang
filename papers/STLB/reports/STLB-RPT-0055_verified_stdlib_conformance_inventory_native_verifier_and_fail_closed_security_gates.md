---
id: "STLB-RPT-0055"
type: "REPORT"
domain: "STLB"
title: "Verified standard-library conformance inventory native verifier and fail-closed security gates"
status: "ACCEPTED"
created: "2026-11-21"
updated: "2026-11-21"
owners:
  - "stdlib"
components:
  - "module-registry"
  - "api-registry"
  - "conformance"
  - "maturity"
  - "crypto"
  - "tls"
  - "x509"
  - "oauth2"
  - "web-session"
  - "allocator"
  - "security-gate"
  - "verification"
related:
  issues:
    - "STLB-ISS-0035"
    - "STLB-ISS-0036"
    - "STLB-ISS-0066"
  plans:
    - "STLB-PLN-0005"
  reports: []
supersedes: "STLB-RPT-0051"
superseded_by: null
tags:
  - "stdlib"
  - "conformance"
  - "security"
  - "fail-closed"
  - "native-verification"
  - "release-gate"
---

# STLB-RPT-0055 — Verified standard-library conformance inventory native verifier and fail-closed security gates

## 1. Executive Summary

This report supersedes `STLB-RPT-0051` and provides end-to-end empirical
verification closing reopened P1 issues **`STLB-ISS-0035`** (conformance
coverage and maturity claims) and **`STLB-ISS-0036`** (security-sensitive
fail-closed gates) under **`STLB-PLN-0005`** on `bin/virc 2026.2.38`
(`SHA-256: cae529776d041a6ee2d4bc4950f25ae9033b8a2e00631509859ae65661141a35`,
unchanged — zero compiler edits required):

1. **Complete machine-readable conformance inventory (`stdlib/conformance/`):**
   - `stdlib/conformance/modules.tsv` classifies **all 394 active Module IDs**
     in `stdlib/stdlib.vri` across `source_path`, `role`, `facade`, `maturity`,
     `compatibility`, `security_tier`, `required_tests`, and `tracking_issue`
     (`20 stable`, `123 draft`, `13 experimental`, `238 blocked`; `313 none`,
     `73 sensitive`, `8 unsafe`).
   - `stdlib/conformance/aliases.tsv` documents all **4** intentional
     physical-target aliases (`rt/alloc.vri`, `rt/syscall.vri`,
     `rt/string_rt.vri`, `image/canvas.vri`).
   - `stdlib/conformance/unmapped.tsv` classifies all **129** `.vri` files under
     `stdlib/vir/` outside `stdlib/stdlib.vri` (`compiler_internal`, `test_only`,
     `internal_helper`, `legacy_retired`), accounting for 100% of all 519 `.vri`
     files on disk.
   - `stdlib/conformance/security_policy.md` establishes named threat models,
     security-tier promotion gates, secret ownership/zeroization rules, and
     `STLB-SPC-0002` allocator concurrency boundaries.
2. **Native, registry-derived verifier (`tools/vir-stdlib-check/` -> `bin/vir-stdlib-check`):**
   - Pure-syscall native Vir tool with mandatory `module.list` and growable
     dynamic tables (`PtrList`, zero fixed module-count ceilings — verified on
     620 synthetic Module IDs).
   - `--validate-inventory` join-validates `stdlib/stdlib.vri`,
     `stdlib/conformance/{modules,aliases,unmapped}.tsv`, and all 62
     `stdlib/registry/*.md` documents, enforcing that `sensitive`/`unsafe`
     modules and compile-blocked modules can NEVER claim `stable`.
   - `--smoke` runs a **separate compiler baseline control check** (`--version`,
     positive `--check`, negative `E2001` diagnostic — exiting with dedicated
     code `2` on baseline failure) before exercising all compile-eligible active
     modules and reporting explicit `PASS` (156) / `FAIL` (0) / `BLOCKED` (238) /
     `NOT_EXERCISED` (0) / `TOTAL` (394) outcomes in `tests/test_stdlib_modules.sh`.
3. **Honest registry reconciliation & follow-up tracking:**
   - Updated `stdlib/registry/SCHEMA.md` to codify `draft | stable | deprecated`
     and enforceable inventory/security promotion gates.
   - Registered `crypto.password`, `data.validator`, and `tls.policy` in
     `stdlib/stdlib.vri` and reconciled stale `source:` names in `char.md`,
     `multipart.md`, `socket.md`, `url.md`, and `tls.md`.
   - Honestly downgraded 13 compile-blocked facades (`cors`, `csv`, `deque`,
     `env`, `fmt`, `fs`, `io`, `map`, `net`, `path`, `process`, `set`, `sqlite`)
     plus security-sensitive/unsafe/draft-dependent facades (`ffi`, `password`,
     `http`, `postgres`, `router`, `multipart`, `socket`, `url`, `char`, `parse`)
     from `stable` to `draft`.
   - Filed follow-up **`STLB-ISS-0066`** (`OPEN`, S2/P2) to track the 238
     empirically compile-blocked stdlib modules; triaged existing audio parity
     issues (`STLB-ISS-0061`, `STLB-ISS-0062`, `STLB-ISS-0063`) as `OPEN`
     without hiding them.
4. **Hardened security modules & executable fail-closed test suites (`STLB-ISS-0036`):**
   - Remediated all 11 security/encoding sources (`crypto.subtle`, `crypto.rng`,
     `crypto.hash`, `encode`, `crypto.x509`, `web.session`, `tls.policy`, `tls`,
     `tls.cert`, `auth`, `crypto.aes`) — all 11/11 pass `./bin/virc <file> --check -q`
     with `0 errors`.
   - Fixed a critical bitwise operator defect (`&`/`or` -> `bit_and`/`bit_or`)
     in `stdlib/vir/encode/encode.vri` and a `vec_push` return-overwrite bug in
     `stdlib/vir/crypto/x509.vri` discovered during runtime execution.
   - Verified `SEC-001`..`SEC-005` via `bin/vir-test` (**5/5 PASS across `-O0`,
     `-O1`, `-O2`, `-O3`**), `test_security_tls_backend_contract.sh` (native
     FFI harness **PASS across `-O0`..`-O3`** + missing-backend fail-closed
     `dyld` exit `134`), and `test_conformance_negative.sh` (**9/9 PASS**),
     all wired permanently into `./run_tests.sh 3`.

## 2. Source Issues

- `STLB-ISS-0035` — Standard-library conformance coverage and maturity claims are incomplete.
- `STLB-ISS-0036` — Security-sensitive standard-library surfaces lack enforceable fail-closed gates.

## 3. Source Plans

- `STLB-PLN-0005` — Standardize standard-library naming capability maturity and security gates.

## 4. Implementation Summary

All phases required to close `STLB-ISS-0035` and `STLB-ISS-0036` (conformance
inventory, registry schema reconciliation, pure-syscall native verifier,
security-tier promotion gates, fail-closed hardening of 11 stdlib security and
encoding modules, and executable positive/negative contract suites) were
implemented without touching `compiler/` or rebuilding `bin/virc 2026.2.38`.

## 5. Changes by Component

### Module Registry & Conformance Inventory
- `stdlib/stdlib.vri`: registered `crypto.password = crypto/password.vri`,
  `data.validator = data/validator.vri`, and `tls.policy = tls/policy.vri`
  (394 active Module IDs across 390 unique `.vri` files).
- `stdlib/conformance/modules.tsv`, `stdlib/conformance/aliases.tsv`,
  `stdlib/conformance/unmapped.tsv`, `stdlib/conformance/security_policy.md`:
  authoritative inventory, alias table, unmapped-file classification, and
  threat-model/promotion policy.

### API Registry
- `stdlib/registry/SCHEMA.md`: removed contradictory `closed` reference and
  codified inventory/security-tier promotion gates.
- `stdlib/registry/*.md`: fixed stale `source:` names (`char.md`,
  `multipart.md`, `socket.md`, `url.md`, `tls.md`) and downgraded 23 optimistic
  `stable` docs to `draft` where backing modules are blocked, security-sensitive,
  unsafe, or depend on `draft` modules.

### Native Verifier & Verification Harness
- `tools/vir-stdlib-check/{module.list,src/sys.vri,src/inventory.vri,src/main.vri}`:
  pure-syscall native Vir conformance & security-gate verifier compiled to
  `bin/vir-stdlib-check` with growable `PtrList` storage (zero fixed caps).
- `tests/test_stdlib_modules.sh` and `run_tests.sh`: replaced hardcoded sample
  list with `bin/vir-stdlib-check --validate-inventory --smoke` and wired
  `test_conformance_negative.sh`, `test_security_tls_backend_contract.sh`, and
  `tests/stdlib_contract/manifest.tsv` into Group 3.

### Security & Encoding Standard-Library Modules
- `stdlib/vir/crypto/subtle.vri`: exported volatile-backed `zeroizeBytes` and
  `constantTimeEqualPtr`.
- `stdlib/vir/crypto/rng.vri`: exported `fillBytes(buffer: ptr, length: int)`
  over CSPRNG `/dev/urandom` with explicit `Result` propagation.
- `stdlib/vir/crypto/hash.vri`: exported `sha256_update_ptr` and `sha256_digest_ptr`.
- `stdlib/vir/encode/encode.vri`: fixed bitwise `&`/`or` -> `bit_and`/`bit_or`
  in Base64, hex, and RFC 3986 URL encoders; exported `base64_url_encode`.
- `stdlib/vir/web/session.vri`: replaced deterministic PRNG with 128-bit CSPRNG
  `generate_session_id`, added `store_rotate` fixation defense, expiry eviction,
  secret zeroization, and fail-closed `cookie_to_header_checked` / `parse_cookies_checked`.
- `stdlib/vir/auth/oauth2.vri`: implemented RFC 7636 S256 PKCE with CSPRNG
  error propagation and scratch zeroization, RFC 3986 `url_encode` on all
  query/form values, fail-closed empty `client_secret`, and CRLF-rejecting
  `oauth2_bearer_header`.
- `stdlib/vir/crypto/aes.vri`: implemented NIST FIPS 197 AES-128/256 and NIST
  SP 800-38D AES-GCM with constant-time tag verification, fail-closed
  `outPlaintext` zeroization on tamper, and explicit key/result cleanup; isolated
  raw block primitive behind `unsafe_aes_encrypt_block`.
- `stdlib/vir/crypto/x509.vri`: replaced corrupted `vec_push` assignment with
  growable `san_ptrs` + `x509_cert_free`, kept `x509_validate` fail-closed
  (`valid: false`), and enforced RFC 6125 wildcard/CN-fallback rules.
- `stdlib/vir/tls/{policy,tls,cert}.vri`: split pure-Vir policy validation into
  `tls.policy`, wired mandatory `native_tls_ctx_set_verify(ctx, true)` and
  `native_tls_ctx_set_min_version(ctx, tlsVersion12)` with fail-closed cleanup
  on native rejection, and ensured missing backends fail closed.

### Security & Negative Test Suites
- `tests/stdlib_contract/manifest.tsv` (`SEC-001`..`SEC-005`),
  `tests/stdlib_contract/mock_tls_backend.c`,
  `tests/stdlib_contract/test_security_tls_backend_harness.vri`,
  `tests/stdlib_contract/test_security_tls_missing_backend_negative.vri`,
  `tests/stdlib_contract/test_security_tls_backend_contract.sh`,
  `tests/stdlib_contract/test_conformance_negative.sh` (`NEG-CONF-001`..`009`).

## 6. Deviations from Plan

- Instead of expanding `vir-test` or `vir-pass-check`, a dedicated pure-syscall
  native verifier `tools/vir-stdlib-check/` (with mandatory `module.list`) was
  added per `STLB-PLN-0005 §5` so directory traversal uses raw kernel syscalls
  (`SYS_getdirentries64` / `SYS_getdents64`) without libc dependencies.
- Pure-Vir TLS policy validation was factored into `stdlib/vir/tls/policy.vri`
  (`tls.policy`, re-exported by `tls`) so pure-Vir policy consumers do not pull
  unresolved `native_tls_*` Mach-O symbols, while `tls` callers continue to fail
  closed at load time when no native TLS backend is linked.
- Phase 5 remediation of the 238 empirically compile-blocked stdlib modules is
  explicitly split into follow-up `STLB-ISS-0066` rather than bundled into this
  conformance and security-gate wave.

## 7. Verification

Baseline compiler provenance:
- `bin/virc --version`: `virc 2026.2.38 (self-hosted)`
- `shasum -a 256 bin/virc`: `cae529776d041a6ee2d4bc4950f25ae9033b8a2e00631509859ae65661141a35`

| Gate / Command | Result | Details |
|---|---|---|
| `perl tools/check_noncanonical_vir_syntax.pl <21 files>` | **PASS** | 21/21 maintained/new Vir sources use canonical `VIRC-ISS-0048` spellings |
| `bash tests/test_registry_naming_gate.sh` | **PASS** | 62 registry files + seeded naming negatives passed |
| `./bin/vir-stdlib-check --validate-inventory --smoke --virc ./bin/virc` | **PASS** | Inventory `stdlib.vri=394 modules.tsv=394 registry_docs=62 errors=0`; baseline 3/3 PASS; sweep `PASS=156 FAIL=0 BLOCKED=238 NOT_EXERCISED=0 TOTAL=394` (36.5s) |
| `VIR_STDLIB_CHECK=./bin/vir-stdlib-check bash tests/stdlib_contract/test_conformance_negative.sh` | **PASS (9/9)** | `NEG-CONF-001`..`NEG-CONF-009`: invalid maturity (`closed`), invalid registry status (`closed`), unclassified module, missing contract doc, stale test mapping, `sensitive -> stable` promotion in `modules.tsv` & `registry/*.md`, broken compiler baseline (isolated exit code `2`), and `620` synthetic Module IDs |
| `./bin/vir-test --manifest tests/stdlib_contract/manifest.tsv --opt -O{0,1,2,3} --require-metadata` | **PASS (20/20)** | `SEC-001`..`SEC-005` 5/5 PASS at every opt level `O0`–`O3` |
| `VIRC=./bin/virc bash tests/stdlib_contract/test_security_tls_backend_contract.sh` | **PASS (5/5)** | Native FFI mock backend harness PASS across `O0`–`O3` (valid handshake, `bad-chain`, `wrong-host`, `expired-cert`, empty/bad host, TLS 1.0 downgrade, verify-setter rejection with 0 context leaks) + `SEC-TLS-MISSING-BACKEND` fail-closed (`dyld` exit `134`) |
| Focused consumer regressions (`password`, `validator`, `crypto.hash` SHA-256 KAT, `crypto.rng`, `MEM-HEAP-009`) | **PASS (5/5)** | Zero regressions on registered stdlib & allocator consumers |
| `./run_tests.sh 3` | **110/111 PASS** | 100% of stdlib conformance, negative, TLS security, `SEC-001`..`SEC-005`, naming, and module resolution gates passed; sole failure is unrelated host missing `rg` in `tests/test_language_library_boundary.sh` (`VIR-ISS-0012`) |
| `./paper registry --check && ./paper validate` | **PASS** | 0 errors |

## 8. Acceptance Criteria

### `STLB-ISS-0035`
- [x] Machine-readable inventory for all active Module IDs (`stdlib/conformance/modules.tsv`, 394 rows).
- [x] Join validation + duplicate/stale/unclassified rejection + intentional aliases (`bin/vir-stdlib-check`, `aliases.tsv`, `NEG-CONF-001`..`005`).
- [x] Reconciled `SCHEMA.md` + valid registry maturity + promotion gates (62 registry docs, `NEG-CONF-002`, `006`, `007`).
- [x] Registry-derived smoke replacing 12-file list with explicit `PASS`/`FAIL`/`BLOCKED`/`NOT_EXERCISED` (`tests/test_stdlib_modules.sh`: `156/0/238/0`).
- [x] Separate compiler baseline check (`run_compiler_baseline_check`, `NEG-CONF-008` exit code `2`).
- [x] Public candidate classification (`canonical`/`internal_only`/`deferred`/`legacy_alias`).
- [x] Unresolved STLB issue triage (`STLB-ISS-0061`/`0062`/`0063` remain `OPEN`; 238 blocked modules tracked in `STLB-ISS-0066`).
- [x] Deterministic negative fixtures (`test_conformance_negative.sh`, 9/9 PASS).
- [x] `./run_tests.sh 3`, focused stdlib contract suites, `./paper registry --check`, and `./paper validate` executed on working baseline.
- [x] VPS PLAN (`STLB-PLN-0005`) and accepted REPORT (`STLB-RPT-0055`) map evidence to every criterion.

### `STLB-ISS-0036`
- [x] Security-tier classification + named threat models (`modules.tsv`, `security_policy.md`).
- [x] Consistent registry maturity with no `sensitive`/`unsafe` module marked `stable` (enforced by `bin/vir-stdlib-check`, `NEG-CONF-006`/`007`).
- [x] TLS peer + hostname wiring & fail-closed missing-backend/bad-chain/wrong-host/expired-cert tests (`test_security_tls_backend_contract.sh` `O0`–`O3`).
- [x] CSPRNG session IDs, rotation, cookie injection/malformed parsing tests (`SEC-001` `O0`–`O3`).
- [x] OAuth2 PKCE entropy propagation, RFC 7636 vector, RFC 3986 percent-encoding & delimiter-injection negatives (`SEC-002` `O0`–`O3`).
- [x] Fail-closed X.509 regression & RFC 6125 hostname matching (`SEC-004` `O0`–`O3`).
- [x] Raw primitive isolation (`unsafe_aes_encrypt_block`), authenticated AES-GCM default, no silent TLS downgrade (`SEC-003`, `SEC-004` `O0`–`O3`).
- [x] Secret ownership, zeroization, borrow negative (`E5001`), and `STLB-SPC-0002` allocator concurrency check (`SEC-003`, `SEC-004`, `SEC-005` `O0`–`O3`).
- [x] Known-answer, negative, FFI link/runtime, and security-tier promotion gates enforced.
- [x] Accepted security verification REPORT (`STLB-RPT-0055`) published; zero `sensitive`/`unsafe` modules promoted to `stable`.

## 9. Known Limitations

- **No `sensitive` or `unsafe` module is promoted to `stable` by this report.**
  All cryptographic, TLS, X.509, OAuth2, session, network/parser, and FFI
  modules remain gated at `experimental` or `draft` until production native TLS
  linking, fuzzing, and multi-target constant-time codegen reviews complete.
- **Multi-target runtime execution:** `SEC-001`..`SEC-005` and the TLS FFI
  harness were executed natively on `macos-arm64`; `linux-arm64`,
  `linux-x86_64`, and `windows-x86_64` verification remains subject to target
  availability (`VIRC-ISS-0117` remains `OPEN` for `linux-x86_64` `LIR_RT_FREE`).
- **Host environment note:** `tests/test_language_library_boundary.sh`
  (`VIR-ISS-0012`) requires `rg` on `PATH` and failed on this host with
  `rg: command not found`; all stdlib, conformance, security, naming, and module
  resolution tests in Group 3 passed.

## 10. Remaining Work

- `STLB-ISS-0066` (`OPEN`): remediate the 238 empirically compile-blocked stdlib
  modules and promote downgraded facades only after passing `bin/vir-stdlib-check`.
- `STLB-ISS-0061`, `STLB-ISS-0062`, `STLB-ISS-0063` (`OPEN`): native audio
  library parity (Muxera, Resona, Flexion).
- Future promotion of any `sensitive` or `unsafe` module to `stable` requires a
  production native TLS backend, fuzzing, and multi-target constant-time audit
  report promoting its `security_tier` to `reviewed`.

## 11. Conclusion

`READY_FOR_CLOSE`

All acceptance criteria of `STLB-ISS-0035` and `STLB-ISS-0036` are verified by
machine-checked native inventory/security gates and executable `-O0`..`-O3`
positive and negative test suites; remaining blocked modules are honestly
recorded and tracked in `STLB-ISS-0066`.

## 12. Related Papers

- `STLB-ISS-0035` — closed by this report.
- `STLB-ISS-0036` — closed by this report.
- `STLB-ISS-0066` — follow-up tracking 238 compile-blocked stdlib modules.
- `STLB-PLN-0005` — standardization plan completed with this wave.
- `STLB-RPT-0051` — superseded by this report.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-21 | Created accepted verification report superseding `STLB-RPT-0051` and closing `STLB-ISS-0035` and `STLB-ISS-0036` |
