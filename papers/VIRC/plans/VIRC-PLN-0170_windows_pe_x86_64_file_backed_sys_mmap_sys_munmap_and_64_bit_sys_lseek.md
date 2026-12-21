---
id: "VIRC-PLN-0170"
type: "PLAN"
domain: "VIRC"
title: "Windows PE x86-64 File-Backed SYS_MMAP/SYS_MUNMAP and 64-bit SYS_LSEEK"
status: "COMPLETED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "@antigravity"
components:
  - "compiler/backend/pe"
related:
  issues:
    - "VIRC-ISS-0194"
  plans: []
  reports:
    - "VIRC-RPT-0201"
supersedes: null
superseded_by: null
tags:
  - "windows"
  - "pe"
  - "x86_64"
  - "mmap"
  - "lseek"
---

# VIRC-PLN-0170 — Windows PE x86-64 File-Backed SYS_MMAP/SYS_MUNMAP and 64-bit SYS_LSEEK

## 1. Objective

Implement Win32 file-backed `SYS_MMAP`, `UnmapViewOfFile` fallback in `SYS_MUNMAP`, and 64-bit `SetFilePointerEx` in `SYS_LSEEK` for Windows PE x86-64 executables.

## 2. Source Issues

- `VIRC-ISS-0194`

## 3. Scope

### In Scope

- Fixed `KERNEL32.dll` IAT thunks for `CreateFileMappingA`, `MapViewOfFile`, `UnmapViewOfFile`, and `SetFilePointerEx`.
- PE stub layout slot adjustment (`PE_STUB_SYSCALL_*`, `PE_STUB_ALLOC..PE_STUB_STACK_OVERFLOW`).
- x86-64 PE syscall stub lowering for `SYS_LSEEK`, `SYS_MMAP`, and `SYS_MUNMAP`.

### Out of Scope

- Windows ARM64 PE syscall stubs (tracked under `VIRC-ISS-0071`).

## 4. Current Architecture

`PE_THUNK_COUNT = 20`, `PE_STUB_SYSCALL_X86_64 = 768`, `PE_STUB_ALLOC = 2048`. `SYS_MMAP` always calls `VirtualAlloc`; `SYS_MUNMAP` only calls `VirtualFree`; `SYS_LSEEK` calls 32-bit `SetFilePointer`.

## 5. Proposed Architecture

Expand `PE_THUNK_COUNT` to `23` (`CreateFileMappingA`, `MapViewOfFile`, `UnmapViewOfFile`), upgrade thunk `8` to `SetFilePointerEx`, shift `PE_STUB_SYSCALL_*` to `832` and `PE_STUB_ALLOC..PE_STUB_STACK_OVERFLOW` by `+512` bytes within `PE_STUB_END = 24576`.

## 6. Design Decisions

### Decision 1

**Decision:** Close `hMap` immediately after `MapViewOfFile` and use `VirtualFree` -> `UnmapViewOfFile` fallback in `SYS_MUNMAP`.

**Rationale:** Avoids kernel handle leaks and requires zero global mapping tables.

## 7. Implementation Plan

1. Update `compiler/src/backend/pe/layout.vri` and `rdata.vri`.
2. Update `compiler/src/backend/pe/stubs_x86_64/syscall_io.vri` (`SetFilePointerEx`).
3. Update `compiler/src/backend/pe/stubs_x86_64/syscall_fs.vri` (`SYS_MMAP` / `SYS_MUNMAP`).
4. Sync `compiler/generated/virc.vri`, run 3-stage bootstrap, and verify on native Windows x86-64.

## 8. Compatibility

Fully backward-compatible for anonymous `sys_mmap` (`fd <= 0` or `MAP_ANONYMOUS`) and all existing PE binaries.

## 9. Migration

No user-code migration required.

## 10. Validation Plan

1. 3-stage bit-exact macOS ARM64 self-host bootstrap (`virc 2026.2.114`).
2. `benchmarks/suite/vm/vm.vri` `-O0..-O3` -> `1679159690`.
3. Native Windows x86-64 `virai_114.exe --cpu --gemma` loading 3.05 GB `gemma_2_2b_q8.vwm` + `main_tests_114.exe` + `test_m1_114.exe`.

## 11. Risks

Stub slot overflow in `PE_STUB_SYSCALL_X86_64` — guarded at compile time by `pe_verify_and_pad_slot`.

## 12. Rollback Strategy

Revert the single `VIRC-ISS-0194` commit.

## 13. Exit Criteria

All validation checks pass on macOS ARM64 and native Windows x86-64.

## 14. Related Papers

- `VIRC-ISS-0194`
- `VIRC-RPT-0201`

## 15. Revision History

| Date | Author | Change |
|---|---|---|
| 2026-12-21 | @antigravity | Created and completed (`virc 2026.2.114`). |
