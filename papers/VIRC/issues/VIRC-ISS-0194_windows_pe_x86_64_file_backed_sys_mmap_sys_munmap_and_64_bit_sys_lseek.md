---
id: "VIRC-ISS-0194"
type: "ISSUE"
domain: "VIRC"
title: "Windows PE x86-64 file-backed SYS_MMAP/SYS_MUNMAP and 64-bit SYS_LSEEK"
status: "CLOSED"
severity: "S1"
priority: "P0"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "@antigravity"
components:
  - "compiler/backend/pe"
related:
  issues: []
  plans:
    - "VIRC-PLN-0170"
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

# VIRC-ISS-0194 — Windows PE x86-64 file-backed SYS_MMAP/SYS_MUNMAP and 64-bit SYS_LSEEK

## 1. Summary

Windows PE x86-64 `SYS_MMAP` ignored `fd`, `flags`, and `offset` (always calling anonymous `VirtualAlloc`), `SYS_MUNMAP` lacked `UnmapViewOfFile` fallback, and `SYS_LSEEK` used 32-bit `SetFilePointer`.

## 2. Context

Deploying VirAI (`virai.exe`) on native Windows x86-64 requires zero-copy `mmap` of `.vwm` model files (3.05 GB Gemma-2 2B, 8.9 GB Qwen-2.5 7B) and tokenizer binaries (`vocab.bin`, `sp_table.bin`, `rope_cache.bin`).

## 3. Expected Behavior

`sys_mmap` maps file contents via `CreateFileMappingA` + `MapViewOfFile` when `fd > 0` and not anonymous, `sys_munmap` unmaps both `VirtualAlloc` and `MapViewOfFile` regions, and `sys_lseek` returns full 64-bit offsets via `SetFilePointerEx`.

## 4. Actual Behavior

`virai.exe --cpu --gemma` failed with `[Error] Failed to open and map models/gemma_2_2b_q8.vwm` because `SYS_MMAP` returned zero-filled anonymous `VirtualAlloc` memory.

## 5. Reproduction

Compile VirAI `src/main.vri` with `virc 2026.2.112` on Windows x86-64 and run `virai.exe --cpu --gemma` with `models/gemma_2_2b_q8.vwm`.

## 6. Evidence

Audit of `compiler/src/backend/pe/stubs_x86_64/syscall_fs.vri` (Case 7/8) and `syscall_io.vri` (Case 6) confirmed anonymous-only `VirtualAlloc` and 32-bit `SetFilePointer`.

## 7. Scope

### Affected

- `compiler/src/backend/pe/layout.vri`
- `compiler/src/backend/pe/rdata.vri`
- `compiler/src/backend/pe/stubs_x86_64/syscall_io.vri`
- `compiler/src/backend/pe/stubs_x86_64/syscall_fs.vri`

### Not affected / Unknown

- macOS ARM64 and Linux ELF backends (already use native kernel `mmap`/`munmap`/`lseek`).

## 8. Impact

Blocked zero-copy file mapping (including VirAI LLM model loading) on native Windows x86-64 PE executables.

## 9. Preliminary Analysis

Win32 supports closing the `CreateFileMappingA` handle immediately after `MapViewOfFile` while keeping the mapped view alive until `UnmapViewOfFile`, requiring zero extra handle tracking state.

## 10. Acceptance Criteria

- [x] `SYS_LSEEK` uses 64-bit `SetFilePointerEx`.
- [x] `SYS_MMAP` supports file-backed `CreateFileMappingA` + `MapViewOfFile` + `CloseHandle(hMap)` and anonymous `VirtualAlloc`.
- [x] `SYS_MUNMAP` supports both `VirtualFree` and `UnmapViewOfFile`.
- [x] Verified on native Windows x86-64 with VirAI 3.05 GB Gemma-2 2B model.

## 11. Related Papers

- `VIRC-PLN-0170`
- `VIRC-RPT-0201`

## 12. Revision History

| Date | Author | Change |
|---|---|---|
| 2026-12-21 | @antigravity | Created and closed after verified native Windows x86-64 fix (`virc 2026.2.114`). |
