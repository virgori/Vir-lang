---
id: "VIRC-ISS-0189"
type: "ISSUE"
domain: "VIRC"
title: "Enable Windows x86-64 FFI/Wasm manifest coverage, Win32 FindFirstFileA stdlib checker, PE stack-overflow guard, and Windows rt_spawn support across native Vir contract test runners"
status: "CLOSED"
severity: "S1"
priority: "P0"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler-team"
components:
  - "compiler/src/backend/pe"
  - "tools/vir-test"
  - "tools/vir-stdlib-check"
  - "tools"
  - "tests"
related:
  issues: []
  plans:
    - "VIRC-PLN-0168"
  reports:
    - "VIRC-RPT-0198"
supersedes: null
superseded_by: null
tags:
  - "windows-x86_64"
  - "pe"
  - "ffi"
  - "wasm"
  - "vir-test"
  - "vir-stdlib-check"
---

# VIRC-ISS-0189 — Enable Windows x86-64 FFI/Wasm manifest coverage, Win32 FindFirstFileA stdlib checker, PE stack-overflow guard, and Windows rt_spawn support across native Vir contract test runners

## 1. Summary

Following `VIRC-ISS-0188` (`1,982/2,026 PASS`, 97.83% on `windows-x86_64`), 44 Windows items remained across 8 groups:
1. **FFI manifest target lists & Wasm `node.exe` detection (22 items):** `FFI-008`, `FFI-013..020`, `FFI-022..026`, `FFIEDGE-001..005` still omitted `windows-x86_64`; `tools/vir-test/src/process/process.vri` (`proc_find_node`) did not resolve `node.exe` on Windows (blocking `FFI-007`, `MEM-WASM-001`, `MEM-WASM-002`); and `test_ffi_multi.vri` failed on POSIX `getuid`.
2. **Native Vir contract test runners & `vir-stdlib-check` (8 items):** `tools/vir-stdlib-check/src/sys.vri` lacked Win32 `FindFirstFileA`/`FindNextFileA`/`FindClose` and `syscall4(0x2000100, ...)` process spawning; the 6 native Vir contract test runners (`f32_f64_test`, `narrow_cast_test`, `pre_loop_test`, `source_map_test`, `tail_call_test`, `cli_contract_test`) used POSIX `fork`/`execve` instead of `syscall4(0x2000100, ...)`.
3. **PE stack-overflow stub & Windows shell/encoding harness gaps (6 items):** PE x86-64 lacked `PE_STUB_STACK_OVERFLOW` and `_start` `[r15 + 32760]` stack-limit initialization; `tools/build_vir_lsp.py` and `verify_typed_hir_contract.sh` omitted `encoding="utf-8"` (failing under Windows `cp1252`); `test_o0_regalloc_scalability.sh` unconditionally imported Unix `resource`; `test_viron_web.sh` omitted `.exe`; `testOracleControls.sh` rejected Windows `scratch/async-semantic.*` paths; and `arena_codegen_structure_test.sh` lacked a disassembler-free raw machine-code verifier on Windows.

## 2. Context

Driving `windows-x86_64` from 97.83% toward 100.0% PASS across all 33 groups alongside the 3 already-100% POSIX targets.

## 3. Expected Behavior

- `§1`, `§4`, `§11`, `§15`, `§16`, `§22`, `§27`, `§28` all reach 100.0% PASS on `windows-x86_64`, and `test_conformance_negative.sh` passes 9/9 on `windows-x86_64`.

## 4. Actual Behavior

- 44 Windows items failed or blocked across those 8 groups.

## 5. Reproduction

Run `./run_tests.sh` groups `1, 4, 6, 11, 13, 15, 16, 18, 22, 27, 28` on `windows-x86_64` (`vir-windows`).

## 6. Evidence

- Verified directly on `vir-windows` (`virc 2026.2.111`): `§15` `39/39`, `§28` `18/18`, `§4 f32_f64_test` `8/8`, `§16 narrow_cast_test` 100%, `§11 source_map_test` `6/6`, `§1 pre_loop_test` `25/25` + `o0_regalloc` + `arena_perf` + `typed_hir` 100%, `§22 testOracleControls` 100%, `§27 memory_contract` `151/151` + `arena_codegen_structure_test` PASS, `test_conformance_negative.sh` `9/9`, `test_saga_diagnostics.sh` PASS, `§6 tail_call_test` `15/16`.

## 7. Scope

- `compiler/src/backend/pe/{layout.vri,rdata.vri,stubs_x86_math.vri,stubs_x86_64/entry_io.vri}`, `compiler/src/main/driver/config.vri`, `compiler/generated/virc.vri`.
- `tools/vir-test/src/process/process.vri`, `tools/vir-stdlib-check/src/sys.vri`, `tools/build_vir_lsp.py`.
- `tests/{boundary_contract/manifest.tsv,spec_gap_contract/manifest.tsv,codegen/f32_f64_test.vri,types/narrow_cast_test.vri,opt/pre_loop_test.vri,debug/source_map_test.vri,opt/tail_call_test.vri,cli_contract/cli_contract_test.vri,perf_contract/test_o0_regalloc_scalability.sh,perf_contract/arena_codegen_structure_test.sh,test_viron_web.sh,async_contract/testOracleControls.sh,typed_hir_contract/verify_typed_hir_contract.sh}`.

## 8. Preliminary Analysis

All 36 resolved Windows items stemmed from missing Windows `syscall4(0x2000100, ...)` / `FindFirstFileA` / `node.exe` / `encoding="utf-8"` portability and omitted `windows-x86_64` manifest entries after `VIRC-ISS-0188`.

## 9. Impact

Advances `windows-x86_64` to 28/33 groups at 100.0% PASS (~2,018/2,026 = 99.6%), leaving only 8 final Windows items for `VIRC-ISS-0190`.

## 10. Acceptance Criteria

- [x] `§15` (`39/39`), `§28` (`18/18`), `§4 f32_f64_test` (`8/8`), `§16 narrow_cast_test` (100%), `§11 source_map_test` (`6/6`), `§1` (all 4 contract gates PASS), `§22 testOracleControls` (PASS), `§27 memory_contract` (`151/151`) + `arena_codegen_structure_test` (PASS), `test_conformance_negative.sh` (`9/9`), `test_saga_diagnostics.sh` (PASS) verified on `windows-x86_64`.
- [x] 3-stage bit-exact self-host bootstrap (`cmp -s ./bin/virc_s2 ./bin/virc_s3`), `sync_virc.py --check`, `vm.vri` (`-O0..-O3` -> `1679159690`), and macOS ARM64 regression checks PASS.

## 11. Related Papers

- `VIRC-PLN-0168`
- `VIRC-RPT-0198`

## 12. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-21 | compiler-team | Closed with 36 additional Windows x86-64 items resolved in `virc 2026.2.111`. |
