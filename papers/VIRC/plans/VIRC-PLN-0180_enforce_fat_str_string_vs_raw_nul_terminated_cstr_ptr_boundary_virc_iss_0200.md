---
id: "VIRC-PLN-0180"
type: "PLAN"
domain: "VIRC"
title: "Enforce fat_str string vs raw NUL-terminated cstr ptr boundary (VIRC-ISS-0200)"
status: "COMPLETED"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "compiler"
components:
  - "compiler/src/semantic"
  - "compiler/src/rt"
  - "stdlib/vir/rt"
related:
  issues:
    - "VIRC-ISS-0200"
  plans: []
  reports:
    - "VIRC-RPT-0212"
supersedes: null
superseded_by: null
tags:
  - "string"
  - "cstr"
  - "type-safety"
  - "memory-safety"
---

# VIRC-PLN-0180 — Enforce fat_str string vs raw NUL-terminated cstr ptr boundary (VIRC-ISS-0200)

## 1. Objective

Eliminate silent runtime `SIGSEGV` crashes caused by passing raw NUL-terminated C-strings (`sb_to_string` / `ptr`) where length-prefixed Vir `string` (`fat_str`) values are expected, by separating `sb_to_cstr(...) -> ptr` from `sb_to_string(...) -> string` and typing `fat_str_len(s: string) -> int` in `stdlib/vir/rt/string_rt.vri`.

## 2. Source Issues

- `VIRC-ISS-0200` (related to `STLB-ISS-0078` and `VIRC-ISS-0197`).

## 3. Scope

- Rename raw C-string returning `sb_to_string` calls across `compiler/src/` and `stdlib/vir/rt/` to `sb_to_cstr` typed `-> ptr`.
- Provide genuine `string`-returning `sb_to_string(...) -> string` consistently across `compiler/src/rt/string_rt.vri`, `compiler/src/bootstrap/prelude/string_rt_prelude.vri`, `stdlib/vir/rt/string_rt.vri`, and `stdlib/vir/str/builder.vri`.
- Type `str_from_cstr(p: int) -> string` and `fat_str_len(s: string) -> int` in `stdlib/vir/rt/string_rt.vri` so `fat_str_len(sb_to_cstr(sb))` and passing `sb_to_cstr(sb)` to `string` parameters fail at compile time with `E3007`.
- Fix any latent cstr-as-string bugs uncovered inside `compiler/src/`.

## 4. Current Architecture

`sb_to_string` returned an untyped raw C-string buffer (`sb.buf`), while `stdlib/vir/rt/string_rt.vri` declared `fat_str_len(s: int)` and untyped `str_from_cstr`. Consequently, `fat_str_len(sb_to_string(sb))` compiled with zero errors and segfaulted at runtime.

## 5. Proposed Architecture

Enforce a clear type boundary:
- `sb_to_cstr(sb: StringBuilder) -> ptr` for explicit raw NUL-terminated C-strings.
- `sb_to_string(...) -> string` and `str_from_cstr(p: int) -> string` for length-prefixed Vir `string` (`fat_str`).
- `fat_str_len(s: string) -> int` so Pass 6 rejects `ptr -> string` mismatches with `E3007`.

## 6. Design Decisions

- Rename all 193 existing raw-cstr call sites in `compiler/src/` to `sb_to_cstr` rather than silently allocating fat headers on every compiler diagnostic/CLI buffer, preserving compiler throughput while making the raw-pointer boundary explicit and type-checked.
- Keep `sb_to_string` returning genuine `string` (`fat_str`) across both `compiler/` and `stdlib/` so no caller of `sb_to_string` can ever receive a raw C-string again.

## 7. Implementation Plan

1. Rename raw-cstr `sb_to_string` -> `sb_to_cstr` across `compiler/src/` and `stdlib/vir/rt/` (54 files) and type it `-> ptr`.
2. Fix 3 latent cstr-assigned-to-string bugs uncovered by typing in `import_expander/expand.vri`, `include_expander/cycle_and_wrap.vri`, and `include_expander/expand.vri`.
3. Add typed `sb_to_string(...) -> string`, `str_from_cstr(p: int) -> string`, and `fat_str_len(s: string) -> int` in `stdlib/vir/rt/string_rt.vri` (plus exports in `mod.vri`/`pkg.vri`) and `string_rt_prelude.vri`.
4. Add `MEM-STR-CSTR-001`..`003` regression contracts in `tests/memory_contract/manifest.tsv`.
5. Complete 3-stage bit-exact bootstrap (`virc 2026.2.124`) and full test verification.

## 8. Compatibility

Code importing `sb_to_string` from `vir.rt` now receives a genuine Vir `string` (matching `vir.str.builder`); low-level callers needing raw `ptr` use `sb_to_cstr`.

## 9. Migration

Low-level callers expecting a raw NUL-terminated buffer from `StringBuilder` call `sb_to_cstr(sb) -> ptr` or explicitly convert via `str_from_cstr(...)`.

## 10. Validation Plan

- `MEM-STR-CSTR-001`: `fat_str_len(sb_to_cstr(sb))` rejected with `E3007`.
- `MEM-STR-CSTR-002`: `takesStr(sb_to_cstr(sb))` rejected with `E3007`.
- `MEM-STR-CSTR-003`: `fat_str_len(sb_to_string(sb))` and `fat_str_len(str_from_cstr(sb_to_cstr(sb) as int))` print `5 / 5`.
- 3-stage bit-exact self-hosting bootstrap (`virc 2026.2.124`) + Group 27 & Group 34 suites.

## 11. Risks

- Hidden untyped callers in `compiler/src/` passing raw cstr into `string` slots — directly caught during Stage-1 bootstrap (3 latent bugs found and fixed!).

## 12. Rollback Strategy

Revert the `sb_to_cstr` rename and `string_rt.vri` typing changes, re-sync `virc.vri`, and rebuild.

## 13. Exit Criteria

- [x] `fat_str_len(sb_to_cstr(sb))` and `ptr -> string` calls rejected at compile time (`E3007`).
- [x] `sb_to_string` consistently returns Vir `string` across `compiler/` and `stdlib/`.
- [x] 3-stage bit-exact bootstrap (`virc 2026.2.124`) and full test suites pass.

## 14. Related Papers

### Issues

- `VIRC-ISS-0200`

### Plans

- None

### Reports

- `VIRC-RPT-0212`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-22 | Plan created and completed for VIRC-ISS-0200 on virc 2026.2.124 |
