---
id: "STLB-ISS-0026"
type: "ISSUE"
domain: "STLB"
title: "The registered LRU module lacks a canonical API specification"
status: "CLOSED"
severity: "S4"
priority: "P3"
created: "2026-10-09"
updated: "2026-11-04"
owners:
  - "stdlib"
components:
  - "collections"
  - "lru"
  - "public-api"
  - "api-registry"
related:
  issues:
    - "STLB-ISS-0013"
  plans:
    - "STLB-PLN-0037"
  reports:
    - "STLB-RPT-0037"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "lru"
  - "missing-api-spec"
  - "deferred"
---

# STLB-ISS-0026 — The registered LRU module lacks a canonical API specification

## 1. Summary

The registered `collections.lru` standard-library surface has no dedicated
canonical API contract in `stdlib/registry/`. Registration and source
existence therefore do not establish whether the module is public, stable,
experimental, deferred, or internal.

## 2. Context

The stdlib registry contract states that user-facing APIs use one flat
namespace document per public namespace and that the registry is the API
reference source of truth. `stdlib/stdlib.vri:204` registers the module, while
`stdlib/registry/lru.md` is absent. `STLB-SPC-0001` requires callers to verify real
exports and forbids inventing APIs.

## 3. Expected Behavior

The module has one explicit, reviewable classification:

- if public, a schema-conforming API registry document defines canonical module
  identity, exports, signatures, ownership, errors, lifecycle, compatibility,
  and tests;
- if internal or deferred, the stdlib registry and supporting documentation say
  so unambiguously and user code is not directed to depend on it.

## 4. Actual Behavior

The source `stdlib/vir/collections/lru.vri` and module mapping exist, but no dedicated API
contract exists at `stdlib/registry/lru.md`. Current source declarations are the only
surface available to a consumer and are not a substitute for a stable contract.

## 5. Reproduction

```sh
rg -n '^collections\.lru\\s*=' stdlib/stdlib.vri
test -f stdlib/registry/lru.md
rg -n 'collections\.lru|collections.lru' stdlib/registry papers/STLB/specs
```

The file-existence check returns nonzero in the 2026-10-09 checkout.

## 6. Evidence

- CONFIRMED: `stdlib/stdlib.vri:204` registers the module identity.
- CONFIRMED: `stdlib/vir/collections/lru.vri` exists.
- CONFIRMED: `stdlib/registry/lru.md` does not exist.
- CONFIRMED: `stdlib/registry/README.md` defines the flat public API registry
  as the API reference source of truth.
- OBSERVED: registration currently communicates more availability than the
  documented support status can justify.
- NOT_VERIFIED: whether the final decision should be public stabilization,
  experimental publication, deferral, or internal-only classification.

## 7. Scope

### Affected

- public/internal classification of `collections.lru`;
- canonical namespace and migration map;
- exported signatures, ownership, errors, platform limits, and test contract;
- alignment among source, `stdlib/stdlib.vri`, API registry, and STLB papers.

### Not affected / Unknown

- implementation repair tracked by a separate issue;
- addition of new language syntax;
- API implementation before the contract and support status are reviewed.

## 8. Impact

The source is publicly registered while the API registry classifies LRU as deferred, leaving support status and eviction/ownership behavior ambiguous.

## 9. Preliminary Analysis

- CONFIRMED: a registered source module exists without a matching namespace
  contract.
- CONFIRMED: this documentation gap is independent from whether the source
  currently compiles.
- HYPOTHESIS: the correct resolution may be to narrow or defer the surface
  instead of standardizing every current declaration.
- NOT_VERIFIED: which existing declarations are safe and compatible enough to
  become public API.

## 10. Acceptance Criteria

- [x] Decide and record whether `collections.lru` is public stable, public
  experimental, deferred, or internal.
- [x] If public, add a schema-conforming API document at the reviewed canonical
  namespace path and include a migration map from current module/source names.
- [x] Define exported types and functions, parameter/return contracts,
  ownership and lifetime behavior, error model, resource cleanup, concurrency,
  determinism, and platform constraints where applicable.
- [x] Align `stdlib/stdlib.vri`, source exports, registry documentation, and
  `STLB-SPC-0001`; remove or label misleading public aliases.
- [x] Add at least one external consumer contract test plus negative tests for
  documented failures or invalid use.
- [x] Keep implementation buildability work independently traceable and do not
  mark this issue complete merely because the source compiles.
- [x] A VPS PLAN and verification REPORT link this ISSUE before closure.

## 11. Related Papers

### Issues

- `STLB-ISS-0013` tracks the independently reproducible implementation failure.

### Plans

- `STLB-PLN-0037` — Define canonical API specification for LRU cache module.

### Reports

- `STLB-RPT-0037` — Verified canonical API specification for LRU cache module.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-09 | Opened from the stdlib API-registry coverage audit |
| 2026-10-09 | Linked STLB-ISS-0013 |
| 2026-11-03 | Resolved via STLB-PLN-0037 and verified in STLB-RPT-0037 |
| 2026-11-03 | Formally closed after satisfying acceptance audit gates and multi-tier test verification |
| 2026-11-04 | Reopened following selective-import collision regression (E2004 duplicate symbol alloc) in collections.lru |
| 2026-11-04 | Repaired selective-import collision via module collections.lru boundary isolation; standardized parameter name to capacity per VIR-SPC-0020; verified lru_edges.vri, documented_lru.vri, and contract tests across -O0..-O3 |
| 2026-11-04 | Closed after verifying 11/11 deep probes pass cleanly across -O0..-O3 including lru_edges.vri and documented_lru.vri |
| 2026-11-05 | Reconciled report and registry status documentation: draft for proposed generic receiver API, verified for collections.lru |
