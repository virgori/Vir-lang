---
id: "VIRC-ISS-0200"
type: "ISSUE"
domain: "VIRC"
title: "Clarify and enforce fat_str (string) vs raw NUL-terminated cstr (ptr) boundary to prevent silent SIGSEGV"
status: "RESOLVED"
severity: "S2"
priority: "P1"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "@antigravity"
components:
  - "compiler/src/semantic"
  - "compiler/src/rt"
  - "stdlib/vir/str"
related:
  issues:
    - "STLB-ISS-0078"
    - "VIRC-ISS-0197"
  plans:
    - "VIRC-PLN-0180"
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

# VIRC-ISS-0200 — Clarify and enforce fat_str (string) vs raw NUL-terminated cstr (ptr) boundary to prevent silent SIGSEGV

## 1. Summary

In `virc` and low-level Vir code, both length-prefixed/fat strings (`string` / `fat_str`) and raw NUL-terminated C-strings (`cstr` / `sb_to_string`) frequently travel through untyped `int` or `string` slots. Passing a raw C-string (such as the return value of `sb_to_string`) to `fat_str_len` / `fat_str_data` (or vice versa) compiles without warning and immediately triggers a `SIGSEGV` at runtime.

## 2. Context

Directly observed while implementing `compiler/src/backend/gpu/msl_emitter.vri`: calling `fat_str_len(sb_to_string(sb))` compiled with 0 errors and crashed with exit code 139 because `sb_to_string` returns a raw NUL-terminated C-string (`ptr`), not a fat string.

## 3. Expected Behavior

- Raw NUL-terminated C-strings have a distinct type (`ptr` or `CStr`) and never share the `string` type with length-prefixed/fat strings without an explicit conversion (`stringFromCString` / `fat_str_new`).
- `sb_to_string` (and similar builder/runtime helpers) either return a genuine `string` (`fat_str`) or are explicitly typed/named `sb_to_cstr(...) -> ptr` so the type checker rejects `fat_str_len(sb_to_cstr(...))` at compile time.

## 4. Actual Behavior

`sb_to_string` returns a raw C-string while being typed/used interchangeably with `string`, allowing silent `SIGSEGV` when passed to `fat_str_*` functions.

## 5. Reproduction

Call `fat_str_len(sb_to_string(sb))` inside any compiler module -> compiles with 0 errors, crashes with `SIGSEGV` (exit 139) at runtime.

## 6. Evidence

- Observed directly during `VIRC-ISS-0134` development (`msl_emitter.vri` exited 139 until switched to `rt_strlen(out_str as int)`).

## 7. Scope

- Audit `sb_to_string` and `compiler/src/rt/string/` vs `stdlib/vir/str/` return types.
- Enforce distinct `string` (length-prefixed/fat) vs `ptr`/`CStr` (NUL-terminated) types across compiler and stdlib APIs.

## 8. Impact

Eliminates an entire class of silent `SIGSEGV` crashes in both `virc` and user FFI/runtime code.

## 9. Preliminary Analysis

Rename or re-type C-string returning helpers (`-> ptr` / `sb_to_cstr`) and ensure `sb_to_string` returns a valid Vir `string` (or `CStr` wrapper), letting Pass 6 catch mismatches at compile time.

## 10. Acceptance Criteria

- [ ] Passing a raw C-string from `sb_to_cstr` / FFI to `fat_str_len` or `string.bytes` is rejected at compile time.
- [ ] `sb_to_string` / `StringBuilder` return contract is unambiguous and consistent across `compiler/` and `stdlib/`.
- [ ] 3-stage bit-exact self-host bootstrap and full `vir-test` suite pass.

## 11. Related Papers

- `STLB-ISS-0078`
- `VIRC-ISS-0197`

## 12. Revision History

| 2026-12-22 | Linked VIRC-PLN-0180 |
| 2026-12-22 | Linked VIRC-RPT-0212 |
- 2026-12-22: Opened following `SIGSEGV` audit during `VIRC-ISS-0134`.
