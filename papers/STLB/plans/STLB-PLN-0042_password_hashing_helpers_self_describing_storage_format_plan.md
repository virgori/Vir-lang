---
id: "STLB-PLN-0042"
type: "PLAN"
domain: "STLB"
title: "Password Hashing Helpers Self-Describing Storage Format and Policy Plan"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "crypto"
  - "password"
  - "public-api"
  - "intervir-auth"
related:
  issues:
    - "STLB-ISS-0046"
  plans: []
  reports:
    - "STLB-RPT-0042"
supersedes: null
superseded_by: null
tags:
  - "crypto"
  - "password"
  - "vps-plan"
---

# STLB-PLN-0042 — Password Hashing Helpers Self-Describing Storage Format and Policy Plan

## 1. Objective

Deliver a complete, secure password hashing and verification subsystem in `stdlib/vir/crypto/password.vri` and registry specification `stdlib/registry/password.md`. The implementation provides:
1. Self-describing modular envelope formatting: `$pbkdf2-sha256$i=<iterations>$<salt_hex>$<hash_hex>`.
2. Checked CSPRNG salt generation from `/dev/urandom`.
3. Constant-time verification to prevent timing side channels.
4. Parameter bounds validation ($1,000 \le \text{iterations} \le 2,000,000$) to protect servers against DoS work factors.
5. Needs-rehash detection for transparent policy upgrades.
6. Fail-closed evaluation of unsupported algorithms (Argon2id).

## 2. Source Issues

- `STLB-ISS-0046`: Password hashing helpers need a self describing storage format and checked policy API.

## 3. Scope

- **In scope**:
  - `stdlib/vir/crypto/password.vri`: implementation of `passwordHash`, `passwordVerify`, `passwordNeedsRehash`, `passwordPolicyDefault`, `passwordPolicyStrict`, and `PasswordNamespace`.
  - `stdlib/registry/password.md`: canonical API documentation adhering to `SCHEMA.md` and `VIR-SPC-0020`.
  - `stdlib/stdlib.vri`: registration of `crypto.password` module.
  - Multi-tier contract test verifying format, valid/invalid password verification, malformed envelope rejection, parameter bounds enforcement, Argon2id fail-closed handling, and InterVir authentication flow.
- **Out of scope**:
  - Direct integration into external InterVir repositories.
  - Standalone Argon2id native C library packaging (fails closed with explicit message).

## 4. Current Architecture

Previously, only low-level primitive functions (`pbkdf2_hash_password` and `pbkdf2_verify`) existed in `crypto/pbkdf2.vri`. Callers were forced to manually manage raw salts, hardcode iteration counts, handle ad-hoc string formatting, and implement timing-safe comparison on their own.

## 5. Proposed Architecture

Introduce `crypto.password` with high-level functions and entity namespace:
- `entity PasswordPolicy`: configuration parameters (`algorithm`, `iterations`, `saltLength`, `keyLength`).
- `passwordHash(password: string, ref policy: PasswordPolicy) -> Result of (string)`: generates CSPRNG salt, runs PBKDF2-HMAC-SHA256, and returns formatted string envelope.
- `passwordVerify(password: string, hashRecord: string) -> Result of (bool)`: parses envelope, extracts parameters, derives candidate key, and compares in constant time.
- `passwordNeedsRehash(hashRecord: string, ref policy: PasswordPolicy) -> bool`: checks if recorded iterations or algorithm fall below target policy.

## 6. Design Decisions

- **Envelope Standard**: Standard modular crypt format `$pbkdf2-sha256$i=<iter>$<salt>$<hash>` for interoperability and clean parsing.
- **Zero-Allocation Parsing**: In-place byte scanning and conversion via raw memory pointers avoiding heap churn and compiler borrow/move issues.
- **Security Bounds**: Reject iteration counts $< 1,000$ (insufficient work factor) or $> 2,000,000$ (denial-of-service vector).
- **Constant-Time Verification**: XOR accumulation across all 32 bytes without early exits.
- **Strict Naming Compliance**: Full `VIR-SPC-0020` conformity (`camelCase` methods, `PascalCase` types, `is` prefix for predicates).

## 7. Implementation Plan

1. Implement `stdlib/vir/crypto/password.vri` with buffer-level HMAC-SHA256 and PBKDF2.
2. Register `crypto.password` in `stdlib/stdlib.vri`.
3. Create comprehensive contract test `tests/spec_gap_contract/test_stdlib_password_contract.vri`.
4. Create `stdlib/registry/password.md` conforming to `SCHEMA.md`.
5. Verify test passes on `-O0`, `-O1`, `-O2`, and `-O3`.
6. Author completion report `STLB-RPT-0042` and resolve `STLB-ISS-0046`.

## 8. Compatibility

Fully backward-compatible. Low-level `crypto.pbkdf2` remains available for primitive use. New code targets `crypto.password`.

## 9. Migration

Application code migrating from raw PBKDF2 calls switches to `password.hash(pwd, pol)` and `password.verify(pwd, hash)`. Stored hashes are automatically recognized and can be upgraded using `password.needsRehash`.

## 10. Validation Plan

- Verify test suite passes on native self-hosted `bin/virc` across all four optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`).
- Run `python3 tools/check_registry_naming.py` and `bash tests/test_registry_naming_gate.sh`.
- Validate paper standard via `./paper validate`.

## 11. Risks

- Work factor overhead: Addressed by setting default iterations to 10,000 (balanced for interactive authentication) and testing with 1,000 in test suites.

## 12. Rollback Strategy

Revert `stdlib/vir/crypto/password.vri`, `stdlib/registry/password.md`, and module registration in `stdlib/stdlib.vri`.

## 13. Exit Criteria

- Contract test executes with code 0 and outputs `PASSWORD_MODULE_CONTRACT_OK`.
- All 8 assertions pass across all 4 optimization tiers.
- Registry naming check passes with 0 violations.

## 14. Related Papers

- `STLB-ISS-0046`: Password hashing helpers need a self describing storage format and checked policy API.
- `STLB-RPT-0042`: Verified Password Hashing Helpers Self-Describing Storage Format Report.
- `VIR-SPC-0020`: Vir API Naming Standard.

## 15. Revision History

- 2026-11-03: Initial release and completed execution for STLB-ISS-0046.
