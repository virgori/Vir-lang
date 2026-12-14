---
id: "STLB-PLN-0005"
type: "PLAN"
domain: "STLB"
title: "Standardize standard-library naming capability maturity and security gates"
status: "COMPLETED"
created: "2026-10-14"
updated: "2026-11-21"
owners:
  - "stdlib"
components:
  - "module-registry"
  - "api-registry"
  - "public-api"
  - "conformance"
  - "security"
  - "release-gate"
related:
  issues:
    - "STLB-ISS-0031"
    - "STLB-ISS-0035"
    - "STLB-ISS-0036"
    - "STLB-ISS-0066"
  plans: []
  reports:
    - "STLB-RPT-0010"
    - "STLB-RPT-0051"
    - "STLB-RPT-0055"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "standardization"
  - "naming"
  - "capability"
  - "security"
---

# STLB-PLN-0005 — Standardize standard-library naming capability maturity and security gates

## 1. Objective

Establish one auditable standard-library lifecycle from registered module to
canonical public name, implemented capability, compatibility policy, security
classification, and executed evidence. Roll out the model in reviewable waves
without bulk-renaming the library or promoting experimental surfaces based on
documentation alone.

## 2. Source Issues

- `STLB-ISS-0031` — canonical registry naming drift and missing naming gate.
- `STLB-ISS-0035` — incomplete conformance coverage and inconsistent maturity.
- `STLB-ISS-0036` — missing enforceable security/fail-closed gates.

Module-specific issues `STLB-ISS-0001` through `STLB-ISS-0030` remain
independent work items. This plan inventories and schedules them but does not
close them implicitly.

## 3. Scope

### In Scope

- all entries in `stdlib/stdlib.vri` and all `.vri` files under `stdlib/vir/`;
- public API registry schema, facade-to-module mapping, naming, maturity, and
  compatibility metadata;
- registry-derived compile/type/ownership/behavior coverage;
- high-risk crypto, TLS, auth, session, network/parser, FFI, and allocator
  boundaries;
- native verification, negative fixtures, release gates, and VPS evidence;
- migration order and deprecation policy for public naming changes.

### Out of Scope

- changing the Vir grammar or canonical language naming specification;
- treating compiler implementation files under `stdlib/vir/compiler/` as
  user-facing stdlib APIs;
- automatically renaming external ABI or protocol-defined identifiers;
- claiming formal security certification;
- closing existing module issues without their own acceptance evidence;
- a one-shot rewrite of all legacy `snake_case` symbols.

## 4. Current Architecture

The audit established four partially disconnected layers:

1. `stdlib/stdlib.vri` registers 358 Module IDs over 355 unique sources.
2. `stdlib/registry/*.md` contains 41 public facade contracts but no complete,
   validated mapping to the registered surface; 23 documents use the
   schema-undefined status `closed`.
3. Source exports retain substantial migration debt. Excluding explicit
   compiler/runtime/test/codegen/VSS/WIR trees, 1,461 of 2,210 exported tokens
   contain underscores. This is a candidate count, not a claim that every token
   is a public naming violation.
4. `tests/test_stdlib_modules.sh` checks 12 files, while the active registry
   maps 355 unique files. The current compiler baseline exits 1 without output,
   so the latest group-3 run cannot classify individual modules reliably.

Security policy is strongest in prose. X.509 currently fails closed, but TLS
verification flags are not applied in source, session IDs are predictable,
OAuth2 PKCE discards entropy failure, and crypto maturity metadata conflicts
with its own experimental gate.

## 5. Proposed Architecture

Use four authoritative artifacts with a native consistency gate:

```text
stdlib/stdlib.vri
  canonical Module ID -> physical source
           |
           v
stdlib/conformance/modules.tsv          (new)
  role | facade | maturity | compat | security tier | required evidence
           |                         |
           v                         v
stdlib/registry/*.md              tests/stdlib_contract/**
  public API contract             compile/behavior/security manifests
           \                         /
            \                       /
             native stdlib conformance gate
                       |
                       v
             per-module evidence + VPS REPORT
```

The conformance manifest does not replace module identity or API documentation.
It joins them and rejects drift. The native gate should live in an existing
verified runner where practical; if a dedicated tool is required, its exact
name and module registry must be approved during implementation.

Each module receives:

- `role`: `public`, `internal`, `test`, `tooling`, or `compatibility`;
- `maturity`: `blocked`, `experimental`, `draft`, `stable`, or `deprecated`;
- `compatibility`: current canonical symbol, legacy aliases, removal policy;
- `security`: `none`, `sensitive`, `unsafe`, or `reviewed`, plus threat model;
- evidence requirements: compile, type/borrow, unit/vector, negative, runtime,
  FFI, fuzz, performance, constant-time review, or multi-target checks.

## 6. Design Decisions

### Decision 1 — Restore the verification baseline before library migration

**Decision:** no module may be reclassified from failing or unknown to passing
until a canonical `bin/virc --version` and focused control fixtures work.

**Rationale:** the 3/69 group-3 result is dominated by a compiler that exits
without diagnostics; attributing those failures to stdlib would corrupt the
inventory.

**Alternatives considered:** continue static-only classification.

**Trade-offs:** delays implementation changes, but preserves trustworthy
evidence.

### Decision 2 — Inventory first, then migrate in compatibility waves

**Decision:** naming changes require an explicit facade/source mapping, caller
inventory, alias decision, removal window, and regression test before source
renames.

**Rationale:** `VIR-SPC-0020` requires compatibility review, and source exports
contain too much legacy debt for a safe global rewrite.

**Alternatives considered:** mechanical repository-wide camelCase conversion.

**Trade-offs:** slower rollout with substantially lower source/ABI break risk.

### Decision 3 — Capability and maturity are evidence-derived

**Decision:** `stable` is a computed eligibility state enforced by required
evidence, not an editorial label. Documentation completeness alone is `draft`,
not `closed` or `stable`.

**Rationale:** existing `closed` registry values conflate design completion
with implementation readiness.

**Alternatives considered:** retain per-document local status semantics.

**Trade-offs:** requires schema migration and temporary downgrades of optimistic
labels.

### Decision 4 — Contain security hazards before broad API polish

**Decision:** TLS verification, session IDs, OAuth2/PKCE, crypto maturity, and
unsafe primitive boundaries are the first implementation wave after baseline
recovery.

**Rationale:** a polished canonical name must not make an unsafe behavior easier
to adopt.

**Alternatives considered:** naming-first rollout across all modules.

**Trade-offs:** some naming inconsistencies remain longer in low-risk areas.

### Decision 5 — Native, registry-derived verification

**Decision:** extend the native verification stack and manifests; do not add a
new Python-only source of truth or a fixed semantic ceiling on module count,
exports, diagnostics, or results.

**Rationale:** repository policy requires native verification and growable or
exactly sized handling instead of arbitrary capacity limits.

**Alternatives considered:** expand the existing 12-element shell array.

**Trade-offs:** higher initial tool work, then lower maintenance drift.

## 7. Implementation Plan

### Phase 0 — Baseline recovery and evidence freeze

- files/modules: `bin/virc` build provenance, `compiler/src/**`,
  `compiler/generated/virc.vri`, `run_tests.sh`, current backend-convergence
  work;
- changes: finish or isolate the in-progress compiler changes, rebuild through
  the canonical workflow, verify `--version`, one positive control, one
  negative diagnostic control, compiler project ingestion, and module group;
- dependencies: current compiler/backend work must reach a reproducible state;
- expected result: stdlib failures once again have source-located diagnostics
  and can be classified independently from baseline failure.

### Phase 1 — Complete conformance inventory and schema

- files/modules: `stdlib/stdlib.vri`, new
  `stdlib/conformance/modules.tsv`, `stdlib/registry/SCHEMA.md`, all registry
  front matter, `papers/STLB/**`;
- changes: classify every Module ID and unmapped source; record intentional
  physical aliases; map public facades to registered sources; replace `closed`
  with the approved maturity vocabulary; attach compatibility and security
  tiers;
- dependencies: Phase 0 for executable checks; `VIR-SPC-0006` and
  `VIR-SPC-0020` remain normative;
- expected result: zero unclassified active Module IDs and zero invalid status
  values.

### Phase 2 — Native conformance and negative gates

- files/modules: `tests/test_stdlib_modules.sh`, `run_tests.sh`, native
  `vir-test`/`vir-pass-check` owners, new `tests/stdlib_contract/` manifests and
  fixtures;
- changes: replace the 12-file sample with manifest/registry-derived coverage;
  emit per-module `PASS`, `FAIL`, `BLOCKED`, `NOT_EXERCISED`; validate registry
  joins, maturity promotion, aliases, exports, and tests; seed invalid fixtures;
- dependencies: Phase 1 inventory;
- expected result: one deterministic command reports complete coverage without
  silent truncation or sample bias.

### Phase 3 — Immediate security containment

- files/modules: `stdlib/vir/tls/**`, `crypto/**`, `auth/oauth2.vri`,
  `web/session.vri`, security registry documents, focused test manifests;
- changes: apply and verify TLS peer/hostname policy; switch session IDs to
  fail-closed CSPRNG; propagate PKCE RNG failure; add verified query/form
  encoding; downgrade conflicting maturity labels; isolate raw/insecure APIs;
  preserve X.509 fail-closed behavior;
- dependencies: Phase 2 security-tier gate and usable native/FFI fixtures;
- expected result: unsafe or unverified surfaces cannot be promoted or silently
  succeed.

### Phase 4 — Naming migration by API cluster

- files/modules: `stdlib/registry/*.md`, affected `stdlib/vir/**`, external
  consumer fixtures, LSP completion/definition fixtures where exported names
  change;
- changes: finish `STLB-ISS-0031`; audit canonical fields across all registry
  docs; migrate in order: core result/option/collections, string/buffer,
  io/fs/path/process, data/encoding, net/web, math/AI, platform/tooling; retain
  legacy names only under explicit compatibility policy;
- dependencies: Phase 1 facade mapping and Phase 2 naming gate;
- expected result: no unclassified `snake_case`, arbitrary abbreviation, or
  `UPPER_SNAKE_CASE` remains in canonical public surfaces.

### Phase 5 — Capability completion by maturity tier

- files/modules: each public cluster plus its existing STLB issues and tests;
- changes: resolve compile/type/borrow errors; implement or remove planned
  stubs; add production-module behavior tests; document ownership, errors,
  bounds, targets, and FFI; promote only when all required evidence passes;
- dependencies: module-specific PLANs for issues whose solution changes public
  contracts;
- expected result: `stable` means compile-clean, behavior-tested, compatible,
  and security-eligible, while incomplete modules remain visibly blocked or
  experimental.

### Phase 6 — Release integration and closure evidence

- files/modules: release checklist, API reference generator, LSP metadata,
  `papers/STLB/reports/`, `papers/REGISTRY.yaml`;
- changes: run all required targets, capture per-criterion evidence, document
  deviations, create follow-up issues, and publish one or more REPORTs;
- dependencies: completed cluster waves;
- expected result: reviewers can trace each stable API from name and source to
  tests, security status, compatibility policy, and accepted report.

## 8. Compatibility

- Source compatibility: each rename receives an explicit keep/deprecate/remove
  decision; aliases are not automatic and must have tests and a sunset rule.
- ABI: FFI/native names remain unchanged unless a separate backend migration is
  approved; public wrappers absorb canonical naming changes.
- Parser/language: no grammar changes are planned.
- Serialized formats and protocols: wire names, HTTP headers, OAuth fields,
  X.509 fields, and external identifiers are preserved exactly.
- LSP: completion, hover, definition, and deprecation metadata change with each
  public rename, not later.
- Public behavior: security defaults may intentionally become stricter; such
  changes require migration notes and negative tests.

## 9. Migration

1. Freeze new public APIs that lack inventory and naming/security review.
2. Introduce inventory and validators without removing existing symbols.
3. Reclassify unsupported surfaces before changing implementation.
4. Land security containment with explicit behavior-change notes.
5. Migrate one API cluster at a time with external consumer fixtures.
6. Deprecate legacy aliases for a documented window; remove only in an
   approved breaking release.
7. Preserve `previous:` and migration-map provenance after removal.

## 10. Validation Plan

- baseline: `./bin/virc --version`, positive and negative control fixtures;
- module/resolver: `./run_tests.sh 3` and real registered-entry checks;
- inventory: native join validation over registry, conformance manifest,
  facade documents, exports, tests, and linked papers;
- naming: field-aware positive and seeded-negative registry/source fixtures;
- capability: production-module unit, integration, ownership, and multi-target
  contract rows, with explicit blocked outcomes;
- security: known-answer vectors, malformed inputs, entropy/backend failure,
  wrong-host/bad-cert TLS, session fixation/collision, OAuth delimiter
  injection, parser fuzzing, FFI link/runtime, and constant-time review;
- compatibility: old/new consumer fixtures and LSP deprecation behavior;
- governance: `./paper registry --check` and `./paper validate`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Compiler baseline hides or fabricates stdlib failures | High | High | Phase 0 controls and provenance before classification |
| Bulk rename breaks callers and UFCS resolution | High | High | Cluster waves, caller inventory, explicit alias policy |
| `stable` remains editorial rather than evidence-based | Medium | High | Native promotion gate and negative fixtures |
| Security warnings are treated as sufficient controls | Medium | Critical | Executable fail-closed and negative gates |
| Manifest duplicates and drifts from `stdlib.vri` | Medium | Medium | Native join validation; `stdlib.vri` remains identity authority |
| Fixed verifier capacities truncate large surfaces | Medium | High | Growable/exact sizing and beyond-former-capacity regression |
| Native backend behavior differs across targets | High | High | Target-specific FFI/runtime evidence and separate status |

## 12. Rollback Strategy

- Keep inventory/schema changes separate from behavior and rename waves.
- Revert one cluster wave without removing historical migration metadata.
- If a security fix cannot be completed safely, keep the module
  `blocked`/`experimental` and fail closed rather than restoring permissive
  behavior.
- Retain legacy aliases only when their prior behavior is safe and explicitly
  tested; otherwise require a breaking-change release decision.
- Never roll back by marking a failing or unverified surface `stable`.

## 13. Exit Criteria

- [x] Compiler and module verification baseline is reproducible and diagnostic.
- [x] Every active Module ID is classified and joined to source, facade,
  maturity, compatibility, security tier, and required evidence.
- [x] Registry status vocabulary and validators are consistent.
- [x] Complete registry-derived conformance coverage replaces the 12-file
  sample gate.
- [x] `STLB-ISS-0031`, `STLB-ISS-0035`, and `STLB-ISS-0036` acceptance criteria
  have direct evidence or explicitly linked follow-up issues (`STLB-ISS-0066`).
- [x] No affected security-sensitive module is stable without its threat-model
  and negative gates.
- [x] Naming migrations preserve approved compatibility and LSP behavior.
- [x] Module-specific unresolved work remains tracked (`STLB-ISS-0061`,
  `STLB-ISS-0062`, `STLB-ISS-0063`, `STLB-ISS-0066`) and is not hidden by the
  program-level report.
- [x] `./paper registry --check` and `./paper validate` pass.
- [x] One or more accepted REPORTs (`STLB-RPT-0010`, `STLB-RPT-0055`) record
  actual implementation, deviations, limitations, and target coverage.

## 14. Related Papers

- `VIR-SPC-0006` — module/registry identity.
- `VIR-SPC-0020` — public API naming standard.
- `STLB-SPC-0001` — standard-library API resolution guidance.
- `STLB-SPC-0002` — allocator thread-safety contract.
- `STLB-ISS-0031` — naming drift.
- `STLB-ISS-0035` — conformance and maturity coverage.
- `STLB-ISS-0036` — security gates.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-14 | Created from the library-wide naming, capability, maturity, and security audit |
| 2026-11-21 | Approved for full execution of Phases 1–3 closing reopened `STLB-ISS-0035` and `STLB-ISS-0036` with native conformance inventory, registry-derived verifier, and executable security/fail-closed gates |
| 2026-11-21 | Completed with `STLB-RPT-0055` closing `STLB-ISS-0035` and `STLB-ISS-0036`; remaining 238 compile-blocked modules delegated to `STLB-ISS-0066` |
