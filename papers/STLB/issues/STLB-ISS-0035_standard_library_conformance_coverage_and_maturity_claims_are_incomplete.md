---
id: "STLB-ISS-0035"
type: "ISSUE"
domain: "STLB"
title: "Standard-library conformance coverage and maturity claims are incomplete"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-10-14"
updated: "2026-12-07"
owners:
  - "stdlib"
components:
  - "module-registry"
  - "api-registry"
  - "conformance"
  - "maturity"
  - "verification"
related:
  issues:
    - "STLB-ISS-0041"
    - "STLB-ISS-0066"
    - "STLB-ISS-0075"
    - "VIRC-ISS-0096"
  plans:
    - "STLB-PLN-0005"
  reports:
    - "STLB-RPT-0051"
    - "STLB-RPT-0055"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "audit"
  - "coverage"
  - "release-gate"
---

# STLB-ISS-0035 — Standard-library conformance coverage and maturity claims are incomplete

## 1. Summary

The active standard-library registry contains hundreds of modules, but the
repository has no single machine-readable inventory that joins module identity,
public/private role, API contract, maturity, compatibility policy, security
classification, and executed verification. Existing smoke and naming gates
cover only selected modules, while API registry documents use maturity states
that do not conform to their own schema.

## 2. Context

`stdlib/stdlib.vri` is the authoritative module-to-source registry.
`stdlib/registry/*.md` is the public API-reference source of truth, and
`stdlib/registry/SCHEMA.md` defines its format. `tests/test_stdlib_modules.sh`
is the current standalone frontend smoke gate used by `./run_tests.sh 3`.

The repository already tracks individual compile, ownership, and API-spec gaps
in `STLB-ISS-0001` through `STLB-ISS-0030`. This issue covers the missing
library-wide coverage and maturity control; it does not replace those
module-specific issues.

## 3. Expected Behavior

- Every active registry entry has a machine-checkable role: public API,
  internal runtime/tooling, test-only, or compatibility-only.
- Every public module is linked to its canonical API contract, maturity state,
  compatibility policy, and verification evidence.
- Maturity values use one authoritative vocabulary and cannot claim `stable`
  unless compile, type, ownership, behavior, compatibility, and applicable
  security gates pass.
- Frontend smoke derives from the active registry or a complete manifest, not
  a hand-maintained sample list.
- A failing compiler baseline is reported separately from per-module failures.
- Test output identifies pass, fail, blocked, and not-exercised modules without
  converting absence of evidence into success.

## 4. Actual Behavior

The 2026-10-14 audit found:

- `stdlib/stdlib.vri` contains 358 mappings to 355 unique `.vri` files. Three
  physical runtime files have two registered identities each.
- `stdlib/vir/` contains 477 `.vri` files; 122 are not mapped by the active
  stdlib registry. Most are compiler or test sources, but the role is not
  recorded in a complete machine-readable inventory.
- `tests/test_stdlib_modules.sh` hard-codes 12 files, covering 3.4% of the 355
  unique mapped files.
- `stdlib/registry/` contains 41 API registry documents. Their first
  front-matter status values are 23 `closed`, 10 `stable`, and 8 `draft`, while
  `SCHEMA.md` permits only `draft`, `stable`, or `deprecated`.
- After excluding the explicit internal prefixes `compiler`, `rt`, `test`,
  `codegen`, `vss`, and `wir`, 249 of 284 registered candidate Module IDs have
  no exact same-named registry document. Six registry facade names have no
  exact registered Module ID. Some mismatches are intentional facades, but no
  deterministic relation records that fact.
- 30 STLB issues remain unresolved: one `TRIAGED` and 29 `OPEN`.
- 61 `.vri` files exist under `stdlib/vir/test/`; none is referenced directly
  by path from `run_tests.sh`. Indirect reachability was not established by
  this audit.

## 5. Reproduction

From the repository root:

```sh
awk -F= '/^[^#].*=/{print $1, $2}' stdlib/stdlib.vri
rg --files stdlib/vir -g '*.vri'
sed -n '1,220p' tests/test_stdlib_modules.sh
rg -n '^status:' stdlib/registry/*.md
./paper list --domain STLB --type ISSUE
./run_tests.sh 3
./bin/virc --version
```

On 2026-10-14, `./run_tests.sh 3` reported 3/69 PASS and 66 failures. The
concurrent `./bin/virc --version` command returned exit code 1 with no output,
and positive and negative tests both lacked compiler diagnostics. Therefore the
run confirms a broken verification baseline, not 66 independent stdlib defects.

## 6. Evidence

- CONFIRMED: all 358 registry targets exist.
- CONFIRMED: the registry has duplicate physical targets for `alloc` /
  `rt.alloc`, `syscall` / `rt.syscall`, and `string_rt` / `rt.string`.
- CONFIRMED: the standalone stdlib smoke gate enumerates only 12 files.
- CONFIRMED: 23 API documents use the schema-undefined `closed` status.
- CONFIRMED: `run_tests.sh` has no direct path reference to any of the 61
  sources under `stdlib/vir/test/`.
- OBSERVED: the current compiler executable exits 1 without version output and
  causes broad empty-output test failures.
- HYPOTHESIS: legacy wave reports and per-cluster conventions allowed maturity
  vocabulary and evidence requirements to diverge.
- NOT_VERIFIED: which stdlib test sources are reached indirectly through a
  registered aggregator.
- NOT_VERIFIED: full per-module compile/runtime status while the compiler
  baseline is broken.

## 7. Scope

### Affected

- `stdlib/stdlib.vri` identity coverage and duplicate-target policy;
- `stdlib/registry/SCHEMA.md` and all public API registry documents;
- stdlib compile, type, ownership, behavior, and compatibility verification;
- maturity and release-readiness claims;
- reporting that joins module, API, tests, and linked VPS evidence.

### Not affected / Unknown

- compiler implementation defects that caused the current baseline failure;
- automatic closure of existing module-specific STLB issues;
- immediate renaming or removal of public symbols;
- package-manager or third-party library policy.

## 8. Impact

Maintainers cannot reliably answer which registered modules are public,
supported, compile-clean, behavior-tested, security-reviewed, or safe to teach.
Selective green gates can be mistaken for library-wide readiness, and invalid
maturity vocabulary prevents downstream tooling from enforcing a consistent
release policy.

## 9. Preliminary Analysis

- CONFIRMED: identity, API contract, maturity, and test evidence are distributed
  across files without a complete validated join.
- CONFIRMED: the current smoke gate's 12-file sample is not proportional to the
  355-file active registry surface.
- CONFIRMED: current verification cannot establish per-module health until the
  compiler baseline is restored.
- CONFIRMED: `stdlib/registry/string.md` was corrected from `stable` to `draft`
  because strict `fromBytes`, UTF-8-safe `byteSlice`, and full Unicode
  case/trim semantics remain incomplete. A canonical executable consumer now
  prevents the implemented String facade from being treated as documentation-
  only evidence.
- HYPOTHESIS: a registry-derived conformance manifest and native validator can
  replace manual sample lists without changing module resolution semantics.
- NOT_VERIFIED: the final public/internal classification of every Module ID.

## 10. Acceptance Criteria

- [x] Define one machine-readable conformance inventory for every active
  stdlib Module ID, including canonical source, role, maturity, compatibility,
  contract document, security tier, and required tests.
- [x] Validate the inventory against `stdlib/stdlib.vri`; reject missing,
  duplicate, stale, or unclassified entries and document intentional aliases.
- [x] Reconcile `stdlib/registry/SCHEMA.md` with every registry document so all
  maturity values are valid and have enforceable promotion gates.
- [x] Replace the 12-file smoke sample with registry-derived or complete
  manifest coverage, with explicit `PASS`, `FAIL`, `BLOCKED`, and
  `NOT_EXERCISED` outcomes.
- [x] Keep compiler-baseline failure separate from per-module conformance
  results and preserve diagnostics for both positive and negative tests.
- [x] Classify every public candidate module as documented public surface,
  internal-only, compatibility-only, or intentionally deferred.
- [x] Triage all unresolved STLB issues against the inventory without closing
  them solely because a broad gate passes.
- [x] Add deterministic negative fixtures for invalid maturity values,
  unclassified modules, missing contracts, and stale test mappings.
- [x] Run `./run_tests.sh 3`, focused stdlib contract suites,
  `./paper registry --check`, and `./paper validate` on a working compiler
  baseline.
- [x] A VPS PLAN and accepted REPORT map verification evidence to each
  criterion before resolution.

## 11. Related Papers

### Issues

- `STLB-ISS-0001` through `STLB-ISS-0030` retain module-specific ownership.
- `STLB-ISS-0031` owns canonical public naming drift.
- `STLB-ISS-0036` owns security-sensitive fail-closed gaps.
- `STLB-ISS-0066` tracks remediation of the 238 empirically compile-blocked stdlib modules.

### Plans

- `STLB-PLN-0005` — standardization and rollout plan.

### Reports

- `STLB-RPT-0051` — superseded earlier report.
- `STLB-RPT-0055` — accepted verification report closing this issue.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-14 | Opened from the library-wide registry, maturity, and verification coverage audit |
| 2026-10-14 | Linked STLB-PLN-0005 |
| 2026-10-16 | Downgraded the incomplete String facade to draft, added canonical Unicode lane coverage, and verified standalone stdlib 14/14, Group 3 77/77, Group 12 24/24, Group 28 9/9, and full suite 1353/1353; issue remains open for complete inventory coverage |
| 2026-10-23 | Linked STLB-ISS-0041 |
| 2026-10-28 | Linked VIRC-ISS-0096 |
| 2026-11-11 | Closed by STLB-RPT-0051 following registry schema conformance and maturity audit |
| 2026-11-12 | Reopened due to missing conformance inventory, hardcoded smoke list, and unverified registry maturity claims |
| 2026-11-21 | Closed by STLB-RPT-0055 after landing `stdlib/conformance/` (394 active Module IDs, 4 aliases, 129 unmapped files), native verifier `bin/vir-stdlib-check`, reconciled `stdlib/registry/*.md`, 9/9 negative/capacity gates, and follow-up `STLB-ISS-0066` |
| 2026-12-07 | Linked STLB-ISS-0075 |
