---
module: password
title: Password
summary: Secure password storage, PBKDF2 derivation, envelope formatting, and constant-time verification.
source:
  - name: crypto.password
    path: vir/crypto/password.vri
status: draft
---

# Password

The `password` module provides secure password hashing, self-describing envelope storage, constant-time verification, and policy upgrade checks.

## Boundary

- **In scope**: Self-describing envelope formats (`$pbkdf2-sha256$i=<iter>$<salt>$<hash>`), CSPRNG salt generation from `/dev/urandom`, constant-time comparison, work factor boundary validation ($1,000 \le \text{iterations} \le 2,000,000$), rehash detection, and fail-closed handling of unsupported algorithms.
- **Out of scope**: Symmetric encryption (see `crypto.aes`, `crypto.chacha20`), digital signatures (see `crypto.ed25519`), session tokens (see `crypto.jwt`).

## Migration map

| Current symbol | Proposed public | Signature (target) | Implementation source | Action |
|---|---|---|---|---|
| `PasswordPolicy` | `password.Policy` | `entity Policy` | `vir/crypto/password.vri` | keep |
| `passwordPolicyDefault` | `password.defaultPolicy` | `password.defaultPolicy() -> Policy` | `vir/crypto/password.vri` | keep |
| `passwordPolicyStrict` | `password.strictPolicy` | `password.strictPolicy() -> Policy` | `vir/crypto/password.vri` | keep |
| `passwordHash` | `password.hash` | `password.hash(password: string, ref policy: Policy) -> Result of (string)` | `vir/crypto/password.vri` | keep |
| `passwordVerify` | `password.verify` | `password.verify(password: string, hashRecord: string) -> Result of (bool)` | `vir/crypto/password.vri` | keep |
| `passwordNeedsRehash` | `password.needsRehash` | `password.needsRehash(hashRecord: string, ref policy: Policy) -> bool` | `vir/crypto/password.vri` | keep |

## API

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `password.policy` | `password.Policy` | `entity Policy` | stable |
| `password.default-policy` | `password.defaultPolicy` | `password.defaultPolicy() -> Policy` | stable |
| `password.strict-policy` | `password.strictPolicy` | `password.strictPolicy() -> Policy` | stable |
| `password.hash` | `password.hash` | `password.hash(password: string, ref policy: Policy) -> Result of (string)` | stable |
| `password.verify` | `password.verify` | `password.verify(password: string, hashRecord: string) -> Result of (bool)` | stable |
| `password.needs-rehash` | `password.needsRehash` | `password.needsRehash(hashRecord: string, ref policy: Policy) -> bool` | stable |

---

### `password.Policy`

Password hashing configuration entity.

```vir
entity Policy:
    algorithm: int
    iterations: int
    saltLength: int
    keyLength: int
end.
```

---

### `password.defaultPolicy`

Returns the default recommended password hashing policy (PBKDF2-HMAC-SHA256, 10,000 iterations, 16-byte salt, 32-byte key).

```vir
func password.defaultPolicy() -> Policy
```

---

### `password.strictPolicy`

Returns an elevated security policy (PBKDF2-HMAC-SHA256, 100,000 iterations, 32-byte salt, 32-byte key).

```vir
func password.strictPolicy() -> Policy
```

---

### `password.hash`

Hashes a plaintext password into a self-describing modular envelope.

```vir
func password.hash(password: string, ref policy: Policy) -> Result of (string)
```

- Generates CSPRNG salt from `/dev/urandom`.
- Validates parameter bounds to protect against DoS.
- Returns `$pbkdf2-sha256$i=<iter>$<salt_hex>$<hash_hex>`.

---

### `password.verify`

Verifies a plaintext password against a stored self-describing envelope using constant-time comparison.

```vir
func password.verify(password: string, hashRecord: string) -> Result of (bool)
```

- Enforces constant-time execution to prevent timing side channels.
- Fails closed on malformed envelopes, invalid characters, or out-of-bounds parameters.
- Evaluates unsupported algorithms (e.g. `$argon2id$`) by failing closed with explicit error reporting.

---

### `password.needsRehash`

Determines whether an existing password hash record needs re-hashing to match an updated policy.

```vir
func password.needsRehash(hashRecord: string, ref policy: Policy) -> bool
```
