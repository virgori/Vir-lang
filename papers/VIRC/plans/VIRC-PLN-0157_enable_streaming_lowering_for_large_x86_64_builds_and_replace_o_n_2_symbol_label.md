---
id: "VIRC-PLN-0157"
type: "PLAN"
domain: "VIRC"
title: "Enable streaming lowering for large x86-64 builds and replace O(N^2) symbol/label scans with O(1) hash maps in x86-64 MC encoder and ELF/PE linkers"
status: "COMPLETED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "pipeline"
  - "backend/mc_encoder_x86_64"
  - "backend/elf"
  - "backend/pe"
related:
  issues:
    - "VIRC-ISS-0178"
  plans: []
  reports:
    - "VIRC-RPT-0187"
supersedes: null
superseded_by: null
tags:
  - "x86_64"
  - "streaming"
  - "performance"
  - "self-host"
  - "mc_encoder"
  - "elf"
  - "pe"
---

# VIRC-PLN-0157 — Enable streaming lowering for large x86-64 builds and replace O(N^2) symbol/label scans with O(1) hash maps in x86-64 MC encoder and ELF/PE linkers

## 1. Objective

Fix `VIRC-ISS-0178` so `virc` cross-compiles the full self-hosted compiler (`compiler/src/entry.vri`, ~9,077 functions) cleanly and quickly to both `linux-x86_64` (ELF) and `windows-x86_64` (PE32+) at both `-O2` and `-O0`, eliminating:
1. The `-O2` `SIGSEGV` (`KERN_INVALID_ADDRESS at 0x125` in `tlsf_remove_block` via `vec_push_rt` inside `mir_rename_variables`) triggered when whole-program `pipeline.vri` retains all ~9,077 functions' MIR in TLSF simultaneously.
2. The `O(N²)` linear symbol/label/relocation lookup stalls in `mc_encoder_x86_64.vri`, `elf.vri`, `pe.vri`, and `pe/reloc.vri`.

## 2. Source Issues

- `VIRC-ISS-0178` — x86-64 self-host cross-compilation `-O2` SIGSEGV in whole-program pipeline and `-O0` `O(N²)` MC encoder stall.

## 3. Scope

### In Scope
- `compiler/src/main/driver/pipeline.vri`: Enable streaming per-function `arena:` lowering (`step_stream.vri`) for large builds (`ast_node_child_count(ast) >= 512`) even at `-O2`/`-O3` when not on the parallel ARM64 path.
- `compiler/src/backend/mc_encoder_x86_64.vri`: Replace all 5 `O(N²)` linear scans (`g_x86_data_relocs` × `func_names`, `g_x86_call_fixups` × `func_names`, runtime stub alias deduplication, `g_x86_branch_fixups` × `g_x86_label_ids`, and `syms` × `func_names`) with `O(1)` open-addressing hash maps.
- `compiler/src/backend/elf.vri`: Replace the `O(n_rel × (n_dsec + n_syms))` linear scans in `X86_64_PC32` relocation patching with `O(1)` hash maps (`dsec_map`, `sym_map`).
- `compiler/src/backend/pe.vri` & `compiler/src/backend/pe/reloc.vri`: Replace the `O(n_secs × n_syms)` and `O(n_rel × n_syms)` linear `rt_streq` scans with `O(1)` hash maps so Windows PE32+ self-host linking is also `O(N)`.
- `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri`: Add pointer-equality (`cmp rdi, rsi`) and null-pointer (`test rdi, rdi`, `test rsi, rsi`) guards to the ELF x86-64 `LIR_RT_STR_EQ` stub (matching ARM64 and Windows PE stubs) so native Linux x86-64 `virc` never dereferences null during `rt_str_eq`.
- `compiler/src/rt/string_rt.vri`: Reject live bump-arena and TLSF heap pointers (`rt_ptr_in_bump_arena`, `tlsf_seg_find`, `tlsf_direct_find`) in `fat_str_packed_ascii_len` so 47-bit Linux x86-64 ASLR addresses (`0x0000_7xxx_xxxx_xxxx`) whose 6 low bytes happen to be printable ASCII are never misclassified as 6-byte packed strings.
- `compiler/src/main/driver/config.vri`: Bump compiler version to `2026.2.100`.

### Out of Scope
- x86-64 `-O3` runtime hangs (`tail_call_mutual_and_tre_e2e`, `mir_inline_multiblock_and_f64_leaf_e2e`) and Windows PE `math.sqrt` native `sqrtsd` lowering (tracked separately in `VIRC-ISS-0179`).
- Multi-worker parallel x86-64 compilation.

## 4. Current Architecture

- On ARM64, `pipeline.vri` routes `-O2`/`-O3` and large builds to `virc_step_parallel_arm64_compile`, which lowers and optimizes every function inside an isolated per-function `arena:` block.
- On x86-64 (`-O2`/`-O3`), `can_stream` is currently gated by `(g_mir_opt_level <= 1)`, forcing all 9,077 functions of `compiler/src/entry.vri` through whole-program `virc_step_lower`. Around function ~6325/9077, TLSF metadata corruption / exhaustion triggers `SIGSEGV` in `tlsf_remove_block` called from `mir_rename_variables`.
- Meanwhile, `step_stream.vri` already implements the complete per-function `-O2`/`-O3` pipeline (`mir_opt_run_spec_pipeline`, `opt_backend_run_mir_post`, `optBackendRunLirPreLevel`, graph-coloring regalloc, `opt_backend_run_lir_post`) inside an `arena:` block.
- In `mc_encoder_x86_64.vri`, `elf.vri`, `pe.vri`, and `pe/reloc.vri`, symbol, label, and data-section lookups use nested `O(N²)` `rt_streq` / integer loops (up to ~60B iterations on self-host branch/call fixups), causing >2m stalls.

## 5. Proposed Architecture

- Widen `can_stream` in `pipeline.vri` to `(g_mir_opt_level <= 1 || ast_node_child_count(ast) >= 512)`:
  - Small and medium programs/benchmarks (`< 512` top-level AST children) retain whole-program inlining and entity SROA at `-O2`/`-O3`.
  - Large builds (`>= 512` top-level AST children, including self-host `compiler/src/entry.vri` with ~15,242 children) run per-function streaming lowering inside `arena:` blocks, bounding peak memory and avoiding TLSF corruption.
- Introduce `O(1)` open-addressing FNV-1a cstr and i64 hash maps (matching `mc_encoder_arm64/relax.vri`) in `mc_encoder_x86_64.vri`, `elf.vri`, `pe.vri`, and `pe/reloc.vri`, using native `arena:` blocks (`avec_new_zeroed_rt`) wherever safe from escaping heap allocations.

## 6. Design Decisions

### Decision 1 — Stream large non-ARM64 builds at `-O2`/`-O3` via AST child-count threshold (`>= 512`)
**Decision:** Gate streaming at `-O2`/`-O3` with `ast_node_child_count(ast) >= 512`.
**Rationale:** Matches the existing large-build threshold pattern in `pipeline.vri`, keeps whole-program `-O2`/`-O3` optimizations (cross-function inlining, entity SROA) active on all benchmarks and E2E tests, and guarantees bounded memory on self-host scale builds.
**Alternatives considered:** Streaming all x86-64 `-O2`/`-O3` builds unconditionally (rejected: would disable cross-function inlining on small benchmarks).
**Trade-offs:** Large builds (`>= 512` top-level items) on x86-64 skip cross-function inlining, matching ARM64's parallel worker compilation model.

### Decision 2 — Keep first-match semantics in all `O(1)` hash maps
**Decision:** Insert into open-addressing tables with first-key-wins semantics (`existing == key || rt_streq(...) == 1` returns early without overwriting).
**Rationale:** Preserves exact tie-breaking behavior of the original linear scans in `mc_encoder_x86_64.vri`, `elf.vri`, `pe.vri`, and `pe/reloc.vri`.
**Alternatives considered:** Sorting and binary search (rejected: requires sorting auxiliary parallel vectors and `O(N log N)` overhead vs `O(N)` hashing).
**Trade-offs:** Small temporary table allocation (~2× key count), immediately reclaimed on scope exit or `vec_free_rt`.

## 7. Implementation Plan

### Phase 1 — Streaming gate for large x86-64 builds
- files/modules: `compiler/src/main/driver/pipeline.vri`
- changes: Widen `can_stream` condition from `(g_mir_opt_level <= 1)` to `(g_mir_opt_level <= 1 || ast_node_child_count(ast) >= 512)`.
- dependencies: None.
- expected result: Self-host x86-64 `-O2` builds stream per-function inside `arena:` without hitting TLSF exhaustion/SIGSEGV.

### Phase 2 — `O(1)` hash maps in x86-64 MC encoder and ELF/PE linkers
- files/modules: `compiler/src/backend/mc_encoder_x86_64.vri`, `compiler/src/backend/elf.vri`, `compiler/src/backend/pe.vri`, `compiler/src/backend/pe/reloc.vri`, `compiler/src/main/driver/config.vri`
- changes: Replace all `O(N²)` symbol, label, alias, and data-section linear scans with FNV-1a / integer open-addressing hash maps; bump compiler version to `2026.2.100`.
- dependencies: Phase 1.
- expected result: `-O0` and `-O2` self-host cross-compiles to both `linux-x86_64` and `windows-x86_64` finish in `< 30s` with 0 errors.

## 8. Compatibility

- Source compatibility: Unchanged.
- ABI / ELF / PE32+ format: Identical binary output semantics; only lookup complexity and memory footprint change.
- Public API / stdlib / LSP: Unchanged.

## 9. Migration

No migration required.

## 10. Validation Plan

- 3-stage bit-exact self-host bootstrap on macOS ARM64 (`cmp -s ./bin/virc_s2 ./bin/virc_s3`).
- Regression gate: `benchmarks/suite/vm/vm.vri` at `-O0..-O3` outputs `1679159690`.
- Cross-compilation timing & exit-code verification:
  - `./bin/virc --target linux-x86_64 -O2 compiler/src/entry.vri -o /tmp/virc_linux_x86_64` (`< 30s`, exit 0)
  - `./bin/virc --target linux-x86_64 -O0 compiler/src/entry.vri -o /tmp/virc_linux_x86_64_o0` (`< 30s`, exit 0)
  - `./bin/virc --target windows-x86_64 -O2 compiler/src/entry.vri -o /tmp/virc_win_x86_64.exe` (`< 30s`, exit 0)
- Live execution verification on `vir-windows`:
  - Run `/tmp/virc_linux_x86_64 --version` and compile+run a `.vri` program natively inside WSL2 Debian (`linux-x86_64`).
  - Run `virc_win_x86_64.exe --version` and compile+run a `.vri` program natively on Windows (`windows-x86_64`).

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Hash table full / infinite probe loop | Low | High | Capacity always `pow2(count * 2 + 16)` (load factor `< 0.5`). |
| Escaping entity allocated inside `arena:` block | Low | High | Use `arena:` strictly around pure-patching loops (`branch_fixups`, `pe_resolve_relocations`, `elf` validation) and `vec_new_zeroed_rt` + `vec_free_rt` when interleaved with heap entity creation. |
| Large non-ARM64 build losing whole-program inlining | Low | Low | Threshold `>= 512` top-level AST nodes keeps all benchmarks and tests on whole-program `-O2`/`-O3`. |

## 12. Rollback Strategy

Revert the dedicated commit for `VIRC-ISS-0178` and rebuild `./bin/virc` from the previous commit (`82112dd7`).

## 13. Exit Criteria

- [x] implementation completed;
- [x] 3-stage bit-exact bootstrap passes on macOS ARM64;
- [x] `linux-x86_64` (`-O2`, `-O0`) and `windows-x86_64` (`-O2`) self-host cross-compilations succeed in `< 30s`;
- [x] emitted native `virc` binaries execute cleanly on `vir-windows` (WSL2 Debian & native Windows);
- [x] verification report `VIRC-RPT-0187` created and accepted;
- [x] `VIRC-ISS-0178` closed and committed in 1 dedicated local git commit.

## 14. Related Papers

- `VIRC-ISS-0178` — Source issue.
- `VIRC-ISS-0179` — Follow-up issue for x86-64 `-O3` runtime hangs and Windows PE `math.sqrt`.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Initial approved implementation plan for `VIRC-ISS-0178`. |
| 2026-12-21 | Marked `COMPLETED` following `VIRC-RPT-0187`. |
| 2026-12-21 | Linked VIRC-RPT-0187 |
