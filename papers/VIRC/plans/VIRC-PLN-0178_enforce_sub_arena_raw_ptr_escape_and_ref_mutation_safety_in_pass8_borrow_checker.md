---
id: "VIRC-PLN-0178"
type: "PLAN"
domain: "VIRC"
title: "Enforce sub-arena raw-ptr escape and ref-mutation safety in pass8 borrow checker (VIRC-ISS-0203)"
status: "COMPLETED"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "compiler"
components:
  - "semantic-borrow"
  - "arena"
  - "lifetime"
  - "diagnostics"
related:
  issues:
    - "VIRC-ISS-0203"
  plans: []
  reports:
    - "VIRC-RPT-0210"
supersedes: null
superseded_by: null
tags:
  - "memory-safety"
  - "borrow-checker"
  - "arena"
  - "e5014"
  - "vir-spc-0029"
---

# VIRC-PLN-0178 — Enforce sub-arena raw-ptr escape and ref-mutation safety in pass8 borrow checker (VIRC-ISS-0203)

## 1. Objective

Enforce `VIR-SPC-0029` v1.1.0 compile-time sub-arena raw-pointer escape safety in Pass 8 (`compiler/src/semantic/sem_pass8_borrow.vri` and `compiler/src/semantic/borrow/`), rejecting non-promotable inner-`arena:` raw pointers escaping to outer owners or via `out` / `ref` parameters with dedicated diagnostic **`E5014`**.

## 2. Source Issues

- `VIRC-ISS-0203` (linked to `VIR-ISS-0029` / `VIR-SPC-0029`).

## 3. Scope

- Add diagnostic `E5014` across `error_codes.vri`, `msg_semantic.vri`, `actions.vri`, and `render.vri`.
- Add intra-procedural `arena:` nesting depth and raw-`ptr` taint propagation in `context.vri`, `arena.vri`, `walk_block.vri`, `walk_func.vri`, and `walk_return.vri`.
- Add inter-procedural `ref`/`out` parameter raw-`ptr` arena-mutation summary in `arena.vri`, `sem_pass8_borrow.vri`, and `walk_call.vri`.
- Audit existing callers (`examples/ui/vir_calculator.vri`) and add positive/negative regression contracts in `tests/memory_contract/manifest.tsv`.

## 4. Current Architecture

`sem_pass8_borrow.vri` tracks only a boolean `in_arena` flag (`0`/`1`) and rejects `&arena_local` borrow escapes with `E5005`. It does not track raw `ptr` taint from built-in `alloc()`, cast laundering (`ptr as int`), tainted aggregates, or inter-procedural `ref` parameter raw-`ptr` stores.

## 5. Proposed Architecture

1. Upgrade `in_arena` to integer nesting depth `0..N` with an `arena:` line stack (`g_pass8_arena_lines`).
2. Track per-binding owner depth (`g_pass8_var_arena_depth`) and raw-`ptr` taint depth (`g_pass8_var_ptr_taint`) keyed by `pass8_state_path(name)`.
3. Propagate taint from built-in `alloc()` and inner `&local` across casts, pointer arithmetic, and aggregates while exempting external/FFI pointers (`vir_alloc`, `extern`).
4. Pre-compute a read-only function summary map (`g_pass8_ref_arena_mask_map`, transitive depth <= 4) before `pass8RunFuncsParallel` so POSIX COW workers inherit it safely, and enforce `owner_depth >= in_arena` at call sites inside `arena:`.

## 6. Design Decisions

- Use dedicated error code **`E5014`** so existing `E5005` borrow-escape tests remain unchanged and `E5014` carries targeted sub-arena raw-`ptr` remediation guidance.
- Preserve `VIR-SPC-0005` auto-promotion for pure typed owned values (`entity`, `string`, `array`, `dict` without tainted raw `ptr`) and allow scalar-only `ref` mutations inside `arena:`.

## 7. Implementation Plan

1. Register `E5014` in diagnostic tables.
2. Implement region-depth & taint tracking in `context.vri`, `arena.vri`, `walk_block.vri`, `walk_func.vri`, `walk_return.vri`.
3. Implement inter-procedural `ref`/`out` summary in `arena.vri`, `sem_pass8_borrow.vri`, `walk_call.vri`.
4. Sync `compiler/generated/virc.vri`, bump version to `2026.2.123`, complete Stage-1 -> Stage-2 self-build.
5. Add `MEM-ARENA-ESC-001`..`006` in `tests/memory_contract/manifest.tsv` and verify Group 27 & Group 34.

## 8. Compatibility

Backward-compatible with all valid Vir programs, pure typed auto-promotion (`VIR-SPC-0005`), scalar-only `ref` mutations, and external/FFI allocators. Only previously silent dangling sub-arena raw-`ptr` escapes are rejected.

## 9. Migration

Any caller mutating an outer-owned growable raw-`ptr` container inside an inner `arena:` block (such as `examples/ui/vir_calculator.vri`) must move the grow/mutation outside the inner `arena:`, allocate at matching depth, or use a typed owned collection / explicit persistent allocator per `VIR-SPC-0029` Rule 3.

## 10. Validation Plan

- Stage-1 -> Stage-2 self-hosted bootstrap (`virc 2026.2.123`) with 0 errors and identical code size.
- `MEM-ARENA-ESC-001`..`006` (5 negative `E5014` + 1 positive safe-patterns contract).
- `./run_tests.sh 27`, `./run_tests.sh 34`, and `./bin/virc --check examples/ui/vir_calculator.vri`.

## 11. Risks

- False positives on compiler self-hosting (`walk_func.vri` global temporary arena swaps) — mitigated by scoping raw-`ptr` taint to built-in `alloc()`, inner `&local`, and explicit `ref`/`out` parameter stores.

## 12. Rollback Strategy

Revert the Pass 8 borrow-checker edits in `compiler/src/semantic/borrow/` and `compiler/src/semantic/sem_pass8_borrow.vri`, re-sync `compiler/generated/virc.vri`, and rebuild `bin/virc`.

## 13. Exit Criteria

- [x] `E5014` emitted on direct, cast-laundered, aggregate, `out`, and transitive `ref`-call sub-arena raw-`ptr` escapes.
- [x] Stage-2 `virc 2026.2.123` self-builds cleanly.
- [x] Group 27 (180/180) and Group 34 (8/8) pass 100%.

## 14. Related Papers

### Issues

- `VIRC-ISS-0203`

### Plans

- None

### Reports

- `VIRC-RPT-0210`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-22 | Initial plan created and completed for VIRC-ISS-0203 |
