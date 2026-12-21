---
id: "VIRC-ISS-0188"
type: "ISSUE"
domain: "VIRC"
title: "Implement Windows PE32+ dynamic FFI import table (ucrtbase.dll, KERNEL32.dll, WS2_32.dll, custom DLLs), Win64 mixed float+int ABI slot indexing, and native Win32 thread/SRWLock/CondVar runtime"
status: "CLOSED"
severity: "S1"
priority: "P0"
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
  issues: []
  plans:
    - "VIRC-PLN-0167"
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

# VIRC-ISS-0188 — Implement Windows PE32+ dynamic FFI import table (ucrtbase.dll, KERNEL32.dll, WS2_32.dll, custom DLLs), Win64 mixed float+int ABI slot indexing, and native Win32 thread/SRWLock/CondVar runtime

## 1. Summary

Full 33-group testing on `windows-x86_64` (`virc 2026.2.109`) showed `1,889/2,026 PASS (93.24%, 137 FAIL)` primarily because:
1. **No dynamic PE32+ FFI import builder (`E3104`):** `compiler/src/backend/pe/rdata.vri` only emitted a hardcoded 20-entry `KERNEL32.dll` import table and `pipeline.vri` / `step_backend.vri` rejected all `@bind(c)` / `FFI_KIND_FOREIGN` calls on Windows with `E3104`, blocking `AI-042..049` (32 tests), `Q80-001/005/011` (12 tests), `WORKER-001..005`, `ASYNCEXEC-001..003`, `SIMD-014`, `testAudioParallelContract`, and `FFI-*`.
2. **Win64 mixed float+int ABI slot bug:** `compiler/src/lower/ast_to_mir/calls.vri` assigned separate integer and float counters (`foreign_integer_index` / `foreign_float_index`) for foreign calls even on Windows x64, causing mixed calls like `ldexp(0.75, 3)` to place `3` in `rcx` (slot 0) instead of `rdx` (slot 1) and return `0.75` instead of `6.0`.
3. **Missing PE x86-64 thread trampoline & Win32 thread runtime:** `stdlib/vir/thread/thread.vri` only called POSIX `pthread_*` / `usleep` / `sched_yield`, and PE x86-64 lacked `PE_STUB_THREAD_TRAMPOLINE` / `PE_STUB_THREAD_GET_TRAMPOLINE`.

## 2. Context

Driving `windows-x86_64` to 100% pass rate alongside `macos-arm64`, `linux-arm64`, and `linux-x86_64`.

## 3. Expected Behavior

- `windows-x86_64` natively compiles and executes `@bind(c)` and `extern from` calls via dynamic PE32+ IAT/ILT/IDT tables (`KERNEL32.dll`, `ucrtbase.dll`, `WS2_32.dll`, custom DLLs) with full Microsoft x64 ABI compliance (including mixed float+int positional argument slots).
- `windows-arm64` continues to fail closed with `E3104`.
- `stdlib/vir/thread/thread.vri` runs real Win32 threads (`CreateThread`, `WaitForSingleObject`, `SRWLOCK`, `CONDITION_VARIABLE`, `Sleep`, `SwitchToThread`, `GetCurrentThreadId`) on Windows (`vir_get_platform() == 6 || 7`) with zero regressions on macOS/Linux.

## 4. Actual Behavior

- All `@bind(c)` math, thread, and FFI tests failed on `windows-x86_64` with `E3104`; `ldexp(0.75, 3)` returned `0.75` before the Win64 positional slot fix.

## 5. Reproduction

Run the 33-group `./run_tests.sh` suite on `windows-x86_64` (`vir-windows`).

## 6. Evidence

- Clean 6-worker junction-based 33-group sweep on `windows-x86_64` (`virc 2026.2.110`): `1,982 / 2,026 PASS (97.83%)` — 20/33 groups at 100.0% PASS, including `§26 AI` (`313/313`), `§32 Audio` (`20/20`), `§33 Multimedia` (`10/10`), `§23 Port` (`16/16`), `§24 GPU/SIMD/Atomic` (`9/9`), `§12 Strings/SQLite/HTML` (`65/65`), and `async_contract` (`32/32`).

## 7. Scope

- PE32+ dynamic import table builder (`pe/rdata.vri`, `pe.vri`, `pe/reloc.vri`, `pe/layout.vri`, `pe/stubs_x86_math.vri`, `mc_encoder_x86_64.vri`), Win64 positional foreign call slots (`ast_to_mir/calls.vri`), `pipeline.vri` / `step_backend.vri` x86-64 Windows FFI enablement, and Win32 thread runtime (`stdlib/vir/thread/thread.vri`).

## 8. Preliminary Analysis

Win64 shadow space (`32` bytes), `xmm0..xmm3` float loading, and `xmm0 -> rax` float return were already present in `lir_to_mc/x86_64.vri`; adding dynamic PE `.rdata` imports, dynamic `.text` IAT thunks, shared positional argument indexing, and Win32 `KERNEL32.dll` thread bindings unlocked 93+ Windows failures in one wave.

## 9. Impact

Raised `windows-x86_64` 33-group pass rate from `93.24%` (`1,889/2,026`) to `97.83%` (`1,982/2,026`), eliminating 93 failures across AI/math, Q8_0, threading, audio parallelism, and FFI.

## 10. Acceptance Criteria

- [x] `windows-x86_64` `§26 AI` (`313/313`), `§32 Audio` (`20/20`), `§23 Port` (`16/16`), `§24 GPU/SIMD` (`9/9`), `async_contract` (`32/32`), and `FFI-008` (`ldexp(0.75, 3) == 6.0`) all PASS.
- [x] `windows-arm64` `FFI-012` continues to fail closed with `E3104`.
- [x] 3-stage bit-exact self-host bootstrap (`cmp -s ./bin/virc_s2 ./bin/virc_s3`), `sync_virc.py --check`, `vm.vri` (`-O0..-O3` -> `1679159690`), and macOS ARM64 `§15` / `§22` 100% PASS.

## 11. Related Papers

- `VIRC-PLN-0167`
- `VIRC-RPT-0197`

## 12. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-21 | compiler-team | Implemented PE32+ dynamic FFI, Win64 mixed float+int slot indexing, and Win32 native thread runtime in `virc 2026.2.110`. |
