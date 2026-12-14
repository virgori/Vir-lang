---
id: "VIRC-PLN-0108"
type: "PLAN"
domain: "VIRC"
title: "Sub-550 MiB self-build via exact-sized bvec_new_cap, per-statement parser arena, zero-tuple lex_advance_byte, fast string literals, and decomposition of remaining 1,300-2,995-line backend god files"
status: "COMPLETED"
created: "2026-11-29"
updated: "2026-12-01"
owners:
  - "compiler"
components:
  - "runtime"
  - "frontend"
  - "backend"
  - "lowering"
  - "performance"
related:
  issues:
    - "VIRC-ISS-0129"
  plans: []
  reports:
    - "VIRC-RPT-0128"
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

# VIRC-PLN-0108 — Sub-550 MiB self-build via exact-sized bvec_new_cap, per-statement parser arena, zero-tuple lex_advance_byte, fast string literals, and decomposition of remaining 1,300-2,995-line backend god files

## 1. Objective

Resolve `VIRC-ISS-0129` by cutting `compiler/generated/virc.vri` self-build peak RAM from `761 MiB` (`-O0`) / `782 MiB` (`-O1`) down to **`<= 550 MiB` (`-O0`) / `<= 580 MiB` (`-O1`)**, cutting wall time from `32.9 s` / `67.8 s` down to **`<= 28 s` / `<= 55 s`**, and decomposing the three largest remaining backend god files (`x86_64.vri`, `stubs_x86_64.vri`, `emit_func.vri`) into cohesive `<= 750`-line modules.

## 2. Source Issues

- `VIRC-ISS-0129`

## 3. Scope

### In Scope
- Phase 1: `bvec_new_cap(cap: int)` in `vec_rt.vri`; exact-sized string data fragments in `step_stream.vri` / `step_backend.vri`; `arena:` / exact-sized SHA-256 buffers in `macho.vri`.
- Phase 2: Per-statement `arena: ... end` in `parser.vri`; zero-tuple `lex_advance_byte` in `lexer/cursor.vri` + `lexer.vri` + `lexer/numbers.vri` + `lexer/strings.vri`; plain string literal fast path + `sb_new_arena()` for escaped strings; cached `"return"`/`"while"` keyword fat-strings.
- Phase 3: Split `lower/lir_to_mc/x86_64.vri` (`2,583` lines), `backend/pe/stubs_x86_64.vri` (`2,995` lines), and `lower/lir_codegen/emit_func.vri` (`1,325` lines) into cohesive leaf modules (`<= 750` lines each), registered in `compiler/module.list`, `compiler/src/entry.vri`, and `virc.vri`.
- Phase 4: Bump to `2026.2.46`, clean 3-stage bit-exact fixpoint, promote `./bin/virc` + `./bin/vir-lsp` (`121/121`), run Groups `1, 3, 4, 9, 13, 15, 27` + gates, publish accepted `VIRC-RPT`, close `VIRC-ISS-0129`.

### Out of Scope
- Changing Vir surface syntax or external binary/LSP ABI.

## 4. Current Architecture

- `bvec_new()` allocates `4 KiB` per short string literal (`~20k` × `4 KiB` = `~80+ MiB`).
- `parse_program` retains ~160 MB of bump tuples across all 5,564 top-level items; `lex_advance` allocates ~86 MB of bump tuples across 5.37M bytes.
- Three monolithic backend functions (`1,889` / `1,680` / `1,319` lines) dominate compile time (`~40%`).

## 5. Proposed Architecture

1. **Exact-Sized Byte Vectors (`bvec_new_cap`):** Allocate `HEADER_SIZE + max(cap, 16)` bytes for string `MCDataFragment`s and Mach-O SHA-256 digests (`~100 MiB` savings).
2. **Per-Statement Parser `arena:` + Zero-Tuple Lexer:** Reclaim all parser tuples after every top-level statement (`~150 MiB` savings); eliminate `(Lexer, byte)` tuples via `lex_advance_byte` (`~86 MiB` savings) and eliminate `sb_new()` per plain string literal.
3. **Backend God-File Decomposition:** Split `lir_func_to_mc_x86_64`, `pe_append_stubs_x86_64`, and `emit_lir_arm64_into` into focused helper modules (`<= 750` lines each) so both maintainability and compiler throughput improve sharply.

## 6. Design Decisions

- **Preserve `lex_advance` compatibility wrapper:** Keep `lex_advance(ref lex: Lexer)` exported for any external callers while hot lexer loops call `lex_advance_byte(ref lex: Lexer) -> int`.
- **Keep `bvec_new()` unchanged for large code/object buffers (`4096 B`)** while small exact-known payloads call `bvec_new_cap(cap)`.

## 7. Implementation Plan

1. Phase 1: `bvec_new_cap` + `step_stream.vri` / `step_backend.vri` / `macho.vri`.
2. Phase 2: `parser.vri` per-statement `arena:` + `lex_advance_byte` + plain string fast path + cached keywords.
3. Phase 3: Split `lir_to_mc/x86_64.vri`, `backend/pe/stubs_x86_64.vri`, `lower/lir_codegen/emit_func.vri` + update `module.list` / `entry.vri` / `virc.vri`.
4. Phase 4: Bump `2026.2.46`, verify clean 3-stage bit-exact fixpoint, promote `./bin/virc` + `./bin/vir-lsp`, run all 7 groups + gates, publish accepted `VIRC-RPT`, close `VIRC-ISS-0129`.

## 8. Compatibility

- 100% source-, ABI-, diagnostic-, and LSP-compatible.

## 9. Migration

- None required.

## 10. Validation Plan

- `/usr/bin/time -l` peak footprint & wall time on `compiler/generated/virc.vri` at `-O0` (`<= 550 MiB`, `<= 28 s`) and `-O1` (`<= 580 MiB`, `<= 55 s`).
- `./bin/virc compiler/src/entry.vri --check` (`0` errors), bit-exact `Stage-2 === Stage-3` fixpoint, `test_arena_and_codegen_perf.sh`, `test_no_raw_struct_offsets.sh`, `vir-lsp-test` (`121/121`), and `./run_tests.sh` Groups `1, 3, 4, 9, 13, 15, 27`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Parser `arena:` reclaims a bump string attached to `p.error_msg` during error recovery | Low | Medium | `p.error_msg` uses `rt_strcat` (TLSF) and `ParserErrorEntry` uses `vir_alloc(56)`; verify negative syntax fixtures in Groups 1, 4, 9, 13, 27 and `vir-lsp-test` (`121/121`). |
| Splitting `x86_64.vri`/`stubs_x86_64.vri`/`emit_func.vri` drops an arm or closing `end` | Medium | Medium | Verify via `./bin/virc compiler/src/entry.vri --check` + Group 3 (which executes x86_64/PE/ARM64 convergence tests!). |

## 12. Rollback Strategy

Revert via `git checkout` and retain `./bin/virc 2026.2.45`.

## 13. Exit Criteria

- [ ] All 4 phases completed and verified against `VIRC-ISS-0129 §10`.
- [ ] Self-build meets `-O0 <= 550 MiB / <= 28 s` and `-O1 <= 580 MiB / <= 55 s`.
- [ ] Bit-exact `Stage-2 === Stage-3` fixpoint, `entry.vri --check` (`0` errors), `vir-lsp-test` `121/121`, all 7 groups PASS, `VIRC-RPT` accepted, `VIRC-ISS-0129` closed.

## 14. Related Papers

- `VIRC-ISS-0129`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-29 | Authored and approved `VIRC-PLN-0108` for `VIRC-ISS-0129`. |
| 2026-12-01 | Linked VIRC-RPT-0128 |
