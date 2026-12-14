---
id: "STLB-PLN-0010"
type: "PLAN"
domain: "STLB"
title: "Repair registered allocator realloc and length-bearing IO string bridges"
status: "COMPLETED"
created: "2026-10-25"
updated: "2026-10-25"
owners:
  - "stdlib"
components:
  - "allocator"
  - "runtime"
  - "filesystem"
  - "stdio"
  - "string-abi"
related:
  issues:
    - "STLB-ISS-0042"
    - "STLB-ISS-0043"
  plans: []
  reports:
    - "STLB-RPT-0009"
supersedes: null
superseded_by: null
tags:
  - "allocator"
  - "realloc"
  - "string-abi"
  - "filesystem"
  - "stdio"
---

# STLB-PLN-0010 — Repair registered allocator realloc and length-bearing IO string bridges

## 1. Objective

Resolve critical runtime defects where:
1. Dynamic buffer and builder growth invokes the registered `realloc` builtin on compiler arena-allocated memory and terminates with exit 134 (`STLB-ISS-0042`).
2. Filesystem readers and stdin line producers return raw byte buffers cast directly to `string`, causing length-bearing string consumers reading length headers at `data - 8` to report length zero or fail UTF-8 validation (`STLB-ISS-0043`).

## 2. Source Issues

- `STLB-ISS-0042`: Registered allocator realloc aborts during ordinary buffer growth (S1/P1).
- `STLB-ISS-0043`: Filesystem and stdin producers return raw C strings to length-bearing string consumers (S1/P1).

## 3. Scope

### In Scope

- Runtime memory management in `stdlib/vir/rt/alloc.vri`: detection of arena pointers vs TLSF blocks in `realloc` and safe migration into TLSF heap.
- Canonical string construction bridge module in `stdlib/vir/str/bridge.vri` implementing `stringFromBytes` and `stringFromCString`.
- Registration of `string.bridge` in `stdlib/stdlib.vri`.
- Standard library filesystem text producers in `stdlib/vir/fs.vri` and `stdlib/vir/fs/fs.vri` returning length-bearing strings.
- Standard I/O producers in `stdlib/vir/io/stdio.vri` and `stdlib/vir/cli.vri` ensuring clean conversions to length-bearing strings without memory leaks.
- End-to-end regression tests verifying both repairs across `-O0` to `-O3`.

### Out of Scope

- Modifying compiler AST lowering or native bump-pointer arena header layout.
- Modifying `mem/alloc.vri` C-interop allocator.

## 4. Current Architecture

- `alloc(n)` is lowered by the compiler to a native arena bump allocation with a 16-byte header `[total_size, 1]`.
- Registered `realloc` in `stdlib/vir/rt/alloc.vri` assumed all pointers belonged to the TLSF free-list heap. Passing an arena pointer misread `total_size` as TLSF flags, failed integrity checks, and triggered `sys_exit(134)`.
- Native Vir strings require an 8-byte length prefix at `data - 8`. `fs.read` and `stdio.readln` returned raw byte arrays directly cast as `string`, missing the required prefix.

## 5. Proposed Architecture

1. Seamless Arena-to-TLSF Migration: Check pointer ownership; if unowned by TLSF and header matches valid arena block, migrate into TLSF heap and release arena metadata.
2. Length-bearing IO Bridges: Implement `string.bridge` returning owned length-prefixed strings for all filesystem and stdio readers.

## 6. Design Decisions

1. Seamless Arena-to-TLSF Migration: Rather than requiring callers to track allocation origin, `heap_realloc` in `stdlib/vir/rt/alloc.vri` inspects whether the pointer is known to TLSF. If unowned by TLSF, it validates the 16-byte arena header. If valid, it allocates a TLSF block, copies the payload, frees the arena pointer, and returns the new block. If invalid, it preserves deterministic `sys_exit(134)` trap.
2. Canonical String Bridge: Implement `string.bridge` with `stringFromBytes` and `stringFromCString`. It allocates length-prefixed storage `[len: u64][payload][NUL]` and frees intermediate raw buffers, preventing leaks and invalid length headers.

## 6. Implementation Plan

1. Implement `heap_realloc_arena` in `stdlib/vir/rt/alloc.vri` and verify reproduction `tests/stdlib_regressions/allocator_realloc_growth_repro.vri`.
2. Implement `stdlib/vir/str/bridge.vri`, register `string.bridge = str/bridge.vri` in `stdlib/stdlib.vri`, and update `fs.vri`, `fs/fs.vri`, `stdio.vri`, and `cli.vri`.
3. Create durable end-to-end regression suites `allocator_realloc_growth_e2e.vri`, `fs_string_bridge_e2e.vri`, and `stdin_string_bridge_e2e.vri`.
4. Register tests into `run_tests.sh` Groups 12, 18, and 27.

## 7. Compatibility

- Fully backward-compatible. Arena allocations can now safely grow via `realloc` without changing compiler builtins.
- Producers returning `string` now produce length-bearing strings compatible with all `string.*` operations, slices, and UTF-8 decoders.

## 8. Migration

No application migration is required. Existing callers of `fs.read`, `readln`, and `realloc` benefit immediately from valid length headers and heap growth.

## 9. Validation Plan

- Verify `allocator_realloc_growth_repro.vri` across `-O0..-O3`.
- Verify `fs_read_string_header_repro.vri` across `-O0..-O3`.
- Execute Group 12, Group 18, and Group 27 suites uncapped.
- Run `tests/test_registry_naming_gate.sh` and `./paper validate`.

## 10. Risks

- Allocator header confusion: Mitigated by validating alignment, flag bit, and positive total size before arena migration.
- stdlib.vri module order: `string.bridge` is registered at the end of `stdlib/stdlib.vri` to avoid shifting line offsets of existing modules.

## 11. Rollback Strategy

Revert changes to `stdlib/vir/rt/alloc.vri`, `stdlib/vir/str/bridge.vri`, `stdlib/stdlib.vri`, `stdlib/vir/fs.vri`, and `stdlib/vir/io/stdio.vri`.

## 12. Exit Criteria

- [x] Repro fixtures pass O0–O3.
- [x] Allocator in-place, moving expansion, and shrink preserve heap invariants.
- [x] Filesystem and stdin return valid length-bearing strings across multibyte, empty, and large inputs.
- [x] Tests registered in Groups 12, 18, and 27.
- [x] Accepted report `STLB-RPT-0009` links this plan.

## 13. Related Papers

- `STLB-ISS-0042`
- `STLB-ISS-0043`
- `STLB-RPT-0009`

## 14. Revision History

| Date | Change |
|---|---|
| 2026-10-25 | Created and completed plan resolving STLB-ISS-0042 and STLB-ISS-0043. |
