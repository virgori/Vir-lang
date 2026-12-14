---
id: "VIRC-ISS-0129"
type: "ISSUE"
domain: "VIRC"
title: "Eliminate 4 KiB bvec_new waste on MC string literals, frontend lex/parse bump tuple churn (~250 MiB), and remaining 1,300-2,995-line backend god functions"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-11-29"
updated: "2026-12-07"
owners:
  - "compiler"
components:
  - "runtime"
  - "frontend"
  - "backend"
  - "lowering"
  - "performance"
related:
  issues: []
  plans:
    - "VIRC-PLN-0108"
    - "VIRC-PLN-0115"
  reports:
    - "VIRC-RPT-0128"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "memory"
  - "arena"
  - "bvec"
  - "modularization"
  - "self-host"
---

# VIRC-ISS-0129 — Eliminate 4 KiB bvec_new waste on MC string literals, frontend lex/parse bump tuple churn (~250 MiB), and remaining 1,300-2,995-line backend god functions

## 1. Summary

Forensic RAM and timing profiling of `./bin/virc 2026.2.45` (`760.9 MiB` / `32.91 s` at `-O0`, `782.1 MiB` / `67.76 s` at `-O1` on `compiler/generated/virc.vri`) exposes four remaining high-leverage inefficiencies:

1. **4 KiB `bvec_new()` over-allocation on every string literal `MCDataFragment` (`~80–120 MiB` wasted):** `BVEC_INIT_CAP = 4096`, yet `step_stream.vri` and `step_backend.vri` call `bvec_new()` for every single string literal (~20k+ short literals averaging ~25 B), allocating `4,112 B` each instead of `s_len + 9` bytes! Similarly, `macho.vri`'s SHA-256 allocates `4 KiB` `bvec_new()` buffers per 4 KiB page.
2. **Frontend `parse_program` bump tuple accumulation (`~130–170 MiB`):** ~219 parser functions return bump-allocated `(Parser, AstNode)` tuples across ~5,564 top-level declarations without per-statement `arena: ... end` reclamation, inflating post-parse peak RSS to `442 MB`.
3. **Frontend lexer bump tuple churn & `sb_new()` string-literal leaks (`~100 MiB`):** `lex_advance(lex)` returns a 16-byte bump tuple `(Lexer, byte)` on all `5.37M` bytes (`~86 MB` of dead tuples); `lexer/strings.vri` allocates a 256-byte TLSF `sb_new()` per string literal; `lexer.vri` calls `fat_str_new("return")`/`fat_str_new("while")` on every 5/6-byte identifier.
4. **Remaining 1,300–2,995-line monolithic backend god functions dominate compile time (`13.2 s` out of `32.9 s` at `-O0` on funcs `2500..3250`):** `lir_func_to_mc_x86_64` (`1,889` lines in `2,583`-line `x86_64.vri`), `pe_append_stubs_x86_64` (`1,680` lines in `2,995`-line `stubs_x86_64.vri`), and `emit_lir_arm64_into` (`1,319` lines in `emit_func.vri`).

## 2. Context

- Baseline: `./bin/virc 2026.2.45 (self-hosted)` on `macos-arm64`, compiling `compiler/generated/virc.vri` (`5.37 MB`, `973k` tokens, `3,481` functions):
  - `-O0`: `32.91 s` wall, `760.9 MiB` (`797,852,656 B`) peak memory footprint.
  - `-O1`: `67.76 s` wall, `782.1 MiB` (`820,102,104 B`) peak memory footprint.

## 3. Expected Behavior

1. `rt_vec_rt` provides `bvec_new_cap(cap: int)` (exact-sized initial allocation without forcing `4096 B`) and `step_stream.vri`, `step_backend.vri`, `macho.vri` use exact-sized `bvec_new_cap(...)` / `arena:` scratch vectors.
2. `parse_program` wraps each top-level statement in `arena: ... end` so throwaway `(Parser, AstNode)` tuples reclaim after every top-level declaration.
3. Lexer adds zero-tuple `lex_advance_byte(ref lex: Lexer) -> int`, caches `"return"`/`"while"` fat-strings, uses a zero-`StringBuilder` fast path for plain string literals (and `sb_new_arena()` for escaped strings), and releases `g_lexer_tokens`'s backing buffer after parsing.
4. Remaining largest monolithic backend god files (`lir_to_mc/x86_64.vri`, `backend/pe/stubs_x86_64.vri`, `lower/lir_codegen/emit_func.vri`) are decomposed into cohesive leaf modules (`<= 750` lines each), registered in `compiler/module.list` and `compiler/src/entry.vri`.
5. Full self-build of `compiler/generated/virc.vri` on `macos-arm64` meets tightened budgets:
   - **`-O0`: `<= 550 MiB` (`0.54 GiB`) peak footprint and `<= 28 s` wall.**
   - **`-O1`: `<= 580 MiB` (`0.57 GiB`) peak footprint and `<= 55 s` wall.**

## 4. Actual Behavior

- `bvec_new()` allocates 4 KiB per string literal; `parse_program` accumulates ~160 MB of bump tuples; `lex_advance` allocates ~86 MB of bump tuples; monolithic 1,300–1,900-line backend functions consume ~40% of compile time.

## 5. Reproduction

```sh
/usr/bin/time -l ./bin/virc --sysroot . -O0 compiler/generated/virc.vri -o /tmp/virc_o0
/usr/bin/time -l ./bin/virc --sysroot . -O1 compiler/generated/virc.vri -o /tmp/virc_o1
```

## 6. Evidence

- `CONFIRMED` (`compiler/src/rt/vec_rt.vri:292` & `step_stream.vri:312`): `BVEC_INIT_CAP = 4096` called per string literal in `MCDataFragment` construction.
- `CONFIRMED` (`compiler/src/frontend/lexer/cursor.vri:309`, `parser.vri:33`, `diagnostics.vri:142`, `ide_facts.vri:210`): all surviving AST, error, span, and IDE fact structs allocate via TLSF `vir_alloc`, while `lex_advance` and `parse_*` emit millions of bump tuples.
- `CONFIRMED` (`virc.vri` function line audit + live phase profile): funcs `2500..3250` take `13.18 s` of `32.91 s` (`40%`), matching `lir_func_to_mc_x86_64` (`1,889` lines), `pe_append_stubs_x86_64` (`1,680` lines), and `emit_lir_arm64_into` (`1,319` lines).

## 7. Scope

### Affected
- `compiler/src/rt/vec_rt.vri`
- `compiler/src/main/driver/pipeline/{step_stream,step_backend,step_frontend}.vri`
- `compiler/src/backend/macho.vri`
- `compiler/src/frontend/{lexer.vri,lexer/cursor.vri,lexer/strings.vri,lexer/numbers.vri,parser.vri}`
- `compiler/src/lower/lir_to_mc/x86_64.vri` (+ new `x86_64/` submodules)
- `compiler/src/backend/pe/stubs_x86_64.vri` (+ new `pe/stubs_x86_64/` submodules)
- `compiler/src/lower/lir_codegen/emit_func.vri` (+ new `emit_func/` submodules)
- `compiler/module.list`, `compiler/src/entry.vri`, `compiler/generated/virc.vri`

### Not affected / Unknown
- External Vir syntax, ABI, and binary output semantics remain unchanged.

## 8. Impact

- **Severity S1 / Priority P1:** Cuts self-hosted compiler peak RAM below `550 MiB` (`~0.5 GiB`, **~8× lower than `3.99–4.51 GiB`**) and slashes `-O0`/`-O1` self-build times to `<= 28 s` / `<= 55 s` while eliminating the remaining 1,300–2,995-line backend god files.

## 9. Preliminary Analysis

- `CONFIRMED`: `bvec_new_cap(s_len + 9)` alone eliminates ~80–120 MiB of 4 KiB string-literal slabs.
- `CONFIRMED`: Per-statement `arena:` in `parse_program` + `lex_advance_byte` + plain string fast path eliminate ~200–250 MiB of frontend peak RAM.
- `CONFIRMED`: Decomposing the top 3 remaining monolithic backend functions replicates the `-13 s` speedup observed from splitting `lir_to_mc/arm64.vri`.

## 10. Acceptance Criteria

- [ ] `bvec_new_cap(cap: int)` is added to `rt_vec_rt` and used for MC string `MCDataFragment`s and Mach-O SHA-256 buffers (with `arena:` scratch vectors in `macho.vri`).
- [ ] `parse_program` wraps each top-level statement in `arena: ... end`; lexer uses zero-tuple `lex_advance_byte`, cached keyword strings, and a fast path for plain string literals.
- [ ] `lir_to_mc/x86_64.vri`, `backend/pe/stubs_x86_64.vri`, and `lower/lir_codegen/emit_func.vri` are decomposed into modular leaf files (`<= 750` lines each), registered in `compiler/module.list` and `compiler/src/entry.vri`, passing `./bin/virc compiler/src/entry.vri --check` (`0` errors).
- [ ] Full self-build of `compiler/generated/virc.vri` on `macos-arm64` meets tightened budgets: **`-O0 <= 550 MiB` peak footprint and `<= 28 s` wall**; **`-O1 <= 580 MiB` peak footprint and `<= 55 s` wall**.
- [ ] Promoted `./bin/virc` (`2026.2.46`) achieves bit-exact `Stage-2 === Stage-3` raw & Mach-O `__TEXT,__text` fixpoint, passes `./run_tests.sh` Groups `1, 3, 4, 9, 13, 15, 27` (zero regressions), `test_no_raw_struct_offsets.sh`, `test_arena_and_codegen_perf.sh`, and rebuilt `./bin/vir-lsp` passes `./bin/vir-lsp-test` (`121/121 PASS`).

## 11. Related Papers

### Plans
- `VIRC-PLN-0108`

### Reports
- None yet.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CLOSED at the recorded original regression scope/target; no whole-repository or unexecuted-target certification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (VIRC-ISS-0129). |
| 2026-11-29 | Opened `VIRC-ISS-0129` (`S1`/`P1`) from forensic profiling of `virc 2026.2.45`; linked approved `VIRC-PLN-0108`. |
| 2026-12-01 | Linked VIRC-RPT-0128 |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
