---
id: "VIRC-RPT-0201"
type: "REPORT"
domain: "VIRC"
title: "Windows PE x86-64 File-Backed SYS_MMAP/SYS_MUNMAP and 64-bit SYS_LSEEK"
status: "ACCEPTED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "@antigravity"
components:
  - "compiler/backend/pe"
related:
  issues:
    - "VIRC-ISS-0194"
  plans:
    - "VIRC-PLN-0170"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "windows"
  - "pe"
  - "x86_64"
  - "mmap"
  - "lseek"
  - "verification"
---

# VIRC-RPT-0201 — Windows PE x86-64 File-Backed SYS_MMAP/SYS_MUNMAP and 64-bit SYS_LSEEK

## 1. Executive Summary

Implemented and verified Win32 file-backed `SYS_MMAP`, `UnmapViewOfFile` fallback in `SYS_MUNMAP`, and 64-bit `SetFilePointerEx` in `SYS_LSEEK` for Windows PE x86-64 (`virc 2026.2.114`). Native Windows `virai_114.exe` now zero-copy maps `models/gemma_2_2b_q8.vwm` (3.05 GB) cleanly.

## 2. Source Issues

- `VIRC-ISS-0194`

## 3. Source Plans

- `VIRC-PLN-0170`

## 4. Implementation Summary

Added fixed `KERNEL32.dll` thunks for `CreateFileMappingA`, `MapViewOfFile`, and `UnmapViewOfFile`, upgraded thunk `8` to `SetFilePointerEx`, adjusted PE stub offsets within `PE_STUB_END = 24576`, and lowered `SYS_LSEEK`, `SYS_MMAP`, and `SYS_MUNMAP` in `compiler/src/backend/pe/stubs_x86_64/`.

## 5. Changes by Component

### `compiler/src/backend/pe/layout.vri` & `rdata.vri`

- change: Added `PE_THUNK_CREATE_FILE_MAPPING_A` (20), `PE_THUNK_MAP_VIEW_OF_FILE` (21), `PE_THUNK_UNMAP_VIEW_OF_FILE` (22), upgraded thunk 8 to `SetFilePointerEx`, shifted `PE_STUB_SYSCALL_*` to 832 and `PE_STUB_ALLOC..PE_STUB_STACK_OVERFLOW` by `+512` bytes.
- reason: Provide Win32 file-mapping and 64-bit seek IAT thunks and sufficient syscall stub room.
- impact: All PE32+ executables can invoke 64-bit `lseek` and file-backed `mmap`/`munmap`.

### `compiler/src/backend/pe/stubs_x86_64/syscall_io.vri` & `syscall_fs.vri`

- change: Lowered `SYS_LSEEK` to `SetFilePointerEx`, `SYS_MMAP` to anonymous vs file-backed dispatch (`CreateFileMappingA` -> `MapViewOfFile` -> `CloseHandle`), and `SYS_MUNMAP` to `VirtualFree` + `UnmapViewOfFile` fallback.
- reason: Fix zero-filled reads on file-backed `sys_mmap` and 32-bit `lseek` truncation.
- impact: Unblocks VirAI 3.05 GB `.vwm` model loading on native Windows x86-64.

## 6. Deviations from Plan

No material deviations from the approved plan.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| macOS ARM64 3-stage bit-exact bootstrap (`-O2 -j 8`) | PASS | `cmp -s /tmp/virc_s2_114_raw /tmp/virc_s3_114_raw` -> `3STAGE_BITEXACT_114_OK` |
| macOS ARM64 `benchmarks/suite/vm/vm.vri` (`-O0..-O3`) | PASS | `1679159690` across `-O0`, `-O1`, `-O2`, `-O3` |
| Windows x86-64 `virai_114.exe --cpu --gemma` (3.05 GB `.vwm`) | PASS | Zero-copy mmap active, KV-Cache + 256k tokenizer online, clean `/exit` |
| Windows x86-64 `main_tests_114.exe` & `test_m1_114.exe` | PASS | 100% PASS on `vir-windows` |

## 8. Acceptance Criteria

- [x] 64-bit `SetFilePointerEx` in `SYS_LSEEK`.
- [x] File-backed `CreateFileMappingA` + `MapViewOfFile` + `CloseHandle` in `SYS_MMAP`.
- [x] `UnmapViewOfFile` fallback in `SYS_MUNMAP`.
- [x] Verified on native Windows x86-64 with VirAI 3.05 GB Gemma-2 2B model.

## 9. Known Limitations

Windows ARM64 PE stubs are out of scope (`VIRC-ISS-0071`).

## 10. Remaining Work

x86-64 scalar/SIMD compute optimization continues under `VIRC-ISS-0191`..`0193`.

## 11. Conclusion

- [x] `READY_FOR_CLOSE`

## 12. Related Papers

- `VIRC-ISS-0194`
- `VIRC-PLN-0170`

## 13. Revision History

| Date | Author | Change |
|---|---|---|
| 2026-12-21 | @antigravity | Initial verification report (`virc 2026.2.114`). |
