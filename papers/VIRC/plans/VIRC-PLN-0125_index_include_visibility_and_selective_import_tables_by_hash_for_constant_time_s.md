---
id: "VIRC-PLN-0125"
type: "PLAN"
domain: "VIRC"
title: "Index include-visibility and selective-import tables by hash for constant-time semantic name lookup"
status: "COMPLETED"
created: "2026-12-13"
updated: "2026-12-13"
owners:
  - "compiler"
components:
  - "semantic/names"
related:
  issues:
    - "VIRC-ISS-0147"
  plans: []
  reports:
    - "VIRC-RPT-0152"
supersedes: null
superseded_by: null
tags:
  - "performance"
---

# VIRC-PLN-0125 — Index include-visibility and selective-import tables by hash for constant-time semantic name lookup

## 1. Objective

Remove the linear scans over the include and selective-import tables from semantic name lookup.

## 2. Source Issues

- VIRC-ISS-0147

## 3. Scope

### In Scope
- Hash indexes in `compiler/src/semantic/names/context.vri` and migration of all consumer-scan call sites.

### Out of Scope
- Backend performance, and the transitive closure in `include_module_link`.

## 4. Current Architecture

Parallel vectors scanned linearly with `fat_str_eq` per row (see VIRC-ISS-0147).

## 5. Proposed Architecture

Two 1024-slot bucket tables, `g_inc_idx` (keyed by consumer scope) and `g_sel_idx` (keyed by local name). Each slot is 0 or a vector of row indices in insertion order. The original vectors stay authoritative; callers still compare the full string, so hash collisions cannot change results.

## 6. Design Decisions

### Decision 1

**Decision:** Index rows rather than copy data into a map.

**Rationale:** Rows stay in insertion order inside each bucket, so first-match and duplicate-detection behavior is identical, and existing accessors (`include_module_visible_consumer/target`) keep working.

**Alternatives considered:** Replace the vectors with a map type; rejected as a larger change touching every accessor.

**Trade-offs:** A fixed 1024-slot table. Fine for the current module counts; a very large module graph would lengthen buckets but never break correctness.

## 7. Implementation Plan

### Phase 1 — Index and accessors
- files/modules: `semantic/names/context.vri`
- changes: `names_hash_str`, `names_idx_*`, `include_module_consumer_bucket`, `include_module_bucket_count`; index maintained in `include_module_link_direct` and `selective_import_register`; `selective_import_resolve` and `include_module_visible_in` use it; new exports.

### Phase 2 — Call sites
- files/modules: `names/lookup.vri`, `typecheck/{lookup,registry}.vri`, `lower/ast_to_mir/{context,layout/field_layout}.vri`
- changes: 15 consumer-scan loops now iterate the matching bucket.

## 8. Compatibility

No language, ABI, serialized format or LSP protocol change. Diagnostics are identical.

## 9. Migration

No migration required.

## 10. Validation Plan

3-stage bit-exact bootstrap; self-check timing; module-resolver, Groups 9/10/30, stdlib sweep, LSP and Viron suites.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Missed call site keeps the slow path | Low | Low | Behavior is unchanged either way; correctness unaffected. |
| Index goes stale if rows are added elsewhere | Low | High | Only `include_module_link_direct` and `selective_import_register` append rows; both update the index. |

## 12. Rollback Strategy

Revert the commit; the original vectors were never removed.

## 13. Exit Criteria

- [x] implementation completed;
- [x] test suite passes;
- [x] acceptance criteria satisfied;
- [x] report generated;
- [x] linked issues moved to closed.

## 14. Related Papers

- VIRC-ISS-0147

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-13 | Initial plan, implemented. |
| 2026-12-13 | Linked VIRC-RPT-0152 |
