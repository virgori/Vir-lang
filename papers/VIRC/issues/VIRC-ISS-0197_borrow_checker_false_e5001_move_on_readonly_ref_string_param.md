---
id: "VIRC-ISS-0197"
type: "ISSUE"
domain: "VIRC"
title: "Borrow checker emits E5001 (use after move) when passing a string variable to a read-only &string parameter"
status: "CLOSED"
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
  plans:
    - "STLB-PLN-0067"
  reports:
    - "VIRC-RPT-0207"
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

Even though read-only string functions in `stdlib/vir/str/string.vri` (`str_byte_len(in s: &string)`, `str_byte_at(in s: &string; index: int)`) explicitly declare their parameters as shared immutable borrows (`&string`), `sem_pass8_borrow.vri` / `compiler/src/semantic/borrow/walk_call.vri` treats passing a `string` binding `s` to those block-parameter free functions in multi-module builds as a move, emitting `[E5001]` on any subsequent use of `s`. By contrast, `StringNamespace` methods with inline `s: &string` (e.g. `string.bytes(s)` followed by `string.byte(s, i)`) already auto-borrow without moving `s`.

## 2. Context

Encountered directly in `VirAI/src/main.vri` (`parsePositiveInt`, `cstrLen`, `printTokenString`), forcing callers to alias `let sAddr = s as int` and cast `sAddr as string` on every read-only string call.

## 3. Expected Behavior

Passing a `string` binding `s` directly to a function or method whose parameter is declared `&string` (either inline `s: &string` or block-parameter `in s: &string`, in both single-module and multi-module builds) performs a read-only auto-borrow and does **not** move or invalidate `s`.

**Spec alignment (verified):**
- `compiler/src/semantic/borrow/walk_call.vri:123-147` (`pass8_walk_call`) explicitly implements call-site auto-borrowing for `&T` parameters on both the AST path (`pass8_type_kind_from_type_str` -> `TypeKind.Ref` in `context.vri:104-108`) and the signature-string fallback (`pass8_type_str_is_ref` in `funcs.vri:125-139`), and `string.bytes(s)` + `string.byte(s, i)` already compiles with 0 errors under `virc 2026.2.119`.
- Therefore, fixing this issue is a **pure compiler bug fix** (making block-parameter `in s: &string` and cross-module callee resolution behave identically to inline `s: &string`), **not** a language rule change.
- Note: `VIR-SPC-0017` §4.8 currently illustrates explicit `&arr` at call sites (`sum_all(&arr2)`), while §14.3 uses bare arguments for `ref` parameters (`increment(n)`) and the stdlib/compiler universally rely on bare-argument auto-borrow for `&T`. If desired, a minor spec clarification in `VIR-SPC-0017` §4.8 can explicitly document call-site auto-borrow for `&T` parameters.

## 4. Actual Behavior

`sem_pass8_borrow.vri` marks `s` as moved after the first read-only call and rejects the second use with `[E5001]`.

## 5. Reproduction

In a multi-module project (e.g., `module virai.main` importing `stdlib/vir/str/string.vri`):

```vir
include string

func parseDigits(s: string) -> int:
    let n = str_byte_len(s)
    if n > 0 do
        out str_byte_at(s, 0) # [E5001] Use of moved value 's', despite both declaring `in s: &string`
    end
    out 0
end.
```

(On `virc 2026.2.119`, replacing `str_byte_len(s)` / `str_byte_at(s, 0)` with `string.bytes(s)` / `string.byte(s, 0)` in the same multi-module file compiles with 0 errors.)

## 6. Evidence

- `stdlib/vir/str/string.vri:76-81` (`in s: &string`) and `:801-849` (`s: &string`) already declare immutable borrows.
- `VirAI/src/main.vri:62-68`, `:87-96`, `:817-829` had to work around `E5001` via `sAddr = s as int`.

## 7. Scope

- `compiler/src/semantic/sem_pass8_borrow.vri` and `compiler/src/semantic/borrow/` (recognize `&T` parameter mode on both inline and block-param functions/methods as non-moving read borrows).

## 8. Impact

Eliminates false-positive `E5001` errors on read-only string/entity inspection calls across user code and stdlib.

## 9. Preliminary Analysis

Verified root cause in `compiler/src/semantic/borrow/funcs.vri` + `sem_pass8_borrow.vri`:
- The borrow checker's call-site auto-borrowing for `&T` parameters (`walk_call.vri:123-147`) was already working correctly — bare-argument calls to `&string` parameters (`string.bytes(s)`, `string.byte(s, i)`, `string.startsWith(s, prefix)`, and `in s: &string` in `stdlib/vir/str/string.vri`) did **not** move `s`.
- The false `[E5001]` in `VirAI/src/main.vri` occurred because:
  1. `VirAI` transitively loaded `stdlib/vir/str/legacy.vri` (via `gpu/metal.vri`), where legacy `str_byte_at` still declared an **owned** parameter (`in s: string; index: int`).
  2. `pass8_collect_funcs` (`funcs.vri:263-273`) indexed every `FuncDef` across all loaded modules under its unqualified name in `g_pass8_func_map` (last-inserted wins), so `string.legacy.str_byte_at` clobbered `string.str_byte_at` (`in s: &string`).
  3. `pass8_resolve_callee` (`funcs.vri:367-380`) looked up `pass8_find_func(call_name)` without module awareness, and Pass 8 never tracked `g_pass6_cur_module` per function.

**Fix implemented (`virc 2026.2.120`, 3-stage bit-exact bootstrap):**
- `compiler/src/semantic/borrow/context.vri`: added `g_pass8_func_mod_map` to map each `FuncDef` AST node to its owning module.
- `compiler/src/semantic/borrow/funcs.vri`: recorded `(fn_node, cur_mod)` during `pass8_collect_funcs` and updated `pass8_resolve_callee` (`AstType.Call`) to resolve via `pass6_find_free_function(call_name)` first before falling back to `pass8_find_func`.
- `compiler/src/semantic/borrow/walk_func.vri`: saved/restored `g_pass6_cur_module` per `FuncDef` (safe under `sys_fork` parallel Pass 8).
- `compiler/src/semantic/sem_pass8_borrow.vri`: initialized `g_pass8_func_mod_map` and updated `g_pass6_cur_module` on top-level `AstType.ModuleStmt`.

## 10. Acceptance Criteria

- [x] **Inline `&string` methods:** Calling `string.bytes(s)` followed by `string.byte(s, 0)` compiles with 0 errors and does not move `s`.
- [x] **Multi-parameter `&string` methods:** Calling `string.startsWith(s, prefix)` (both parameters `&string`) followed by reusing both `s` and `prefix` compiles with 0 errors and moves neither argument.
- [x] **Block-parameter `in s: &string` (multi-module):** Calling `str_byte_len(s)` + `str_byte_at(s, i)` in `VirAI/src/main.vri` (`module virai.main`, with transitive `string.legacy` loaded) and a dedicated `func blockHelper: in s: &string` compiles with 0 errors and does not move `s`.
- [x] **Owned `string` parameter negative test (move still enforced):** Passing `s` to `func consume(s: string)` (without `&`) and reusing `s` emits `[E5001]`; using `s` after `string.free(s)` emits `[E5001]`.
- [x] Full `vir-test` suite passes with 0 regressions (`120 PASS / 0 FAIL / 2 BLOCKED`, `BIT-EXACT 2026.2.120`).

## 11. Related Papers

- `STLB-ISS-0078`
- `STLB-PLN-0067`
- `VIRC-ISS-0200`

## 12. Revision History

- 2026-12-22: Opened after confirming `stdlib/vir/str/string.vri` already declares `&string` borrows.
- 2026-12-22: Clarified §3/§9 call-site auto-borrow contract against `walk_call.vri:123-147` and `VIR-SPC-0017` §4.8/§14.3; expanded §10 acceptance criteria with `string.startsWith(s, prefix)`, multi-module block-param `in s: &string`, and owned `func consume(s: string)` negative test.
- 2026-12-22: Closed after fixing module-aware callee resolution in Pass 8 (`virc 2026.2.120`, bit-exact bootstrap, all 4 acceptance criteria + `vir-test` 120/120 PASS).
