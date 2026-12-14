---
id: "VIRC-ISS-0119"
type: "ISSUE"
domain: "VIRC"
title: "Entity field name matching string leaks into unrelated integer addition as _rt_str_cat"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-11-21"
updated: "2026-12-07"
owners:
  - "compiler"
components:
  - "lowering"
  - "mir"
  - "typecheck"
related:
  issues:
    - "STLB-ISS-0066"
    - "VIRC-ISS-0121"
  plans:
    - "STLB-PLN-0056"
    - "VIRC-PLN-0102"
    - "VIRC-PLN-0115"
  reports:
    - "STLB-RPT-0056"
    - "VIRC-RPT-0122"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "compiler"
  - "lowering"
  - "miscompilation"
  - "string-concat"
---

# VIRC-ISS-0119 — Entity field name matching string leaks into unrelated integer addition as _rt_str_cat

## 1. Summary

Declaring an entity field of type `string` (for example `entity Foo: raw: string end.`) causes `virc 2026.2.38` MIR lowering to misclassify unrelated integer arithmetic (`+`) in another function that has a local variable with the same identifier name (`raw`), lowering integer pointer arithmetic into `bl _rt_str_cat` and causing an immediate `SIGSEGV` (exit `139`) at runtime.

## 2. Context

Discovered during `STLB-ISS-0066` Wave-1 runtime testing when combining `path` (`entity Path: raw: string end.`) with `data.csv` / `alloc` (`stdlib/vir/rt/alloc.vri` `heap_alloc` previously had `let raw = native_read_i64(block, 0)`). Importing `path` alongside `vir_alloc` caused three integer additions inside `heap_alloc` (`block + needed`, `g_heap.used + needed`) to be emitted as `bl _rt_str_cat`.

## 3. Expected Behavior

Entity field types (`Foo.raw: string`) must remain scoped strictly to member-access expressions on `Foo` and must never leak into local variable type inference or `+` operator dispatch in unrelated functions.

## 4. Actual Behavior

With `bin/virc 2026.2.38`, compiling a program that defines `entity Foo: raw: string end.` alongside a function with an integer local `let raw = ...` lowers integer `+` expressions downstream of `raw` to `bl _rt_str_cat`, crashing with exit `139`.

## 5. Reproduction

```vir
import vir_alloc from alloc
entity Foo:
    raw: string
end.
func main():
    print(vir_alloc(144) > 0)
end.
```

Compile and run on `bin/virc 2026.2.38` before renaming `raw` in `stdlib/vir/rt/alloc.vri` (or replace `vir_alloc` with a local function containing `let raw = 16; let block_size = raw bit_and 255; let x = 100 + block_size`): `-S` output shows `bl _rt_str_cat` instead of `add`.

## 6. Evidence

- CONFIRMED: On `bin/virc 2026.2.38` (`macos-arm64`), diffing `_heap_alloc` assembly with and without `entity Foo: raw: string end.` showed three `add` instructions replaced by `bl _rt_str_cat`, producing exit `139`.
- CONFIRMED: Renaming the internal local `raw` -> `hdrWord` in `stdlib/vir/rt/alloc.vri` immediately restored `add` emission and exit `0` for `path` + `data.csv` + `fmt`.

## 7. Scope

### Affected
- Compiler MIR/lowering string-type lookup for `+` operator dispatch when an entity field shares an identifier with an unrelated local variable.

### Not affected / Unknown
- `stdlib/vir/rt/alloc.vri` was defensively mitigated (`raw` -> `hdrWord`), but any user entity defining a `string` field whose name collides with an integer local in another function remains exposed until the compiler lowering table is scoped properly.

## 8. Impact

Silent miscompilation (`SIGSEGV`) whenever an entity declares a `string` field whose name happens to match an integer local variable in another function or imported stdlib module.

## 9. Preliminary Analysis

- HYPOTHESIS: AST-to-MIR lowering tracks string-typed variable names in a flat/global name set populated by entity field declarations as well as local variables, causing `is_string_expr` on `+` to misfire on identically named integer locals.

## 10. Acceptance Criteria

- [x] Scope string-type tracking in AST-to-MIR lowering strictly per function/symbol and never merge entity field names into local variable name sets (`compiler/src/lower/ast_to_mir/{context,stmt,func}.vri`).
- [x] Add a regression fixture (`run` across `-O0`..`-O3`) combining `entity Foo: raw: string end.` with an unrelated function using integer locals named `raw` in arithmetic `+` and verifying zero `_rt_str_cat` calls and exact integer output (`LOWER-SCOPE-001` / `TYPE-LOWER-SCOPE-001`, verified via `-O0..-O3` execution and `-S` assembly inspection).
- [x] Verify bootstrap (`Stage-2 === Stage-3` bit-exact `__TEXT` fixpoint on promoted `./bin/virc 2026.2.40`) and regression test suites pass with an accepted VPS REPORT (`VIRC-RPT-0122`).

## 11. Related Papers

### Issues
- `STLB-ISS-0066` — surfaced during Wave-1 runtime facade verification.
- `VIRC-ISS-0121` — broader canonical typed IR lowering follow-up.

### Plans
- `STLB-PLN-0056`
- `VIRC-PLN-0102`

### Reports
- `STLB-RPT-0056`
- `VIRC-RPT-0122`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CLOSED at the recorded original regression scope/target; no whole-repository or unexecuted-target certification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (VIRC-ISS-0119). |
| 2026-11-21 | Opened from minimal 6-line assembly-diff repro discovered during `STLB-ISS-0066` Wave-1 runtime verification |
| 2026-11-27 | Linked VIRC-ISS-0121 |
| 2026-11-28 | Linked VIRC-PLN-0102; implemented `ast_to_mir` entity-field scope separation (`context.vri`, `stmt.vri`, `func.vri`), verified `-O0..-O3` & `-S` zero `_rt_str_cat` on Stage-1 compiler; `bin/virc` promotion blocked on pre-existing `VIR-PLN-0016` semantic Stage-2 self-host errors (`IMPLEMENTING`). |
| 2026-11-28 | Promoted self-hosted `./bin/virc 2026.2.40` (`Stage-2 === Stage-3` bit-exact `__TEXT`), verified `LOWER-SCOPE-001` (`-O0..-O3` + `-S`), `TYPE-LOWER-SCOPE-001` (`./run_tests.sh 4` `244/244 PASS`), stdlib `226/226`, and version policy; published accepted `VIRC-RPT-0122` and closed `VIRC-ISS-0119`. |
| 2026-11-28 | Linked VIRC-RPT-0122 |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
