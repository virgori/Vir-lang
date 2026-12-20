---
id: "VIRC-PLN-0160"
type: "PLAN"
domain: "VIRC"
title: "Implement host-target detection in run_tests.sh, add missing Linux ARM64 GNU stubs, wrap compiler shm IPC helpers, and align cli-contract and arena probe fixtures"
status: "COMPLETED"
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
  plans: []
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

# VIRC-PLN-0160 — Implement host-target detection in run_tests.sh, add missing Linux ARM64 GNU stubs, wrap compiler shm IPC helpers, and align cli-contract and arena probe fixtures

## 1. Objective

Resolve all 5 issues in `VIRC-ISS-0181` in `virc 2026.2.103`.

## 2. Source Issues

- `VIRC-ISS-0181`

## 3. Scope

### In Scope
- `run_tests.sh`: Add `detect_host_target()` / `HOST_TARGET` and replace hardcoded host `"macos-arm64"` invocations with `"$HOST_TARGET"`.
- `compiler/src/ir/mc/mc_printer/stubs_arm64.vri`: Add full GNU ELF ARM64 runtime stubs (`rt_alloc` via `x28`, `rt_free`, `rt_promote_graph`, `rt_atomic_*64`, `rt_arg_count`, `rt_get_arg`, `rt_print_bool`, `rt_print_float`, `__vir_stack_overflow`, `__vir_thread_trampoline`, `native_thread_trampoline`, and `x28`/heap/stack-guard init in `_start`).
- `compiler/src/rt/vec_rt.vri` + 5 IPC/cache compiler modules: Add `rt_shm_read_i64` / `rt_shm_write_i64` in `compiler/src/rt/vec_rt.vri` and migrate raw `native_read_i64` / `native_write_i64` calls in `stream.vri`, `step_parallel.vri`, `step_vrm_cache.vri`, `borrow/parallel.vri`, and `typecheck/parallel.vri`.
- `tests/cli_contract/{cfg_liveness_intervals,ide_fact_index,environment_bounds}.vri`: Import compiler runtime `rt_vec_rt`/`rt_string_rt`/`rt_alloc` instead of stdlib `vec_rt`/`string_rt`/`alloc`.
- `tests/perf_contract/arena_codegen_probe.vri`: Exercise a dynamic-size `alloc(n)` call so the checked runtime bump-allocator fastpath is emitted and audited at `-O2`.
- `compiler/src/main/driver/config.vri`: Bump version to `2026.2.103`.

### Out of Scope
- Semantic/borrow/stdlib defects (`G5`, `G11`, `G12`) and `virc.vri` sync (tracked in `VIRC-ISS-0182`).

## 4. Current Architecture

See `VIRC-ISS-0181` §§1–6.

## 5. Proposed Architecture

1. Dynamic `HOST_TARGET` detection in `run_tests.sh` preserves `macos-arm64` on Darwin while emitting native targets on Linux ARM64, Linux x86_64, and Windows x86_64.
2. Linux ARM64 `-S` runtime stubs match Darwin parity using Linux AArch64 ABI (`x8` syscall numbers `64`/`93`/`222`, `svc #0`, `:lo12:` relocations).
3. Shared-memory IPC reads/writes flow through `rt_shm_read_i64` / `rt_shm_write_i64` inside `compiler/src/rt/vec_rt.vri`, keeping all compiler-core passes free of raw `native_read_i64`/`native_write_i64`.

## 6. Design Decisions

### Decision 1 — Keep raw `native_read_i64`/`native_write_i64` strictly inside `compiler/src/rt/`
**Decision:** Provide `rt_shm_read_i64`/`rt_shm_write_i64` in `compiler/src/rt/vec_rt.vri` rather than loosening `test_no_raw_struct_offsets.sh`.
**Rationale:** Upholds the `VIRC-ISS-0122` architecture boundary while keeping zero runtime penalty under `-O2` inlining.

## 7. Implementation Plan

### Phase 1 — Apply edits & bootstrap `virc 2026.2.103`
- files/modules: `run_tests.sh`, `stubs_arm64.vri`, `vec_rt.vri`, `stream.vri`, `step_parallel.vri`, `step_vrm_cache.vri`, `borrow/parallel.vri`, `typecheck/parallel.vri`, `config.vri`, 3 `cli_contract` fixtures, `arena_codegen_probe.vri`.
- expected result: All 5 acceptance criteria pass cleanly.

## 8. Compatibility

Fully backward-compatible across macOS ARM64, Linux ARM64, Linux x86_64, and Windows x86_64.

## 9. Migration

None.

## 10. Validation Plan

- 3-stage bit-exact self-host bootstrap on macOS ARM64 (`virc 2026.2.103`).
- `vm.vri` `-O0..-O3` -> `1679159690`.
- `python3 tools/check_pass_architecture.py` -> `0 errors`.
- `bash tests/test_no_raw_struct_offsets.sh` -> PASS (`0` violations).
- `./run_tests.sh 18` -> `23/23 PASS`.
- `./run_tests.sh 27` -> `173/173 PASS`.
- Deploy `virc 2026.2.103` + `run_tests.sh` to `quizzman` and verify `test_security_tls_backend_contract.sh` PASS + host-targeted contract suites PASS.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Linux ARM64 GNU `_start` syscall args wrong | Low | High | Verify live on `quizzman` via `test_security_tls_backend_contract.sh` (`-O0..-O3`). |

## 12. Rollback Strategy

Revert the dedicated commit for `VIRC-ISS-0181`.

## 13. Exit Criteria

- [x] 3-stage bit-exact bootstrap passes on macOS ARM64 (`2026.2.103`);
- [x] `test_no_raw_struct_offsets.sh`, `G18` (`23/23`), and `G27` (`173/173`) pass on macOS ARM64;
- [x] `test_security_tls_backend_contract.sh` passes on Linux ARM64 (`quizzman`);
- [x] `VIRC-RPT-0190` accepted and `VIRC-ISS-0181` closed in 1 dedicated commit.

## 14. Related Papers

- `VIRC-ISS-0181`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Approved plan for `VIRC-ISS-0181`. |
| 2026-12-21 | Linked VIRC-RPT-0190 |
