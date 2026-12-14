---
id: "STLB-PLN-0011"
type: "PLAN"
domain: "STLB"
title: "Repair crypto hash compression loop variable mutability and declaration groups"
status: "COMPLETED"
created: "2026-10-26"
updated: "2026-10-26"
owners:
  - "stdlib"
components:
  - "crypto.hash"
  - "sha256"
  - "sha512"
  - "declaration-groups"
related:
  issues:
    - "STLB-ISS-0040"
  plans: []
  reports:
    - "STLB-RPT-0011"
supersedes: null
superseded_by: null
tags:
  - "e3003"
  - "compile-failure"
  - "iching-consumer"
  - "declaration-groups"
  - "vir-clean-code"
---

# STLB-PLN-0011 — Repair crypto hash compression loop variable mutability and declaration groups

## 1. Objective

Resolve `STLB-ISS-0040` by refactoring local variable bindings in `stdlib/vir/crypto/hash.vri` to strictly conform to `VIR-SPC-0017` declaration group rules and `vir-clean-code`. Specifically, eliminate spurious `[E3003] Assignment to immutable variable (declared with 'let')` errors during SHA-256 and SHA-512 compilation by isolating immutable allocations in explicit `let` bindings and declaring all mutable loop counters, message-schedule accumulators, and working state variables in explicit `var` declaration groups.

## 2. Source Issues

- `STLB-ISS-0040`: Crypto hash SHA-256 consumer fails compilation with E3003 in hash compression loops (S2/P1).

## 3. Scope

### In Scope

- `stdlib/vir/crypto/hash.vri`:
  - `_sha256_compress`: Separate `let wp = alloc(...)` from mutable variables (`var i = 0, word = 0, a = ctx.h0, ...`).
  - `_sha512_compress`: Separate `let wp = alloc(...)` from mutable variables (`var i = 0, word = 0, a = ctx.h0, ...`).
  - `sha256_update` & `sha512_update`: Explicitly declare loop counter `var i = 0`.
  - `sha512_finish`: Explicitly declare `var i = 112` and `var v = ctx.h0` to prevent inheriting outer `let dig` group.
  - `_buf_zero` and `_digest_ptr_to_arr`: Ensure explicit `var i = 0` declarations.
- Comprehensive NIST FIPS 180-4 test vectors (empty string, short string, "abc", boundary strings, and multi-block buffers).
- Acceptance verification across `-O0`, `-O1`, `-O2`, and `-O3`.

### Out of Scope

- Cryptographic algorithm modifications or algorithmic optimizations (e.g. SIMD SHA extensions).
- Changes to compiler frontend or semantic analysis logic (the compiler's diagnostic behavior is correct per `VIR-SPC-0017`).

## 4. Current Architecture

Under Vir's declaration group semantics (`VIR-SPC-0017`, `vir-clean-code`), an initial keyword `let` or `var` opens an active declaration group within a lexical block. Any subsequent bare assignment `name = expr` where `name` was not previously declared declares a new binding inheriting the active group's mutability.

In `stdlib/vir/crypto/hash.vri:171-195`:
```vir
func _sha256_compress(ref ctx: Sha256):
    let wp = alloc(64 * 8)
    i = 0
```
Because `let wp` opens a `let` group, the bare assignment `i = 0` is classified as `let i = 0` (immutable).
When the compression loop later attempts to advance the counter:
```vir
    i = i + 1
```
Semantic pass 6 correctly emits:
`[E3003] Assignment to immutable variable (declared with 'let')`.

The same defect is present in:
- `_sha256_compress` lines 172, 179, 188, 194.
- `_sha512_compress` lines 512, 523, 531, 536.
- `sha512_finish` lines 595, 612.

## 5. Proposed Architecture

Restructure all variable declarations within `stdlib/vir/crypto/hash.vri` into explicit, well-scoped groups:

1. In `_sha256_compress`:
   ```vir
   let wp = alloc(64 * 8)
   var
       i = 0
       word = 0
   ...
   var
       a = ctx.h0
       b = ctx.h1
       c = ctx.h2
       d = ctx.h3
       e = ctx.h4
       f = ctx.h5
       g = ctx.h6
       h = ctx.h7
       t = 0
   ```
2. In `_sha512_compress`:
   ```vir
   let wp = alloc(80 * 8)
   var
       i = 0
       word = 0
   ...
   var
       a = ctx.h0
       b = ctx.h1
       c = ctx.h2
       d = ctx.h3
       e = ctx.h4
       f = ctx.h5
       g = ctx.h6
       h = ctx.h7
       t = 0
   ```
3. In `sha512_finish`:
   ```vir
   var i = 112
   when i < 120 loop ... end
   var v = ctx.h0
   ```

## 6. Design Decisions

### Decision 1 — Strict adherence to VIR-SPC-0017 declaration groups

**Decision:** Fix the standard library code to declare `var` explicitly rather than altering compiler declaration-group semantics.
**Rationale:** The compiler's behavior accurately enforces Vir v2.0 language specifications. Grouped declarations (`let` and `var`) provide clean code syntax and prevent accidental mutation of constants. Standard library code must strictly adhere to these language invariants.

## 7. Implementation Plan

### Phase 1 — Standard Library Declaration Group Clean-up

- Edit `stdlib/vir/crypto/hash.vri` to declare all mutable state using explicit `var` blocks.
- Edit loop counters across all functions in `hash.vri` to use explicit `var i = 0`.

### Phase 2 — Regression and NIST Test Vector Suite

- Create `tests/strict_v2/crypto_hash_sha256_known_answers_e2e.vri` covering:
  - Empty string: `e3b0c442...`
  - `"abc"`: `ba7816bf...`
  - 56-byte message `"abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq"`.
  - Multi-block 112-byte and 130-byte messages.
- Create `tests/strict_v2/crypto_hash_sha512_known_answers_e2e.vri` covering:
  - Empty string: `cf83e135...`
  - `"abc"`: `ddaf35a1...`
  - Multi-block 128+ byte messages.

### Phase 3 — Full Regression Verification

- Run `/tmp/hash_consumer.vri` to verify successful compilation and exit code 0.
- Run Group 3 standard library tests (`./run_tests.sh 3`).
- Run minimum test suite (`./run_tests.sh min`).

## 8. Compatibility

- 100% backwards compatible.
- Does not change public API or signatures of `crypto.hash`.
- Unblocks all downstream consumers (including `iching-vir`).

## 9. Migration

No migration required for external code.

## 10. Validation Plan

- Verify `/tmp/hash_consumer.vri` compiles and runs cleanly.
- Verify NIST known-answer tests produce exact byte matches.
- Run `./run_tests.sh min` (946/946 PASS).
- Validate paper registry with `./paper registry --write && ./paper validate`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Accidental change to hash computation arithmetic | Low | High | Guarded by NIST FIPS 180-4 known-answer test vectors checking exact hex digests |

## 12. Rollback Strategy

Revert changes to `stdlib/vir/crypto/hash.vri` via `git checkout stdlib/vir/crypto/hash.vri`.

## 13. Exit Criteria

- [x] `stdlib/vir/crypto/hash.vri` compiles cleanly without `E3003`.
- [x] NIST FIPS 180-4 known-answer tests pass for SHA-256 and SHA-512.
- [x] Group 3 test suite passes.
- [x] Full minimum test suite passes.
- [x] Report generated and `STLB-ISS-0040` closed.

## 14. Related Papers

- `papers/STLB/issues/STLB-ISS-0040_crypto_hash_sha_256_consumer_fails_compilation_with_e3003_in_hash_compression_lo.md`
- `papers/STLB/plans/STLB-PLN-0004_align_rand_and_crypto_rng_public_apis_with_the_vir_naming_standard.md`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-26 | Initial plan approved for STLB-ISS-0040 resolution |
| 2026-10-26 | Linked STLB-RPT-0011 |
| 2026-10-26 | Marked plan COMPLETED following successful verification in STLB-RPT-0011 |
