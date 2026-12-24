---
id: "VIRC-RPT-0212"
type: "REPORT"
domain: "VIRC"
title: "Verification of fat_str string vs raw cstr ptr boundary enforcement (VIRC-ISS-0200)"
status: "ACCEPTED"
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
  plans:
    - "VIRC-PLN-0180"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "string"
  - "cstr"
  - "type-safety"
  - "memory-safety"
---

# VIRC-RPT-0212 — Verification of fat_str string vs raw cstr ptr boundary enforcement (VIRC-ISS-0200)

## 1. Executive Summary

Separated raw NUL-terminated C-string builder output (`sb_to_cstr(...) -> ptr`) from genuine length-prefixed Vir strings (`sb_to_string(...) -> string`) across `compiler/src/` and `stdlib/vir/rt/`, typed `str_from_cstr(p: int) -> string` and `fat_str_len(s: string) -> int` in `stdlib/vir/rt/string_rt.vri`, fixed 3 latent raw-cstr-as-string bugs uncovered inside the compiler's include/import cycle reporters, and verified compile-time `E3007` rejection + positive conversion contracts (`MEM-STR-CSTR-001`..`003`) on `virc 2026.2.124 (self-hosted)`. Verdict: **READY_FOR_CLOSE**.

## 2. Source Issues

- `VIRC-ISS-0200`

## 3. Source Plans

- `VIRC-PLN-0180`

## 4. Implementation Summary

Renamed all 193 raw-cstr `sb_to_string` sites in `compiler/src/` and `stdlib/vir/rt/` to `sb_to_cstr` typed `-> ptr`, provided consistent `string`-returning `sb_to_string(...) -> string` across `compiler/src/rt/string_rt.vri`, `compiler/src/bootstrap/prelude/string_rt_prelude.vri`, and `stdlib/vir/rt/string_rt.vri` (matching `stdlib/vir/str/builder.vri`), and typed `fat_str_len(s: string) -> int` in `stdlib/vir/rt/string_rt.vri` so raw `ptr` arguments fail at compile time with `E3007`.

## 5. Changes by Component

- **Compiler Runtime & Prelude (`compiler/src/rt/string_rt.vri`, `compiler/src/bootstrap/prelude/string_rt_prelude.vri`):** Typed `sb_to_cstr(sb: StringBuilder) -> ptr` and provided `sb_to_string(...) -> string`.
- **Compiler Call Sites (54 files across `compiler/src/`):** Renamed raw C-string callers to `sb_to_cstr`; fixed 3 latent `E3007` bugs where raw C-string from `sb_to_cstr` was assigned to `string` `cycle_str` in `compiler/src/main/import_expander/expand.vri`, `compiler/src/main/include_expander/cycle_and_wrap.vri`, and `compiler/src/main/include_expander/expand.vri`.
- **Stdlib Runtime (`stdlib/vir/rt/{string_rt,mod,pkg,io}.vri`):** Typed `sb_to_cstr(...) -> ptr`, added `sb_to_string(sb: StringBuilder) -> string`, typed `str_from_cstr(p: int) -> string` and `fat_str_len(s: string) -> int`, and exported both `sb_to_cstr` and `sb_to_string`.
- **Tests (`tests/memory_contract/{cstr_to_fat_str_len_negative,cstr_to_string_param_negative,cstr_to_string_conversion_positive}.vri`, `manifest.tsv`):** Added `MEM-STR-CSTR-001`..`003`.

## 6. Deviations from Plan

None.

## 7. Verification

- **3-Stage Bit-Exact Self-Host Bootstrap (`virc 2026.2.124`):**
  - Stage-1 -> Stage-2 -> Stage-3 converged bit-exact (`7160348 bytes code`, `cmp` exit 0), with 0 semantic errors across all 4,243 compiler functions.
- **Regression Contracts (`tests/memory_contract/manifest.tsv` at `-O0`):**
  - `MEM-STR-CSTR-001` (`fat_str_len(sb_to_cstr(sb))`): rejected with `E3007` — **PASS**.
  - `MEM-STR-CSTR-002` (`takesStr(sb_to_cstr(sb))`): rejected with `E3007` — **PASS**.
  - `MEM-STR-CSTR-003` (`fat_str_len(sb_to_string(sb))` & `fat_str_len(str_from_cstr(sb_to_cstr(sb) as int))`): `stdout=5\n5` — **PASS**.
- **Test Suites:**
  - `./run_tests.sh 27`: **184/184 PASS** (162/162 memory contracts at `-O0` + `LIFETIME` `-O0`..`-O3` 12/12 + intrinsics & perf contracts).
  - `./run_tests.sh 34`: **8/8 PASS**.

## 8. Acceptance Criteria

- [x] Passing a raw C-string from `sb_to_cstr` to `fat_str_len` or `string`-typed parameters is rejected at compile time (`E3007`).
- [x] `sb_to_string` / `StringBuilder` return contract is unambiguous (`sb_to_string -> string`, `sb_to_cstr -> ptr`) across `compiler/` and `stdlib/`.
- [x] 3-stage bit-exact self-host bootstrap and Group 27 / Group 34 test suites pass.

## 9. Known Limitations

- Internal compiler helper `compiler/src/rt/string_rt.vri`'s `fat_str_len(s: i64)` still accepts `i64` for internal self-hosting code that stores fat-string handles in untyped `i64` vector slots; all public `stdlib/vir/rt/string_rt.vri` callers are strictly checked against `string`.

## 10. Remaining Work

- Dedicated closure commit transitioning `VIRC-ISS-0200` from `RESOLVED` to `CLOSED` once `papers/REGISTRY.yaml` is cleanly staged.

## 11. Conclusion

`VIRC-ISS-0200` is verified and **READY_FOR_CLOSE** on `virc 2026.2.124 (self-hosted)`.

## 12. Related Papers

### Issues

- `VIRC-ISS-0200`

### Plans

- `VIRC-PLN-0180`

### Reports

- None

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-22 | Verification report accepted for VIRC-ISS-0200 on virc 2026.2.124 |
