---
id: "STLB-PLN-0004"
type: "PLAN"
domain: "STLB"
title: "Align rand and crypto.rng public APIs with the Vir naming standard"
status: "COMPLETED"
created: "2026-10-13"
updated: "2026-10-13"
owners:
  - "stdlib"
components:
  - "rand"
  - "crypto-rng"
  - "public-api"
  - "api-registry"
  - "naming"
  - "entropy"
related:
  issues:
    - "STLB-ISS-0034"
  plans: []
  reports:
    - "STLB-RPT-0004"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "prng"
  - "csprng"
  - "camel-case"
  - "migration"
---

# STLB-PLN-0004 — Align rand and crypto.rng public APIs with the Vir naming standard

## 1. Objective

This plan establishes the canonical public API surface, registry specifications,
and backwards-compatibility contracts for `rand` and `crypto.rng` in conformance
with `VIR-SPC-0020`, resolving `STLB-ISS-0034`. It enforces the strict boundary
between deterministic non-cryptographic PRNG (`rand`) and OS-entropy fail-closed
CSPRNG (`crypto.rng`), provides full-word parameter names, removes undeclared
exports, resolves internal syntax defects, and adds external consumer test fixtures.

## 2. Source Issues

- `STLB-ISS-0034` — The rand and crypto.rng public APIs do not conform to the Vir
  naming standard.

## 3. Scope

### In Scope

- Author canonical schema-conforming `stdlib/registry/rand.md` defining the
  xoshiro256** deterministic PRNG public contract, seeding, state ownership,
  and explicit prohibition on secret use.
- Update `stdlib/registry/crypto.md` to specify exact signatures with full-word
  parameter names (`buffer`, `length`), classify access paths, and map legacy
  buffer-mutating calls to `crypto.rng.fill` and allocating calls to
  `crypto.rng.bytes`.
- Align `stdlib/vir/rand/rand.vri` with canonical camelCase functions and
  methods (`rngNew`, `fromTime`, `nextU64`, `nextI64`, `nextU32`, `nextBool`,
  `nextF64`, `rangeI64`, `rangeUsize`, `rangeF64`, `shuffle`, `choice`,
  `fillBytes`, `randomU64`, `randomI64`, `randomF64`, `randomRange`,
  `randomBool`, `seedRandom`).
- Fix syntax defects in `rand.vri` (replace `%` with `mod`, remove C-style `*v`
  dereference, use `(bits as float)` instead of missing `native_u64_to_f64`, and
  use `native_write_i64` / `write_byte` in `fillBytes`).
- Implement and classify compatibility wrappers for existing `rng_*`,
  `random_*`, and previously undeclared `rand_int`, `rand_float`, `rand_u32`,
  and `rand_bytes` exports.
- Update `stdlib/vir/crypto/rng.vri` with full-word parameter names `buffer`
  and `length`, camelCase constant aliases (`csprng128Bytes`, `csprng256Bytes`),
  and maintain compatibility aliases.
- Add external consumer test fixtures exercising both canonical and compatibility
  APIs, same-seed determinism, allocate-vs-fill ownership, and fail-closed
  entropy behavior.
- Add registry naming verification ensuring canonical fields are free of
  unclassified `snake_case`, abbreviated parameters, and `UPPER_SNAKE_CASE`
  constants.

### Out of Scope

- Changing the underlying PRNG algorithm (xoshiro256** remains canonical for
  non-cryptographic use).
- Modifying compiler module resolution internals (module IDs `rand` and
  `crypto.rng` remain resolved via `stdlib/stdlib.vri`).
- Implementing external cryptographic primitives outside the RNG boundary.

## 4. Current Architecture

Currently:
- `stdlib/stdlib.vri` maps `rand` to `rand/rand.vri` and `crypto.rng` to
  `crypto/rng.vri`.
- `stdlib/vir/rand/rand.vri` exports legacy snake_case symbols and four
  undeclared symbols (`rand_bytes`, `rand_float`, `rand_int`, `rand_u32`),
  contains compile errors (`%` instead of `mod`, `*v`), and lacks an API
  registry document `stdlib/registry/rand.md`.
- `stdlib/vir/crypto/rng.vri` uses abbreviated parameter names (`buf`, `len`),
  exports uppercase constants (`CSPRNG_128_BYTES`, `CSPRNG_256_BYTES`), and
  provides overlapping facades (`rng` entity and top-level functions).
- `stdlib/registry/crypto.md` conflates `fill` and `bytes` in its legacy
  migration table row.

## 5. Proposed Architecture

### Module `rand`

- **Canonical API**:
  - Entity: `Rng` (fields `s0`, `s1`, `s2`, `s3`)
  - Constructors: `rngNew(seed: int) -> Rng`, `new(seed: int) -> Rng`,
    `fromTime() -> Rng`
  - Generator operations (UFCS-ready free functions with `ref r: Rng`):
    - `nextU64(ref r: Rng) -> int`
    - `nextI64(ref r: Rng) -> int`
    - `nextU32(ref r: Rng) -> int`
    - `nextBool(ref r: Rng) -> bool`
    - `nextF64(ref r: Rng) -> float`
    - `rangeI64(ref r: Rng, low: int, high: int) -> int`
    - `rangeUsize(ref r: Rng, low: int, high: int) -> int`
    - `rangeF64(ref r: Rng, low: float, high: float) -> float`
    - `shuffle of (T)(ref r: Rng, ref values: Vec of (T))`
    - `choice of (T)(ref r: Rng, values: Vec of (T)) -> T`
    - `fillBytes(ref r: Rng, buffer: ptr, length: int)`
  - Global convenience functions:
    - `randomU64() -> int`
    - `randomI64() -> int`
    - `randomF64() -> float`
    - `randomRange(low: int, high: int) -> int`
    - `randomBool() -> bool`
    - `seedRandom(seed: int)`
- **Compatibility Layer**:
  - Legacy `rng_*` and `random_*` functions forwarding to canonical equivalents.
  - Previously undeclared `rand_int`, `rand_float`, `rand_u32`, and `rand_bytes`
    implemented and documented in the migration map.

### Module `crypto.rng`

- **Canonical API**:
  - `bytes(length: int) -> Result of ([int])` (allocates and returns owned bytes)
  - `fill(buffer: [int], length: int) -> Result` (mutates caller-provided storage)
  - Constants: `csprng128Bytes = 16`, `csprng256Bytes = 32`
- **Compatibility Layer**:
  - `csprng_fill`, `crypto_random_bytes` forwarding to `fill(buffer, length)`
  - `csprng_128`, `csprng_256` forwarding to `bytes(16)` and `bytes(32)`
  - `CSPRNG_128_BYTES = 16`, `CSPRNG_256_BYTES = 32`
  - `RngNamespace` / `rng` instance maintained for existing consumers.

## 6. Design Decisions

### Decision 1 — Full-Word Public Identifiers

**Decision:** Replace `buf` with `buffer` and `len` with `length` across all
public signatures, in strict adherence to `VIR-SPC-0020` §3.3–3.4.

**Rationale:** The naming standard forbids abbreviations like `buf` and `len`
in public APIs and requires full descriptive English words.

### Decision 2 — 1-to-1 Mapping for Buffer Mutation vs Allocation

**Decision:** Map `crypto_random_bytes` and `csprng_fill` exclusively to
`crypto.rng.fill`, and `csprng_128` / `csprng_256` to `crypto.rng.bytes`.

**Rationale:** `crypto_random_bytes` and `csprng_fill` take a caller-provided
buffer and mutate it in-place. Mapping them to `bytes` causes semantic and
memory-safety mismatches because `bytes` allocates a new owned buffer.

### Decision 3 — Implementation of Undeclared Legacy Exports in `rand`

**Decision:** Declare and implement `rand_int`, `rand_float`, `rand_u32`, and
`rand_bytes` in `rand.vri` as compatibility helpers rather than silently dropping
them.

**Rationale:** Downstream modules (`stdlib/vir/ai/data.vri`,
`stdlib/vir/ai/transform.vri`, and `stdlib/vir/uuid/uuid.vri`) explicitly import
these symbols. Providing compatibility wrappers prevents breaking existing
callers while registering them as legacy in `stdlib/registry/rand.md`.

## 7. Implementation Plan

### Phase 1 — Specification & Registry

- Create `stdlib/registry/rand.md` according to `stdlib/registry/SCHEMA.md`.
- Update `stdlib/registry/crypto.md` to reflect canonical parameter names,
  constants, and separate migration rows.

### Phase 2 — Implementation & Syntax Fixes

- Update `stdlib/vir/rand/rand.vri`:
  - Add canonical functions and aliases.
  - Implement compatibility wrappers for `rand_int`, `rand_float`, `rand_u32`,
    `rand_bytes`.
  - Fix `%` to `mod`, `(bits as float)`, and `native_write_i64` / `write_byte`.
- Update `stdlib/vir/crypto/rng.vri`:
  - Update parameters to `buffer` and `length`.
  - Add `csprng128Bytes` and `csprng256Bytes`.
  - Maintain compatibility exports.

### Phase 3 — External Consumer Tests

- Create `tests/strict_v2/rand_canonical_consumer_e2e.vri`:
  - Exercises canonical `rand` methods, same-seed determinism, and legacy aliases.
- Create `tests/strict_v2/crypto_rng_canonical_consumer_e2e.vri`:
  - Exercises canonical `bytes` and `fill`, fail-closed entropy error handling,
    and allocate vs fill contracts.

### Phase 4 — Verification, Report & Closure

- Run `./run_tests.sh min`.
- Run deterministic registry naming checks.
- Create verification REPORT `STLB-RPT-0004`.
- Validate via `./paper registry --check` and `./paper validate`.
- Close `STLB-ISS-0034` and mark `STLB-PLN-0004` COMPLETED.

## 8. Compatibility

- Source compatibility: 100% preserved through explicit legacy wrapper functions
  and constant aliases.
- ABI: Unaffected (internal calling conventions preserved).
- Modules: Module IDs `rand` and `crypto.rng` remain resolved via `stdlib/stdlib.vri`.

## 9. Migration

- Callers using `rng_next_u64(&r)` can migrate to `r.nextU64()` or `nextU64(r)`.
- Callers using `crypto_random_bytes(buf, len)` can migrate to `fill(buffer, length)`.
- Migration tables in `stdlib/registry/rand.md` and `stdlib/registry/crypto.md`
  provide exact one-to-one mapping.

## 10. Validation Plan

- Native compilation of `rand.vri` and `crypto/rng.vri` with `bin/virc`.
- Conformance execution of `rand_canonical_consumer_e2e.vri` and
  `crypto_rng_canonical_consumer_e2e.vri`.
- Full `./run_tests.sh min` suite execution.
- VPS validation via `./paper registry --check` and `./paper validate`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Inadvertent fallback from crypto.rng to rand | Low | Critical | Strict fail-closed error handling with Result.Failure; no rand imports in crypto.rng |
| Breaking existing callers of undeclared rand exports | Medium | High | Explicitly implement rand_int, rand_float, rand_u32, and rand_bytes |
| Compiler AST/LIR lowering issues on generic Vec | Medium | Medium | Use free function vec_len, vec_get, vec_set with ref Vec |

## 12. Rollback Strategy

If regressions appear, stdlib changes can be reverted via `git checkout` on the
affected files, and the PLAN paper updated with observed findings.

## 13. Exit Criteria

- [x] `stdlib/registry/rand.md` created conforming to `SCHEMA.md`.
- [x] `stdlib/registry/crypto.md` updated with exact parameters and 1-to-1 migration.
- [x] `stdlib/vir/rand/rand.vri` updated and compilable with `virc`.
- [x] `stdlib/vir/crypto/rng.vri` updated and compilable with `virc`.
- [x] External consumer tests for `rand` and `crypto.rng` pass.
- [x] Full `./run_tests.sh min` passes (100%).
- [x] VPS validation (`./paper validate` and `./paper registry --check`) passes clean.
- [x] Verification REPORT `STLB-RPT-0004` accepted and `STLB-ISS-0034` closed.

## 14. Related Papers

- `STLB-ISS-0034` — source issue.
- `STLB-ISS-0031` — related registry naming issue.
- `VIR-SPC-0020` — VIR API Naming Standard.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-13 | Created and accepted implementation plan for STLB-ISS-0034 |
| 2026-10-13 | Linked STLB-RPT-0004 |
| 2026-10-13 | Completed implementation and verified in STLB-RPT-0004 |
