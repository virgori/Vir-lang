---
id: "VIRON-RPT-0004"
type: "REPORT"
domain: "VIRON"
title: "End-to-end Viron lifecycle, spec reconciliation, and CI qualification"
status: "ACCEPTED"
created: "2026-12-08"
updated: "2026-12-08"
owners:
  - "VIRON"
  - "toolchain"
components:
  - "cli"
  - "stdlib-lifecycle"
  - "library-development"
  - "toolchain"
  - "package-cache"
  - "registry"
  - "ci-cd"
  - "specs"
related:
  issues:
    - "VIRON-ISS-0001"
    - "VIRON-ISS-0002"
    - "VIRON-ISS-0003"
  plans:
    - "VIRON-PLN-0001"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "viron"
  - "closure"
  - "lifecycle"
  - "specs"
  - "ci-cd"
---

# VIRON-RPT-0004 — End-to-end Viron lifecycle, spec reconciliation, and CI qualification

## 1. Executive Summary

This report qualifies closure of **`VIRON-ISS-0001`**, **`VIRON-ISS-0002`**, and **`VIRON-ISS-0003`** and completion of **`VIRON-PLN-0001`** on promoted **`virc 2026.2.51`** and rebuilt standalone **`viron 2.1.0`** (`bin/viron` SHA-256 `c1cd8ffb9688e05b9fb310fd9e693795cf2f5895d6dd57d7ea8d6cda93e26bc0`, provenance recorded in `bin/viron.build.json`).

Building on the previously accepted sub-reports `VIRON-RPT-0002` (configurable HTTP/OAuth Device + PKCE registry client, `56/56 PASS`) and `VIRON-RPT-0003` (streaming USTAR+PAX `.tar.zst` packager and normalized POSIX `fork`/`waitpid`/`execv`/`getenv` runner), this qualification resolves the four remaining closure gaps:
1. Rebuilt `bin/viron` with `./bin/virc 2026.2.51` and fixed `proc_find_sysroot` in `tools/viron/src/process/process.vri` so explicit `VIR_SYSROOT` is honored and `$VIR_HOME/sysroot` is only selected as a compiler sysroot when `$VIR_HOME/sysroot/stdlib/vir` is present; `python3 tools/bump_viron_version.py --check` passes (`viron version metadata is synchronized`).
2. Added and registered the comprehensive black-box local lifecycle integration suite `tests/viron_web/localLifecycleContract.cjs` (`9/9 PASS`) inside `tests/test_viron_web.sh` (`./run_tests.sh viron-web` and `./run_tests.sh 3`), achieving **`70/70 PASS` at both `-O0` and `-O3`** (`56/56` web + `3/3` archive + `9/9` local lifecycle + `2/2` POSIX/process).
3. Added `.github/workflows/viron-ci.yml` invoking only production `bin/viron` commands, `tools/build_viron.py`, `./run_tests.sh viron-web`, and SHA-256 + `bin/viron.build.json` provenance artifact verification (verified locally with `CI_WORKFLOW_LOCAL_DRYRUN_PASS`).
4. Reconciled `VIRON-SPC-0001` through `VIRON-SPC-0006` (`v1.1.0`) with the verified standalone `viron 2.1.0` contract and promoted all six specs from `DRAFT` to `ACTIVE`.

## 2. Source Issues

- `VIRON-ISS-0001` — Viron lacks a standard library lifecycle manager
- `VIRON-ISS-0002` — Viron lacks an executable library development workflow
- `VIRON-ISS-0003` — Viron has no end-to-end implementation across toolchain, package, and registry lifecycles

## 3. Source Plans

- `VIRON-PLN-0001` — Implement the end-to-end Viron lifecycle

## 4. Implementation Summary

1. **Sysroot selection fix (`tools/viron/src/process/process.vri`)**:
   - Updated `proc_find_sysroot` to honor explicit `VIR_SYSROOT` when `<VIR_SYSROOT>/stdlib/stdlib.vri` exists, and only select `$VIR_HOME/sysroot` when `$VIR_HOME/sysroot/stdlib/vir` exists (preventing a minimal `viron std install` directory without the full `stdlib/vir/` tree from breaking subsequent `viron build`/`viron test` invocations).
2. **Production binary rebuild & provenance (`bin/viron`, `bin/viron.build.json`)**:
   - Rebuilt `bin/viron` via `python3 tools/build_viron.py` using `./bin/virc 2026.2.51` (`exitCode=0`, `497.03 ms`, `SHA-256: c1cd8ffb9688e05b9fb310fd9e693795cf2f5895d6dd57d7ea8d6cda93e26bc0`), resolving the stale manifest hash drift after `VIRON-ISS-0005/0006`.
3. **Registered local lifecycle contract suite (`tests/viron_web/localLifecycleContract.cjs`, `tests/test_viron_web.sh`)**:
   - Added 9 black-box contracts (`VIRON-LC-001..009`) against the real native `viron` binary covering CLI baseline, standalone app vertical slice (including deterministic `vir.lock`, `--frozen --offline`, `--release`, argument forwarding), library workflow (`new --lib`, `add`, `check`, `lock`, `build`, `test`, `LICENSE` negative guard `VIR4302`, streaming `.tar.zst` package) from alternate CWD, malformed manifest/registry/lock negative controls (`VIR4001`, `VIR4002`, `VIR4204`), `setup` + `cache` (`path/info/clean/prune`), `toolchain` (`list/install/verify/default/rollback/repair` + uncataloged/corrupted negative controls), `std` (`list/install/update/verify/repair/rollback` + missing/empty negative controls), `doctor [--repair]`, and stdlib isolation (`stdlib/vir/viron` removed, zero `viron*` entries in `stdlib/stdlib.vri`).
   - Registered `localLifecycleContract.cjs` in `tests/test_viron_web.sh` so both `./run_tests.sh viron-web` and `./run_tests.sh 3` run it across `-O0` and `-O3`.
4. **Production CI workflow (`.github/workflows/viron-ci.yml`)**:
   - Invokes `python3 tools/build_viron.py`, `python3 tools/bump_viron_version.py --check`, `./run_tests.sh viron-web`, production `bin/viron` lifecycle commands (`setup`, `toolchain`, `std`, `doctor`, `new --lib`, `check`, `lock`, `build --frozen --offline`, `test`, `package`), and SHA-256 provenance verification/upload without reimplementing any resolver or packager logic.
5. **Specification reconciliation (`papers/VIRON/specs/VIRON-SPC-0001..0006`)**:
   - Added verified `viron 2.1.0` contract reconciliation sections (`tools/viron/`, mandatory `module.list` + `--sysroot`, streaming USTAR+PAX `.tar.zst`, `web.conf` + OAuth Device/PKCE, private credential permissions, `VIR_HOME` lifecycle separation) and promoted all six specs `DRAFT` → `ACTIVE` (`v1.1.0`).

## 5. Changes by Component

### `tools/viron/src/process/process.vri`, `bin/viron`, `bin/viron.build.json`
- change: Fixed `proc_find_sysroot` precedence (`VIR_SYSROOT` -> full `$VIR_HOME/sysroot/stdlib/vir` -> `virc` parent dir) and rebuilt `bin/viron` with `virc 2026.2.51`.
- reason: Prevent `std install` from poisoning `virc --sysroot` resolution and synchronize `bin/viron.build.json` with current canonical sources.
- impact: `viron` builds and runs cleanly before and after `viron std install`; `bump_viron_version.py --check` passes.

### `tests/viron_web/localLifecycleContract.cjs`, `tests/test_viron_web.sh`
- change: Added 9 black-box local lifecycle tests (`VIRON-LC-001..009`) and registered them in `tests/test_viron_web.sh`.
- reason: Replace removed legacy `tests/test_viron.py` with registered black-box coverage running on fresh `-O0` and `-O3` builds.
- impact: `./run_tests.sh viron-web` now verifies 70/70 end-to-end checks at both `-O0` and `-O3`.

### `.github/workflows/viron-ci.yml`
- change: Added CI/provenance workflow running production `bin/viron` commands and `./run_tests.sh viron-web`.
- reason: Fulfill CI/release workflow acceptance criteria for `VIRON-ISS-0002` and `VIRON-ISS-0003`.
- impact: CI executes the exact developer CLI workflow and publishes `bin/viron`, `bin/viron.build.json`, and `viron-release.sha256`.

### `papers/VIRON/specs/VIRON-SPC-0001..0006`
- change: Reconciled specs with verified `viron 2.1.0` implementation contracts (`v1.1.0`) and promoted `DRAFT` → `ACTIVE`.
- reason: Complete spec conformance requirement of `VIRON-ISS-0001` and `VIRON-ISS-0003`.
- impact: All 6 Viron specs are now active, accurate, and backed by registered executable tests.

## 6. Deviations from Plan

- Compiler-side `--module-map` flag ingestion remains deferred to a future compiler iteration; Viron deterministically emits and validates mandatory `module.list` registries alongside `--sysroot`, which is now reconciled explicitly in `VIRON-SPC-0001` and `VIRON-SPC-0002`.
- Production remote registry/OAuth server deployment outside the repository is separate infrastructure; Viron's wire client, TLS verification, Device + PKCE OAuth flows, and archive upload are verified against live local HTTP/HTTPS/OAuth mock servers (`56/56 PASS`) and configured via `web.conf` / environment variables (`tools/viron/WEB.md`).

## 7. Verification

### Tests (`macos-arm64`, `./bin/virc 2026.2.51`)

| Test / Gate | Result | Evidence |
|---|---|---|
| `python3 tools/build_viron.py` | **PASS** | Built `bin/viron` (`497.03 ms`, `exitCode=0`, SHA-256 `c1cd8ffb9688e05b9fb310fd9e693795cf2f5895d6dd57d7ea8d6cda93e26bc0`) and updated `bin/viron.build.json` |
| `python3 tools/bump_viron_version.py --check` | **PASS** | `viron version metadata is synchronized.` (`2.1.0`, all 25 source hashes + binary hash verified) |
| `./run_tests.sh viron-web` (`-O0`) | **PASS (`70/70`)** | `Viron web: 56/56 PASS`, `packageArchiveContract: 3/3 PASS`, `localLifecycleContract: 9/9 PASS`, `POSIX child PASS`, `process runner PASS` |
| `./run_tests.sh viron-web` (`-O3`) | **PASS (`70/70`)** | `Viron web: 56/56 PASS`, `packageArchiveContract: 3/3 PASS`, `localLifecycleContract: 9/9 PASS`, `POSIX child PASS`, `process runner PASS` |
| Exact `.github/workflows/viron-ci.yml` local dry-run | **PASS** | `CI_WORKFLOW_LOCAL_DRYRUN_PASS`: `setup`, `toolchain install/verify`, `std install/verify`, `doctor` (`0 issues`), `new --lib`, `check`, `lock`, `build --frozen --offline`, `test`, `package` (`ci_fixture_lib-0.1.0.tar.zst`, SHA-256 `e413a77e...`) |
| `.github/workflows/viron-ci.yml` YAML syntax | **PASS** | `yaml.safe_load` valid (`YAML_OK`) |
| `./paper registry --check` & `./paper validate` | **PASS** | All production papers including promoted `VIRON-SPC-0001..0006` (`ACTIVE`) pass with 0 errors |

### Regression

- Registered `localLifecycleContract.cjs` inside `tests/test_viron_web.sh` (invoked by `./run_tests.sh viron-web` and `./run_tests.sh 3`).
- Verified `proc_find_sysroot` regression by running `viron test` after `viron std install vir.json` in the CI workflow dry-run.

### Conformance

- `VIRON-SPC-0001`..`VIRON-SPC-0006` reconciled to `v1.1.0` (`ACTIVE`) matching actual CLI, packaging, security, registry, and sysroot behavior.
- Stdlib isolation confirmed (`stdlib/vir/viron` absent, 0 `viron*` entries in `stdlib/stdlib.vri`).

## 8. Acceptance Criteria

- [x] `VIRON-ISS-0001`: Ownership, release/compatibility contracts (`VIRON-SPC-0001/0002/0006` `ACTIVE`), `viron std` lifecycle (`list/install/update/verify/repair/rollback`), corruption/missing negative guards (`VIRON-LC-007`), and stdlib isolation verified.
- [x] `VIRON-ISS-0002`: Standalone `tools/viron/` project with `module.list` and `bin/viron`, full library workflow (`new --lib`, `check`, `add`, `lock`/`--frozen`, `build`, `test`, `package`, `LICENSE` guard) from alternate CWD (`VIRON-LC-002..004`), and production CI workflow (`.github/workflows/viron-ci.yml`) verified.
- [x] `VIRON-ISS-0003`: All six `VIRON-SPC-0001..0006` reconciled and `ACTIVE`, local-first + toolchain + cache + mock registry/OAuth + stdlib lifecycles + streaming USTAR/PAX + POSIX process runner + CI workflow verified (`70/70 PASS` at `-O0` and `-O3`).

## 9. Known Limitations

- Production remote Vir Registry / OAuth identity provider infrastructure outside this repository is not yet deployed; client integration is verified end-to-end against real local TLS/HTTP/OAuth servers (`56/56 PASS`) and configured via `web.conf` / environment variables.
- Runtime execution of the Viron contract suite is verified on `macos-arm64`; Linux ARM64/x86_64 execution requires native Linux CI runners (cross-compilation verified in `VIRON-RPT-0003`).
- GitHub Actions workflow `.github/workflows/viron-ci.yml` was verified locally via YAML parsing and full local dry-run execution; remote Actions execution occurs upon push to GitHub.

## 10. Remaining Work

None for `VIRON-ISS-0001`, `VIRON-ISS-0002`, `VIRON-ISS-0003`, or `VIRON-PLN-0001`. Future remote registry production integration and compiler `--module-map` ingestion may be opened as new scoped issues when those external services/features are scheduled.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRON-ISS-0001`, `VIRON-ISS-0002`, `VIRON-ISS-0003`
- `VIRON-PLN-0001`
- `VIRON-RPT-0001`, `VIRON-RPT-0002`, `VIRON-RPT-0003`
- `VIRON-SPC-0001`, `VIRON-SPC-0002`, `VIRON-SPC-0003`, `VIRON-SPC-0004`, `VIRON-SPC-0005`, `VIRON-SPC-0006`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-08 | Initial report drafted and accepted (`READY_FOR_CLOSE`) qualifying rebuilt `bin/viron 2.1.0`, `localLifecycleContract.cjs` (`9/9 PASS`), `.github/workflows/viron-ci.yml`, `VIRON-SPC-0001..0006` promotion to `ACTIVE`, closure of `VIRON-ISS-0001..0003`, and completion of `VIRON-PLN-0001`. |
