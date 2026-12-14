---
id: "STLB-PLN-0058"
type: "PLAN"
domain: "STLB"
title: "Read-Only Borrow Signatures for Slice and String Namespace Methods"
status: "COMPLETED"
created: "2026-12-02"
updated: "2026-12-02"
owners:
  - "stdlib"
components:
  - "stdlib-mem"
  - "stdlib-string"
related:
  issues:
    - "STLB-ISS-0068"
  plans: []
  reports:
    - "STLB-RPT-0058"
supersedes: null
superseded_by: null
tags:
  - "e5001"
  - "ownership"
  - "slice"
  - "string"
  - "borrow"
---

# STLB-PLN-0058 — Read-Only Borrow Signatures for Slice and String Namespace Methods

## 1. Objective

Resolve `STLB-ISS-0068` by updating read-only `Slice` and `String` stdlib functions and namespace methods to accept shared borrows (`&Slice` / `&string`) while keeping consuming `str_free` / `StringNamespace.free` by move.

## 2. Source Issues

- `STLB-ISS-0068`

## 3. Scope

- In scope: `stdlib/vir/mem/slice.vri`, `stdlib/vir/str/string.vri`, positive regression & negative E5001 tests in `tests/strict_v2/` registered in `run_tests.sh`.
- Out of scope: Changing Pass 8 move semantics for owned heap handles.

## 4. Current Architecture

- `SliceNamespace` methods and `slice_*` helpers take `Slice` by value (move), and `StringNamespace` methods + most `str_*` helpers take `string` by value despite `str_len`/`str_byte_len`/`str_starts_with`/`str_ends_with` already using `&string`.

## 5. Proposed Architecture

- Use `&Slice` across all `slice_*` and `SliceNamespace` view operations plus `StringNamespace.fromBytes`.
- Use `&string` across all read-only `str_*` helpers and `StringNamespace` methods; keep `str_free(s: string)` and `StringNamespace.free(s: string)` by value (move) so use-after-free remains rejected with `E5001`.

## 6. Design Decisions

- Aligns the entire `Slice`/`String` surface with existing `&string` signatures (`str_len`, `str_byte_len`, `str_starts_with`, `str_ends_with`) without weakening Pass 8 ownership enforcement.

## 7. Implementation Plan

1. Update `stdlib/vir/mem/slice.vri` parameter annotations from `Slice` to `&Slice`.
2. Update `stdlib/vir/str/string.vri` read-only functions and `StringNamespace` methods from `string`/`Slice` to `&string`/`&Slice`, preserving `free(s: string)` by move.
3. Add positive (`slice_string_readonly_borrow_e2e.vri`) and negative (`string_free_use_after_move_rejected.vri`) tests and register them in `run_tests.sh` Group 12.

## 8. Compatibility

- Auto-borrow at call sites preserves full source and binary compatibility for existing callers.

## 9. Migration

- None required; callers can remove `as int` / `slice.new` workarounds.

## 10. Validation Plan

- Verify with `./bin/virc 2026.2.48` on Group 12 (`slice_string_readonly_borrow_e2e.vri` PASS, `string_free_use_after_move_rejected.vri` PASS-REJECT with `E5001`) and LSP suite (`121/121`).

## 11. Risks

| Risk | Mitigation |
|---|---|
| Breaking `E5001` use-after-free detection | Keep `str_free` and `StringNamespace.free` taking `string` by move and cover with negative test. |

## 12. Rollback Strategy

- Revert parameter annotations in `slice.vri` and `string.vri` if any incompatibility appears.

## 13. Exit Criteria

- All acceptance criteria of `STLB-ISS-0068` verified with positive & negative tests in `run_tests.sh` and accepted `STLB-RPT-0058`.

## 14. Related Papers

- `STLB-ISS-0068`
- `STLB-RPT-0058`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-02 | Created and completed plan for `STLB-ISS-0068`. |
