---
id: "VIRON-RPT-0003"
type: "REPORT"
domain: "VIRON"
title: "Streaming USTAR PAX package builder and POSIX process runner verification"
status: "ACCEPTED"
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
  plans:
    - "VIRON-PLN-0003"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "package"
  - "ustar"
  - "pax"
  - "fork"
  - "environment"
  - "verification"
---

# VIRON-RPT-0003 — Streaming USTAR PAX package builder and POSIX process runner verification

## 1. Executive Summary

Resolved `VIRON-ISS-0005` and `VIRON-ISS-0006`. Replaced Viron's fixed 2 MiB TAR buffer and unchecked fixed path buffers with a streaming POSIX USTAR + PAX (`'x'`) generator (`tools/viron/src/package/package.vri`), and replaced the unnormalized raw Darwin `fork` syscall and bounded 64 KiB / 510-entry environment helpers with POSIX libc `fork`/`waitpid`/`execv`/`getenv` and dynamic unbounded environment collection (`tools/viron/src/process/process.vri`). Registered full automated archive-member/SHA-256 and real-child fork/signal/environment regressions in `tests/test_viron_web.sh` (`./run_tests.sh viron-web` and `./run_tests.sh 3`); all checks passed at `-O0` and `-O3` on `macos-arm64`, and cross-compilation succeeded for `linux-arm64` and `linux-x86_64`.

## 2. Source Issues

- `VIRON-ISS-0005`
- `VIRON-ISS-0006`

## 3. Source Plans

- `VIRON-PLN-0003`

## 4. Implementation Summary

1. **Streaming POSIX USTAR / PAX Packager (`tools/viron/src/package/package.vri`)**:
   - Eliminated the fixed `2097152`-byte buffer; streams file payloads in 64 KiB chunks directly to the target `.tar` via checked `fopen`/`fread`/`fwrite`/`fclose`.
   - Added exact-length checked path join helpers (`pkg_join2..5`), path traversal validation (`pkg_validate_rel_path`, `pkg_validate_ident_component`), `module.list` `root = <dir>` resolution, deduplication, fail-closed cleanup (`pkg_abort_archive`), and checked `zstd -f <tar> -o <zst>` execution (`proc_run_tool4`).
   - Added full USTAR `prefix` (155 B) + `name` (100 B) splitting (`tar_classify_path`) and POSIX.1-2001 PAX extended header (`'x'`) emission (`tar_write_pax_path`) for paths `>255` bytes or single components `>100` bytes.
2. **Normalized POSIX Fork & Unbounded Environment Runner (`tools/viron/src/process/process.vri`, `tools/viron/src/web/platform.vri`)**:
   - Consolidated portable POSIX libc bindings (`fopen`, `fclose`, `fread`, `fwrite`, `fork`, `waitpid`, `execv`, `getenv`) in `process.vri`.
   - Normalized `proc_sys_fork()` via libc `fork()`, `proc_sys_wait4()` via libc `waitpid()`, and `proc_decode_wait_status()` (`sig = status & 127` -> `128 + sig`, else `(status >> 8) & 255`).
   - Replaced `proc_getenv` with libc `getenv`; updated `proc_compile_file`, `proc_run_binary_with_args`, `proc_run_tool`, and `proc_run_tool4` to use `proc_spawn_wait` (`fork` + `execv` + `waitpid`), inheriting the complete unmodified environment.
   - Replaced fixed 64 KiB / 510-entry ceilings in `proc_build_envp()` and `proc_get_self_exe()` with two-pass Darwin `sysctl(KERN_PROCARGS2)` sizing and growable Linux `/proc/self/environ` + dynamic pointer-table allocation.

## 5. Changes by Component

- `tools/viron/src/package/package.vri`: streaming USTAR/PAX archive generator, checked path construction, `module.list` `root` support, checked `zstd` invocation.
- `tools/viron/src/process/process.vri`: POSIX libc `fork`/`waitpid`/`execv`/`getenv`, dynamic `proc_build_envp`, `proc_get_self_exe`, `proc_clean_dir`, `proc_run_tool4`.
- `tools/viron/src/web/platform.vri`: removed duplicate `@bind(c)` declarations now owned by `viron.process`.
- `tests/viron_web/packageArchiveContract.cjs`: automated archive verification (>2.5 MiB payload, USTAR prefix+name, PAX >255B & >100B leaf, `zstd -d` + `tar -xf` SHA-256 verification, missing-source & traversal negative controls).
- `tests/viron_web/processRunnerContract.vri` & `tests/viron_web/processRunnerContract.cjs`: native real-child fork (`branch == 0`), exit status (`37`), signal termination (`SIGKILL` -> `137`), >64 KiB (`70000` B) & >510-entry (`650` entries) `proc_getenv`, `proc_build_envp`, and child environment forwarding.
- `tests/test_viron_web.sh`: registered both new suites at `-O0` and `-O3` (invoked by `./run_tests.sh viron-web` and `./run_tests.sh 3`).

## 6. Deviations from Plan

None.

## 7. Verification

- **Original evidence reproducers (macOS ARM64, `bin/virc 2026.2.38`, `-O0` and `-O3`):**
  - `tests/viron_web/legacyForkEvidence.vri`: child returned `0` (POSIX expected `0`), parent exited `0` at both `-O0` and `-O3` (previously child returned PID and exited `77`).
  - `node tests/viron_web/legacyPackageEvidence.cjs`: `sourceBytes=2500000`, `tarBytes=2504704`, `commandExit=0`, `mainPresent=true`, 4 unique members (`vir.toml`, `module.list`, `LICENSE`, `src/main.vri`) at both `-O0` and `-O3` (previously `tarBytes=4096`, `mainPresent=false`).
- **Registered suite (`./run_tests.sh viron-web`, `-O0` and `-O3`):**
  - `Viron web`: `56/56 PASS` at `-O0` and `56/56 PASS` at `-O3`.
  - `packageArchiveContract.cjs`: `3/3 PASS` (`VIRON-PKG-001..003`) at `-O0` and `-O3`.
  - `platformContract.vri`: `Viron POSIX child contract PASS` at `-O0` and `-O3`.
  - `processRunnerContract.vri` + `processRunnerContract.cjs`: `Viron process runner contract PASS` at `-O0` and `-O3`.
- **Cross-compilation structural check (`bin/virc 2026.2.38`, `-O0`):**
  - `linux-arm64`: `viron` (`721,674` B), `processRunnerContract` (`197,386` B) compiled cleanly with exit `0`.
  - `linux-x86_64`: `viron` (`684,810` B), `processRunnerContract` (`86,794` B) compiled cleanly with exit `0`.
  - Runtime execution on Linux ARM64/x86_64 hosts was not executed in this macOS host session.

## 8. Acceptance Criteria

### `VIRON-ISS-0005`
- [x] Replaced fixed archive capacity with checked streamed storage.
- [x] Preserved paths according to USTAR (`prefix`+`name`) and PAX (`'x'`) limits and explicitly rejected unsafe/missing paths.
- [x] Eliminated unchecked path copies on the affected path.
- [x] Registered automated archive-member/SHA-256 checks including >2 MiB inputs and long paths, validating the actual decompressed `.tar.zst` archive.

### `VIRON-ISS-0006`
- [x] Used verified POSIX libc `fork`/`waitpid`/`execv` boundary for all legacy callers.
- [x] Collected and forwarded complete inherited environment with libc `getenv`/`execv` and dynamic unbounded `proc_build_envp`.
- [x] Registered native real-child tests for exit/signal results and >64 KiB / >510-entry environments across `-O0` and `-O3`.

## 9. Known Limitations

- Native runtime execution was verified on `macos-arm64`; `linux-arm64` and `linux-x86_64` were verified for clean cross-compilation only on this host.

## 10. Remaining Work

None for `VIRON-ISS-0005` and `VIRON-ISS-0006`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRON-ISS-0005`, `VIRON-ISS-0006`, `VIRON-PLN-0003`, `VIRON-ISS-0004`, `VIRON-RPT-0002`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-28 | Implemented fixes and registered automated suites; all `-O0`/`-O3` macOS ARM64 runtime checks and Linux cross-compiles passed; `READY_FOR_CLOSE`. |
