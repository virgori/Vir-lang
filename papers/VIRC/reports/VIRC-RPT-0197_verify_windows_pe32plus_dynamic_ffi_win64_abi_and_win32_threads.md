---
id: "VIRC-RPT-0197"
type: "REPORT"
domain: "VIRC"
title: "Verify PE32+ dynamic FFI, Win64 mixed float+int ABI, and Win32 thread runtime on Windows x86-64 in virc 2026.2.110"
status: "ACCEPTED"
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
  plans:
    - "VIRC-PLN-0167"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "verification"
  - "windows-x86_64"
  - "pe"
  - "ffi"
  - "threads"
---

# VIRC-RPT-0197 — Verify PE32+ dynamic FFI, Win64 mixed float+int ABI, and Win32 thread runtime on Windows x86-64 in virc 2026.2.110

## 1. Executive Summary

All deliverables in `VIRC-ISS-0188` / `VIRC-PLN-0167` are verified in `virc 2026.2.110` (3-stage bit-exact self-host bootstrap, `sync_virc.py --check` clean, `vm.vri` `-O0..-O3` -> `1679159690`). On `windows-x86_64`, a clean junction-based 6-worker 33-group sweep jumped from **`1,889/2,026` (93.24%, 137 FAIL)** to **`1,982/2,026` (97.83%, 44 remaining)** — eliminating 93 failures in one wave and achieving 100.0% PASS across 20/33 groups including `§26 AI` (`313/313`), `§32 Audio` (`20/20`), `§33 Multimedia` (`10/10`), `§23 Port` (`16/16`), `§24 GPU/SIMD/Atomic` (`9/9`), `§12 Strings/SQLite/HTML` (`65/65`), `async_contract` (`32/32`), and `FFI-008` (`ldexp(0.75, 3) == 6.0`).

## 2. Source Issues

- `VIRC-ISS-0188`

## 3. Source Plans

- `VIRC-PLN-0167`

## 4. Implementation Summary

- Implemented dynamic multi-DLL PE32+ import builder in `compiler/src/backend/pe/rdata.vri` with automatic RVA patching, `KERNEL32.dll` / `ucrtbase.dll` / `WS2_32.dll` / custom DLL grouping, POSIX->UCRT symbol aliases, and dead-branch POSIX stub routing.
- Added `PE_STUB_THREAD_TRAMPOLINE`, `PE_STUB_THREAD_GET_TRAMPOLINE`, and `PE_STUB_NOOP_ZERO` (`pe/layout.vri`, `pe/stubs_x86_math.vri`), dynamic IAT thunks (`pe.vri`, `mc_encoder_x86_64.vri`), and dynamic page-offset relocation (`pe/reloc.vri`).
- Fixed Win64 mixed float+int positional slot assignment in `compiler/src/lower/ast_to_mir/calls.vri` and enabled `windows-x86_64` foreign FFI in `pipeline.vri` / `step_backend.vri`.
- Implemented lazy `KERNEL32.dll` Win32 thread/`SRWLOCK`/`CONDITION_VARIABLE` backend in `stdlib/vir/thread/thread.vri`.

## 5. Changes by Component

- `compiler/src/backend/pe/{layout.vri,rdata.vri,reloc.vri,stubs_x86_math.vri}`, `compiler/src/backend/{pe.vri,mc_encoder_x86_64.vri}`
- `compiler/src/lower/ast_to_mir/calls.vri`, `compiler/src/pipeline.vri`, `compiler/src/main/driver/pipeline/step_backend.vri`, `compiler/src/main/driver/config.vri`, `compiler/generated/virc.vri`
- `stdlib/vir/thread/thread.vri`
- `tests/spec_gap_contract/{bind_c_external_runtime.vri,bind_c_windows_abi_negative.vri}`, `tests/windows_conformance/test_windows_conformance_gates.sh`

## 6. Deviations from Plan

- None. During verification, `vir_get_platform()` on Windows x86-64 was confirmed to return `6` (and `7` on Windows ARM64), and `thread.vri` was updated accordingly before the full sweep.

## 7. Verification

- Local 3-stage bit-exact self-host bootstrap (`cmp -s ./bin/virc_s2 ./bin/virc_s3` PASS), `sync_virc.py --check` PASS, `vm.vri` (`-O0..-O3` -> `1679159690`).
- macOS ARM64 `§15` (`39/39 PASS`) and `§22` (`27/27 PASS`), `FFI-012` fails closed with `E3104` on `windows-arm64`.
- Windows x86-64 (`vir-windows`): `FFI-008` exact oracle (`7`, `11`, `2.5`, `6.0`, `true`, `!`), `async_contract` (`32/32 PASS`), and clean 6-worker 33-group sweep (`1,982 / 2,026 PASS`, 97.83%).

## 8. Acceptance Criteria

- [x] `windows-x86_64` `§26` (`313/313`), `§32` (`20/20`), `§23` (`16/16`), `§24` (`9/9`), `async_contract` (`32/32`), `FFI-008` PASS.
- [x] `windows-arm64` `FFI-012` fails closed with `E3104`.
- [x] 3-stage bit-exact bootstrap, `sync_virc.py --check`, `vm.vri`, and macOS `§15`/`§22` PASS.

## 9. Known Limitations

- 44 Windows x86-64 items remain (19 manifest target-list entries for `FFI-*`/`FFIEDGE-*`, 3 `node.exe` Wasm runner detections, and 22 Windows shell/tool harness items).

## 10. Remaining Work

- Close the final 44 Windows x86-64 items in `VIRC-ISS-0189` to achieve 100.0% across all 4 native targets.

## 11. Conclusion

`READY_FOR_CLOSE` — all acceptance criteria for `VIRC-ISS-0188` are verified with zero regressions.

## 12. Related Papers

- `VIRC-ISS-0188`
- `VIRC-PLN-0167`

## 13. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-21 | compiler-team | Recorded `windows-x86_64` 97.83% (`1,982/2,026`) verification in `virc 2026.2.110`. |
