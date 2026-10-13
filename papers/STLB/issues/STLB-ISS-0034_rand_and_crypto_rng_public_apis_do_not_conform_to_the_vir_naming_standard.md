---
id: "STLB-ISS-0034"
type: "ISSUE"
domain: "STLB"
title: "The rand and crypto.rng public APIs do not conform to the Vir naming standard"
status: "CLOSED"
severity: "S2"
priority: "P1"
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
    - "STLB-ISS-0031"
  plans:
    - "STLB-PLN-0004"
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

# STLB-ISS-0034 — The rand and crypto.rng public APIs do not conform to the Vir naming standard

## 1. Summary

The registered `rand` and `crypto.rng` modules expose inconsistent public
names, redundant facades, abbreviated public parameters, and legacy
`snake_case` symbols without a closed compatibility contract. The surface does
not conform to `VIR-SPC-0020`, and the current migration documentation does not
preserve the ownership distinction between allocating random bytes and filling
a caller-owned buffer.

## 2. Context

`VIR-SPC-0020` requires `lowercase` or `camelCase` for public functions,
methods, parameters, modules, and constants; `PascalCase` for types; complete
words instead of arbitrary abbreviations; and an explicit compatibility plan
for breaking renames.

The active stdlib registry maps `rand` to `rand/rand.vri` and `crypto.rng` to
`crypto/rng.vri`. Module identity belongs to `stdlib/stdlib.vri` and the stdlib
resolver. This issue does not add compiler-owned module aliases or duplicate a
module registry in consumers.

The two modules also have different security contracts:

- `rand` is a deterministic, non-cryptographic xoshiro256** PRNG;
- `crypto.rng` obtains operating-system entropy and must fail closed;
- a naming migration must not make these sources interchangeable or allow a
  security-sensitive caller to fall back from `crypto.rng` to `rand`.

`STLB-ISS-0031` tracks the repository-wide registry naming gate. This issue
tracks the concrete PRNG/CSPRNG public surface, migration map, and entropy
boundary.

## 3. Expected Behavior

- The canonical module identities remain `rand` and `crypto.rng` and are
  resolved from `stdlib/stdlib.vri`.
- Every canonical public type, function, method, parameter, and constant
  follows `VIR-SPC-0020`.
- Names do not repeat an already established namespace merely to simulate
  hierarchy; receiver-style operations use one coherent UFCS-compatible
  surface where supported.
- Allocating bytes and filling caller-owned storage have distinct names,
  signatures, ownership contracts, and migration entries.
- Legacy names are either compatibility-only wrappers with an approved removal
  policy or are removed through an explicit breaking-change plan. They are not
  co-presented as equal canonical APIs.
- The public names make the non-cryptographic `rand` versus OS-entropy
  `crypto.rng` boundary unambiguous.

## 4. Actual Behavior

`stdlib/vir/rand/rand.vri` exports a predominantly `snake_case` surface,
including `rng_new`, `rng_from_time`, `rng_next_u64`, `rng_range_i64`,
`rng_fill_bytes`, `random_u64`, and `seed_random`. It additionally exports
`rand_bytes`, `rand_float`, `rand_int`, and `rand_u32`, although those symbols
are not declared in the module.

`stdlib/vir/crypto/rng.vri` correctly identifies `bytes` and `fill` as the
canonical operations, but it also:

- uses abbreviated public parameters `buf` and `len`;
- exports `CSPRNG_128_BYTES` and `CSPRNG_256_BYTES`, which violate the public
  constant casing rule;
- exports legacy `crypto_random_bytes`, `csprng_fill`, `csprng_128`, and
  `csprng_256` beside the canonical operations;
- exports both direct functions and an `RngNamespace`/`rng` facade for the same
  operations;
- is re-exported by `crypto.mod` with the legacy names still exposed.

The current registry migration row groups `crypto_random_bytes` and
`csprng_fill` with both `crypto.rng.bytes` and `crypto.rng.fill`. In source,
both legacy functions mutate caller-provided storage and therefore correspond
to `fill`, while `bytes` allocates and returns owned storage. The grouped row is
not a lossless migration contract.

No canonical `stdlib/registry/rand.md` exists, so the intended replacement
names, signatures, compatibility window, ownership, determinism, and security
boundary are not specified in one source of truth.

## 5. Reproduction

Run from the repository root:

```sh
rg -n '^rand\s*=|^crypto\.rng\s*=' stdlib/stdlib.vri
rg -n '^func .*_|^export .*_|^const [A-Z][A-Z0-9_]*' \
  stdlib/vir/rand/rand.vri stdlib/vir/crypto/rng.vri stdlib/vir/crypto/mod.vri
rg -n '\b(buf|len)\b' stdlib/vir/crypto/rng.vri
rg -n 'crypto_random_bytes|csprng_fill|crypto\.rng\.bytes|crypto\.rng\.fill' \
  stdlib/registry/crypto.md stdlib/vir/crypto/rng.vri stdlib/vir/crypto/mod.vri
test -f stdlib/registry/rand.md
```

The file-existence check returns nonzero in the 2026-10-13 checkout.

## 6. Evidence

- CONFIRMED: `stdlib/stdlib.vri:102` registers `rand`; line 235 registers
  `crypto.rng`.
- CONFIRMED: `stdlib/vir/rand/rand.vri:175-180` exports the `snake_case`
  surface and four undeclared `rand_*` names.
- CONFIRMED: `stdlib/vir/crypto/rng.vri:130-169` exports direct canonical
  functions, legacy functions, constants, and a second namespace facade.
- CONFIRMED: `stdlib/vir/crypto/mod.vri:25-29` imports and re-exports legacy
  RNG names from the umbrella module.
- CONFIRMED: `stdlib/registry/crypto.md` declares `crypto.rng.bytes` and
  `crypto.rng.fill` as targets and forbids falling back to `rand`.
- CONFIRMED: `stdlib/registry/rand.md` is absent.
- CONFIRMED: `VIR-SPC-0020` forbids new public `snake_case` and
  `UPPER_SNAKE_CASE`, applies naming rules to public parameters, and requires
  compatibility review before renaming public APIs.
- OBSERVED: the registered `rand` implementation is intended for testing,
  fuzzing, simulation, and non-secret randomization, while `crypto.rng` is the
  security-sensitive entropy surface.
- NOT_VERIFIED: which existing external callers depend on each legacy export;
  that inventory is required before implementation renames.

## 7. Scope

### Affected

- canonical naming and API registry contracts for `rand` and `crypto.rng`;
- `rand`, `crypto.rng`, and `crypto.mod` exports;
- public function, method, parameter, type, and constant names;
- migration and compatibility policy for existing `rng_*`, `random_*`,
  `rand_*`, `csprng_*`, and `crypto_random_*` symbols;
- ownership language for allocate-versus-fill operations;
- callers that select deterministic PRNG or OS entropy by public API name;
- tests and validation preventing naming regression or entropy-boundary drift.

### Not affected / Unknown

- replacement of xoshiro256** with a different non-cryptographic algorithm;
- a claim that basic distribution tests certify cryptographic security;
- compiler-owned module registries or compiler aliases;
- native/FFI symbol spelling when explicitly classified as external ABI;
- automatic retention of every legacy alias without a compatibility decision;
- unrelated crypto primitives.

## 8. Impact

Users cannot infer one stable naming family for random generation, generated
documentation may publish undeclared or legacy names as canonical, and a
lossy migration map can change an operation from caller-buffer mutation to
owned allocation. In security-sensitive code, ambiguous RNG naming also raises
the risk that deterministic PRNG output is used where OS entropy is required.

## 9. Preliminary Analysis

- CONFIRMED: the current `rand` export surface violates the public function
  naming rule throughout.
- CONFIRMED: `crypto.rng.bytes` and `crypto.rng.fill` themselves satisfy the
  one-word function rule, but their public parameter names, exported constants,
  compatibility exports, and duplicate facade remain unresolved.
- CONFIRMED: `crypto_random_bytes(buffer, length)` and
  `csprng_fill(buffer, length)` semantically migrate to `crypto.rng.fill`, not
  to the allocating `crypto.rng.bytes` operation.
- HYPOTHESIS: a canonical `rand` surface can remove redundant `rng` prefixes
  under the module or receiver context, for example `nextU64`, `rangeI64`,
  `fillBytes`, and `randomU64`; exact names must be locked in the API registry
  before source renames.
- HYPOTHESIS: `CSPRNG_128_BYTES` and `CSPRNG_256_BYTES` need not remain public
  if callers can request explicit lengths through `bytes`; if retained, they
  require compliant names and documented meaning.
- NOT_VERIFIED: whether the `RngNamespace` facade is needed for current module
  namespace resolution or can be removed without compatibility impact.

## 10. Acceptance Criteria

- [x] Inventory every exported symbol and every in-repository and external
  caller before approving source-level renames.
- [x] Add a schema-conforming `stdlib/registry/rand.md` defining the canonical
  non-cryptographic API, deterministic seeding contract, state ownership,
  thread behavior, error behavior, and explicit prohibition on secret use.
- [x] Update the `crypto.rng` registry contract with exact signatures and
  public parameter names such as `buffer` and `length`, not undocumented
  abbreviations.
- [x] Lock one canonical naming family conforming to `VIR-SPC-0020`: public
  values/functions/methods/constants use lowercase or `camelCase`; public
  types use `PascalCase`; no redundant namespace prefixes remain.
- [x] Decide whether each exported constant is public. Remove it from the
  public surface or rename and document it according to the lowercase/
  `camelCase` constant rule.
- [x] Replace the grouped crypto RNG migration row with a one-to-one map that
  sends caller-buffer legacy APIs to `crypto.rng.fill` and allocating APIs to
  `crypto.rng.bytes`.
- [x] Select exactly one canonical access path for each crypto RNG operation;
  classify `RngNamespace`/`rng`, direct functions, and umbrella re-exports as
  canonical, compatibility-only, internal, or removed.
- [x] Remove the four undeclared `rand_*` exports or implement and classify
  them through the approved registry contract; an export may not name a
  missing declaration.
- [x] Preserve `rand` and `crypto.rng` as resolver-owned module IDs in
  `stdlib/stdlib.vri`; do not add their module inventory to the compiler or to
  consumer libraries.
- [x] Provide a reviewed compatibility window and deprecation/removal plan for
  every retained legacy `snake_case` name. Do not generate aliases
  automatically.
- [x] Migrate security-sensitive callers to `crypto.rng` and deterministic
  testing/simulation callers to `rand`; add a negative check preventing a
  `crypto.rng` fallback to `rand`.
- [x] Add external consumer tests covering every canonical public symbol,
  deterministic same-seed behavior for `rand`, allocate-versus-fill ownership,
  entropy-source failure propagation, and legacy names only for the approved
  compatibility window.
- [x] Extend the deterministic naming validation from `STLB-ISS-0031` to reject
  unclassified `snake_case`, abbreviated public parameters, and
  `UPPER_SNAKE_CASE` constants in these canonical registry entries.
- [x] Run module-resolution checks, stdlib compile/type/ownership tests,
  consumer tests, `./paper registry --check`, and `./paper validate`.
- [x] A VPS PLAN and verification REPORT link this ISSUE before closure.

## 11. Related Papers

### Issues

- `STLB-ISS-0031` — repository-wide canonical naming drift and validation.

### Plans

- `STLB-PLN-0004` — implementation plan for rand and crypto.rng naming alignment.

### Reports

- `STLB-RPT-0004` — verification report confirming implementation and passing gates.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-13 | Opened from the stdlib entropy and PRNG API audit |
| 2026-10-13 | Linked STLB-PLN-0004 |
| 2026-10-13 | Linked STLB-RPT-0004 |
| 2026-10-13 | Closed after full verification in STLB-RPT-0004 |
