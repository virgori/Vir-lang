---
id: "STLB-ISS-0068"
type: "ISSUE"
domain: "STLB"
title: "Read-only Slice and String namespace methods take values by move and trigger E5001 on repeated reads"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-11-29"
updated: "2026-12-07"
owners:
  - "stdlib"
components:
  - "stdlib-mem"
  - "stdlib-string"
  - "borrow-checker"
related:
  issues: []
  plans:
    - "STLB-PLN-0058"
    - "VIRC-PLN-0115"
  reports:
    - "STLB-RPT-0058"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "e5001"
  - "ownership"
  - "slice"
  - "string"
  - "ergonomics"
---

# STLB-ISS-0068 — Read-only Slice and String namespace methods take values by move and trigger E5001 on repeated reads

## 1. Summary

Read-only namespace methods in `stdlib/vir/mem/slice.vri` (`SliceNamespace.get`, `len`, `sub`, `eq`, `find`, `copyTo`) and `stdlib/vir/str/string.vri` (`StringNamespace.bytes`, `byte`, `eq`, `startsWith`, etc.) accept `Slice` and `string` parameters by value (move) instead of by shared borrow (`&Slice` / `&string`) or non-moving view semantics. As a result, calling two read-only methods on the same `Slice` or `string` variable — or calling a read-only method inside a loop — fails semantic pass 8 with `[E5001] BorrowChecker: Use of moved value`.

## 2. Context

- Compiler baseline: `virc 2026.2.43 (self-hosted)`, commit `1e3ffa92`.
- Affected standard-library modules:
  - `stdlib/vir/mem/slice.vri` (`Slice` is documented as a non-owning borrowed view `(ptr, len)`).
  - `stdlib/vir/str/string.vri` (`StringNamespace` read-only inspection methods).
- Discovered during cross-repository migration from `native_read_u8`/`native_write_u8` to canonical `slice.*` and `string.*` APIs across `iching-vir`, `intervir`, and `VirAI`.

## 3. Expected Behavior

1. Reading from a `Slice` or inspecting a `string` via read-only namespace methods (`slice.get`, `slice.len`, `slice.sub`, `slice.eq`, `slice.find`, `string.bytes`, `string.byte`, `string.eq`, `string.startsWith`, etc.) does not consume the caller's binding.
2. Sequential calls and loop iterations reading the same `Slice` or `string` compile cleanly without `[E5001]` and without requiring raw pointer workarounds (`s as int` cast back to `string` or repeated `slice.new(...)` reconstruction).

## 4. Actual Behavior

Calling `slice.get(sl, 0)` followed by `slice.get(sl, 1)` on the same `sl: Slice`, or `string.bytes(s)` followed by `string.byte(s, 0)` on the same `s: string`, is rejected by Pass 8 with `[E5001] BorrowChecker` (`Use of moved value`).

## 5. Reproduction

Run with `virc 2026.2.43` (`commit 1e3ffa92`):

```vir
include slice
include string

func main:
    let buf = alloc(8)
    let sl = slice.new(buf as ptr, 8)
    let a = slice.get(sl, 0)
    let b = slice.get(sl, 1)
    let s = "hello"
    let n = string.bytes(s)
    let c = string.byte(s, 0)
end.
```

Command:

```sh
./bin/virc /tmp/vps_repro/r1_move.vri -o /tmp/vps_repro/r1
```

Observed output:

```text
Code        : [E5001] BorrowChecker
Code        : [E5001] BorrowChecker
virc: 2 error(s), 0 warning(s)
virc: semantic analysis found 2 error(s)
virc: compilation aborted — 2 semantic error(s)
```

## 6. Evidence

- `CONFIRMED` (`virc 2026.2.43`, commit `1e3ffa92`): Minimal 11-line reproducer above fails Pass 8 with 2× `[E5001] BorrowChecker` on the second read of `sl` and second read of `s`.
- `CONFIRMED` (`stdlib/vir/mem/slice.vri`): `SliceNamespace.get(s: Slice, i: int)` and `slice_get(s: Slice, i: int)` take `s: Slice` by value rather than `&Slice`, despite `Slice` being documented as a non-owning borrowed view.
- `OBSERVED`: Consumers in `iching-vir`, `intervir`, and `VirAI` had to work around this by reconstructing `slice.new(ptr, len)` on every access or capturing `let addr = s as int` and re-casting `addr as string` before calling `string.*`.

## 7. Scope

### Affected

- `stdlib/vir/mem/slice.vri` (`SliceNamespace` and underlying `slice_*` functions).
- `stdlib/vir/str/string.vri` (`StringNamespace` read-only methods).
- Downstream users of canonical camelCase stdlib APIs (`slice.*`, `string.*`).

### Not affected / Unknown

- `NOT_VERIFIED`: Whether `Slice` should additionally be treated as a trivial non-owning `Copy` view by Pass 8 (compiler/language spec decision) vs exclusively fixing stdlib parameter signatures to `&Slice` / `&string`, and whether other stdlib read-only methods (`buffer.len`, `vec.len`, etc.) exhibit the same move ergonomics issue.

## 8. Impact

Significantly degrades ergonomics and readability of idiomatic Vir code using canonical `slice.*` and `string.*` APIs, forcing unsafe-looking `as int` / `as string` pointer round-trips or redundant `slice.new(...)` boilerplate inside every loop.

## 9. Preliminary Analysis

- `CONFIRMED`: Both `slice.get(sl, ...)` and `string.bytes(s)` move their first argument under Pass 8 because the parameter declarations omit `&` borrow annotations and neither `Slice` nor `string` is exempted as a `Copy` type.
- `OBSERVED`: Passing `&` parameters or re-casting through `int` avoids the E5001 diagnostic.
- `HYPOTHESIS`: Changing read-only stdlib parameters to `&Slice` / `&string` (with auto-borrow at call sites) or introducing non-owning view copy semantics for `Slice` in Pass 8 will resolve the ergonomics gap without weakening true use-after-move detection for owned heap buffers.
- `NOT_VERIFIED`: ABI compatibility of switching `SliceNamespace`/`StringNamespace` parameters to `&Slice`/`&string` across existing stdlib callers and self-hosted compiler tests.

## 10. Acceptance Criteria

- [ ] The minimal reproducer in Section 5 compiles with 0 errors and runs cleanly on native targets.
- [ ] Reading from a `Slice` and inspecting a `string` across multiple sequential calls and inside a `when` loop compiles without `[E5001]` and without `as int` pointer casts.
- [ ] True use-after-move of owned values (e.g., freed/moved heap handles) continues to be rejected with `[E5001]`.
- [ ] Automated regression test is registered in `./run_tests.sh` and passes.

## 11. Related Papers

### Issues

- None linked yet.

### Plans

- None linked yet.

### Reports

- None linked yet.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CLOSED at the recorded original regression scope/target; no whole-repository or unexecuted-target certification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (STLB-ISS-0068). |
| 2026-11-29 | Initial issue created with confirmed reproduction on virc 2026.2.43 (`1e3ffa92`) |
| 2026-12-02 | Linked STLB-PLN-0058 |
| 2026-12-02 | Linked STLB-RPT-0058 |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
