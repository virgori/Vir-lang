---
id: "VIRC-ISS-0130"
type: "ISSUE"
domain: "VIRC"
title: "Eliminate +130 MiB streaming TLSF leaks, +87 MiB Pass 6/8 leaks, 10.5s semantic O(N) lookups, -O1 hotspots, and remaining >1000-line god files"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-12-01"
updated: "2026-12-08"
owners:
  - "compiler"
components:
  - "runtime"
  - "semantic"
  - "lowering"
  - "ir"
  - "backend"
  - "performance"
related:
  issues: []
  plans:
    - "VIRC-PLN-0109"
    - "VIRC-PLN-0115"
    - "VIRC-PLN-0116"
  reports:
    - "VIRC-RPT-0129"
    - "VIRC-RPT-0133"
    - "VIRC-RPT-0134"
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "memory"
  - "arena"
  - "semantic"
  - "modularization"
  - "self-host"
---

# VIRC-ISS-0130 — Eliminate +130 MiB streaming TLSF leaks, +87 MiB Pass 6/8 leaks, 10.5s semantic O(N) lookups, -O1 hotspots, and remaining >1000-line god files

## 1. Summary

Phase-by-phase RSS and timing profiling of `./bin/virc 2026.2.46` (`508.3 MiB` / `24.81 s` at `-O0`, `530.3 MiB` / `50.80 s` at `-O1` on `compiler/generated/virc.vri`) exposes four concrete remaining bottlenecks:

1. **`+129.5 MiB` streaming TLSF leak across 3,495 functions (`371.6 → 501.0 MiB`):** Per-function scratch vectors in `ast_to_mir/builder.vri` (`buckets = vec_new_zeroed_rt(256)` + 4 `vec_new_rt()` per scope frame), `ast_to_mir/context.vri`, `mir_ssa.vri`, `lir_liveness.vri`, `lir_interference.vri`, `lir_regalloc_color.vri`, and `mir/opt/*` still allocate via TLSF `vec_new_*_rt()` instead of arena `avec_new_*_rt()`, leaking ~38 KiB/function outside `step_stream.vri`'s per-function `arena: ... end`.
2. **`+87.0 MiB` un-reclaimed Pass 6 (`+56.8 MiB`) and Pass 8 (`+30.2 MiB`) bump/TLSF retention (`284.2 → 371.5 MiB`):** All 10 semantic passes run inside a single outer `arena:` in `semantic.vri`, stacking Pass 6 and Pass 8 bump tables instead of isolating each pass and per-function borrow/typecheck scratch scopes in nested `arena: ... end` blocks.
3. **`10.51 s` (`42.5%` of `-O0`) spent in Semantic Passes 3, 4, 6, 8 (`2.52 s`, `1.84 s`, `3.57 s`, `2.58 s`):**
   - `pass4_update_symbol_type` / `pass4_update_func_return` / `pass4_update_func_ast` linearly scan all ~5,000 global symbols (`O(N²)`) instead of reusing `pass3_lookup_global`'s O(1) hash index.
   - `pass3_lookup_global` falls through to a full ~5,000-symbol linear scan on every hash miss looking for dotted suffixes instead of indexing dotted globals.
   - Pass 6, Pass 8, and `-O1` `mir_opt`/`lir_regalloc_color` retain additional linear lookup / `O(V²)` hotspots.
4. **Remaining `>1,000`-line god files / `>800`-line functions** (`mc_printer.vri` `2,369`, `mc_printer/stubs_x86.vri` `1,185`, `lir_codegen_wasm.vri` `1,158`, `lir_codegen/intrinsics.vri` `979`, `lir_codegen_x86/emit_func.vri` `919`, `ast_to_mir/expr.vri` `1,797`, etc.) keep the last 745 streaming functions taking `6.34 s` (`>53%` of `-O0` backend time).

## 2. Context

- Baseline: `./bin/virc 2026.2.46 (self-hosted)` on `macos-arm64`, compiling `compiler/generated/virc.vri` (`5.36 MB`, `974,885` tokens, `3,495` functions):
  - `-O0`: `24.81 s` wall, `508.3 MiB` (`533,005,080 B`) peak memory footprint.
  - `-O1`: `50.80 s` wall, `530.3 MiB` (`556,106,544 B`) peak memory footprint.

## 3. Expected Behavior

1. Per-function scratch vectors in `ast_to_mir`, `mir_ssa`, `mir/opt`, `lir_liveness`, `lir_interference`, `lir_regalloc`, and `lir_to_mc` use `avec_new_*_rt` (with arena-safe `vec_free_rt` guard in `vec_rt.vri`) so `step_stream.vri`'s `arena: ... end` reclaims them automatically.
2. `semantic.vri` wraps Pass 6 and Pass 8 in isolated `arena: ... end` blocks and adds per-function `arena:` where safe in Pass 8/Pass 6.
3. Pass 4 reuses `pass3_lookup_global` O(1) index for global scope; Pass 3 indexes dotted global symbols so hash misses never scan all ~5,000 globals; Pass 6/8 and `-O1` optimizer/regalloc hot lookups are accelerated.
4. Remaining `>1,000`-line god files / `>800`-line backend & lowering functions are decomposed into cohesive leaf modules (`<= 750` lines each), registered cleanly in `compiler/module.list`, `compiler/src/entry.vri`, and `compiler/generated/virc.vri`.
5. Full self-build of `compiler/generated/virc.vri` on `macos-arm64` meets tightened budgets:
   - **`-O0`: `<= 360 MiB` peak footprint and `<= 18 s` wall.**
   - **`-O1`: `<= 390 MiB` peak footprint and `<= 38 s` wall.**

## 4. Actual Behavior

- `-O0`: `508.3 MiB` peak footprint, `24.81 s` wall.
- `-O1`: `530.3 MiB` peak footprint, `50.80 s` wall.

## 5. Reproduction

```bash
/usr/bin/time -l ./bin/virc --sysroot . compiler/generated/virc.vri -O0 -o /tmp/virc_o0
/usr/bin/time -l ./bin/virc --sysroot . compiler/generated/virc.vri -O1 -o /tmp/virc_o1
```

## 6. Evidence

- Baseline `2026.2.46` `/usr/bin/time -l` on `compiler/generated/virc.vri`: `-O0` `508.3 MiB` (`533,005,080 B`), `24.81 s` wall; `-O1` `530.3 MiB` (`556,106,544 B`), `50.80 s` wall.
- Phase breakdown: Semantic Passes 3/4/6/8 totaled `10.51 s` (`2.52 s`, `1.84 s`, `3.57 s`, `2.58 s`), Pass 6/8 retained `+87.0 MiB`, and streaming 3,495 functions leaked `+129.5 MiB` TLSF.

## 7. Preliminary Analysis

1. `ast_to_mir/builder.vri` allocates `buckets = vec_new_zeroed_rt(256)` + `vec_new_rt()` per variable bucket and 4 `vec_new_rt()` per scope push in TLSF; `mir_ssa.vri` and `lir_*` regalloc/liveness/interference allocate dozens of TLSF scratch vectors per function without freeing them.
2. `semantic.vri` keeps Pass 6 and Pass 8 bump allocations stacked inside one outer `arena:` instead of nesting per-pass / per-function arenas.
3. `pass4_update_symbol_type`, `pass4_update_func_return`, `pass4_update_func_ast`, and `pass3_lookup_global`'s dotted fallback perform `O(N)` scans over ~5,000 global symbols.
4. Remaining `800–1,175`-line functions trigger superlinear register allocation / MIR pass costs on the final 745 functions of `virc.vri`.

## 8. Impact

- Cuts compiler self-build RAM by ~150 MiB and cuts both `-O0` and `-O1` compile times by ~30–32%.

## 9. Scope

- In scope: `vec_rt.vri` arena-safe free guard; `ast_to_mir`, `ir/mir`, `ir/lir`, `lir_to_mc` arena hygiene; `semantic` Pass 3/4/6/8 arena isolation & lookup optimization; decomposition of largest remaining `>1,000`-line god files / `>800`-line functions; `2026.2.47` fixpoint bootstrap, LSP rebuild, test suites, and VPS closure.
- Out of scope: Changing Vir surface syntax or external binary/LSP ABI.

## 10. Related Papers

- `VIRC-PLN-0109`
- `VIRC-RPT-0129`

## 11. Acceptance Criteria

### Retrospective verification, 2026-12-07

**CLOSED → REOPENED → TRIAGED.** On current pinned `virc 2026.2.50` and
`compiler/generated/virc.vri`, three isolated O0 self-builds measure peak
footprints `382075504`, `382091912`, `382059096` bytes (364.36–364.39 MiB),
all above this issue's explicit `<= 360 MiB` criterion. First O0 wall time
is `12.37 s`; O1 is `22.87 s` / `387.27 MiB` and passes its `38 s` / `390 MiB`
limits. This is a reproducible budget regression on the current source; it
does not prove the historical TLSF leak has returned. The 2026.2.47 report
remains a record of the older 3495-function input; this replay has 3547 functions.

Registered command: `./run_tests.sh closure-audit perf` (run without sandbox
restrictions on `time -l` resource statistics). Evidence:
`docs/evidence/acceptance-2026-12-07/closure-audit/selfbuild-O0.log`,
`selfbuild-O0-repeat2.log`, `selfbuild-O0-repeat3.log`, `selfbuild-O1.log`,
`selfbuild-budget.summary.log`, and baseline hashes. Existing large-function
regalloc and strengthened deep-promotion/arena algorithm gates pass. Do not
raise the budget or fix production code as part of this verification audit.

1. Streaming TLSF leak eliminated via `avec_new_*_rt` + arena-safe `vec_free_rt` guard; Pass 6 & Pass 8 isolated in `arena: ... end`.
2. Pass 4 global updates use O(1) hash lookup; Pass 3 dotted-suffix lookup eliminates full-table linear scans; Pass 6/8 and `-O1` hot loops accelerated.
3. Remaining largest god files (`mc_printer.vri`, `mc_printer/stubs_x86.vri`, `lir_codegen_wasm.vri`, `lir_codegen/intrinsics.vri`, `lir_codegen_x86/emit_func.vri`, `ast_to_mir/expr.vri`) decomposed into cohesive modules (`<= 750` lines each), registered cleanly and passing `./bin/virc --sysroot . compiler/src/entry.vri --check` (`0 errors`).
4. Full self-build of `compiler/generated/virc.vri` on `macos-arm64` meets:
   - **`-O0`: `<= 360 MiB` peak memory footprint and `<= 18 s` wall.**
   - **`-O1`: `<= 390 MiB` peak memory footprint and `<= 38 s` wall.**
5. Version bumped to **`2026.2.47`**, clean 3-stage bit-exact `Stage-2 === Stage-3` raw + `__TEXT,__text` fixpoint passed from `./bin/virc 2026.2.46`, promoted & codesigned `./bin/virc` and `./bin/vir-lsp` (`121/121 PASS`), `./run_tests.sh` Groups `1, 3, 4, 9, 13, 15, 27` (zero regressions), all guards passed, accepted report published, and `./paper validate` passes with 0 errors.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | CLOSED → REOPENED → TRIAGED via VIRC-RPT-0133: current O0 full self-build exceeds 360 MiB in three isolated measurements; O1 and arena/regalloc gates pass; no leak root cause inferred and historical evidence preserved. |
| 2026-12-01 | Opened `VIRC-ISS-0130` from forensic profile of `2026.2.46`. |
| 2026-12-01 | Linked `VIRC-RPT-0129`; closed after `2026.2.47` bit-exact fixpoint and full verification. |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
| 2026-12-07 | Linked VIRC-PLN-0116 |
| 2026-12-08 | Linked VIRC-RPT-0134 |
| 2026-12-08 | TRIAGED → CLOSED via accepted `VIRC-RPT-0134`: lossless inline 62-bit packed `SourceSpan` compaction (`sm_release_spans`) reduces `virc 2026.2.51` self-build peak memory to `329.97–329.98 MiB` (`13.95–14.17 s`, 3/3 isolated `-O0` runs `<= 360 MiB / 18 s`) and `348.81 MiB` (`25.96 s`, `-O1 <= 390 MiB / 38 s`) while passing `closure-audit perf` `4/4 PASS` and preserving lowering diagnostic provenance (`tests/test_lowering_enum_diagnostic.sh` PASS). |
