---
id: "STLB-ISS-0078"
type: "ISSUE"
domain: "STLB"
title: "Add camelCase pointer offset helpers (ptrAdd/ptrSub or ptr.add/ptr.sub) while preserving explicit low-level casts"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "@antigravity"
components:
  - "stdlib/vir/core"
  - "stdlib/vir/mem"
related:
  issues:
    - "VIRC-ISS-0197"
    - "VIRC-ISS-0200"
  plans:
    - "STLB-PLN-0067"
  reports:
    - "STLB-RPT-0070"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "ptr"
  - "camelCase"
  - "ergonomics"
---

# STLB-ISS-0078 — Add camelCase pointer offset helpers (ptrAdd/ptrSub or ptr.add/ptr.sub) while preserving explicit low-level casts

## 1. Summary

Low-level and kernel Vir code (`VirAI`, `stdlib/vir/gpu`, `virc`) currently lacks direct byte-offset pointer helpers in stdlib, forcing repetitive `((p as int) + offset) as ptr` round-trips. Adding canonical **camelCase** pointer helpers (`ptrAdd` / `ptrSub` or namespace methods `ptr.add` / `ptr.sub`) eliminates boilerplate while keeping Vir's strict explicit `as ...` cast requirement for dangerous raw-memory / entity / FFI conversions intact.

*(Note: The `E5001` move bug on `string.bytes(s)` / `str_byte_len(s)` was audited against `stdlib/vir/str/string.vri:76-81` and `:801-849` — the stdlib signatures already borrow `s: &string` and expose the canonical camelCase `StringNamespace` API; the `E5001` bug is tracked separately in `VIRC-ISS-0197`.)*

## 2. Context

Per `vir-clean-code`, all new stdlib public APIs must use **camelCase** (no new `snake_case` APIs). Meanwhile, explicit casts like `(cfg as i64) as Entity` or `sAddr as string` serve as intentional safety markers at raw memory / FFI boundaries and must NOT be relaxed.

## 3. Expected Behavior

- Stdlib provides canonical **camelCase** pointer offset helpers (`ptrAdd(p: ptr, offset: int) -> ptr`, `ptrSub(p: ptr, offset: int) -> ptr`, and/or `ptr.add` / `ptr.sub`).
- Explicit `as` casts for raw memory, entity reinterpretation, and FFI boundaries remain strictly required.

## 4. Actual Behavior

Every byte-offset pointer calculation in kernels and runtimes must be written as `((base as int) + offset) as ptr`.

## 5. Reproduction

Inspect `VirAI/src/kernel/arm64/neon_gemv.vri` (>20 occurrences of `((p as int) + offset) as ptr`).

## 6. Evidence

- `VirAI/src/kernel/arm64/neon_gemv.vri` and `stdlib/vir/gpu/` repeatedly cast `ptr -> int -> ptr` solely to add a byte offset.
- `stdlib/vir/str/string.vri:800-883` confirms stdlib's canonical API is camelCase (`string.bytes`, `string.byte`, `string.startsWith`, `string.cmp`).

## 7. Scope

- Add camelCase pointer offset helpers (`ptrAdd`, `ptrSub`, `ptrDiff` / namespace equivalents) in stdlib.
- **Explicitly out of scope:** relaxing explicit `as` casts between integers, pointers, entities, or FFI types; adding any new `snake_case` public APIs.

## 8. Impact

Removes noisy `((p as int) + offset) as ptr` boilerplate in kernel/runtime code while preserving strict type-safety boundaries.

## 9. Preliminary Analysis

Thin inlineable stdlib helpers wrapping `((p as int) + offset) as ptr` add zero runtime overhead at `-O2/-O3`.

## 10. Acceptance Criteria

- [ ] Canonical camelCase pointer offset helpers (`ptrAdd` / `ptrSub` or `ptr.add` / `ptr.sub`) are exported in stdlib and covered by unit tests.
- [ ] No new `snake_case` public APIs are introduced.
- [ ] Explicit low-level `as` cast rules remain unchanged.

## 11. Related Papers

- `VIRC-ISS-0197` (borrow checker `E5001` on `&string` parameters)

## 12. Revision History

- 2026-12-22: Opened and aligned with Vir camelCase stdlib API standard; split compiler borrow-checker `E5001` root cause into `VIRC-ISS-0197`.
