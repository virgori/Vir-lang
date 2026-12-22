---
id: "STLB-PLN-0067"
type: "PLAN"
domain: "STLB"
title: "Remove Legacy snake_case String APIs, Add camelCase Pointer Offset Helpers, and Refactor VirAI"
status: "COMPLETED"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "@antigravity"
components:
  - "stdlib/vir/str"
  - "stdlib/vir/core"
  - "stdlib/vir/mem"
related:
  issues:
    - "STLB-ISS-0078"
    - "VIRC-ISS-0197"
  plans: []
  reports:
    - "VIRC-RPT-0207"
    - "STLB-RPT-0070"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "camelCase"
  - "cleanup"
  - "ptr"
  - "virai"
---

# STLB-PLN-0067 — Remove Legacy snake_case String APIs, Add camelCase Pointer Offset Helpers, and Refactor VirAI

## 1. Objective

Complete the camelCase API standardization of Vir's `string` and pointer stdlib surface by:
1. Removing exported legacy `snake_case` string APIs (`str_byte_len`, `str_byte_at`, `str_starts_with`, `str_ends_with`, `str_cmp`, `str_eq`, `str_len`, `str_new`, etc.) from `stdlib/vir/str/string.vri` and `stdlib/vir/str/legacy.vri`, keeping the canonical camelCase `StringNamespace` (`string.bytes`, `string.byte`, `string.startsWith`, `string.cmp`, `string.eq`, etc.) as the single public surface.
2. Adding canonical camelCase pointer offset helpers (`ptrAdd` / `ptrSub` / `ptrDiff` or `ptr.add` / `ptr.sub`) while preserving strict explicit `as ...` casts for raw memory, entity reinterpretation, and FFI boundaries.
3. Refactoring `VirAI` (`/Users/gengyang/Desktop/Repo/VirAI`) to use the canonical camelCase `string.*` API (eliminating the `sAddr = s as int` borrow workarounds) and camelCase pointer offset helpers.

## 2. Source Issues

- `STLB-ISS-0078`
- `VIRC-ISS-0197`

## 3. Scope

- `stdlib/vir/str/string.vri` and `stdlib/vir/str/legacy.vri` (remove legacy `snake_case` public exports; internal helpers prefixed with `_` camelCase where needed).
- `stdlib/vir/core/` or `stdlib/vir/mem/` (add `ptrAdd`, `ptrSub`, `ptrDiff` / `ptr.add`, `ptr.sub`).
- `tests/` and `stdlib/` call sites that still reference removed `str_*` legacy names (migrate to `string.*`).
- `VirAI/src/` (`main.vri`, `kernel/arm64/neon_gemv.vri`, `kernel/linear.vri`, etc.) refactored to canonical camelCase APIs.

## 4. Current Architecture

`stdlib/vir/str/string.vri` exports both the canonical camelCase `StringNamespace` (`string.bytes`, `string.byte`, `string.startsWith`, ...) and ~30 legacy `snake_case` free functions (`str_byte_len`, `str_byte_at`, ...). Empirically, `string.bytes(s)` + `string.byte(s, i)` compiles cleanly in `VirAI` with 0 borrow errors, whereas the legacy `snake_case` free functions trigger `[E5001]` under multi-module borrow checking (`VIRC-ISS-0197`). Pointer offset arithmetic requires verbose `((p as int) + offset) as ptr` everywhere.

## 5. Proposed Architecture

- **String stdlib:** Single canonical camelCase `StringNamespace` (`string.*`) public API; remove `export str_*` legacy aliases (and retire `legacy.vri` or keep compiler-internal only if required).
- **Pointer helpers:** Export `ptrAdd(p: ptr, offset: int) -> ptr`, `ptrSub(p: ptr, offset: int) -> ptr`, and `ptrDiff(a: ptr, b: ptr) -> int` (and/or namespace `ptr.add`/`ptr.sub`) without relaxing `as` casts for unsafe memory/FFI reinterpretation.
- **VirAI:** Migrate all `str_*` calls in `VirAI/src/main.vri` to `string.*` (removing `sAddr` workarounds) and replace `((p as int) + off) as ptr` in `neon_gemv.vri` with `ptrAdd`.

## 6. Design Decisions

- Keeping a single canonical camelCase API eliminates duplicate documentation, avoids the `E5001` trap on legacy free functions, and enforces `vir-clean-code` uniformly.
- Pointer offset helpers only handle `ptr ± int -> ptr`; raw `int -> Entity` / `ptr -> Entity` / FFI conversions remain explicit `as ...` casts as safety markers.

## 7. Implementation Plan

1. Audit all references to `str_*` exports across `stdlib/`, `tests/`, and `compiler/` (excluding compiler's own `rt_string_rt` internal helpers if isolated).
2. Migrate stdlib and test call sites from `str_*` to `string.*`, then remove legacy `str_*` public exports from `stdlib/vir/str/string.vri`.
3. Implement and export camelCase `ptrAdd` / `ptrSub` / `ptrDiff` in stdlib with unit tests.
4. Refactor `VirAI` (`src/main.vri`, `src/kernel/arm64/neon_gemv.vri`, etc.) to use `string.*` and `ptrAdd`, rebuild with `virc`, and verify Gemma-2 2B-it output and throughput.
5. Run full multi-target `vir-test` suite and 3-stage bootstrap check.

## 8. Compatibility

Breaking change for callers still using deprecated `snake_case` `str_*` functions from `module string`; callers must migrate to canonical `string.*` camelCase methods.

## 9. Migration

Replace `str_byte_len(s)` -> `string.bytes(s)`, `str_byte_at(s, i)` -> `string.byte(s, i)`, `str_starts_with(s, p)` -> `string.startsWith(s, p)`, `str_cmp(a, b)` -> `string.cmp(a, b)`, `str_eq(a, b)` -> `string.eq(a, b)`, and `((p as int) + off) as ptr` -> `ptrAdd(p, off)`.

## 10. Validation Plan

- `./bin/vir-test --virc ./bin/virc` passes `120/120` with 0 regressions across macOS ARM64, Linux ARM64, Linux x86-64, and Windows x86-64.
- Refactored `VirAI` compiles cleanly with 0 `sAddr as string` workarounds and generates exact `Hello! 👋` at full ARM64 SDOT speed (`~13 tok/s` on Apple M2).

## 11. Risks

Some external or legacy test fixtures may still call `str_*`; Step 1 audit ensures all in-repo callers are migrated before removing exports.

## 12. Rollback Strategy

Revert the `STLB-ISS-0078` commit in `Vir-3.0` and the refactor commit in `VirAI`.

## 13. Exit Criteria

- Zero legacy `snake_case` `str_*` exports remain in `stdlib/vir/str/string.vri`.
- `ptrAdd`/`ptrSub`/`ptrDiff` are exported and tested.
- `VirAI` is refactored, builds cleanly, and passes runtime verification.
- Multi-target `vir-test` passes with 0 regressions.

## 14. Related Papers

- Issues: `STLB-ISS-0078`, `VIRC-ISS-0197`

## 15. Revision History

- 2026-12-22: Proposed plan opened per user direction.
