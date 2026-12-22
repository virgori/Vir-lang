---
id: "VIRC-ISS-0197"
type: "ISSUE"
domain: "VIRC"
title: "Borrow checker emits E5001 (use after move) when passing a string variable to a read-only &string parameter"
status: "OPEN"
severity: "S2"
priority: "P1"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "@antigravity"
components:
  - "compiler/src/semantic/borrow"
related:
  issues:
    - "STLB-ISS-0078"
    - "VIRC-ISS-0200"
  plans: []
  reports: []
supersedes: null
superseded_by: null
tags:
  - "borrow"
  - "semantic"
  - "string"
  - "E5001"
---

# VIRC-ISS-0197 — Borrow checker emits E5001 (use after move) when passing a string variable to a read-only &string parameter

## 1. Summary

Even though read-only string functions in `stdlib/vir/str/string.vri` (`string.bytes(s: &string)`, `str_byte_len(in s: &string)`, `string.byte(s: &string, i: int)`, `string.startsWith(s: &string, prefix: &string)`) explicitly declare their parameters as shared immutable borrows (`&string`), `sem_pass8_borrow.vri` treats passing a `string` binding `s` to them as a move, emitting `[E5001]` on any subsequent use of `s`.

## 2. Context

Encountered directly in `VirAI/src/main.vri` (`parsePositiveInt`, `cstrLen`, `printTokenString`), forcing callers to alias `let sAddr = s as int` and cast `sAddr as string` on every read-only string call.

## 3. Expected Behavior

Passing `s` to a function whose parameter is declared `&string` (either inline `s: &string` or block `in s: &string`) performs a read-only borrow and does NOT move or invalidate `s`.

## 4. Actual Behavior

`sem_pass8_borrow.vri` marks `s` as moved after the first read-only call and rejects the second use with `[E5001]`.

## 5. Reproduction

```vir
include string

func parseDigits(s: string) -> int:
    let n = string.bytes(s)
    if n > 0 do
        out string.byte(s, 0) # E5001 despite both parameters being &string
    end
    out 0
end.
```

## 6. Evidence

- `stdlib/vir/str/string.vri:76-81` (`in s: &string`) and `:801-849` (`s: &string`) already declare immutable borrows.
- `VirAI/src/main.vri:62-68`, `:87-96`, `:817-829` had to work around `E5001` via `sAddr = s as int`.

## 7. Scope

- `compiler/src/semantic/sem_pass8_borrow.vri` and `compiler/src/semantic/borrow/` (recognize `&T` parameter mode on both inline and block-param functions/methods as non-moving read borrows).

## 8. Impact

Eliminates false-positive `E5001` errors on read-only string/entity inspection calls across user code and stdlib.

## 9. Preliminary Analysis

`sem_pass8_borrow.vri` likely checks only explicit `&s` at the call site or misses `&T` parameter annotations on block-param `in s: &string` / `StringNamespace` methods when deciding whether a call argument is moved.

## 10. Acceptance Criteria

- [ ] Calling `string.bytes(s)` / `str_byte_len(s)` followed by `string.byte(s, 0)` compiles with 0 errors and does not move `s`.
- [ ] Actual use-after-move on owned `string` parameters (e.g. `string.free(s)`) still triggers `[E5001]`.
- [ ] Full `vir-test` suite passes with 0 regressions.

## 11. Related Papers

- `STLB-ISS-0078`

## 12. Revision History

- 2026-12-22: Opened after confirming `stdlib/vir/str/string.vri` already declares `&string` borrows.
