---
id: "STLB-ISS-0053"
type: "ISSUE"
domain: "STLB"
title: "Pure Vir SQLite engine lacks Linux OS profile and persistence support"
status: "CLOSED"
severity: "S3"
priority: "P1"
created: "2026-10-28"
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
    - "STLB-ISS-0050"
  plans:
    - "STLB-PLN-0047"
  reports:
    - "STLB-RPT-0047"
supersedes: null
superseded_by: null
tags:
  - "sqlite"
  - "linux"
  - "storage"
---

# STLB-ISS-0053 — Pure Vir SQLite engine lacks Linux OS profile and persistence support

## 1. Summary

The pure-Vir SQLite embedded storage engine (`stdlib/vir/sqlite/io.vri`) restricts persistent database file operations to Darwin 64-bit platforms, uses Darwin-specific open flags and a 144-byte Darwin `stat64` struct layout, causing runtime failures when opening database files on Linux x86-64 / ARM64.

## 2. Context

Production deployment of containerized web services (such as `quizzman-personal`) targets Linux Docker environments (`linux/amd64` and `linux/arm64`). While the `virc` self-hosting compiler successfully cross-compiles applications to Linux ELF x86-64 binaries, running the binary in a Linux container fails immediately upon calling `sqlite.open(path)`.

## 3. Expected Behavior

The pure Vir SQLite engine should support persistent storage on Linux operating systems:
- Accurately identify Linux platforms (`Platform.Linux_x86_64` and `Platform.Linux_ARM64`).
- Use correct Linux file open flags (`O_RDWR | O_CREAT`, `O_RDONLY`).
- Correctly parse Linux kernel `struct stat` layouts (128 bytes on 64-bit Linux).
- Maintain file locking and data durability across process restarts.

## 4. Actual Behavior

Calling `sqlite.open("data/app.db")` on Linux fails with error code 1000:
`"persistent SQLite OS profile currently requires Darwin 64-bit"`.

## 5. Reproduction

1. Compile any program that calls `sqlite.open("data/test.db")` with `--target linux-x86_64`.
2. Execute the resulting binary on a Linux system or container.
3. Observe `open` returns error code -1 and fails initialization.

## 6. Evidence

In `/Users/gengyang/Vir-3.0/stdlib/vir/sqlite/io.vri`:
- Lines 101-102:
  ```vir
  let platform = sys_platform(); input = (path as ptr) as int
  if platform != 0 & platform != 1 do sqFail(context, 1000, 0, "persistent SQLite OS profile currently requires Darwin 64-bit"); out handle end
  ```
- Lines 112-114:
  `var flags = 0x0202` (Darwin specific flags `O_RDWR=0x0002 | O_CREAT=0x0200`, whereas Linux `O_CREAT` is `0x0040`).
- Lines 116-120:
  `sys_fstat(handle.fd, info.data as int)` assumes Darwin `stat64` (144 bytes with `st_mode` at bytes 4..6), whereas Linux 64-bit `stat` is 128 bytes with `st_mode` at offset 24.

## 7. Scope

### Affected
- `stdlib/vir/sqlite/io.vri` (`sqIoOpen`, `sqIoClose`, `sqReadFd`, `sqWriteFd`, `sqSync`).
- All server and CLI applications targeting Linux using pure Vir SQLite.

### Not affected
- Memory-only SQLite profiles (`:memory:`).
- Darwin macOS 64-bit execution.

## 8. Impact

Blocks containerized Linux / Docker production deployment of any pure-Vir application using the embedded SQLite engine.

## 9. Preliminary Analysis

- CONFIRMED: `io.vri` explicitly rejects non-Darwin platforms.
- CONFIRMED: Syscall numbers and struct layouts differ between Darwin and Linux.
- HYPOTHESIS: Introducing platform-conditioned branches in `io.vri` using `sys_platform()` will enable full persistence on Linux.

## 10. Acceptance Criteria

- [x] Add Linux x86-64 (`platform == 3`) and Linux ARM64 (`platform == 2`) to allowed persistent profiles in `vir/sqlite/io.vri`.
- [x] Translate Linux open flags correctly (`O_RDWR | O_CREAT = 0x0042`).
- [x] Parse Linux 64-bit `struct stat` correctly (`st_mode` at offset 24, `st_size` at offset 48).
- [x] Implement Linux file durability and sync (`sys_fsync`).
- [x] Verify test suite passes on Linux target.

## 11. Related Papers

### Issues
- `STLB-ISS-0050`

### Plans
- `STLB-PLN-0047`

### Reports
- `STLB-RPT-0047`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-28 | Created issue paper for SQLite Linux OS profile and persistence. |
| 2026-10-28 | Implemented Linux platform support, syscalls, and verified Darwin + Linux cross-compilation. Marked RESOLVED. |
| 2026-11-03 | Linked STLB-PLN-0047 and STLB-RPT-0047. |
| 2026-11-03 | Verified in STLB-RPT-0047. Marked CLOSED. |
