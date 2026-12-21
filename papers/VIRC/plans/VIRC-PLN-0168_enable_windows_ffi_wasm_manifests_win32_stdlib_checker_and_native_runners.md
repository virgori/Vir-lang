---
id: "VIRC-PLN-0168"
type: "PLAN"
domain: "VIRC"
title: "Enable Windows x86-64 FFI/Wasm manifests, Win32 FindFirstFileA stdlib checker, PE stack-overflow stub, and Windows rt_spawn in native Vir test runners"
status: "COMPLETED"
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
  issues:
    - "VIRC-ISS-0189"
  plans: []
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
---

# VIRC-PLN-0168 — Enable Windows x86-64 FFI/Wasm manifests, Win32 FindFirstFileA stdlib checker, PE stack-overflow stub, and Windows rt_spawn in native Vir test runners

## 1. Objective

Close `VIRC-ISS-0189` in `virc 2026.2.111` by resolving 36 of the remaining 44 Windows x86-64 items across FFI/Wasm manifests, `vir-test`, `vir-stdlib-check`, PE stack-overflow handling, native Vir test runners, and Windows shell/UTF-8 contract scripts.

## 2. Source Issues

- `VIRC-ISS-0189`

## 3. Scope

- Add `windows-x86_64` to 19 `FFI-*` and `FFIEDGE-*` manifest rows, resolve `node.exe` on Windows in `tools/vir-test`, and route dead-branch POSIX process/uid externs to `PE_STUB_NOOP_ZERO`.
- Add Win32 `FindFirstFileA`/`FindNextFileA`/`FindClose` and `syscall4(0x2000100, ...)` spawning to `tools/vir-stdlib-check/src/sys.vri`.
- Add `PE_STUB_STACK_OVERFLOW` and `_start` `[r15 + 32760]` stack-limit initialization (`rsp - 14 MiB`) within the 256-byte PE `_start` slot.
- Add Windows `syscall4(0x2000100, ...)` support to the 6 native Vir test runners and fix Windows UTF-8/path/disassembler compatibility in `build_vir_lsp.py`, `verify_typed_hir_contract.sh`, `test_o0_regalloc_scalability.sh`, `test_viron_web.sh`, `testOracleControls.sh`, and `arena_codegen_structure_test.sh`.

## 4. Current Architecture

- Native test runners and `vir-stdlib-check` assumed POSIX `fork`/`execve`/`getdents64`; Windows Python scripts omitted `encoding="utf-8"`; PE `_start` left `[r15 + 32760]` zeroed.

## 5. Proposed Architecture

- Use PE's built-in `syscall4(0x2000100, cmd, out, err, timeout)` across all native runners and `vir-stdlib-check`, lazy `KERNEL32.dll` `FindFirstFileA` for directory walking, and raw machine-code opcode verification in `arena_codegen_structure_test.sh` when no disassembler is installed.

## 6. Design Decisions

- Trim 6 bytes from PE `_start` (`lea rax, [rsp - 0xE00000]` + removing dead post-`ExitProcess` epilogue) so `[r15 + 32760]` initialization fits in `254 <= 256` bytes with zero layout constant churn.

## 7. Implementation Plan

1. Update `pe/layout.vri`, `pe/rdata.vri`, `pe/stubs_x86_math.vri`, `pe/stubs_x86_64/entry_io.vri`, and bump `config.vri` to `2026.2.111`.
2. Update `tools/vir-test/src/process/process.vri`, `tools/vir-stdlib-check/src/sys.vri`, `tools/build_vir_lsp.py`, and the 6 native Vir runners + 6 shell contract scripts.
3. Bootstrap 3-stage bit-exact `virc 2026.2.111`, cross-compile Windows PE, and verify all updated groups on `vir-windows` and macOS ARM64.

## 8. Compatibility

- Fully backward-compatible on macOS ARM64, Linux ARM64, and Linux x86-64.

## 9. Migration

- None required.

## 10. Validation Plan

- 3-stage bit-exact self-host bootstrap, `sync_virc.py --check`, `vm.vri` (`-O0..-O3`), macOS ARM64 contract checks, and targeted Windows x86-64 verification on `vir-windows`.

## 11. Risks

- PE `_start` slot size is strictly enforced at 256 bytes; verified at compile time by `pe_verify_and_pad_slot`.

## 12. Rollback Strategy

- Revert the single dedicated `VIRC-ISS-0189` commit and re-run 3-stage bootstrap.

## 13. Exit Criteria

- `§1`, `§4`, `§11`, `§15`, `§16`, `§22`, `§27`, `§28`, and `test_conformance_negative.sh` verified PASS on `windows-x86_64` with zero macOS regressions.

## 14. Related Papers

- `VIRC-ISS-0189`
- `VIRC-RPT-0198`

## 15. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-21 | compiler-team | Authored and completed plan for `VIRC-ISS-0189` in `virc 2026.2.111`. |
