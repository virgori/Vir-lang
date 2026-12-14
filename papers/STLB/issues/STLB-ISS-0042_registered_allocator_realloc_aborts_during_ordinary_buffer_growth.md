---
id: "STLB-ISS-0042"
type: "ISSUE"
domain: "STLB"
title: "Registered allocator realloc aborts during ordinary buffer growth"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-10-23"
updated: "2026-11-04"
owners:
  - "stdlib"
components:
  - "allocator"
  - "buffer"
  - "runtime"
related:
  issues:
    - "STLB-ISS-0041"
    - "STLB-ISS-0043"
    - "VIRC-ISS-0094"
  plans:
    - "STLB-PLN-0010"
  reports:
    - "STLB-RPT-0008"
    - "STLB-RPT-0009"
supersedes: null
superseded_by: null
tags: []
---

# STLB-ISS-0042 — Registered allocator realloc aborts during ordinary buffer growth

## 1. Summary

CONFIRMED: `alloc(64)` followed by registered `realloc(data, 128)` exits 134 on
the tested native macOS ARM64 build. Buffer/string-builder growth encountered
this failure while implementing STLB-ISS-0041. Buffer now uses checked
allocate/copy/free growth; the generic realloc defect remains independently open.

## 2. Context

`virc 2026.2.20`, binary SHA-256
`3a7eb66e6e9c709024ff6674af16437efb5860ea431544587162e6df3eba59f6`,
macOS ARM64 O1, dirty working tree on 2026-10-23. `alloc` is registered to
`stdlib/vir/rt/alloc.vri`; this is not the `mem/alloc.vri` libc-like interface.

## 3. Expected Behavior

Reallocating a valid 64-byte allocation to 128 bytes succeeds, preserves its
initialized bytes, and permits subsequent growth and free. Failure must not
silently abort a valid ordinary request without a diagnostic.

## 4. Actual Behavior

The executable exits 134 before the first print (128). A 1024-scalar shared
UTF-8 append fixture also exited 134 using Buffer's former realloc growth;
the same fixture passes after allocate/copy/free growth.

## 5. Reproduction

`tests/stdlib_regressions/allocator_realloc_growth_repro.vri` is the retained
known-failing fixture, deliberately not an accepted passing gate:

```sh
./bin/virc -O1 tests/stdlib_regressions/allocator_realloc_growth_repro.vri -o /private/tmp/realloc-growth
/private/tmp/realloc-growth
```

Expected stdout: 128, 256, 512, 1024, 2048, 4096 on separate lines and exit 0.
Observed with the equivalent temporary source: empty stdout, exit 134.

## 6. Evidence

CONFIRMED: direct reproduction compile exit 0, runtime 134; compile log
`/private/tmp/vir-0041-realloc-growth.compile.log`. Source is retained in the
checked-in fixture. `tests/strict_v2/unicode_buffer_growth_e2e.vri` and
`unicode_algorithms_consumer_e2e.vri` verify the Buffer mitigation across O0–O3,
including content and growth beyond 64 bytes. No general allocator repair or
compiler cause has been established.

## 7. Scope

### Affected

- Registered allocator realloc and Buffer/builder callers of that path.

### Not affected / Unknown

- Compiler-versus-runtime root cause is NOT_VERIFIED.
- Other targets and every realloc branch remain NOT_VERIFIED.

## 8. Impact

Ordinary dynamic buffer growth can terminate programs. The mitigation restores
text operations but does not certify other callers of generic realloc.

## 9. Preliminary Analysis

- CONFIRMED: registered realloc reproduces abort independently of Unicode logic.
- OBSERVED: the allocator contains exit-134 validation paths and separate
  in-place/moving realloc branches.
- OBSERVED: the registered allocator also imposes `MAX_ALLOC_SIZE = 1073741824`
  in `stdlib/vir/rt/alloc.vri` without a target-derived justification. This
  source-level ceiling is additional allocator debt; requests near or beyond
  it were not exercised by this Unicode task and must not become a text limit.
- HYPOTHESIS: a branch corrupts allocator metadata or ABI lowering mishandles it.
- NOT_VERIFIED: exact failing branch, root cause and cross-target behavior.

## 10. Acceptance Criteria

- [x] The retained reproduction passes O0–O3 with exact output and intact data.
- [x] In-place expansion, moving expansion, shrink and free preserve heap invariants.
- [x] Invalid-pointer cases retain deterministic failure behavior.
- [x] Root cause and affected targets are documented with native regression tests.

## 11. Related Papers

### Issues

- STLB-ISS-0041: discovered through strict text growth testing.
- STLB-ISS-0043: companion IO string buffer producer defect.
- VIRC-ISS-0094: related allocator lowering and trap invariants.

### Plans

- STLB-PLN-0010: owns allocator realloc arena migration and IO string bridge repair.

### Reports

- STLB-RPT-0008 records the Buffer mitigation and its verification.
- STLB-RPT-0009 certifies the root-cause allocator repair and regression suite.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-23 | Opened with minimal realloc reproduction; separated Buffer mitigation from unverified allocator root cause. |
| 2026-10-23 | Linked STLB-ISS-0041 |
| 2026-10-23 | Linked STLB-RPT-0008 |
| 2026-10-24 | Linked STLB-ISS-0043 |
| 2026-10-25 | Linked VIRC-ISS-0094 |
| 2026-10-25 | Resolved via heap_realloc_arena in stdlib/vir/rt/alloc.vri; verified on O0–O3 and Group 27; closed under STLB-PLN-0010 and STLB-RPT-0009. |
| 2026-11-04 | REOPENED per acceptance audit: 64 MiB allocation realloc exited 134 across O0–O3 due to hardcoded 64 MiB ceiling excluding 16-byte header. Unified provenance check via rt_is_arena_block up to MAX_ALLOC_SIZE + BLOCK_HEADER across heap_realloc, heap_free, and rt_promote_graph. |
| 2026-11-04 | Removed 1,000,000 loop bound in arena traversal; unified string chunk header layout with arena allocation metadata, verifying arenaAfterString.vri across -O0..-O3 |
| 2026-11-04 | Closed after complete multi-tier verification of arena boundary provenance, string interpolation chunk layout, and promotion traversal |
