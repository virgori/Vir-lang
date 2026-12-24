---
id: "STLB-ISS-0080"
type: "ISSUE"
domain: "STLB"
title: "Rename manual TLSF heap functions vir_alloc vir_realloc vir_free to prevent confusion with built-in arena alloc"
status: "OPEN"
severity: "S2"
priority: "P2"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "stdlib"
components:
  - "rt.alloc"
  - "memory"
  - "naming"
related:
  issues: []
  plans: []
  reports: []
supersedes: null
superseded_by: null
tags:
  - "memory"
  - "arena"
  - "tlsf"
  - "naming"
  - "vir-spc-0020"
---

# STLB-ISS-0080 — Rename manual TLSF heap functions vir_alloc vir_realloc vir_free to prevent confusion with built-in arena alloc

## 1. Summary

The manual TLSF heap allocator functions in `stdlib/vir/rt/alloc.vri` (and `compiler/src/rt/alloc.vri`) are named `vir_alloc`, `vir_realloc`, and `vir_free`. The `vir_` prefix misleads developers and AI agents into assuming `vir_alloc` is Vir's canonical language-level allocator, when in fact it bypasses Vir's built-in bump arena (`alloc(size)` / `MIR_MEM_ALLOC`) and lexical `arena: ... end` reclamation (`MIR_MEM_RESET`), causing silent RSS leaks unless manually freed on every exit path. In addition, `vir_alloc` / `vir_realloc` / `vir_free` use legacy `snake_case`, violating `VIR-SPC-0020`.

## 2. Context

- Vir's built-in language allocator is `alloc(size)` (`BuiltinId.Alloc` → `MIR_MEM_ALLOC` / `LIR_RT_ALLOC`), which allocates on the standard runtime bump arena (`[native_runtime_header() + 0]`) and is reclaimed in `O(1)` on `arena: ... end` exit (`MIR_MEM_RESET`), with automatic escape promotion (`MIR_MEM_PROMOTE`).
- `stdlib/vir/rt/alloc.vri` implements a manual Two-Level Segregated Fit (TLSF) heap allocator intended only for specialized low-level patterns (such as persistent cross-request buffers or compiler/runtime internals).
- Because of the misleading name `vir_alloc`, `stdlib/vir/rt/alloc.vri` currently relies on a 30-line warning banner (`!! ARCHITECTURAL POLICY — READ BEFORE IMPORTING !!`) to discourage accidental usage, and `STLB-ISS-0077` had to migrate core stdlib modules off `vir_alloc` to stop unbounded RSS growth.

## 3. Expected Behavior

- Manual TLSF heap allocation functions have self-documenting, `VIR-SPC-0020`-compliant `camelCase` names that make it unmistakable they allocate on the **manual heap outside lexical `arena:`** (e.g., `tlsfAlloc` / `tlsfRealloc` / `tlsfFree` or `manualHeapAlloc` / `manualHeapRealloc` / `manualHeapFree`, to be finalized in the linked PLAN).
- Built-in `alloc(size)` remains the clear, unambiguous default arena allocator for Vir code.
- All in-tree callers across `stdlib/`, `compiler/src/`, and `tests/` (that genuinely require manual TLSF heap rather than built-in bump arena) are migrated to the new names, and any remaining `vir_alloc` references in runtime/backend symbol maps are cleanly updated or explicitly documented as ABI compatibility shims if required.
- Documentation, skills (`vir-memory-management`), and stdlib headers reflect the new canonical names with zero misleading `vir_alloc` recommendations.

## 4. Actual Behavior

- `stdlib/vir/rt/alloc.vri` and `compiler/src/rt/alloc.vri` export `vir_alloc`, `vir_realloc`, and `vir_free` (plus `heap_alloc`, `heap_realloc`, `heap_free`, and `alloc`/`free`/`realloc` aliases).
- A repository scan finds **593** references to `vir_alloc` across `stdlib/`, `compiler/src/`, and `tests/` (including stdlib modules such as `stdlib/vir/crypto/jwt.vri` and `stdlib/vir/net/net.vri`).
- Developers and automated agents regularly confuse `vir_alloc` with the built-in arena `alloc(size)`.

## 5. Reproduction

1. Read `stdlib/vir/rt/alloc.vri` lines 1–30 (explicit warning banner required solely because `vir_alloc` is mistaken for the default allocator).
2. Run `grep -rn "vir_alloc" stdlib/ compiler/src/ tests/ | wc -l` → reports `593` occurrences across stdlib, compiler, and tests.

## 6. Evidence

- `CONFIRMED`: `stdlib/vir/rt/alloc.vri:1-28` documents that built-in `alloc(size)` (`MIR_MEM_ALLOC`) allocates on the standard runtime bump arena reclaimed by `arena: ... end`, whereas `vir_alloc` allocates on the TLSF heap and is never reclaimed by `MIR_MEM_RESET`.
- `CONFIRMED`: `compiler/src/frontend/parser/builtins.vri:165` and `compiler/src/lower/lir_codegen/types.vri:1263` lower built-in `alloc` to `BuiltinId.Alloc` / `LIR_RT_ALLOC`.
- `CONFIRMED`: `grep -rn "vir_alloc" stdlib/ compiler/src/ tests/ | wc -l` returned `593` matches on 2026-12-22, including `stdlib/vir/crypto/jwt.vri` and `stdlib/vir/net/net.vri`.
- `CONFIRMED`: `compiler/src/backend/pe/layout.vri:272` references `"vir_alloc"` in backend symbol matching; compiler/runtime symbol tables must be audited before removing the old symbol.

## 7. Scope

### Affected

- `stdlib/vir/rt/alloc.vri` and `stdlib/stdlib.vri` (if module/export surface changes)
- `compiler/src/rt/alloc.vri` and any compiler/backend symbol maps referencing `vir_alloc`
- Callers in `stdlib/vir/**` (audit whether each caller should migrate to built-in `alloc()` or the renamed manual TLSF API)
- `tests/**`, `papers/` references, and `.agents/skills/vir-memory-management/SKILL.md`

### Not affected / Unknown

- Built-in language `alloc(size)` (`MIR_MEM_ALLOC`) and `arena: ... end` semantics (`VIR-SPC-0005`) — unchanged.
- `NOT_VERIFIED`: Whether any external bootstrap binary or prebuilt compiler stage depends on the exact linker symbol name `vir_alloc` during Stage 0 → Stage 1 self-hosting (must be verified in the PLAN before deleting any alias).

## 8. Impact

- **Readability & Safety:** Eliminates the #1 naming trap in Vir memory management where callers accidentally opt out of `arena: ... end` reclamation and introduce RSS leaks.
- **API Conformance:** Aligns manual heap allocator names with `VIR-SPC-0020` (`camelCase`).
- **Maintainability:** Makes manual heap allocations immediately greppable and auditable across `stdlib/` and user codebases.

## 9. Preliminary Analysis

- `CONFIRMED`: The name `vir_alloc` carries no indication that it bypasses `arena: ... end` or requires manual freeing; a name containing `tlsf` or `manualHeap` (e.g., `tlsfAlloc` / `tlsfRealloc` / `tlsfFree` or `manualHeapAlloc` / `manualHeapRealloc` / `manualHeapFree`) makes the semantic boundary self-evident at every call site.
- `OBSERVED`: Several stdlib modules still calling `vir_alloc` or manual `alloc_zeroed`/`free` from `rt.alloc` (e.g. `crypto/jwt.vri`, `net/net.vri`, and `font/raster.vri` lines 12, 99–843) appear to allocate short-lived scratch buffers that may actually belong on the built-in bump arena (`alloc()` + `arena: ... end`) rather than manual TLSF heap.
- `HYPOTHESIS`: Renaming in two staged phases (Phase 1: introduce new `camelCase` names and migrate callers + compiler references; Phase 2: remove legacy `vir_alloc` exports after verifying bootstrap self-build and full test suite) will prevent bootstrap breakage.

## 10. Acceptance Criteria

- [ ] Canonical `VIR-SPC-0020`-compliant replacement names for `vir_alloc`, `vir_realloc`, and `vir_free` are finalized in the linked PLAN (clearly distinguishing manual TLSF heap from built-in bump-arena `alloc()`).
- [ ] `stdlib/vir/rt/alloc.vri` and `compiler/src/rt/alloc.vri` export the new canonical names, and all in-tree callers and compiler/backend references are migrated (or explicitly audited for built-in arena `alloc()`).
- [ ] No remaining unapproved `vir_alloc` / `vir_realloc` / `vir_free` public exports exist in `stdlib/vir/rt/alloc.vri` (verified by grep and naming check).
- [ ] Compiler self-build and relevant `./run_tests.sh` memory/stdlib suites (including Group 27 memory contracts) pass with zero regressions, with regression coverage registered in `./run_tests.sh`.
- [ ] `./paper registry --check` and `./paper validate` pass cleanly.

## 11. Related Papers

### Issues

- Referenced context: `STLB-ISS-0077` (migration of core stdlib allocations from TLSF `vir_alloc` to standard runtime bump arena).

### Plans

- None yet.

### Reports

- None yet.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-22 | Initial issue opened to rename manual TLSF heap `vir_alloc`/`vir_realloc`/`vir_free` to prevent confusion with built-in arena `alloc()` |
