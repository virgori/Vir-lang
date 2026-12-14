---
id: "VIRC-ISS-0128"
type: "ISSUE"
domain: "VIRC"
title: "Push self-hosted compiler peak RAM below 1 GiB via per-function arena streaming (AST->MIR->SSA->Opt->LIR->RegAlloc->MC), compact VEC_INIT_CAP=4, and lazy token SourceSpans"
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
  - "ir"
  - "lowering"
  - "backend"
  - "performance"
related:
  issues: []
  plans:
    - "VIRC-PLN-0107"
    - "VIRC-PLN-0115"
  reports:
    - "VIRC-RPT-0127"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "memory"
  - "arena"
  - "streaming"
  - "self-host"
---

# VIRC-ISS-0128 — Push self-hosted compiler peak RAM below 1 GiB via per-function arena streaming (AST->MIR->SSA->Opt->LIR->RegAlloc->MC), compact VEC_INIT_CAP=4, and lazy token SourceSpans

## 1. Summary

Although `VIRC-ISS-0124` (`virc 2026.2.44`) reduced full self-build peak RAM to `1.33 GiB` (`-O0`) and `1.54 GiB` (`-O1`), phase-by-phase profiling of `compiler/generated/virc.vri` (`5.34 MB`, `3,462` functions) shows three large structural memory wastes that still hold `~650–800 MiB` of unnecessary resident memory:

1. **Whole-program bump accumulation of MIR + SSA + `-O1` MIR Opt + LIR (`~480 MB` at `-O0`, `~700 MB` at `-O1`):** Even though `-O0` and `-O1` run **zero** cross-function passes (`OptPassInlining` has `min_level = 2`), `virc` lowers all `3,462` functions to `MirFunc`/`MirInstr` (`~310 MB` + `+131 MB` CFG/SSA + `+224 MB` `-O1` opt churn) and `LirFunc`/`LirInstr` (`~150 MB`) on the global bump heap without per-function `arena: ... end` reclamation.
2. **Oversized `VEC_INIT_CAP = 16` (`144 B` / `160 B` TLSF per small vector):** Hundreds of thousands of tiny vectors (`AstNode.children`, `MirBlock` CFG lists, semantic/opt scratch vectors) hold `1–4` elements but allocate `16` slots (`3×` over-allocation, `~80–120 MB`).
3. **Eager `SourceSpan` creation on all `966,014` tokens (`~93 MB`):** `token_new` eagerly allocates a `64 B` TLSF `SourceSpan` for every token — including ~435k pure delimiters/newlines (`Newline`, `Eof`, `,`, `)`, `]`, `}`, `:`, `;`, `.`, `=`, `do`, `end`, `loop`) — and then `tokenize_finalize` recomputes file/line/col a second time.

## 2. Context

- Baseline: `./bin/virc 2026.2.44 (self-hosted)` on `macos-arm64`, compiling `compiler/generated/virc.vri` (`5,340,618 B`, `966,014` tokens, `3,462` functions).
- Baseline metrics:
  - `-O0`: `38.21 s` wall, `1.33 GiB` (`1,425,786,248 B`) peak footprint (`1,251.9 MB` RSS).
  - `-O1`: `81.19 s` wall, `1.54 GiB` (`1,649,706,520 B`) peak footprint.

## 3. Expected Behavior

1. `VEC_INIT_CAP` is reduced from `16` to `4` in `compiler/src/rt/vec_rt.vri` so small AST/CFG/MIR/LIR/MC vectors use `48 B` instead of `144 B`.
2. `token_new` stops eagerly allocating `SourceSpan`s; `tokenize_finalize` allocates `SourceSpan` once and skips non-origin syntax delimiters (`Newline`, `Eof`, `Comma`, `RParen`, `RBracket`, `RBrace`, `Semicolon`, `Colon`, `Dot`, `Assign`, `Do`, `End`, `Loop`).
3. `MCInst` and `MCOperand` fallbacks allocate via TLSF (`vir_alloc`) so `MCModule` is 100% immune to `arena: ... end` resets.
4. For `-O0` and `-O1` (when not `Wasm32`, `--dump-mir`, `--dump-lir`, `--use-hir`, or mutation mode), `virc` streams each function one at a time inside a per-function `arena: ... end` (`AST -> MIR -> CFG/Dom/SSA -> (-O1 Opt) -> LIR -> RegAlloc -> MC`), automatically reclaiming 100% of per-function MIR/SSA/Opt/LIR bump memory before the next function starts.
5. Full self-build of `compiler/generated/virc.vri` on `macos-arm64` achieves **sub-gigabyte peak RAM**:
   - **`-O0`: `<= 0.95 GiB` peak footprint and `<= 40 s` wall.**
   - **`-O1`: `<= 1.05 GiB` peak footprint and `<= 85 s` wall.**

## 4. Actual Behavior

- `./bin/virc 2026.2.44` peaks at `1.33 GiB` (`-O0`) and `1.54 GiB` (`-O1`) because all 3,462 functions' MIR and LIR bump allocations accumulate simultaneously, `VEC_INIT_CAP = 16` wastes `3×` on small vectors, and `966k` `SourceSpan`s are eagerly allocated.

## 5. Reproduction

```sh
/usr/bin/time -l ./bin/virc --sysroot . -O0 compiler/generated/virc.vri -o /tmp/virc_o0
/usr/bin/time -l ./bin/virc --sysroot . -O1 compiler/generated/virc.vri -o /tmp/virc_o1
```

## 6. Evidence

- `CONFIRMED` (`compiler/src/backend/opt_pass.vri:54-65`): `OptPassInlining` has `min_level = 2`; `g_mir_opt_program` is read ONLY in `inlining.vri:215,226`. Zero cross-function passes execute at `-O0` or `-O1`.
- `CONFIRMED` (`compiler/src/ir/mc/mc_module.vri`): `MCModule`, `MCFunction`, `MCSymbol`, `MCRelocation`, `MCDataFragment` already allocate via `vir_alloc`; only `MCInst` and `MCOperand` cache-miss fallback still use bump.
- `CONFIRMED` (`compiler/src/rt/vec_rt.vri:32`): `const VEC_INIT_CAP = 16` clamps every `vec_new_rt` / `avec_new_rt` / `vec_new_cap_rt` to at least 16 elements (`144 B` + TLSF overhead).
- `CONFIRMED` (`compiler/src/frontend/lexer/tokens.vri:262` & `lexer.vri:85`): `token_new` calls `sm_add_span` on all 966k tokens and `tokenize_finalize` recomputes file/line/col a second time.

## 7. Scope

### Affected
- `compiler/src/rt/vec_rt.vri`
- `compiler/src/frontend/lexer/{tokens.vri}`, `compiler/src/frontend/lexer.vri`, `compiler/src/main/driver/pipeline/step_frontend.vri`
- `compiler/src/ir/mc/mc.vri`
- `compiler/src/lower/ast_to_mir.vri`, `compiler/src/lower/ast_to_mir/context.vri`
- `compiler/src/pipeline.vri`
- `compiler/src/main/driver/pipeline.vri`, `compiler/src/main/driver/pipeline/step_backend.vri`

### Not affected / Unknown
- `-O2`/`-O3` cross-function inlining, Wasm32, `--dump-mir`, `--dump-lir`, `--use-hir`, and mutation testing continue to use the whole-program path unchanged.

## 8. Impact

- **Severity S1 / Priority P1:** Cuts self-hosted compiler peak RAM below `1 GiB` for both `-O0` and `-O1` (saving another `~450–650 MiB` on top of `VIRC-ISS-0124`) and improves cache locality across all 3,462 functions.

## 9. Preliminary Analysis

- `CONFIRMED`: Per-function `arena: ... end` streaming eliminates the entire `~480 MB` (`-O0`) / `~700 MB` (`-O1`) MIR+SSA+Opt+LIR bump accumulation so all 3,462 functions reuse ~2 MB of hot bump memory.
- `CONFIRMED`: `VEC_INIT_CAP = 4` + skipping trivial token `SourceSpan`s trims another `~120–160 MB` across AST, CFG, and frontend.

## 10. Acceptance Criteria

- [x] `VEC_INIT_CAP` is reduced to `4` in `compiler/src/rt/vec_rt.vri` with zero regressions.
- [x] `token_new` no longer eagerly allocates `SourceSpan`s; `tokenize_finalize` skips pure-delimiter/whitespace tokens while preserving 100% diagnostic and `vir-lsp` span fidelity (`121/121 PASS`).
- [x] `mc_inst_new` and `mc_opnd_new` support TLSF/bump modes so `MCModule` and inline ARM64 encoding survive per-function `arena:` exits cleanly.
- [x] Per-function `arena: ... end` streaming (`AST -> MIR -> CFG/Dom/SSA -> (-O1 Opt) -> LIR -> RegAlloc -> MC -> Relax -> Verify -> ARM64 Encode`) is active for `-O0` and `-O1` (with whole-program fallback preserved for `-O2`/`-O3`, Wasm32, dumps, HIR, and mutation modes).
- [x] Full self-build of `compiler/generated/virc.vri` on `macos-arm64` meets sub-gigabyte budgets: **`-O0 <= 0.95 GiB` peak footprint and `<= 40 s` wall** (`760.9 MiB / 32.91 s`); **`-O1 <= 1.05 GiB` peak footprint and `<= 85 s` wall** (`782.1 MiB / 67.76 s`).
- [x] Promoted `./bin/virc` (`2026.2.45`) achieves bit-exact `Stage-2 === Stage-3` raw & Mach-O `__TEXT,__text` fixpoint, passes `./run_tests.sh` Groups `1, 3, 4, 9, 13, 15, 27` (zero new regressions), `test_no_raw_struct_offsets.sh`, `test_arena_and_codegen_perf.sh`, and rebuilt `./bin/vir-lsp` passes `./bin/vir-lsp-test` (`121/121 PASS`).

## 11. Related Papers

### Plans
- `VIRC-PLN-0107`

### Reports
- `VIRC-RPT-0127`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CLOSED at the recorded original regression scope/target; no whole-repository or unexecuted-target certification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (VIRC-ISS-0128). |
| 2026-11-29 | Opened `VIRC-ISS-0128` (`S1`/`P1`) to push self-hosted compiler peak RAM below `1 GiB` via per-function arena streaming, `VEC_INIT_CAP=4`, and lazy token `SourceSpan`s; linked approved `VIRC-PLN-0107`. |
| 2026-11-29 | Closed `VIRC-ISS-0128` upon accepted `VIRC-RPT-0127`, completed `VIRC-PLN-0107`, modularized 4 god files into 18 leaf modules (`<= 705` lines each), and promoted `./bin/virc 2026.2.45` (`760.9 MiB` / `32.91 s` `-O0`, `782.1 MiB` / `67.76 s` `-O1`). |
| 2026-11-29 | Linked VIRC-RPT-0127 |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
