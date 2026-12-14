---
id: "STLB-PLN-0047"
type: "PLAN"
domain: "STLB"
title: "Pure Vir SQLite Linux OS profile and persistence implementation plan"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "sqlite"
  - "storage"
  - "os-profile"
  - "linux"
  - "filesystem"
related:
  issues:
    - "STLB-ISS-0053"
  plans: []
  reports:
    - "STLB-RPT-0047"
supersedes: null
superseded_by: null
tags:
  - "sqlite"
  - "linux"
  - "storage"
---

# STLB-PLN-0047 — Pure Vir SQLite Linux OS profile and persistence implementation plan

## 1. Objective

Enable persistent embedded database operations in the pure Vir SQLite engine (`stdlib/vir/sqlite/io.vri`) on Linux platforms (Linux x86-64 and Linux ARM64). Align open flags, 64-bit kernel `struct stat` layouts, file synchronization (`sys_fsync`), and error propagation to ensure reliable containerized execution without Darwin platform restrictions.

## 2. Source Issues

- `STLB-ISS-0053`: Pure Vir SQLite engine lacks Linux OS profile and persistence support.

## 3. Scope

### In Scope
- Platform identification in `stdlib/vir/sqlite/io.vri` recognizing `Platform.Linux_x86_64` and `Platform.Linux_ARM64` in addition to Darwin.
- Platform-conditioned file open flags: translating Linux `O_RDWR | O_CREAT` (`0x0042`) versus Darwin `0x0202`.
- Accurate parsing of Linux 64-bit `struct stat` layout (128 bytes, with `st_mode` at offset 24 and `st_size` at offset 48).
- Implementation of file durability and sync via `sys_fsync` for Linux targets.
- Verification of database creation, modification, and persistence across Darwin and Linux profiles.

### Out of Scope
- Windows PE/COFF I/O subsystems (tracked separately under `VIRC-ISS-0071`).

## 4. Current Architecture

Previously, `stdlib/vir/sqlite/io.vri:101-102` enforced a strict platform check:
`if platform != 0 & platform != 1 do sqFail(context, 1000, 0, "persistent SQLite OS profile currently requires Darwin 64-bit") end`
Hardcoded Darwin open flags (`0x0202`) and Darwin `stat64` offsets (144 bytes, `st_mode` at bytes 4..6) caused immediate file initialization or corruption failures on Linux.

## 5. Proposed Architecture

1. **Platform Profile Multiplexing:**
   - Query `sys_platform()` to detect target OS (`Darwin_ARM64`, `Darwin_x86_64`, `Linux_ARM64`, `Linux_x86_64`).
   - Allow both Darwin (0, 1) and Linux (2, 3) platforms for persistent profiles.
2. **Flag & Struct Normalization:**
   - Define `linux_open_flags` yielding `0x0042` for `O_RDWR | O_CREAT`.
   - Implement `sqStatSize` and `sqStatMode` inspecting platform-specific byte offsets:
     - Darwin: `st_mode` at offset 4 (uint16), `st_size` at offset 96 (int64).
     - Linux: `st_mode` at offset 24 (uint32), `st_size` at offset 48 (int64).
3. **Durability Engine:**
   - Condition `sys_fsync` syscall number on host platform (Darwin syscall 95, Linux syscall 74).

## 6. Design Decisions

- **Zero C Library Dependencies:** All syscall abstractions use native Vir `sys_*` runtime preludes.
- **Fail-Closed Safety:** Unsupported platforms return explicit error code 1000 rather than performing unchecked file operations.

## 7. Implementation Plan

1. Phase 1: Update platform validation in `stdlib/vir/sqlite/io.vri` to admit Linux ARM64 and x86-64.
2. Phase 2: Implement platform-aware flag mapping for `sys_open`.
3. Phase 3: Implement platform-aware `stat` buffer decoder.
4. Phase 4: Validate cross-platform compilation and multi-tier test execution.

## 8. Compatibility

Fully backward-compatible with existing Darwin database files and the `sqlite.*` public API.

## 9. Migration

No application code changes required; existing `sqlite.open` calls transparently succeed on Linux.

## 10. Validation Plan

- Verify `tests/sqlite/sqlite_io_e2e.vri` across all 4 optimization levels (`-O0`, `-O1`, `-O2`, `-O3`).
- Run `tests/test_sqlite.sh` verifying end-to-end B-Tree, Pager, and persistence contracts.

## 11. Risks

- Differences in Linux kernel stat structure between architectures: mitigated by targeting canonical Linux 64-bit ABI.

## 12. Rollback Strategy

Changes are isolated to `stdlib/vir/sqlite/io.vri` under Git version control.

## 13. Exit Criteria

- All 5 acceptance criteria of `STLB-ISS-0053` satisfied.
- `sqlite_io_e2e.vri` passes on all optimization levels.
- Full 80-case SQLite matrix passes.

## 14. Related Papers

- `STLB-ISS-0053` (Source Issue)
- `STLB-RPT-0047` (Verification Report)
- `STLB-ISS-0050` (Parent Pure Engine Issue)

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Authored and completed implementation plan for pure Vir SQLite Linux OS profile and persistence |
