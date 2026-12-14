---
id: "STLB-ISS-0038"
type: "ISSUE"
domain: "STLB"
title: "Raw JSON implementation helpers remain exported from the public stdlib surface"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-10-15"
updated: "2026-10-15"
owners:
  - "stdlib"
components:
  - "json"
  - "public-api"
  - "api-registry"
  - "compatibility"
  - "validation"
related:
  issues:
    - "STLB-ISS-0003"
  plans:
    - "STLB-PLN-0006"
  reports:
    - "STLB-RPT-0005"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "json"
  - "canonical-api"
  - "deprecation"
  - "migration"
---

# STLB-ISS-0038 — Raw JSON implementation helpers remain exported from the public stdlib surface

## 1. Summary

The registered `json` module provides the canonical namespace API, including
`json.set`, `json.push`, `json.get`, and `json.at`, but an external consumer can
still resolve raw implementation helpers such as `json_obj_set` from the same
public module. The canonical surface therefore exists without being enforced.

## 2. Context

`stdlib/stdlib.vri` maps the public module identity `json` to `json.vri`.
`stdlib/vir/json.vri` includes `vir.data.json`, whose export list still contains
raw object/array helpers and free compatibility aliases. The JSON API registry
already maps these names to `json.*` and states that free public aliases should
become internal or be removed after migration.

`STLB-ISS-0003` tracks JSON ownership/buildability, while `STLB-ISS-0031`
tracks global canonical naming governance. This issue owns the JSON-specific
export boundary, compatibility policy, migration gate, and removal evidence.

## 3. Expected Behavior

- `include json` exposes one documented canonical public surface under
  `json.*`, plus public types and constants intentionally approved by the API
  registry.
- Raw storage helpers such as `json_obj_set`, `json_obj_get`, `json_arr_push`,
  and `json_arr_get` are internal implementation details or explicitly bounded
  compatibility aliases with a documented removal policy.
- New consumers cannot accidentally choose raw helpers over the namespace API.
- Internal stdlib modules may share implementation primitives without making
  those primitives public to external consumers.
- `stdlib.vri` remains the owner of module identity; no compiler-side symbol
  registry or consumer-maintained copy is introduced.

## 4. Actual Behavior

`stdlib/vir/data/json.vri` explicitly exports both the canonical operations and
raw helpers, including `json_obj_get`, `json_obj_set`, `json_arr_get`, and
`json_arr_push`. Because the canonical entry includes that module, an external
file containing only `include json` can call both `json_obj_set(...)` and
`json.set(...)`; the active compiler accepts the file with zero diagnostics.

The registry migration map identifies `json.get`/`json.set` and
`json.at`/`json.push` as the public targets, but source visibility still permits
continued production use of the old surface.

## 5. Reproduction

Create `/private/tmp/stlb_json_raw_public_repro.vri`:

```vir
include json

func main:
    var obj = json.object()
    json_obj_set(obj, "legacy", json.number(1))
    json.set(obj, "canonical", json.number(2))
    out 0
end.
```

Run from the Vir-3.0 repository root:

```sh
./bin/virc /private/tmp/stlb_json_raw_public_repro.vri --check --json
rg -n '^export .*json_obj_set|json_arr_push' stdlib/vir/data/json.vri
rg -n 'json_obj_get.*json.get|json_arr_get.*json.at' stdlib/registry/json.md
```

Observed on 2026-10-15: compilation succeeds with `error_count: 0` and
`warning_count: 0`.

## 6. Evidence

- CONFIRMED: `stdlib/stdlib.vri:58` registers `json = json.vri`.
- CONFIRMED: `stdlib/vir/data/json.vri:1856` exports raw and canonical JSON
  operations in the same export declaration.
- CONFIRMED: the external reproduction using only `include json` compiles while
  calling both `json_obj_set` and `json.set`.
- CONFIRMED: `stdlib/vir/test/json_matrix_vtest.vri` exercises the namespace
  operations as the canonical API.
- CONFIRMED: `stdlib/registry/json.md` maps raw names to `json.*` and states
  that free public aliases are to become internal or be removed.
- OBSERVED: I Ching still has 489 raw `set`/`push` calls in maintained source;
  its consumer migration is tracked by `ICH-ISS-0006` in that repository.
- NOT_VERIFIED: the complete downstream caller inventory across external
  repositories and frozen release trees.

## 7. Scope

### Affected

- public exports of the registered `json` module;
- raw helper visibility in `stdlib/vir/data/json.vri` and compatibility facades;
- stdlib internal callers and maintained external conformance consumers;
- JSON API registry migration status and source-validation gates.

### Not affected / Unknown

- invention of new JSON parsing or serialization semantics;
- compiler module-resolution architecture;
- unrelated standard-library naming migrations;
- frozen releases unless a separate freeze/release task authorizes changes;
- immediate removal without an approved compatibility and consumer migration
  decision.

## 8. Impact

Documentation and tests teach the namespace API while the module continues to
accept raw helper calls. Code generators and users can therefore depend on
implementation spellings, increasing migration cost and preventing the stdlib
from changing JSON internals without breaking consumers.

## 9. Preliminary Analysis

- CONFIRMED: this is an export-boundary problem, not absence of `json.set`.
- CONFIRMED: the behavior is reachable from an external consumer through the
  registered `json` module.
- OBSERVED: the canonical entry uses an include-based facade over the data
  module, so simply documenting preferred names does not restrict visibility.
- HYPOTHESIS: a private implementation module plus an explicit canonical facade
  can preserve internal reuse while preventing transitive raw exports.
- NOT_VERIFIED: whether the active module system can express that boundary
  without migrating additional stdlib includes; the PLAN must test it before
  choosing an implementation.

## 10. Acceptance Criteria

- [x] Inventory every raw/free JSON symbol reachable through `include json`,
  classify it as canonical, compatibility-only, or internal, and identify all
  maintained stdlib callers.
- [x] Define an explicit compatibility window and removal decision for raw
  object/array helpers; do not silently break consumers.
- [x] Make the registered `json` entry expose only the approved canonical API
  after the compatibility gate, while retaining implementation access only
  where intentionally internal.
- [x] Migrate maintained stdlib callers and at least one real external consumer
  to `json.*` before raw aliases are removed.
- [x] Add a positive external-consumer test for `json.set`/`json.push` and a
  negative test proving raw helpers are not public at the removal stage.
- [x] Preserve documented missing/null/OOB behavior, especially the semantic
  difference between raw `json_arr_get` and canonical `json.at`.
- [x] Update `stdlib/registry/json.md` migration status and generated API reports
  to match the verified source surface.
- [x] Run JSON matrix, ownership checking, registry/schema checks, representative
  consumer tests, and stdlib/module resolver regressions.
- [x] `./paper registry --check` and `./paper validate` pass.
- [x] A VPS PLAN and verification REPORT link this ISSUE before closure.

## 11. Related Papers

### Issues

- `STLB-ISS-0003` — JSON ownership and buildability.
- `STLB-ISS-0031` — global public naming and validation governance.
- `ICH-ISS-0006` — downstream I Ching migration, maintained in `iching-vir`.

### Plans

- `STLB-PLN-0006` — Enforce canonical JSON public export boundary and compatibility migration.

### Reports

- `STLB-RPT-0005` — JSON public export boundary and compatibility migration verification report.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-15 | Opened from a successful external raw-helper visibility reproduction |
| 2026-10-15 | Linked STLB-PLN-0006 and transitioned to IMPLEMENTING |
| 2026-10-15 | Linked STLB-RPT-0005 |
| 2026-10-15 | Verification accepted under STLB-RPT-0005; closed |
