---
id: "STLB-PLN-0022"
type: "PLAN"
domain: "STLB"
title: "Classify low-level arena module and define canonical API specification"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "memory"
  - "arena"
  - "ownership"
  - "public-api"
  - "api-registry"
related:
  issues:
    - "STLB-ISS-0021"
  plans: []
  reports:
    - "STLB-RPT-0022"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "arena"
  - "api-registry"
  - "memory"
---

# STLB-PLN-0022 — Classify low-level arena module and define canonical API specification

## 1. Objective

Provide an authoritative classification, migration policy, and schema-conforming
API specification for the registered standard library `mem.arena` module
(`stdlib/vir/mem/arena.vri`), establishing explicit architectural guidance
directing general application code toward first-class lexical `arena: ... end.`
sub-arenas while documenting low-level manual bump primitives and batch reservation
layouts at `stdlib/registry/arena.md` with full multi-opt verification to resolve
`STLB-ISS-0021`.

## 2. Source Issues

- `STLB-ISS-0021` — The low-level arena module lacks a canonical API specification (P1/S4).

## 3. Scope

### In Scope

- audit compiler builtin interceptors (`BuiltinId.ArenaNew`, `ArenaAlloc`, `ArenaFree`)
  and analyze identifier collisions with bare functions in `mem.arena`;
- record the classification of `mem.arena` as `deferred` / internal low-level primitives;
- author a schema-conforming registry specification at `stdlib/registry/arena.md` adhering
  to `stdlib/registry/SCHEMA.md`;
- document boundary, migration map, API index table, entity definitions (`Arena`,
  `ArenaBatchLayout`), and utility functions (`arena_batch_reserve2`, `arena_save`,
  `arena_restore`, `arena_bulk_*`);
- create external consumer contract and negative validation test suite in
  `tests/spec_gap_contract/test_stdlib_arena_contract.vri`;
- verify compiler lowering and runtime execution across `-O0`, `-O1`, `-O2`, and `-O3`.

### Out of Scope

- removing compiler builtin intrinsics for language-level sub-arenas;
- changing runtime TLSF memory allocator implementations.

## 4. Current Architecture

The file `stdlib/vir/mem/arena.vri` provides manually managed bump allocation
over raw pointer addresses. However, `compiler/src/lower/ast_to_mir/calls.vri`
intercepts calls to identifiers `arena_new`, `arena_alloc`, and `arena_free`
when they are not declared within the AST of the compiling unit, lowering them
directly into runtime allocator syscalls. Consequently, direct invocation of
manual arena functions creates ambiguity with the first-class `arena: ... end.`
lexical block constructs supported by the compiler.

## 5. Proposed Architecture

1. **Language-Level First-Class Construct**:
   Vir provides first-class language syntax `arena: ... end.` with compile-time
   borrow tracking and lexical lifetime guarantees. This is designated as the
   canonical public surface for sub-arena allocation.
2. **Deferred Low-Level Surface**:
   The `mem.arena` module is classified with `status: deferred` in `stdlib/registry/arena.md`.
   Its manual data structures (`Arena`, `ArenaBatchLayout`) and compound reservation
   utilities (`arena_batch_reserve2`) are maintained as internal/deferred primitives
   for specialized low-level systems.
3. **Canonical Documentation**:
   A complete specification is published at `stdlib/registry/arena.md` detailing the
   migration path, architectural boundaries, and parameter contracts.

## 6. Design Decisions

- **Classification as Deferred**:
  Rather than promoting manual bump allocation functions to public stable and causing
  silent semantic clashes with compiler intrinsics, `mem.arena` is explicitly classified
  as `deferred` with an unambiguous migration map pointing callers to `arena:` blocks.
- **Contract Verification Coverage**:
  The contract test fixture covers both first-class lexical arenas (including nested sub-arenas)
  and manual batch reservation layouts with strict power-of-two alignment checks.

## 7. Implementation Plan

1. Author `stdlib/registry/arena.md` conforming to `stdlib/registry/SCHEMA.md`.
2. Construct comprehensive contract test `tests/spec_gap_contract/test_stdlib_arena_contract.vri`.
3. Validate compilation and execution across `-O0`, `-O1`, `-O2`, and `-O3`.
4. Validate documentation registry gates and paper consistency.

## 8. Compatibility

Zero backward compatibility breakage. Existing code relying on language-level `arena:`
blocks continues functioning unchanged. Callers inspecting `stdlib/registry/` receive
clear guidance regarding supported usage patterns.

## 9. Migration

The migration map instructs developers using manual arena allocation to transition to
first-class `arena:` blocks:
- `arena_new(...)` / `arena_alloc(...)` -> `arena: let x = alloc(...) end.`
- Lifetime management is automated via scope exit rather than explicit `arena_free`.

## 10. Validation Plan

- Verify `tests/spec_gap_contract/test_stdlib_arena_contract.vri` passes under:
  - `-O0`
  - `-O1`
  - `-O2`
  - `-O3`
- Ensure output matches all expected tokens:
  - `FIRST_CLASS_ARENA_OK: 1`
  - `NESTED_ARENA_OK: 1`
  - `OUTER_ARENA_OK: 1`
  - `BATCH_RESERVE_OK: 1`
  - `BATCH_ALIGN_OK: 1`
  - `BATCH_NEG_OK: 1`
  - `ARENA_CONTRACT_OK`
- Run `./paper registry --write && ./paper validate` to verify paper integrity.

## 11. Risks

- *Risk*: Users might attempt to use `arena_alloc` expecting it to modify a manual `Arena` struct.
  - *Mitigation*: The documentation explicitly documents the builtin collision and recommends language-level `arena:` blocks.

## 12. Rollback Strategy

If registry documentation causes confusion, `stdlib/registry/arena.md` can be adjusted
without affecting runtime binaries or language compiler behavior.

## 13. Exit Criteria

- `stdlib/registry/arena.md` is created with required frontmatter and sections.
- Consumer contract test passes cleanly across `-O0..-O3`.
- All acceptance criteria of `STLB-ISS-0021` are fulfilled.
- Verification report `STLB-RPT-0022` is accepted.

## 14. Related Papers

- `STLB-ISS-0021` — The low-level arena module lacks a canonical API specification.
- `STLB-RPT-0022` — Verified classification and API contract of low-level arena module.

## 15. Revision History

| Date | Author | Description |
|---|---|---|
| 2026-11-03 | Stdlib Team | Initial authored plan and completed implementation. |
