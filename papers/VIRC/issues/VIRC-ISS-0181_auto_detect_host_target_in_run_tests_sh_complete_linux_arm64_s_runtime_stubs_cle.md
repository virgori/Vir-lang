---
id: "VIRC-ISS-0181"
type: "ISSUE"
domain: "VIRC"
title: "Auto-detect host target in run_tests.sh, complete Linux ARM64 -S runtime stubs, clean compiler IPC struct-offset boundary, and fix cli-contract and arena-probe tests"
status: "CLOSED"
severity: "S1"
priority: "P0"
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
  issues: []
  plans:
    - "VIRC-PLN-0160"
  reports:
    - "VIRC-RPT-0190"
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

# VIRC-ISS-0181 — Auto-detect host target in run_tests.sh, complete Linux ARM64 -S runtime stubs, clean compiler IPC struct-offset boundary, and fix cli-contract and arena-probe tests

## 1. Summary

Full 33-group `./run_tests.sh full` sweeps across macOS ARM64, Linux ARM64 (`quizzman`), Linux x86_64 (WSL2), and Windows x86_64 (`vir-windows`) revealed 5 harness/assembly/architecture issues:
1. **`run_tests.sh` hardcodes `"macos-arm64"` across ~25 host contract-suite invocations**: On Linux ARM64 (`quizzman`), Windows x86_64, and Linux x86_64, `vir-test` compiled Mach-O binaries and attempted to execute them (`ENOEXEC`), causing **483/549** failures on Linux ARM64 and **~398/449** failures on Windows x86_64.
2. **Linux ARM64 GNU ELF `-S` runtime stubs incomplete (`stubs_arm64.vri`)**: `print_mc_stubs_arm64_gnu` lacked `rt_free`, `rt_promote_graph`, `rt_atomic_*64`, `rt_arg_count`, `rt_get_arg`, `rt_print_bool`, `rt_print_float`, `__vir_stack_overflow`, and `x28` heap/stack-guard setup in `_start`, causing `test_security_tls_backend_contract.sh` linker errors on Linux ARM64.
3. **`G3 test_no_raw_struct_offsets.sh` failure**: 5 compiler IPC/cache modules (`stream.vri`, `step_parallel.vri`, `step_vrm_cache.vri`, `borrow/parallel.vri`, `typecheck/parallel.vri`) called raw `native_read_i64`/`native_write_i64` directly instead of going through an allowlisted `compiler/src/rt/` helper.
4. **`G18 cli-contract-test` (`37/40`, 3 FAIL)**: `cfg_liveness_intervals.vri`, `ide_fact_index.vri`, and `environment_bounds.vri` mixed compiler-internal `virc.*` modules (`types_prelude.vri`) with stdlib `vec_rt`/`string_rt`/`alloc` (`stdlib/vir/core/types.vri`), triggering duplicate primitive type `[E2004]` errors.
5. **`G27 arena_codegen_structure_test.sh` failure**: Constant-size `alloc(32)` + `write_word` + `read_word` in `arena_codegen_probe.vri` is now completely constant-folded/SROA'd at `-O2` (`mov x0, #42`), eliminating the dynamic checked bump-allocator sequence the structural audit inspects.

## 2. Context

Follow-up immediately after `VIRC-ISS-0180` (`76e6b998`, `virc 2026.2.102`).

## 3. Expected Behavior

- `run_tests.sh` auto-detects `HOST_TARGET` (`macos-arm64`, `linux-arm64`, `linux-x86_64`, `windows-x86_64`) and uses it for all host contract suites.
- `test_security_tls_backend_contract.sh` passes `-O0..-O3` + missing-backend fail-closed on both macOS ARM64 and Linux ARM64 (`quizzman`).
- `tests/test_no_raw_struct_offsets.sh` passes with 0 unallowlisted `native_read_i64`/`native_write_i64` calls.
- `cli-contract-test` passes `40/40` (`Group 18`: `23/23 PASS`).
- `tests/perf_contract/arena_codegen_structure_test.sh` passes (`Group 27`: `173/173 PASS`).

## 4. Actual Behavior

- Linux ARM64 full test fails 483 contract tests with Mach-O `ENOEXEC` and fails TLS native backend with `undefined reference to rt_free / __vir_stack_overflow / rt_print_bool`.
- macOS ARM64 fails `test_no_raw_struct_offsets.sh`, `cli-contract-test` (3/40), and `arena_codegen_structure_test.sh`.

## 5. Reproduction

```sh
bash tests/test_no_raw_struct_offsets.sh
VIRC=./bin/virc ./bin/cli-contract-test
bash tests/perf_contract/arena_codegen_structure_test.sh ./bin/virc
# On Linux ARM64 (quizzman):
VIRC=./bin/virc bash tests/stdlib_contract/test_security_tls_backend_contract.sh
```

## 6. Evidence

- `CONFIRMED`: `grep -n "macos-arm64" run_tests.sh` shows 25+ host contract calls hardcoded to `"macos-arm64"`.
- `CONFIRMED`: `stubs_arm64.vri` `print_mc_stubs_arm64_gnu` stops at `rt_bool_to_str` and omits `x28` setup in `_start`.
- `CONFIRMED`: `otool -tvV` of `arena_codegen_probe.vri` at `-O2` emits `mov x0, #0x2a; bl print` with zero runtime allocation.

## 7. Scope

### Affected
- `run_tests.sh`
- `compiler/src/ir/mc/mc_printer/stubs_arm64.vri`
- `compiler/src/rt/vec_rt.vri`
- `compiler/src/backend/mc_encoder_arm64/stream.vri`
- `compiler/src/main/driver/pipeline/step_parallel.vri`
- `compiler/src/main/driver/pipeline/step_vrm_cache.vri`
- `compiler/src/semantic/borrow/parallel.vri`
- `compiler/src/semantic/typecheck/parallel.vri`
- `compiler/src/main/driver/config.vri`
- `tests/cli_contract/{cfg_liveness_intervals,ide_fact_index,environment_bounds}.vri`
- `tests/perf_contract/arena_codegen_probe.vri`

### Not affected
- Semantic/borrow/stdlib issues (`G5`, `G11`, `G12`), tracked separately in `VIRC-ISS-0182`.

## 8. Impact

Eliminates ~483 false Linux ARM64 failures, ~398 Windows harness failures, Linux ARM64 `-S` TLS linking failures, and 3 macOS ARM64 group failures (`G3`, `G18`, `G27`).

## 9. Preliminary Analysis

All 5 causes are directly confirmed from live execution logs and disassembly.

## 10. Acceptance Criteria

- [x] 3-stage bit-exact self-host bootstrap succeeds on macOS ARM64 (`virc 2026.2.103`).
- [x] `bash tests/test_no_raw_struct_offsets.sh` passes with 0 violations.
- [x] `./run_tests.sh 18` passes `23/23` (`cli-contract-test`: `40/40 PASS`).
- [x] `./run_tests.sh 27` passes `173/173` (`arena_codegen_structure_test.sh` PASS).
- [x] Linux ARM64 (`quizzman`) passes `test_security_tls_backend_contract.sh` (`-O0..-O3` + fail-closed) and runs host-targeted contract suites cleanly.

## 11. Related Papers

### Issues
- None.

### Plans
- `VIRC-PLN-0160`

### Reports
- `VIRC-RPT-0190`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Opened `VIRC-ISS-0181`. |
| 2026-12-21 | Linked VIRC-RPT-0190 |
