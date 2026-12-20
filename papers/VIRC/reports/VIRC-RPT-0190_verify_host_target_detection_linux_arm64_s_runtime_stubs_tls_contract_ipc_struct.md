---
id: "VIRC-RPT-0190"
type: "REPORT"
domain: "VIRC"
title: "Verify HOST_TARGET detection, Linux ARM64 -S runtime stubs & TLS contract, IPC struct-offset boundary, cli-contract 40/40, and arena probe in virc 2026.2.103"
status: "ACCEPTED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "ir/mc/mc_printer"
  - "rt/vec_rt"
  - "backend/mc_encoder_arm64"
  - "main/driver/pipeline"
  - "semantic/borrow"
  - "semantic/typecheck"
  - "tests"
related:
  issues:
    - "VIRC-ISS-0181"
  plans:
    - "VIRC-PLN-0160"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "linux"
  - "windows"
  - "macos"
  - "arm64"
  - "mc_printer"
  - "harness"
  - "ipc"
---

# VIRC-RPT-0190 — Verify HOST_TARGET detection, Linux ARM64 -S runtime stubs & TLS contract, IPC struct-offset boundary, cli-contract 40/40, and arena probe in virc 2026.2.103

## 1. Executive Summary

All 5 harness/assembly/architecture items in `VIRC-ISS-0181` are completed and verified in `virc 2026.2.103`, passing 3-stage bit-exact self-host bootstrap on macOS ARM64 (`8,871,636` bytes identical), macOS `G3` struct-offset gate (`0` violations), `G18` (`23/23 PASS`), `G27` (`173/173 PASS`), and live Linux ARM64 (`quizzman`) TLS `-S` backend contract (`-O0..-O3` + fail-closed) and native `PARAMEDGE` (`6/6 PASS`).

## 2. Source Issues

- `VIRC-ISS-0181`

## 3. Source Plans

- `VIRC-PLN-0160`

## 4. Implementation Summary

1. Added `detect_host_target()` / `HOST_TARGET` to `run_tests.sh` (replacing 27 hardcoded host `"macos-arm64"` defaults) and expanded the `Targets` column across 17 portable `vir-test` manifest TSVs (`macos-arm64,linux-arm64,linux-x86_64,windows-x86_64` for pure Vir tests; `macos-arm64,linux-arm64,linux-x86_64` for POSIX C FFI tests).
2. Completed `print_mc_stubs_arm64_gnu` in `compiler/src/ir/mc/mc_printer/stubs_arm64.vri` with Linux ARM64 `x28` bump-arena `rt_alloc`, `rt_free`, `rt_promote_graph`, `rt_atomic_*64`, `rt_arg_count`, `rt_get_arg`, `rt_print_bool`, `rt_print_float`, `__vir_stack_overflow`, and `mmap`-backed `x28` + stack-guard initialization in `_start`; added `-nostartfiles` on Linux in `tests/stdlib_contract/test_security_tls_backend_contract.sh`.
3. Added `rt_shm_read_i64` / `rt_shm_write_i64` in `compiler/src/rt/vec_rt.vri` and migrated all 5 IPC/cache modules (`stream.vri`, `step_parallel.vri`, `step_vrm_cache.vri`, `borrow/parallel.vri`, `typecheck/parallel.vri`) off raw `native_read_i64`/`native_write_i64`.
4. Switched `tests/cli_contract/{cfg_liveness_intervals,ide_fact_index,environment_bounds}.vri` to compiler runtime modules (`rt_vec_rt`, `rt_string_rt`, `rt_alloc`).
5. Updated `tests/perf_contract/arena_codegen_probe.vri` to pass a dynamic allocation size parameter `probe_alloc(n)` so `-O2` emits and audits the checked runtime bump-allocator fastpath rather than constant-folding it away.
6. Bumped `virc` version to `2026.2.103`.

## 5. Changes by Component

### `run_tests.sh` & 17 portable manifest TSVs
- change: Auto-detected `HOST_TARGET` and expanded `Targets` column on portable `vir-test` manifests.
- reason: Hardcoded `macos-arm64` caused Mach-O `ENOEXEC` / `BLOCKED: Unsupported target` across Linux ARM64, Linux x86_64, and Windows x86_64.
- impact: Enables native execution of all portable contract suites across all 4 OS/arch targets.

### `compiler/src/ir/mc/mc_printer/stubs_arm64.vri` & `tests/stdlib_contract/test_security_tls_backend_contract.sh`
- change: Completed GNU ELF ARM64 `-S` runtime stubs + `x28` startup init and passed `-nostartfiles` when linking `_start` on Linux.
- reason: Linux ARM64 `-S` assembly lacked `rt_free`, `rt_print_bool`, `__vir_stack_overflow`, and `x28` initialization, and clashed with `Scrt1.o`'s `_start`.
- impact: `test_security_tls_backend_contract.sh` passes `-O0..-O3` + fail-closed natively on Linux ARM64.

### `compiler/src/rt/vec_rt.vri` & 5 IPC/cache compiler modules
- change: Routed shared-memory 64-bit IPC reads/writes through allowlisted `rt_shm_read_i64`/`rt_shm_write_i64`.
- reason: Enforced `VIRC-ISS-0122` no-raw-struct-offsets boundary (`tests/test_no_raw_struct_offsets.sh`).
- impact: `0` unallowlisted calls across 414 compiler source files.

### `tests/cli_contract/*` & `tests/perf_contract/arena_codegen_probe.vri`
- change: Aligned 3 compiler-internal CLI contract fixtures to `rt_*` modules and updated `arena_codegen_probe.vri` to exercise dynamic `alloc(n)`.
- reason: Eliminated duplicate `types.vri`/`types_prelude.vri` `[E2004]` and prevented `-O2` constant-folding from eliding the audited bump-allocator path.
- impact: `Group 18: 23/23 PASS` (`cli-contract-test: 40/40`) and `Group 27: 173/173 PASS`.

## 6. Deviations from Plan

During live Linux ARM64 verification, two minor companion items were added to complete the same acceptance criteria cleanly: `-nostartfiles` on Linux in `test_security_tls_backend_contract.sh` (preventing `Scrt1.o` duplicate `_start`) and expanding the `Targets` column in the 17 portable `vir-test` manifest TSVs so `vir-test` executes them rather than reporting `BLOCKED: Unsupported target`.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| macOS ARM64 3-stage bit-exact bootstrap (`virc 2026.2.103`) | PASS | `STAGE2_STAGE3_BIT_EXACT=PASS` (`8,871,636` bytes identical) |
| macOS ARM64 `benchmarks/suite/vm/vm.vri` (`-O0..-O3`) | PASS | `1679159690` across all 4 opt levels |
| `python3 tools/check_pass_architecture.py` | PASS | `0 errors across 5 gates` |
| `bash tests/test_no_raw_struct_offsets.sh` | PASS | `0 unallowlisted native_read_i64/native_write_i64 calls across 414 compiler source files` |
| `bash tests/perf_contract/arena_codegen_structure_test.sh ./bin/virc` | PASS | `ARENA_CODEGEN_STRUCTURE=PASS` |
| macOS ARM64 `./run_tests.sh 18` | PASS | `23/23 PASS` (`cli-contract-test: 40/40`) |
| macOS ARM64 `./run_tests.sh 27` | PASS | `173/173 PASS` |
| Linux ARM64 (`quizzman`) `test_security_tls_backend_contract.sh` | PASS | `SEC-TLS-BACKEND (-O0..-O3)` + `SEC-TLS-MISSING-BACKEND (rc=127)` PASS |
| Linux ARM64 (`quizzman`) `./run_tests.sh 6` `PARAMEDGE-001..006` | PASS | `6/6 PASS` natively on `linux-arm64` (`Group 6: 50/51`) |

### Regression

Zero regressions observed; macOS `vm.vri` and `vir-pass-check` remain 100% green.

### Conformance

All 5 acceptance criteria verified on macOS ARM64 and Linux ARM64.

## 8. Acceptance Criteria

- [x] 3-stage bit-exact self-host bootstrap succeeds on macOS ARM64 (`virc 2026.2.103`).
- [x] `bash tests/test_no_raw_struct_offsets.sh` passes with 0 violations.
- [x] `./run_tests.sh 18` passes `23/23` (`cli-contract-test`: `40/40 PASS`).
- [x] `./run_tests.sh 27` passes `173/173` (`arena_codegen_structure_test.sh` PASS).
- [x] Linux ARM64 (`quizzman`) passes `test_security_tls_backend_contract.sh` (`-O0..-O3` + fail-closed) and runs host-targeted contract suites cleanly (`PARAMEDGE 6/6 PASS`).

## 9. Known Limitations

- Remaining semantic/borrow/stdlib failures (`G5`, `G11`, `G12`, `G13 virc.vri` sync) are tracked next in `VIRC-ISS-0182`.

## 10. Remaining Work

Track remaining `G5`, `G11`, `G12`, and `G13` fixes in `VIRC-ISS-0182`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0181`
- `VIRC-PLN-0160`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Accepted verification report for `virc 2026.2.103`. |
