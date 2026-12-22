---
id: "VIRC-RPT-0207"
type: "REPORT"
domain: "VIRC"
title: "Verification of VIRC-ISS-0197 (Module-Aware Callee Resolution in Pass 8 Borrow Checker)"
status: "ACCEPTED"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "@antigravity"
components:
  - "compiler/src/semantic/borrow"
related:
  issues:
    - "VIRC-ISS-0197"
  plans:
    - "STLB-PLN-0067"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "borrow"
  - "semantic"
  - "verification"
  - "E5001"
---

# VIRC-RPT-0207 — Verification of VIRC-ISS-0197 (Module-Aware Callee Resolution in Pass 8 Borrow Checker)

## 1. Executive Summary

Fixed Pass 8 borrow checker callee resolution (`virc 2026.2.120`) so that bare-name function calls resolve in the caller's module context via `pass6_find_free_function` before falling back to `g_pass8_func_map`, preventing transitively-loaded modules (e.g. `string.legacy.str_byte_at` with owned `in s: string`) from clobbering the caller's directly-included `&string` callee (`string.str_byte_at`).

## 2. Source Issues

- `VIRC-ISS-0197`

## 3. Source Plans

- `STLB-PLN-0067`

## 4. Implementation Summary

- Added `g_pass8_func_mod_map` in `compiler/src/semantic/borrow/context.vri` and initialized it in `compiler/src/semantic/sem_pass8_borrow.vri`.
- Recorded each `FuncDef` (and entity method) owning module during `pass8_collect_funcs` in `compiler/src/semantic/borrow/funcs.vri`.
- Saved/restored `g_pass6_cur_module` per `FuncDef` in `compiler/src/semantic/borrow/walk_func.vri` (safe under `sys_fork` parallel Pass 8) and updated `g_pass6_cur_module` on top-level `ModuleStmt` in `sem_pass8_borrow.vri`.
- Updated `pass8_resolve_callee` (`AstType.Call`) to query `pass6_find_free_function(call_name)` first.

## 5. Changes by Component

- `compiler/src/semantic/borrow/context.vri`
- `compiler/src/semantic/borrow/funcs.vri`
- `compiler/src/semantic/borrow/walk_func.vri`
- `compiler/src/semantic/sem_pass8_borrow.vri`
- `compiler/src/main/driver/config.vri`, `compiler/version.json`, `compiler/generated/virc.vri`

## 6. Deviations from Plan

None. Root cause investigation confirmed call-site auto-borrow (`walk_call.vri:123-147`) was already functioning; the false `E5001` was strictly caused by module-unaware clobbering in `g_pass8_func_map`.

## 7. Verification

- **`VirAI/src/main.vri` (`parsePositiveInt(s: string)` with `str_byte_len(s)` + `str_byte_at(s, i)` in loop, no `sAddr` workaround):** `success: true`, `0` diagnostics (previously failed with `[E5001]`).
- **Positive suite (`string.bytes(s)` + `string.byte(s, 0)`, `string.startsWith(s, prefix)`, block-param `func blockHelper: in s: &string`):** `success: true`, `0` diagnostics.
- **Negative tests:** `func consume(s: string)` emits `[E5001]` at line 11; `string.free(s)` emits `[E5001]` at line 7.
- **3-stage bit-exact self-host bootstrap (`virc 2026.2.120`):** `BIT-EXACT 2026.2.120` (7,104,604 bytes code).
- **`./bin/vir-test`:** `120 PASS / 0 FAIL / 2 BLOCKED / 122 TOTAL`.

## 8. Acceptance Criteria

- [x] Inline `&string` methods (`string.bytes`, `string.byte`) do not move `s`.
- [x] Multi-parameter `&string` methods (`string.startsWith(s, prefix)`) move neither `s` nor `prefix`.
- [x] Multi-module block-parameter `in s: &string` (`str_byte_len` / `str_byte_at`, `blockHelper`) does not move `s`.
- [x] Owned `string` parameters (`consume(s: string)`, `string.free(s)`) still trigger `[E5001]`.
- [x] Full `vir-test` passes with 0 regressions.

## 9. Known Limitations

None.

## 10. Remaining Work

- Execute `STLB-PLN-0067` (remove legacy `snake_case` string exports, add `ptrAdd`/`ptrSub`/`ptrDiff`, refactor `VirAI`).

## 11. Conclusion

`READY_FOR_CLOSE`

## 12. Related Papers

- Issue: `VIRC-ISS-0197`
- Plan: `STLB-PLN-0067`

## 13. Revision History

- 2026-12-22: Created and accepted.
