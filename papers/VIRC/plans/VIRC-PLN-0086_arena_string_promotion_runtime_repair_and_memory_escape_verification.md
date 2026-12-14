---
id: "VIRC-PLN-0086"
type: "PLAN"
domain: "VIRC"
title: "Arena string promotion runtime repair and memory escape verification"
status: "COMPLETED"
created: "2026-11-05"
updated: "2026-11-05"
owners:
  - "compiler"
components:
  - "arena-escape"
  - "string-runtime"
  - "codegen"
related:
  issues:
    - "VIRC-ISS-0099"
  plans: []
  reports:
    - "VIRC-RPT-0106"
supersedes: null
superseded_by: null
tags:
  - "memory-management"
  - "arena-escape"
  - "string-runtime"
---

# VIRC-PLN-0086 — Arena string promotion runtime repair and memory escape verification

## 1. Objective

Resolve `VIRC-ISS-0099` where arena-local concatenated strings lose their characters and headers upon escaping an inner arena scope across optimization levels `-O0..-O3`. Ensure pointer alignment differences between regular objects (`p = chunk_base + 16`, `p & 8 == 0`) and string chunks (`s = chunk_base + 24`, `s & 8 == 8`, `*(s - 8) == str_len`) are handled correctly in graph promotion runtime stubs (`emit_lir_rt_promote_stub` in ARM64, `emit_lir_rt_promote_stub_x86` in x86_64, and `rt_promote_graph` in `promote.vri`).

## 2. Source Issues

- `VIRC-ISS-0099`: Arena string escape loses concatenated value after scope reset.

## 3. Scope

### In Scope

- ARM64 native machine code generator runtime promote stub (`compiler/src/lower/lir_codegen/rt_stubs_base.vri`).
- x86-64 native machine code generator runtime promote stub (`compiler/src/lower/lir_codegen_x86/rt_stubs_base.vri`).
- Allocator graph promotion helper in compiler runtime (`compiler/src/rt/alloc/promote.vri`).
- Verification across `-O0`, `-O1`, `-O2`, `-O3` with memory contract fixture `tests/memory_contract/arena_string_escape.vri` (`MEM-ESC-006`).
- Full memory contract suite validation (`tests/memory_contract/manifest.tsv`, 149 tests).
- Unblocking Group 28 filter regression suite (`test_vir_test_filter_regression.sh` and `./run_tests.sh 28`).

### Out of Scope

- Modifying user-level string ABI or arena allocation layouts.
- Adding third-party memory allocators or C library wrappers.

## 4. Current Architecture

Standard arena allocations allocate chunk headers at `chunk_base` and return `p = chunk_base + 16` (`p & 15 == 0`), with total chunk size at `*(p - 16)` and mark flag at `*(p - 8)`.
In contrast, string values created by runtime stubs (`rt_str_cat`, `rt_int_to_str`, `rt_bool_to_str`) place an 8-byte `str_len` header at `chunk_base + 16` and return pointer `s = chunk_base + 24` pointing directly to UTF-8 character data. Consequently, `s & 8 == 8` and `*(s - 8) == str_len`.
Prior to this plan, `rt_promote_stub` unconditionally read `*(p - 16)` as `total_alloc`. For string pointers, this read offset `chunk_base + 8` (the mark flag word, value 1) instead of `chunk_base` (the chunk size). This produced `payload_size = 1 - 16 = -15`, resulting in zero copied bytes and an uninitialized chunk returned at `cur_heap + 16` instead of `cur_heap + 24`.

## 5. Proposed Architecture

1. In runtime promotion stubs, determine pointer kind using bitwise test `(p & 8)`:
   - If `(p & 8) == 8`, it is a string pointer: header base is `p - 24`, payload starts at `p - 8` (including `str_len`), and promoted pointer returned to caller is `cur_heap + 24`.
   - If `(p & 8) == 0`, it is an object pointer: header base is `p - 16`, payload starts at `p`, and promoted pointer returned is `cur_heap + 16`.
2. For strings, skip recursive child pointer traversal entirely, preventing ASCII character byte sequences from being misinterpreted as child heap pointers.
3. Apply identical semantics to ARM64, x86-64, and the self-hosted runtime source in `compiler/src/rt/alloc/promote.vri`.

## 6. Design Decisions

### Decision 1: Bit 3 discrimination (`p & 8`)

**Decision:** Use `p & 8` to distinguish string pointers from 16-byte aligned object pointers.
**Rationale:** Chunk base is always 16-byte aligned. Object pointers are `chunk_base + 16` (bit 3 is 0). String pointers are `chunk_base + 24` (bit 3 is 1). This check requires only a single bitwise AND instruction and zero additional metadata.
**Alternatives considered:** Adding a type tag header to all chunks. Rejected due to increased header overhead and memory footprint.
**Trade-offs:** Preserves zero overhead and complete backward compatibility with existing Vir memory layout.

## 7. Implementation Plan

### Phase 1 — ARM64 & x86-64 Codegen Stubs

- files: `compiler/src/lower/lir_codegen/rt_stubs_base.vri`, `compiler/src/lower/lir_codegen_x86/rt_stubs_base.vri`
- changes: Add `(p & 8)` check, dynamic header offset calculation (`p - (16 + is_str)`), payload copy from `p - is_str`, promoted return value `cur_heap + 16 + is_str`, and skip child scanning for strings.

### Phase 2 — Compiler Runtime Graph Promotion

- files: `compiler/src/rt/alloc/promote.vri`
- changes: Mirror parity check for string headers and copy lengths.

### Phase 3 — Toolchain Sync & Rebuild

- files: `tools/sync_virc.py`, `bin/virc`
- changes: Sync modular sources to single-file compiler bundle and rebuild self-hosted binary from `compiler/src/entry.vri`.

## 8. Compatibility

- Preserves full source and binary ABI compatibility with all existing memory contracts.
- No changes to user-visible syntax or standard library APIs.

## 9. Migration

No migration required.

## 10. Validation Plan

- Verify standalone execution of `tests/memory_contract/arena_string_escape.vri` across `-O0`, `-O1`, `-O2`, `-O3` emitting `vir-memory` (exit code 0).
- Run `vir-test` across all 149 tests in `tests/memory_contract/manifest.tsv`.
- Run `tests/test_vir_test_filter_regression.sh` (6/6 PASS).
- Run Group 28 test suite (`./run_tests.sh 28`, 18/18 PASS).
- Verify compiler pass check `./bin/vir-pass-check` (5/5 PASS).
- Verify toolchain sync parity `python3 tools/sync_virc.py --check`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| String payload size calculation overflow | Low | High | Fall back to `*(p - 8) + 24` if `hdr[0]` appears corrupted |
| Architecture divergence | Low | High | Implemented identical logic in ARM64, x86-64, and promote.vri |

## 12. Rollback Strategy

Revert changes in `compiler/src/lower/lir_codegen/rt_stubs_base.vri`, `compiler/src/lower/lir_codegen_x86/rt_stubs_base.vri`, and `compiler/src/rt/alloc/promote.vri`, then resync and rebuild compiler binary.

## 13. Exit Criteria

- [x] Implementation completed across ARM64, x86-64, and runtime module;
- [x] Test suite passes: MEM-ESC-006 passes at -O0, -O1, -O2, -O3;
- [x] All 149 memory contract tests pass;
- [x] Group 28 filter regression passes 18/18;
- [x] Report VIRC-RPT-0106 generated and accepted;
- [x] VIRC-ISS-0099 moved to RESOLVED / CLOSED.

## 14. Related Papers

- `VIRC-ISS-0099`: Arena string escape loses concatenated value after scope reset
- `VIRC-RPT-0106`: Verified arena string promotion runtime and graph preservation

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-05 | Initial plan authored for VIRC-ISS-0099 arena string promotion runtime repair |
| 2026-11-05 | Implementation verified across all tiers; marked COMPLETED |
