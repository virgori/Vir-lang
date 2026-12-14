---
id: "VIRC-ISS-0147"
type: "ISSUE"
domain: "VIRC"
title: "Semantic name lookup scans include and selective-import tables linearly causing quadratic type-check time"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-12-13"
updated: "2026-12-13"
owners:
  - "compiler"
components:
  - "semantic/names"
  - "semantic/typecheck"
related:
  issues: []
  plans:
    - "VIRC-PLN-0125"
  reports:
    - "VIRC-RPT-0152"
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "semantic"
---

# VIRC-ISS-0147 — Semantic name lookup scans include and selective-import tables linearly causing quadratic type-check time

## 1. Summary

Self-checking `compiler/src/entry.vri` spent about 58 s in semantic analysis. A sampling profile showed roughly 63% of self time in `fat_str_eq` and `vec_get_rt`, called from linear scans over the include-visibility table and the selective-import table during pass 6 name lookup.

## 2. Context

`g_inc_mod_consumers` / `g_inc_mod_targets` (include edges) and `g_sel_imp_importers` / `g_sel_imp_locals` / `g_sel_imp_targets` (selective imports) are parallel vectors in `compiler/src/semantic/names/context.vri`. Every global-name lookup in pass 6 (`pass6_lookup_global`, `pass6_find_free_function`, `pass6_find_extern`) and in AST→MIR lowering scanned them end to end.

## 3. Expected Behavior

Lookup cost depends on the number of entries sharing a key, not on the total table size. Observable resolution results are unchanged.

## 4. Actual Behavior

Each lookup is O(table size) with one string comparison per row. Total pass cost grows as (lookups × rows).

## 5. Reproduction

`./bin/virc compiler/src/entry.vri --check` on `virc 2026.2.65`, sampled with macOS `sample` after the first ~12 s.

## 6. Evidence

- `CONFIRMED`: top-of-stack samples were `fat_str_eq` 50.6%, `vec_get_rt` 12.7%, allocator helpers about 14%.
- `CONFIRMED`: the dominant callers were `pass6_lookup_global` (about 21,700 of 25,072 samples), `selective_import_resolve`, `pass6_find_extern` and `pass6_find_free_function`.
- Caveat: the binary is stripped, so addresses were mapped to function names from the function order in a bootstrap log, and cross-checked by disassembling the hottest leaf.

## 7. Scope

### Affected
- `compiler/src/semantic/names/context.vri`, `names/lookup.vri`, `typecheck/{lookup,registry}.vri`, `lower/ast_to_mir/context.vri`, `lower/ast_to_mir/layout/field_layout.vri`.

### Not affected
- Backend (about 2 minutes of a self-compile) was not profiled and is out of scope here.
- `include_module_link` transitive closure remains a nested linear scan.

## 8. Impact

Compiler self-check and bootstrap time; no language-visible behavior.

## 9. Preliminary Analysis

Hash both tables by consumer scope (include edges) and by local name (selective imports). Keep the original vectors as the source of truth so row order and first-match semantics are preserved.

## 10. Acceptance Criteria

- [x] Both tables are indexed; every consumer-scan loop uses the index.
- [x] Self-check semantic time drops measurably with identical diagnostics (0 errors, 7 warnings).
- [x] 3-stage bit-exact bootstrap.
- [x] Module resolver, precedence, operator, control-flow, stdlib, LSP and Viron suites pass.

## 11. Related Papers

- `VIRC-PLN-0125`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-13 | Opened from profiling during VIRC-ISS-0146 follow-up; implemented and closed. |
| 2026-12-13 | Linked VIRC-RPT-0152 |
