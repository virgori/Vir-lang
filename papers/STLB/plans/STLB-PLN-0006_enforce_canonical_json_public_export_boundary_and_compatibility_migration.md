---
id: "STLB-PLN-0006"
type: "PLAN"
domain: "STLB"
title: "Enforce canonical JSON public export boundary and compatibility migration"
status: "COMPLETED"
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
    - "STLB-ISS-0038"
  plans: []
  reports:
    - "STLB-RPT-0005"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "json"
  - "canonical-api"
  - "compatibility"
  - "migration"
---

# STLB-PLN-0006 — Enforce canonical JSON public export boundary and compatibility migration

## 1. Objective

This plan enforces the canonical public API boundary for the registered `json`
standard-library module in conformance with `VIR-SPC-0020` and `STLB-SPC-0001`,
resolving `STLB-ISS-0038`. It ensures that `include json` provides only the
approved canonical surface under `json.*` along with approved types and
constructors, moves legacy storage helpers (`json_obj_set`, `json_arr_push`,
etc.) and raw operations into the explicit compatibility module `json.json`
(`stdlib/vir/json/json.vri`), migrates maintained stdlib callers (`lsp.vri`) and
real external callers (`iching-vir`) to canonical `json.*`, and establishes
positive and negative consumer verification fixtures.

## 2. Source Issues

- `STLB-ISS-0038` — Raw JSON implementation helpers remain exported from the
  public stdlib surface.

## 3. Scope

### In Scope

- Audit and classify every symbol declared and exported by `stdlib/vir/data/json.vri`,
  `stdlib/vir/json.vri`, and `stdlib/vir/json/json.vri`.
- Restrict `stdlib/vir/data/json.vri` exports so that internal storage helpers
  (`json_obj_set`, `json_arr_push`, `json_obj_get`, `json_arr_get`, etc.) and
  generic global free functions (`set`, `push`, `get`, `at`, `len`, `clear`,
  `remove`, etc.) are internalized and not leaked through `include json`.
- Preserve the canonical public surface in `stdlib/vir/json.vri` (`json.*` via
  `json: JsonNamespace`, `JsonValue`, `JsonType`, `JsonNamespace`,
  `JSON_MAX_DOCUMENT_BYTES`, and approved constructor functions).
- Provide full backwards compatibility for legacy callers during the deprecation
  window via `json.json` (`stdlib/vir/json/json.vri`), including `json_obj_set`,
  `json_obj_get`, `json_arr_push`, and `json_arr_get` with documented OOB
  semantics (`json_null()` on OOB vs `Option.None` in canonical `json.at`).
- Migrate maintained stdlib internal callers (`stdlib/vir/lsp/lsp.vri`) to
  canonical `json.set`, `json.push`, `json.object`, `json.array`, etc.
- Migrate representative external downstream callers (`iching-vir`
  `libiching/presentation/hexagram_json.vri`) to canonical `json.*`.
- Author positive consumer tests (`tests/strict_v2/json_canonical_consumer_e2e.vri`),
  compatibility tests (`tests/strict_v2/json_compat_consumer_e2e.vri`), and
  negative rejection tests (`tests/strict_v2/json_raw_helpers_rejected.vri`
  expecting `E2002`).
- Update `stdlib/registry/json.md` migration maps and status to document the
  boundary enforcement and removal policy.

### Out of Scope

- Redesigning the RFC 8259 parser or serializer engine.
- Floating-point JSON number path (tracked separately under the float gate).
- Modifying compiler module resolution architecture (`stdlib.vri` remains
  authoritative).

## 4. Current Architecture

Currently:
- `stdlib/stdlib.vri` maps `json` to `json.vri`, `data.json` to `data/json.vri`,
  and `json.json` to `json/json.vri`.
- `stdlib/vir/json.vri` contains `include vir.data.json`.
- `stdlib/vir/data/json.vri` defines both internal parsing/serialization logic,
  `JsonNamespace`, and exports over 60 symbols at line 1856, including
  `json_obj_set`, `json_arr_push`, `json_obj_get`, `json_arr_get`, and free
  functions (`set`, `push`, `get`, `at`, `clear`, `remove`, `len`, etc.).
- Because `include json` splices declarations into consumer scope, an external
  program that only includes `json` can directly call `json_obj_set` and
  `json_arr_push`, bypassing the canonical `json.set` and `json.push` methods.
- `stdlib/vir/lsp/lsp.vri` uses `json_obj_set` (35 call sites) and
  `json_arr_push` (2 call sites) instead of `json.set` and `json.push`.

## 5. Proposed Architecture

Use a three-tier separation of concerns:

```text
┌────────────────────────────────────────────────────────────────────────┐
│                        External Consumer                               │
│                   include json / import json                           │
└───────────────────────────────────┬────────────────────────────────────┘
                                    │
                                    v
┌────────────────────────────────────────────────────────────────────────┐
│                 Canonical Facade: stdlib/vir/json.vri                  │
│  Exposes: json (JsonNamespace), JsonValue, JsonType, JsonNamespace,    │
│           JSON_MAX_DOCUMENT_BYTES, and approved constructors           │
│  Enforces: NO raw helpers (json_obj_set, json_arr_push, etc.)          │
│            NO generic free functions (set, push, get, len, clear, etc.)│
└───────────────────────────────────┬────────────────────────────────────┘
                                    │
                                    v
┌────────────────────────────────────────────────────────────────────────┐
│             Internal Engine: stdlib/vir/data/json.vri                  │
│  Implements RFC 8259 parser, serializer, tree structures, and          │
│  internal helpers (_json_obj_set, _json_arr_push, etc.)                │
│  JsonNamespace methods wrap internal helpers cleanly                   │
└───────────────────────────────────┬────────────────────────────────────┘
                                    │
                                    v
┌────────────────────────────────────────────────────────────────────────┐
│          Compatibility Module: stdlib/vir/json/json.vri (json.json)    │
│  Preserves legacy names for existing callers during migration:         │
│  json_obj_set, json_arr_push, json_obj_get, json_arr_get, etc.        │
│  Guarantees exact legacy OOB return behavior (json_null() on OOB)      │
└────────────────────────────────────────────────────────────────────────┘
```

1. **Internal Engine (`data/json.vri`)**:
   - Internal storage primitives renamed to `_json_obj_set`, `_json_obj_get`,
     `_json_arr_push`, `_json_arr_get`, `_json_arr_len`, `_json_obj_len`, etc.
   - `JsonNamespace` methods call these internal primitives directly.
   - Global free functions (`set`, `push`, `get`, `at`, `clear`, `remove`, `len`,
     etc.) removed from top-level `data/json.vri`.
   - Export list trimmed to only canonical types, namespace object, and approved
     constructors.

2. **Canonical Entry (`json.vri`)**:
   - Registered as `json` in `stdlib/stdlib.vri`.
   - Re-exports only canonical declarations.

3. **Compatibility Facade (`json/json.vri`)**:
   - Registered as `json.json` in `stdlib/stdlib.vri`.
   - Forwards legacy calls to canonical operations.
   - Preserves `json_arr_get` returning `JsonValue` (and `json_null()` on OOB).

## 6. Design Decisions

### Decision 1 — Internalize raw storage helpers and eliminate free namespace polluters

**Decision:** Internalize `json_obj_*` and `json_arr_*` with leading underscores
and remove free functions (`set`, `push`, `get`, etc.) from `data/json.vri`.

**Rationale:** Vir's `include` mechanism physically splices declarations into
the compilation unit. If free functions like `set` or `push` exist at the top level
of an included file, they pollute the consumer's global scope and bypass
canonical UFCS / method dispatch. Internalizing them ensures `include json` exposes
only the intended canonical surface.

**Alternatives considered:** Rely on documentation alone; rejected because
reproduction confirmed that raw helpers remain callable and actively used.

**Trade-offs:** Requires migrating internal callers that depended on raw names.

### Decision 2 — Retain raw helpers in the compatibility module `json.json`

**Decision:** Maintain `json_obj_set`, `json_arr_push`, `json_obj_get`, and
`json_arr_get` in `stdlib/vir/json/json.vri` (`json.json`).

**Rationale:** Downstream projects like `iching-vir` currently have 489 call
sites tracked under `ICH-ISS-0006`. Moving raw helpers to the compatibility
shim prevents breaking unmigrated consumers while enforcing clean boundaries
for all new code using `include json`.

**Alternatives considered:** Immediate total deletion; rejected because it
would break external consumers without an approved deprecation period.

**Trade-offs:** Retains a small wrapper footprint during the compatibility window.

### Decision 3 — Preserve distinct array indexing semantics between legacy and canonical APIs

**Decision:** Maintain `json.at(arr, idx) -> Option of (JsonValue)` (returning
`Option.None` on out-of-bounds) while compatibility `json_arr_get` returns
`JsonValue` (returning `json_null()` on out-of-bounds).

**Rationale:** `stdlib/registry/json.md` Decision D2 explicitly defines this
behavior change. Preserving the exact legacy behavior in the compatibility
wrapper ensures existing code does not suffer runtime behavioral divergence.

**Alternatives considered:** Coerce legacy `json_arr_get` to Option; rejected
because legacy callers expect direct `JsonValue`.

## 7. Implementation Plan

### Phase 1 — Internal Engine and Canonical Facade Alignment

- files/modules: `stdlib/vir/data/json.vri`, `stdlib/vir/json.vri`
- changes:
  - Internalize `json_obj_*` and `json_arr_*` storage helpers to `_json_obj_*`
    and `_json_arr_*`.
  - Update `JsonNamespace` methods to delegate to internal helpers.
  - Remove top-level free functions (`set`, `push`, `get`, `at`, `clear`,
    `remove`, `len`, `count`, `size`, `kind`, `contains`, `insert`, etc.).
  - Trim `export` declaration in `data/json.vri` and `json.vri` to canonical
    approved surface only.
- dependencies: None.
- expected result: `include json` no longer provides `json_obj_set` or `set`.

### Phase 2 — Compatibility Shim Expansion

- files/modules: `stdlib/vir/json/json.vri`
- changes:
  - Add compatibility wrappers for `json_obj_set`, `json_obj_get`,
    `json_arr_push`, `json_arr_get`, `json_arr_pop`, `json_arr_insert`,
    `json_arr_remove`, `json_arr_contains`, `json_arr_clear`, `json_obj_remove`,
    `json_obj_clear`, `json_obj_keys`, `json_obj_values`, `json_obj_entries`,
    `json_deep_equal`, `json_deep_clone`, and `json_obj_merge`.
  - Export all compatibility helpers.
- dependencies: Phase 1.
- expected result: Existing legacy callers can resolve all helpers via `include json.json`.

### Phase 3 — Migrate Maintained Internal Callers and Real External Consumer

- files/modules:
  - `stdlib/vir/lsp/lsp.vri`
  - `Desktop/Repo/iching-vir/libiching/presentation/hexagram_json.vri`
- changes:
  - Replace all `json_obj_set(...)` with `json.set(...)`.
  - Replace all `json_arr_push(...)` with `json.push(...)`.
  - Replace `json_object()` and `json_array()` with `json.object()` and
    `json.array()`.
- dependencies: Phase 1.
- expected result: Maintained callers compile cleanly without raw helper dependencies.

### Phase 4 — Consumer Verification Fixtures and Registry Update

- files/modules:
  - `tests/strict_v2/json_canonical_consumer_e2e.vri`
  - `tests/strict_v2/json_compat_consumer_e2e.vri`
  - `tests/strict_v2/json_raw_helpers_rejected.vri`
  - `run_tests.sh`
  - `stdlib/registry/json.md`
- changes:
  - Add positive E2E tests for `json.set`, `json.push`, `json.get`, `json.at`.
  - Add negative test proving `json_obj_set` is rejected with `E2002` under
    `include json`.
  - Add compatibility E2E test verifying `include json.json` works as intended.
  - Wire tests into `run_tests.sh` Group 3.
  - Update `stdlib/registry/json.md` migration status.
- dependencies: Phase 1–3.
- expected result: All tests pass, registry naming checks pass, and `./paper validate` succeeds.

## 8. Compatibility

- **Source compatibility**: Existing code using `include json` and calling
  canonical `json.*` is 100% compatible. Existing code relying on raw helpers
  can transition to `include json.json` during the migration window.
- **ABI**: Internal FFI and memory layouts of `JsonValue` remain identical.
- **Parser/language**: No changes to compiler language semantics.
- **LSP / Tooling**: LSP server (`lsp.vri`) is updated to use canonical `json.*`.
- **Runtime behavior**: `json.at` vs `json_arr_get` OOB semantics are strictly
  preserved.

## 9. Migration

1. Downstream consumers currently calling `json_obj_set` or `json_arr_push` with
   `include json` should replace them with `json.set` and `json.push`.
2. Consumers unable to immediately migrate can switch to `include json.json`
   during the deprecation window.
3. The compatibility wrappers in `json.json` will be maintained through the
   compatibility lifecycle before removal.

## 10. Validation Plan

- Verify `stdlib/vir/json.vri` and `stdlib/vir/json/json.vri` compile cleanly.
- Verify `stdlib/vir/lsp/lsp.vri` compiles cleanly with canonical `json.*`.
- Verify `stdlib/vir/test/json_matrix_vtest.vri` compiles and runs successfully.
- Verify positive consumer fixture `tests/strict_v2/json_canonical_consumer_e2e.vri` runs.
- Verify negative consumer fixture `tests/strict_v2/json_raw_helpers_rejected.vri`
  fails with `E2002`.
- Verify compatibility fixture `tests/strict_v2/json_compat_consumer_e2e.vri` runs.
- Verify real downstream consumer `iching-vir` compiles cleanly.
- Run `tools/check_registry_naming.py` on `stdlib/registry/json.md`.
- Run `./run_tests.sh min`.
- Run `./paper registry --check` and `./paper validate`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Downstream callers break when raw helpers removed from `include json` | High | Medium | Provide compatibility module `json.json` and document migration path |
| Behavioral regression in array indexing on OOB | Low | High | Explicitly test `Option.None` in `json.at` vs `json_null()` in `json_arr_get` |
| Internal stdlib modules fail to build | Low | High | Migrate `lsp.vri` and run `test_stdlib_modules.sh` |

## 12. Rollback Strategy

If regressions occur, the previous `data/json.vri` export declaration and
unprefixed helper names can be restored from git revision history without
affecting external data formats or compiler binaries.

## 13. Exit Criteria

- [x] Implementation completed across `data/json.vri`, `json.vri`, and `json/json.vri`.
- [x] `stdlib/vir/lsp/lsp.vri` migrated to canonical `json.*`.
- [x] Real external consumer (`iching-vir`) migrated and verified.
- [x] Positive, negative, and compatibility consumer test fixtures added and passing.
- [x] `./run_tests.sh min` passes 100%.
- [x] `stdlib/registry/json.md` updated and naming checks clean.
- [x] `./paper registry --check` and `./paper validate` pass.
- [x] Verification REPORT created and accepted.
- [x] `STLB-ISS-0038` and `STLB-PLN-0006` closed.

## 14. Related Papers

- `STLB-ISS-0038` — Raw JSON implementation helpers remain exported from the public stdlib surface.
- `STLB-ISS-0003` — The public JSON module fails ownership checking.
- `STLB-ISS-0031` — Standard library API specifications retain snake_case in canonical surfaces.
- `VIR-SPC-0020` — Public API naming standard.
- `ICH-ISS-0006` — Migrate I Ching JSON call sites to the canonical stdlib API.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-15 | Created plan to enforce canonical JSON export boundary and compatibility migration |
| 2026-10-15 | Linked STLB-RPT-0005 |
| 2026-10-15 | Verification accepted under STLB-RPT-0005; completed |
