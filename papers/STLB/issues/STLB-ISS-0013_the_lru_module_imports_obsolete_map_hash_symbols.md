---
id: "STLB-ISS-0013"
type: "ISSUE"
domain: "STLB"
title: "The LRU module imports obsolete map hash symbols"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-10-09"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "collections"
  - "lru"
  - "map"
  - "imports"
related:
  issues:
    - "STLB-ISS-0026"
  plans:
    - "STLB-PLN-0029"
  reports:
    - "STLB-RPT-0029"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "lru"
  - "compile-failure"
  - "specialized-collection"
---

# STLB-ISS-0013 — The LRU module imports obsolete map hash symbols

## 1. Summary

The registered `collections.lru` standard-library module does not pass the active
compiler check. The first confirmed failure is `E2113` in
`stdlib/vir/collections/lru.vri:15`, so the module is not a usable release-qualified
dependency.

## 2. Context

`stdlib/stdlib.vri:204` publishes the module identity and maps it to the active source.
This issue records implementation buildability only; API design or missing
canonical documentation is tracked separately where applicable.

## 3. Expected Behavior

- `collections.lru` passes the active compiler's parser, name, type, and ownership
  checks through its registered identity.
- Exported behavior is callable from an external stdlib consumer.
- Focused positive and negative tests cover the repaired boundary.

## 4. Actual Behavior

The module imports `native_hash_i64`, which is not exported by the active map module.

## 5. Reproduction

```sh
rg -n '^collections\.lru\\s*=' stdlib/stdlib.vri
./bin/virc stdlib/vir/collections/lru.vri --check --json
```

Run from the repository root with the active `./bin/virc` on 2026-10-09.

## 6. Evidence

- CONFIRMED: `stdlib/stdlib.vri:204` registers the affected module.
- CONFIRMED: the command exits nonzero with `E2113` and points to
  `stdlib/vir/collections/lru.vri:15`.
- OBSERVED: the repository-wide module/resolver suite passes independently, so
  this reproduction is localized to the module or its direct dependencies.
- NOT_VERIFIED: downstream failures hidden by the first parser/name/type error
  and compatibility with unsupported targets.

## 7. Scope

### Affected

- `collections.lru` source, exports, dependencies, and focused consumers;
- regression coverage for the reported diagnostic;
- registry accuracy if the module cannot remain public.

### Not affected / Unknown

- unrelated stdlib modules;
- new Vir language semantics;
- performance work before correctness and buildability are restored.

## 8. Impact

The specialized LRU collection is registered but cannot be built or assessed for supported use.

## 9. Preliminary Analysis

- CONFIRMED: the registered source fails the current compiler.
- CONFIRMED: the failure is reproducible without changing compiler or stdlib
  source.
- HYPOTHESIS: the immediate failure is migration debt against current syntax or
  exported dependency names, not a resolver defect.
- NOT_VERIFIED: the complete set of semantic and runtime defects after the
  first failure is repaired.

## 10. Acceptance Criteria

- [x] The registered module passes `./bin/virc stdlib/vir/collections/lru.vri --check --json`
  with zero diagnostics on a newly built active compiler.
- [x] Public exports resolve from a consumer outside the module source
  directory through `stdlib/stdlib.vri`.
- [x] A focused regression test fails before the repair and passes afterward,
  including the relevant error or ownership path.
- [x] The repair uses current Vir syntax and explicitly exported dependency
  names; it does not rely on selective-import fail-open behavior.
- [x] Existing module/resolver and relevant stdlib test groups remain green.
- [x] Any API contract change is linked to the applicable API specification
  issue rather than being decided implicitly in this implementation issue.
- [x] A VPS PLAN and verification REPORT link this ISSUE before closure.

## 11. Related Papers

### Issues

- `STLB-ISS-0026`: The registered LRU module lacks a canonical API specification.

### Plans

- `STLB-PLN-0029`: Remediate LRU cache module dependencies and borrow semantics.

### Reports

- `STLB-RPT-0029`: Verified remediation of LRU cache module dependencies and borrow semantics.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-09 | Opened from the registered-stdlib compile audit with a direct compiler reproduction |
| 2026-10-09 | Linked STLB-ISS-0026 |
| 2026-11-03 | Resolved via STLB-PLN-0029; verified by STLB-RPT-0029 across -O0..-O3 |
| 2026-11-03 | Formally closed after satisfying acceptance audit gates and multi-tier test verification |
