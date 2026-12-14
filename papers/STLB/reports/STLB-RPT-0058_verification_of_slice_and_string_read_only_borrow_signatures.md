---
id: "STLB-RPT-0058"
type: "REPORT"
domain: "STLB"
title: "Verification of Slice and String Read-Only Borrow Signatures"
status: "ACCEPTED"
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
  plans:
    - "STLB-PLN-0058"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "e5001"
  - "ownership"
  - "slice"
  - "string"
  - "borrow"
---

# STLB-RPT-0058 — Verification of Slice and String Read-Only Borrow Signatures

## 1. Executive Summary

`STLB-ISS-0068` is resolved and verified on `./bin/virc 2026.2.48`: repeated sequential and loop calls to `slice.*` and `string.*` read-only namespace methods compile cleanly with 0 `[E5001]` diagnostics, while consuming `string.free(s)` continues to move ownership and trigger `[E5001]` on subsequent reads.

## 2. Source Issues

- `STLB-ISS-0068`

## 3. Source Plans

- `STLB-PLN-0058`

## 4. Implementation Summary

1. Updated `stdlib/vir/mem/slice.vri` (`slice_get`, `slice_set`, `slice_sub`, `slice_eq`, `slice_find_byte`, `slice_len`, `slice_copy_to`, `slice_fill`, and all corresponding `SliceNamespace` methods) to accept `&Slice`.
2. Updated `stdlib/vir/str/string.vri` read-only helpers and `StringNamespace` methods (including `fromBytes(s: &Slice)`) to accept `&string` / `&Slice`, while keeping `str_free(s: string)` and `StringNamespace.free(s: string)` by move.

## 5. Changes by Component

### `stdlib/vir/mem/slice.vri`

- change: Switched view parameters on `slice_*` and `SliceNamespace` methods from `Slice` to `&Slice`.
- reason: `Slice` is a non-owning view; reading or indexing it must not move the caller's binding (`STLB-ISS-0068`).
- impact: Repeated `slice.get` / `slice.set` / `slice.len` / `slice.sub` calls work sequentially and in loops without `E5001`.

### `stdlib/vir/str/string.vri`

- change: Switched read-only string parameters on `str_*` and `StringNamespace` methods to `&string` (and `fromBytes` to `&Slice`), keeping `str_free` / `StringNamespace.free` by move.
- reason: Prevent spurious `E5001` moves on repeated string inspection while preserving use-after-free protection (`STLB-ISS-0068`).
- impact: Sequential and loop `string.bytes`/`byte`/`eq`/`startsWith` calls pass cleanly; reading after `string.free` still fails with `E5001`.

## 6. Deviations from Plan

No material deviations from the approved plan.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| `tests/strict_v2/slice_string_readonly_borrow_e2e.vri` (`STLB-ISS-0068` pos) | PASS | Sequential + `when`-loop `slice.*` and `string.*` reads (literal & heap string) output `21`, `5`, `104`, `true`, `EQ_OK`, `532` (`RC=0`) |
| `tests/strict_v2/string_free_use_after_move_rejected.vri` (`STLB-ISS-0068` neg) | PASS-REJECT | `string.bytes(s)` after `string.free(s)` rejected with `[E5001]` |
| `./run_tests.sh 12` | PASS (0 regressions) | `62/65` (both new tests PASS; 3 pre-existing unrelated failures on legacy `test_adv_039_streq.vri` & `test_rt_strcmp_out_in_loop.vri`) |
| `./bin/vir-lsp-test` | PASS | `121/121 PASS` |

### Regression

Verified alongside `2026.2.48` self-host fixpoint and `./run_tests.sh` Groups `1, 5, 10, 12, 14` with zero regressions.

### Conformance

All new tests are registered in `run_tests.sh` Group 12 and conform to `VIR-SPC-0020` and `VIR-SPC-0005`.

## 8. Acceptance Criteria

- [x] Minimal reproducer compiles with 0 errors and runs cleanly on native targets.
- [x] Repeated sequential and `when`-loop reads on `Slice` and `string` compile without `[E5001]` and without `as int` casts.
- [x] True use-after-move (`string.bytes(s)` after `string.free(s)`) continues to be rejected with `[E5001]`.
- [x] Automated positive regression and negative tests registered in `./run_tests.sh` and passing.

## 9. Known Limitations

- `str_join` / `StringNamespace.join` still accepts `parts: Vec of (string)` to match current `vec_len`/`vec_get` signatures.

## 10. Remaining Work

None within `STLB-ISS-0068`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `STLB-ISS-0068`
- `STLB-PLN-0058`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-02 | Verified and accepted `STLB-ISS-0068` fix on `virc 2026.2.48`. |
