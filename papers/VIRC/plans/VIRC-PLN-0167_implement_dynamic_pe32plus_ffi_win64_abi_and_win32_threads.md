---
id: "VIRC-PLN-0167"
type: "PLAN"
domain: "VIRC"
title: "Implement dynamic PE32+ import directory/IAT/thunks, Win64 positional FFI slots, and Win32 KERNEL32 thread runtime"
status: "COMPLETED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler-team"
components:
  - "compiler/src/backend/pe"
  - "compiler/src/backend"
  - "compiler/src/lower/ast_to_mir"
  - "compiler/src/main/driver/pipeline"
  - "stdlib/vir/thread"
  - "tests"
related:
  issues:
    - "VIRC-ISS-0188"
  plans: []
  reports:
    - "VIRC-RPT-0197"
supersedes: null
superseded_by: null
tags:
  - "windows-x86_64"
  - "pe"
  - "ffi"
  - "win64-abi"
  - "threads"
---

# VIRC-PLN-0167 — Implement dynamic PE32+ import directory/IAT/thunks, Win64 positional FFI slots, and Win32 KERNEL32 thread runtime

## 1. Objective

Close `VIRC-ISS-0188` in `virc 2026.2.110` by implementing full dynamic PE32+ FFI imports, Microsoft x64 mixed float+int argument slot indexing, and native Win32 threading/synchronization on `windows-x86_64`.

## 2. Source Issues

- `VIRC-ISS-0188`

## 3. Scope

- Dynamic PE32+ `.rdata` IAT/ILT/IDT/Hint-Name/reloc builder (`pe/rdata.vri`, `pe/reloc.vri`, `pe.vri`) with automatic RVA calculation and POSIX->UCRT alias mapping (`getpid->_getpid`, `write->_write`, `read->_read`, `open->_open`, `close->_close`, `getcwd->_getcwd`, `isatty->_isatty`, `fileno->_fileno`).
- Dynamic 8-byte IAT jump thunks (`FF 25 <disp32> CC CC`) appended after `PE_STUB_END` (`mc_encoder_x86_64.vri`, `pe.vri`).
- `PE_STUB_THREAD_TRAMPOLINE`, `PE_STUB_THREAD_GET_TRAMPOLINE`, and `PE_STUB_NOOP_ZERO` (`pe/layout.vri`, `pe/stubs_x86_math.vri`).
- Shared positional foreign argument index on Windows x64 (`ast_to_mir/calls.vri`).
- Lazy `dlopen("KERNEL32.dll")` + `dlsym` Win32 thread/`SRWLOCK`/`CONDITION_VARIABLE` backend in `stdlib/vir/thread/thread.vri` (`vir_get_platform() == 6 || 7`).

## 4. Current Architecture

- Hardcoded 20-entry `KERNEL32.dll` `.rdata` table with manual RVA constants; all foreign calls rejected with `E3104` on Windows; POSIX-only `thread.vri`.

## 5. Proposed Architecture

- Preserve the 20 fixed `KERNEL32.dll` runtime IAT slots at `rdata_rva + 0..159` and dynamically emit additional `KERNEL32.dll`, `ucrtbase.dll`, `WS2_32.dll`, and custom DLL descriptors + IAT thunks.
- Route dead-branch POSIX-only thread/syscall externs (`pthread_*`, `sched_yield`, `usleep`, `syscall`) to `PE_STUB_NOOP_ZERO` on PE so portable stdlib modules never fail Windows loader entry-point lookup.

## 6. Design Decisions

- Use `ucrtbase.dll` (built-in Windows 10/11 OS UCRT) for standard C/math `@bind(c)` symbols.
- Keep `windows-arm64` fail-closed with `E3104` (`FFI-012`) until ARM64 PE dynamic FFI thunks are implemented.
- Load Win32 thread APIs lazily via `dlopen("KERNEL32.dll")` / `dlsym` in `thread.vri` so macOS and Linux binaries incur zero Windows symbol references.

## 7. Implementation Plan

1. Add `PE_STUB_THREAD_TRAMPOLINE`, `PE_STUB_THREAD_GET_TRAMPOLINE`, `PE_STUB_NOOP_ZERO` to `pe/layout.vri` and `pe/stubs_x86_math.vri`.
2. Rewrite `pe/rdata.vri` for dynamic multi-DLL IAT/ILT/IDT/Hint-Name emission and update `pe/reloc.vri`, `pe.vri`, `mc_encoder_x86_64.vri`.
3. Enable `windows-x86_64` foreign FFI in `pipeline.vri` / `step_backend.vri` and fix Win64 positional slot indexing in `ast_to_mir/calls.vri`.
4. Add Win32 thread/SRWLock/CondVar backend to `stdlib/vir/thread/thread.vri`, update `FFI-008` / `FFI-012`, bump `config.vri` to `2026.2.110`, bootstrap 3-stage, and run clean 6-worker 33-group sweep on `vir-windows`.

## 8. Compatibility

- Backward-compatible across all 4 native targets; fixed `KERNEL32.dll` runtime thunks `0..19` remain at identical offsets.

## 9. Migration

- None required; `@bind(c)` and `thread` APIs work transparently on `windows-x86_64`.

## 10. Validation Plan

- 3-stage bit-exact self-host bootstrap, `sync_virc.py --check`, `vm.vri` (`-O0..-O3`), macOS `§15`/`§22`, and full 33-group sweep on `vir-windows`.

## 11. Risks

- Mixed float+int Win64 FFI calls could misalign registers; verified explicitly via `FFI-008` (`ldexp(0.75, 3) == 6.0`).

## 12. Rollback Strategy

- Revert the single dedicated `VIRC-ISS-0188` commit and re-run 3-stage bootstrap.

## 13. Exit Criteria

- `windows-x86_64` passes `§26` (`313/313`), `§32` (`20/20`), `§23` (`16/16`), `§24` (`9/9`), `async_contract` (`32/32`), and `FFI-008`, with zero macOS regressions.

## 14. Related Papers

- `VIRC-ISS-0188`
- `VIRC-RPT-0197`

## 15. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-21 | compiler-team | Authored and completed plan for `VIRC-ISS-0188` in `virc 2026.2.110`. |
