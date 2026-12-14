---
id: "VIRON-PLN-0003"
type: "PLAN"
domain: "VIRON"
title: "Streaming USTAR PAX package builder and POSIX fork unbounded environment plan"
status: "COMPLETED"
created: "2026-11-28"
updated: "2026-11-28"
owners:
  - "VIRON"
components:
  - "package"
  - "process"
  - "cli"
related:
  issues:
    - "VIRON-ISS-0005"
    - "VIRON-ISS-0006"
  plans: []
  reports:
    - "VIRON-RPT-0003"
supersedes: null
superseded_by: null
tags:
  - "package"
  - "tar"
  - "ustar"
  - "pax"
  - "process"
  - "fork"
  - "environment"
---

# VIRON-PLN-0003 — Streaming USTAR PAX package builder and POSIX fork unbounded environment plan

## 1. Objective

Eliminate silent archive truncation, fixed 2 MiB TAR buffers, unchecked path copies, unnormalized raw Darwin `fork` syscalls, and fixed 64 KiB / 510-entry environment ceilings in Viron's `package` and `process` subsystems (`VIRON-ISS-0005`, `VIRON-ISS-0006`).

## 2. Source Issues

- `VIRON-ISS-0005` — Legacy package builder silently drops files beyond its fixed tar buffer and truncates archive paths.
- `VIRON-ISS-0006` — Legacy process runner uses unnormalized Darwin fork syscall and bounded environment collection.

## 3. Scope

### In Scope
- Rewrite `tools/viron/src/package/package.vri` with streaming POSIX USTAR + PAX (`'x'`) archive generation via `fopen`/`fread`/`fwrite`/`fclose`, checked exact path allocation, `module.list` `root = <dir>` resolution, deduplication, fail-closed partial archive removal, and checked `zstd` compression.
- Rewrite `tools/viron/src/process/process.vri` with libc `fork`/`waitpid`/`execv`/`getenv`, proper exit/signal status decoding (`status & 127`), dynamic two-pass Darwin `sysctl(KERN_PROCARGS2)` and growable Linux `/proc/self/environ` collection, and deduplicated POSIX `@bind(c)` declarations shared with `tools/viron/src/web/platform.vri`.
- Register `packageArchiveContract.cjs` and `processRunnerContract.{vri,cjs}` in `tests/test_viron_web.sh` (`./run_tests.sh viron-web` and `./run_tests.sh 3`).

### Out of Scope
- Remote registry service deployment and lockfile solver (`VIRON-ISS-0001..0003`).

## 4. Current Architecture

Previously, `package.vri` wrote TAR output into a single fixed 2 MiB buffer, silently dropped files exceeding the buffer, truncated archive paths to 100 bytes, copied paths into fixed 128/256-byte buffers, and ignored `zstd` failures. `process.vri` invoked raw Darwin syscall `2` for `fork` without child register normalization, capped environment inspection at 64 KiB / 510 entries, and dropped large inherited environments on spawn.

## 5. Proposed Architecture

Stream TAR records in 64 KiB chunks directly to disk using USTAR `prefix+name` (`101..255` bytes) and POSIX PAX `'x'` extended headers (`> 255` bytes or `> 100`-byte leaf), abort and unlink partial files on any error, and normalize all process spawning and environment handling through portable POSIX libc (`fork`, `waitpid`, `execv`, `getenv`) plus unbounded two-pass `sysctl` / growable `/proc/self/environ`.

## 6. Design Decisions

### Decision 1 — Streaming USTAR + PAX (`'x'`) TAR writer

**Decision:** Stream files via `fopen`/`fread`/`fwrite`/`fclose` and emit PAX `'x'` headers whenever a path exceeds USTAR limits.

**Rationale:** Removes any fixed archive size cap and preserves arbitrarily deep or long filenames identically across `tar` implementations.

**Alternatives considered:** Growable in-memory byte buffer (unbounded RAM usage on large packages).

**Trade-offs:** Requires checked stream teardown (`pkg_abort_archive`) on error paths.

### Decision 2 — Portable POSIX libc process/env wrappers

**Decision:** Centralize `@bind(c)` declarations for `fopen`, `fclose`, `fread`, `fwrite`, `fork`, `waitpid`, `execv`, `getenv` in `process.vri` and use dynamic buffers in `proc_build_envp` and `proc_get_self_exe`.

**Rationale:** Eliminates raw Darwin `fork` ABI bug while compiling cleanly on macOS ARM64, Linux ARM64, and Linux x86_64.

**Alternatives considered:** Target-specific inline assembly for `fork`.

**Trade-offs:** Relies only on universal POSIX C library symbols already linked by Viron.

## 7. Implementation Plan

### Phase 1 — Process runner & libc deduplication
- files/modules: `tools/viron/src/process/process.vri`, `tools/viron/src/web/platform.vri`.
- changes: Consolidate libc bindings, implement normalized `proc_sys_fork`/`proc_sys_wait4`/`proc_decode_wait_status`/`proc_getenv`/`proc_spawn_wait`/`proc_build_envp`/`proc_run_tool4`.
- dependencies: None.
- expected result: Real child fork (`branch == 0`), exit/signal decoding, and >64 KiB / >510-entry environments work at `-O0` and `-O3`.

### Phase 2 — Streaming package builder & regressions
- files/modules: `tools/viron/src/package/package.vri`, `tests/viron_web/packageArchiveContract.cjs`, `tests/viron_web/processRunnerContract.{vri,cjs}`, `tests/test_viron_web.sh`.
- changes: Streaming USTAR/PAX writer, fail-closed error handling, checked `zstd`, and automated contract tests.
- dependencies: Phase 1.
- expected result: `./run_tests.sh viron-web` and `./run_tests.sh 3` pass at `-O0` and `-O3`, and cross-compilation succeeds for `linux-arm64` and `linux-x86_64`.

## 8. Compatibility

Backward-compatible with existing Viron CLI commands and existing `.tar.zst` consumers (`tar` / `zstd`).

## 9. Migration

No user migration required.

## 10. Validation Plan

- Run `./run_tests.sh viron-web` and `./run_tests.sh 3` at `-O0` and `-O3`.
- Verify `legacyPackageEvidence.cjs` and `legacyForkEvidence.vri` at `-O0` and `-O3`.
- Cross-compile `tools/viron/src/main.vri` and `tests/viron_web/processRunnerContract.vri` to `linux-arm64` and `linux-x86_64`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Duplicate `@bind(c)` symbol conflicts across Viron modules | Low | High | Consolidated shared POSIX bindings into `process.vri` and removed duplicates from `platform.vri` |
| Partial `.tar` / `.tar.zst` left behind on failure | Low | Medium | Added `pkg_abort_archive` and verified in `VIRON-PKG-002` and `VIRON-PKG-003` |

## 12. Rollback Strategy

Revert `tools/viron/src/{process/process.vri,package/package.vri,web/platform.vri}` and `tests/viron_web/` test additions.

## 13. Exit Criteria

- All acceptance criteria of `VIRON-ISS-0005` and `VIRON-ISS-0006` verified at `-O0` and `-O3` with accepted `VIRON-RPT-0003`.

## 14. Related Papers

- `VIRON-ISS-0005`
- `VIRON-ISS-0006`
- `VIRON-RPT-0003`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-28 | Authored, implemented, verified, and completed plan for `VIRON-ISS-0005` and `VIRON-ISS-0006`. |
