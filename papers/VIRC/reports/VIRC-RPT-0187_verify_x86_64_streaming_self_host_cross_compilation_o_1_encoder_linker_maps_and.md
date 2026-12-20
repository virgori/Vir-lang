---
id: "VIRC-RPT-0187"
type: "REPORT"
domain: "VIRC"
title: "Verify x86-64 streaming self-host cross-compilation, O(1) encoder/linker maps, and native WSL2/Windows execution"
status: "ACCEPTED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "pipeline"
  - "backend/mc_encoder_x86_64"
  - "backend/elf"
  - "backend/pe"
  - "lower/lir_codegen_x86"
  - "rt/string_rt"
related:
  issues:
    - "VIRC-ISS-0178"
  plans:
    - "VIRC-PLN-0157"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "x86_64"
  - "streaming"
  - "performance"
  - "self-host"
  - "aslr"
---

# VIRC-RPT-0187 — Verify x86-64 streaming self-host cross-compilation, O(1) encoder/linker maps, and native WSL2/Windows execution

## 1. Executive Summary

`VIRC-ISS-0178` is resolved and verified across macOS ARM64, WSL2 Debian (`linux-x86_64`), and native Windows (`windows-x86_64`) on `virc 2026.2.100`:
- Full 9,092-function self-host cross-compilation succeeds in **22.17s** (`linux-x86_64 -O2`), **12.58s** (`linux-x86_64 -O0`, down from `>2m15s` infinite stall), and **21.65s** (`windows-x86_64 -O2`).
- Live execution of the emitted native `virc 2026.2.100` binaries uncovered and fixed two additional Linux x86-64 runtime bugs: missing null/identity guards in the ELF x86-64 `LIR_RT_STR_EQ` stub (`stub_emit.vri`), and 47-bit Linux x86-64 ASLR pointers (`0x0000_7xxx_xxxx_xxxx`) colliding with 6-byte packed ASCII detection in `fat_str_packed_ascii_len`.
- Final native checks passed **20/20** under WSL2 Debian ASLR and cleanly on native Windows PE32+.

## 2. Source Issues

- `VIRC-ISS-0178`

## 3. Source Plans

- `VIRC-PLN-0157`

## 4. Implementation Summary

1. Enabled streaming per-function `arena:` lowering (`step_stream.vri`) for large non-ARM64 builds (`ast_node_child_count(ast) >= 512`) in `pipeline.vri`, preventing whole-program TLSF exhaustion/SIGSEGV while preserving whole-program `-O2`/`-O3` inlining and SROA on small/medium programs.
2. Replaced all `O(N²)` linear symbol, call, alias, branch-label, and data-section scans with `O(1)` open-addressing hash maps in `mc_encoder_x86_64.vri`, `elf.vri`, `pe.vri`, and `pe/reloc.vri` (using `arena:` blocks for pure-patching tables).
3. Added `cmp rdi, rsi` and null-pointer guards (`test rdi, rdi`, `test rsi, rsi`) to the ELF x86-64 `LIR_RT_STR_EQ` runtime stub in `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri`.
4. Guarded `fat_str_packed_ascii_len` in `compiler/src/rt/string_rt.vri` against live bump-arena and TLSF heap pointers (`rt_ptr_in_bump_arena`, `tlsf_seg_find`, `tlsf_direct_find`).
5. Bumped compiler version to `2026.2.100` in `compiler/src/main/driver/config.vri`.

## 5. Changes by Component

### `compiler/src/main/driver/pipeline.vri`
- change: Widened `can_stream` condition from `(g_mir_opt_level <= 1)` to `(g_mir_opt_level <= 1 || ast_node_child_count(ast) >= 512)`.
- reason: Whole-program `-O2` on 9,092 functions overflowed/corrupted TLSF inside `mir_rename_variables` (`SIGSEGV`).
- impact: Self-host x86-64 `-O2` builds run in bounded memory per function inside `arena:`.

### `compiler/src/backend/mc_encoder_x86_64.vri`
- change: Replaced 5 `O(N²)` linear scans (`address_ri`, `call_fixups`, alias dedup, `branch_fixups`, `syms`) with `O(1)` FNV-1a cstr and i64 hash maps.
- reason: Eliminates ~60B-iteration branch/call fixup stalls on self-host builds.
- impact: `-O0` cross-compile dropped from `>135s` hang to `12.58s`.

### `compiler/src/backend/elf.vri`, `compiler/src/backend/pe.vri`, `compiler/src/backend/pe/reloc.vri`
- change: Replaced `O(N²)` relocation and data-section symbol scans with `O(1)` open-addressing hash maps (`arena:`-backed in `elf.vri` and `pe/reloc.vri`).
- reason: Eliminates linker-phase quadratic scans for both Linux ELF and Windows PE32+ self-host binaries.
- impact: Full ELF and PE32+ linking completes in `< 1s`.

### `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri`
- change: Added pointer-equality and null-pointer guards to `LIR_RT_STR_EQ`.
- reason: Live WSL2 execution of `virc_linux_x86_64` faulted at `movzbq (%rsi), %rdx` with `rsi = 0` (`ptrace` verified).
- impact: Matches ARM64 and Windows PE `rt_str_eq` null safety.

### `compiler/src/rt/string_rt.vri`
- change: Rejected bump-arena and TLSF pointers in `fat_str_packed_ascii_len`.
- reason: 47-bit Linux x86-64 ASLR pointers (`0x0000_7xxx_xxxx_xxxx`) occasionally have 6 printable ASCII low bytes, causing `6 bytes after preprocess` truncation.
- impact: `20/20` consecutive runs passed under default Linux x86-64 ASLR.

## 6. Deviations from Plan

Expanded scope during live verification on `vir-windows` to fix the two Linux x86-64 runtime issues (`stub_emit.vri` `LIR_RT_STR_EQ` null guard and `string_rt.vri` 47-bit ASLR pointer guard) required for Acceptance Criterion 3 (native `virc` compiling programs cleanly on WSL2 Debian). Both updates were recorded in `VIRC-PLN-0157`.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| macOS ARM64 3-stage bit-exact self-host bootstrap | PASS | `cmp -s ./bin/virc_s2 ./bin/virc_s3` (`BIT_EXACT_OK 8864815`, `virc 2026.2.100`) |
| `benchmarks/suite/vm/vm.vri` `-O0..-O3` gate | PASS | `1679159690` across all 4 optimization levels |
| `./bin/virc --target linux-x86_64 -O2 compiler/src/entry.vri` | PASS | `12,678,885` B code, `real 22.17s`, exit `0` |
| `./bin/virc --target linux-x86_64 -O0 compiler/src/entry.vri` | PASS | `13,882,319` B code, `real 12.58s`, exit `0` |
| `./bin/virc --target windows-x86_64 -O2 compiler/src/entry.vri` | PASS | `11,816,255` B code, `real 21.65s`, exit `0` |
| Native WSL2 Debian `virc_linux_x86_64 -O2` 20x ASLR stress | PASS | `WSL2_20_RUNS=20/20` (output `142` each run) |
| Native Windows PE32+ `virc_win_x86_64.exe -O2` compile+exec | PASS | `WIN_O2_EXIT=0`, `WIN_O2_OUT=142`, compile time `~25 ms` |

### Regression
- macOS ARM64 self-host determinism and JumpTable `vm.vri` (`-O0..-O3`) verified intact.

### Conformance
- ELF64 and PE32+ binaries run directly on Linux x86-64 (WSL2 Debian) and Windows 11 x86-64 with zero external linker dependencies.

## 8. Acceptance Criteria

- [x] `./bin/virc --target linux-x86_64 -O2 compiler/src/entry.vri -o /tmp/virc_linux_x86_64` and `--target windows-x86_64 -O2` succeed with 0 errors and produce runnable binaries on `vir-windows` (WSL2 Debian and native Windows).
- [x] `-O0` x86-64 self-host cross-compilation completes in `< 30s` (`12.58s`, eliminating the `O(N²)` encoder/linker bottleneck).
- [x] Native `virc` on WSL2 `linux-x86_64` passes `--version` and compiles test programs cleanly (`20/20` runs PASS).

## 9. Known Limitations

- `windows-x86_64` PE self-host build emits a non-fatal warning `unresolved symbol for PE target: rt_atomic_add64` for unused parallel-worker helper paths (parallel workers are ARM64-only); does not affect execution.
- x86-64 `-O3` runtime hangs on two E2E tests and Windows PE `math.sqrt` native `sqrtsd` lowering are tracked in `VIRC-ISS-0179`.

## 10. Remaining Work

- Proceed to `VIRC-ISS-0179` (x86-64 `-O3` hangs and native `sqrtsd`).

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0178` — Closed by this report.
- `VIRC-PLN-0157` — Completed by this report.
- `VIRC-ISS-0179` — Next x86-64 issue.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Accepted verification report for `VIRC-ISS-0178` (`virc 2026.2.100`). |
