---
id: "VIRC-RPT-0138"
type: "REPORT"
domain: "VIRC"
title: "Stackless async tasks typed MPSC ports and replaceable executors verification report"
status: "ACCEPTED"
created: "2026-12-08"
updated: "2026-12-08"
owners:
  - "compiler"
  - "runtime"
  - "stdlib"
components:
  - "async"
  - "coroutine-abi"
  - "executor-protocol"
  - "port"
  - "worker-executor"
  - "ownership"
  - "compiler-tests"
related:
  issues:
    - "VIRC-ISS-0105"
  plans:
    - "VIRC-PLN-0092"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "async"
  - "conformance"
  - "port"
  - "worker"
  - "runtime-separation"
---

# VIRC-RPT-0138 — Stackless async tasks typed MPSC ports and replaceable executors verification report

## 1. Executive Summary

`VIRC-ISS-0105` and `VIRC-PLN-0092` are completed and execution-qualified on `macos-arm64` with self-hosted `virc 2026.2.54` (`RAW Stage-2 == Stage-3 == f478dfc24df5b78502b7bf73a81c71537a658f314928e6573775c160babfde28`).

Key outcomes:
- Phase 0 ABI specification `VIRC-SPC-0010` (`ACTIVE v1.0.0`) finalized the executor-neutral 128-byte `CoroFrame`, 96-byte `ExecutorHeader` vtable, 96-byte `MpscPortHeader`, exclusive-poll CAS, lost-wakeup repoll protocol, and D5 lifecycle ledger.
- Compiler lowering transforms every `async func` into a heap-owned frame constructor and `__vir_poll_<fn>(frame, waker) -> PollStatus` state machine with spilled live locals across suspensions (`await`, `await pass`, `task`, `wait`, `cancel`, `quiet`, `select`, `timeout`, `send`, `recv`), single-execution guarded `ensure`/`revert` cleanup, full Pass 8 borrow barrier coverage (including bounded `send` -> `E5011`), real 64-bit/32-bit atomic builtins on ARM64 and x86-64 MC pipelines, zero-cost absence in non-async binaries, and fail-closed `E3164` rejection on unsupported targets (`wasm32`, `linux-riscv64`).
- Three replaceable library executors implement the exact `ExecutorHeader` ABI without compiler coupling: `SerialExecutor` (FIFO, `async.executor`), `LifoSerialExecutor` (LIFO, `async.worker`), and `WorkerExecutor` (real OS multi-threaded worker pool over `thread.pool`, `async.worker`).
- `sync.port` provides canonical camelCase MPSC port API (`createPort`, `trySend`, `tryRecv`, `closePort`, `portLen`, `portCapacity`, `portIsClosed`, `selectTwoPorts`) unified on `MpscPortHeader` while preserving legacy `PORTCOMPAT-001..004`.
- All three previously `BLOCKED` contracts (`ASYNC-003`, `ASYNC-009`, `PORTGAP-001`) are converted to real executable `PASS` contracts across `-O0`..`-O3`. Group 22 = `27/27 PASS`, Group 23 = `16/16 PASS`, Group 31 = `16/16 PASS`, `async_contract` = `32/32 × 4 = 128/128 PASS`, `spec_gap_contract` = `120/120` executable `PASS` (`0 FAIL`).

## 2. Source Issues

- `VIRC-ISS-0105`

## 3. Source Plans

- `VIRC-PLN-0092`

## 4. Implementation Summary

- Authored `VIRC-SPC-0010` (`ACTIVE v1.0.0`) and activated `VIRC-PLN-0092`.
- Added stackless coroutine & MPSC port lowering in `compiler/src/lower/ast_to_mir/coro.vri` wired into both streaming (`step_stream.vri`) and non-streaming (`ast_to_mir.vri`, `func.vri`) lowering pipelines.
- Extended Pass 8 borrow barrier (`compiler/src/semantic/borrow/async.vri`) to cover bounded `send` (`E5011`), added `E3164` target capability check (`walk_decl.vri`, `pipeline.vri`, `msg_semantic.vri`), and wired native 64-bit/32-bit `rt_atomic_*` MC stubs across ARM64 & x86-64.
- Implemented `stdlib/vir/async/executor.vri`, `stdlib/vir/async/worker_executor.vri`, and upgraded `stdlib/vir/sync/port.vri` with Vir arena-managed lifetimes (no manual `free*` public APIs; `shutdownExecutor`/`closePort` manage OS resource lifecycle).
- Converted `ASYNC-003`, `ASYNC-009`, and `PORTGAP-001` into real executable tests and added `ASYNCEXEC-001..003`, `PORTNEG-007`, and `testZeroCostAndTargets.sh`.

## 5. Changes by Component

### `compiler/src/lower/ast_to_mir/coro.vri` + `func.vri`, `ast_to_mir.vri`, `step_stream.vri`, `expr.vri`, `expr_ops.vri`, `stmt.vri`, `stmt_control/async_arena.vri`, `calls.vri`, `context.vri`
- change: Implemented `coro_lower_ctor`, `ast_lower_coro_poll`, state-machine dispatch, frame slot spill/reload, cooperative `await`/`await pass`/`task`/`wait`/`cancel`/`quiet`/`select`/`timeout`/`port`/`send`/`recv` lowering, nested-await wake propagation, and guarded single-execution `ensure`/`revert`.
- reason: Replace synchronous/marker placeholders with true executor-neutral stackless coroutines per `VIRC-SPC-0010` and `VIR-SPC-0028`.
- impact: Zero overhead for non-async binaries; full coroutine execution on `macos-arm64` across `-O0`..`-O3`.

### `compiler/src/lower/lir_to_mc/{arm64,x86_64}/intrinsics_builtin.vri`, `compiler/src/backend/{mc_encoder_arm64/runtime_map.vri,mc_encoder_x86_64.vri}`, `compiler/src/ir/mc/mc_verify.vri`
- change: Wired `rt_atomic_{load,store,add,sub,cas,exchange}{32,64}` builtins into ARM64 and x86-64 MC lowering and verification.
- reason: Atomic CAS/load/store were missing in the streaming MC backend, causing `atomic_load`/`atomic_cas` to return their address argument instead of performing atomic operations.
- impact: Real lock-free exclusive-poll CAS, spinlocks, and monotonic ID counters across native targets.

### `compiler/src/semantic/{borrow/async.vri,typecheck/walk_decl.vri,typecheck/type_str.vri,typecheck/eval.vri,diagnostics/msg_semantic.vri}` + `compiler/src/main/driver/pipeline.vri`
- change: Added bounded `SendStmt` borrow barrier (`E5011`), `AwaitExpr` type propagation, early `set_codegen_target`, and fail-closed `E3164` rejection for unsupported targets (`wasm32`, `linux-riscv64`).
- reason: Complete semantic & target-capability conformance gates.
- impact: Borrow safety covers all suspension points; unsupported targets fail closed without artifacts.

### `stdlib/vir/async/{executor.vri,worker_executor.vri}`, `stdlib/vir/sync/port.vri`, `stdlib/stdlib.vri`
- change: Registered `async.executor` (`SerialExecutor` + generic dispatch) and `async.worker` (`LifoSerialExecutor` + `WorkerExecutor`), upgraded `sync.port` with canonical camelCase MPSC `createPort`/`trySend`/`tryRecv`/`closePort`/`selectTwoPorts` preserving legacy `PORTCOMPAT-001..004`.
- reason: Provide replaceable library executors and typed MPSC ports with zero global scheduler default and Vir-idiomatic arena lifetimes.
- impact: Two or more compatible executors coexist with explicit affiliation, import-order invariance, and real OS worker parallelism.

## 6. Deviations from Plan

No material deviations from the approved plan (`VIRC-PLN-0092`).

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| 3-stage bit-exact self-hosting (`virc 2026.2.54`) | PASS | `RAW_S2 == RAW_S3 == f478dfc24df5b78502b7bf73a81c71537a658f314928e6573775c160babfde28`; promoted `./bin/virc` SHA-256 `6572b7cafe3d268df32fb771624078139347fc5ee16d89120b489f21543ab64e` |
| `tests/async_contract/manifest.tsv` (`-O0`..`-O3`) | PASS | `32/32 × 4 = 128/128 PASS` (`0 FAIL`, `0 BLOCKED`) |
| `tests/spec_gap_contract/manifest.tsv` (`ASYNC`, `-O0`..`-O3`) | PASS | `2/2 × 4 = 8/8 PASS` (`ASYNC-003 => 2026`, `ASYNC-009 => 9009`) |
| `./run_tests.sh 22` (Group 22 Async & Task) | PASS | `27/27 PASS` (`0 FAIL`, `0 BLOCKED`) incl. `ZERO-COST-001`, `TARGET-REJECT-wasm32/linux-riscv64`, oracle controls |
| `./run_tests.sh 23` (Group 23 Port & Worker Channels) | PASS | `16/16 PASS` (`0 FAIL`, `0 BLOCKED`) incl. `PORTGAP-001`, `PORTNEG-007`, `PORTCOMPAT-001..004` |
| `./run_tests.sh 31` (Group 31 Strict v2.0 & Runner Integrity) | PASS | `16/16 PASS` (`0 FAIL`, `0 BLOCKED`) |
| Full `tests/spec_gap_contract/manifest.tsv` | PASS | `120/120` executable `PASS` (`0 FAIL`; only unrelated `UI-004`/`UI-005` remain `BLOCKED`) |
| Rebuilt `./bin/vir-lsp` (`1.3.2`) completion suites | PASS | `11/11` checks PASS (`4` handshake + `7` completion_contract) |
| `tests/test_recent_closure_audit.sh perf` | PASS | `4/4` PASS (`selfbuild-O0`, `selfbuild-O1`, `regalloc-scalability`, `arena-codegen-perf`) |

### Regression

- Rebuilt `./bin/vir-lsp` (SHA-256 `c4dbcbc30879cfb8a6680053d841443be4650564e0041c84ed17a71c9a00d156`) and `./bin/viron` (SHA-256 `579517661768e753595f18db628ab479f12c703ea571f9049f87952d3e5f302e`).
- Preserved `PORTCOMPAT-001..004`, `WORKER-001..005`, `AI-001..054`, `SIMD-012..015`, `FFI-001..026`, and Group 31 runner integrity (`16/16`).

### Conformance

- Execution-qualified target: `macos-arm64` (`-O0`, `-O1`, `-O2`, `-O3`) for `SerialExecutor`, `LifoSerialExecutor`, `WorkerExecutor`, and unified MPSC `Port`.
- Unsupported targets (`wasm32`, `linux-riscv64`) fail closed with `[E3164]` and emit no artifact.

## 8. Acceptance Criteria

- [x] User decisions recorded in `VIR-SPC-0028` (ACTIVE v1.2.0); current source surface preserved as baseline.
- [x] Phase 0 ABI/lifecycle completed and activated (`VIRC-SPC-0010` ACTIVE v1.0.0; `VIRC-PLN-0092` ACTIVE -> COMPLETED).
- [x] Executor-neutral coroutine/frame/wake/lifecycle contract defined and implemented without scheduler policy in compiler.
- [x] Two tasks demonstrably interleave (`121212`) across `await pass`, pending/resume and live locals preserved across `-O0`..`-O3` (`ASYNC-003`).
- [x] `wait`/`await`/`cancel`/`select`/`timeout`/`quiet` execute conformantly; `select` losers not auto-cancelled; cleanup executes once on every exit path (`ASYNC-003`, `ASYNC-009`).
- [x] Typed MPSC port satisfies per-producer FIFO, Copy & Move owned-graph payloads, bounded cooperative suspension, non-blocking `trySend` preserving payload on Full/Closed, unbounded growth `> 1024`, close drain, and non-consuming `selectTwoPorts` (`PORTGAP-001`, `PORTNEG-002..007`).
- [x] Pass 8 borrow barrier covers all suspension points including bounded `send` (`PORTNEG-007`, `ASYNCNEG-003..004`, `PORTNEG-003`).
- [x] `SerialExecutor` runs real contract; `LifoSerialExecutor` & `WorkerExecutor` added with zero compiler core/syntax changes; dual executors coexist with explicit binding, import-order invariance, and cross-executor rejection (`ASYNCEXEC-001`, `ASYNCEXEC-002`).
- [x] Native-worker provider qualified with real OS worker thread IDs, simultaneous barrier overlap, exclusive poll CAS, no lost wakeup, and safe shutdown/join (`ASYNCEXEC-003`, `WORKER-001..005`).
- [x] Queues/registries grow dynamically beyond 64/1024 (`1100` concurrent tasks in `ASYNC-003`, `1200` messages in `PORTGAP-001`).
- [x] Zero-cost absence verified (`ZERO-COST-001`); missing executor binding rejected with `E3162` (`ASYNCNEG-005..006`).
- [x] Legacy placeholders replaced; `ASYNC-003`, `ASYNC-009`, `PORTGAP-001` converted to executable `PASS` tests with metadata.
- [x] Target qualification documented (`macos-arm64` execution-qualified; `wasm32` and `linux-riscv64` fail closed with `E3164`).
- [x] Verification report `VIRC-RPT-0138` maps every AC, compiler bumped to `2026.2.54` with bit-exact fixed point, `./paper validate` clean.

## 9. Known Limitations

- Execution qualification was performed on the host `macos-arm64` target. `linux-arm64`, `linux-x86_64`, and `windows-x86_64` codegen emit the same ABI + atomic stubs, but require independent runtime execution runners on those OS/architectures before claiming runtime qualification there.
- `wasm32` and `linux-riscv64` do not yet implement coroutine runtime qualification and fail closed with `E3164`.

## 10. Remaining Work

None within the scope of `VIRC-ISS-0105`. Cross-OS hardware execution qualification for Linux/Windows runners is tracked as external host-runner qualification.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIR-SPC-0028`
- `VIRC-SPC-0010`
- `VIRC-ISS-0105`
- `VIRC-PLN-0092`
- `VIRC-RPT-0116`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-08 | Initial ACCEPTED closure report for VIRC-ISS-0105 and VIRC-PLN-0092 verified on self-hosted virc 2026.2.54. |
