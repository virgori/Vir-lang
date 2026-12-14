---
id: "STLB-ISS-0023"
type: "ISSUE"
domain: "STLB"
title: "The snapshot test module lacks a canonical API specification"
status: "CLOSED"
severity: "S4"
priority: "P1"
created: "2026-10-09"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "test"
  - "snapshot"
  - "developer-tooling"
  - "api-registry"
related:
  issues:
    - "STLB-ISS-0010"
  plans:
    - "STLB-PLN-0020"
  reports:
    - "STLB-RPT-0020"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "snapshot"
  - "missing-api-spec"
  - "testing"
---

# STLB-ISS-0023 — The snapshot test module lacks a canonical API specification

## 1. Summary

The registered `test.snapshot` standard-library surface has no dedicated
canonical API contract in `stdlib/registry/`. Registration and source
existence therefore do not establish whether the module is public, stable,
experimental, deferred, or internal.

## 2. Context

The stdlib registry contract states that user-facing APIs use one flat
namespace document per public namespace and that the registry is the API
reference source of truth. `stdlib/stdlib.vri:187` registers the module, while
`stdlib/registry/snapshot.md` is absent. `STLB-SPC-0001` requires callers to verify real
exports and forbids inventing APIs.

## 3. Expected Behavior

The module has one explicit, reviewable classification:

- if public, a schema-conforming API registry document defines canonical module
  identity, exports, signatures, ownership, errors, lifecycle, compatibility,
  and tests;
- if internal or deferred, the stdlib registry and supporting documentation say
  so unambiguously and user code is not directed to depend on it.

## 4. Actual Behavior

The source `stdlib/vir/test/snapshot.vri` and module mapping exist, but no dedicated API
contract exists at `stdlib/registry/snapshot.md`. Current source declarations are the only
surface available to a consumer and are not a substitute for a stable contract.

## 5. Reproduction

```sh
rg -n '^test\.snapshot\\s*=' stdlib/stdlib.vri
test -f stdlib/registry/snapshot.md
rg -n 'test\.snapshot|test.snapshot' stdlib/registry papers/STLB/specs
```

The file-existence check returns nonzero in the 2026-10-09 checkout.

## 6. Evidence

- CONFIRMED: `stdlib/stdlib.vri:187` registers the module identity.
- CONFIRMED: `stdlib/vir/test/snapshot.vri` exists.
- CONFIRMED: `stdlib/registry/snapshot.md` does not exist.
- CONFIRMED: `stdlib/registry/README.md` defines the flat public API registry
  as the API reference source of truth.
- OBSERVED: registration currently communicates more availability than the
  documented support status can justify.
- NOT_VERIFIED: whether the final decision should be public stabilization,
  experimental publication, deferral, or internal-only classification.

## 7. Scope

### Affected

- public/internal classification of `test.snapshot`;
- canonical namespace and migration map;
- exported signatures, ownership, errors, platform limits, and test contract;
- alignment among source, `stdlib/stdlib.vri`, API registry, and STLB papers.

### Not affected / Unknown

- implementation repair tracked by a separate issue;
- addition of new language syntax;
- API implementation before the contract and support status are reviewed.

## 8. Impact

Snapshot naming, serialization, update policy, filesystem behavior, and deterministic comparison semantics are undefined.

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

- [x] Decide and record whether `test.snapshot` is public stable, public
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

- `STLB-ISS-0010` tracks the independently reproducible implementation failure.

### Plans

- `STLB-PLN-0020`: Repair snapshot test module and define canonical API contract

### Reports

- `STLB-RPT-0020`: Snapshot test module and API contract verification report

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-09 | Opened from the stdlib API-registry coverage audit |
| 2026-10-09 | Linked STLB-ISS-0010 |
| 2026-11-03 | Resolved via STLB-PLN-0020 and STLB-RPT-0020 with published stdlib/registry/snapshot.md and test_stdlib_snapshot_contract |
| 2026-11-03 | Formally closed after satisfying acceptance audit gates and multi-tier test verification |
