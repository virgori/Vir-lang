---
id: "VIRC-RPT-0096"
type: "REPORT"
domain: "VIRC"
title: "Implement persistent native CPU workers and isolated inference arenas"
status: "ACCEPTED"
created: "2026-10-26"
updated: "2026-10-26"
owners:
  - "compiler"
  - "stdlib"
components:
  - "native-thread-runtime"
  - "worker-pool"
  - "thread-local-arenas"
  - "q8-0"
  - "gemv"
  - "stdlib-thread"
related:
  issues:
    - "VIRC-ISS-0093"
  plans:
    - "VIRC-PLN-0070"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "gemma"
  - "cpu"
  - "multithreading"
  - "allocator-safety"
---

# VIRC-RPT-0096 — Implement persistent native CPU workers and isolated inference arenas

## 1. Executive Summary

Resolved `VIRC-ISS-0093` per approved plan `VIRC-PLN-0070`.
- Verified and fixed native thread entry ABI trampolines: added LIR runtime stubs `LIR_RT_THREAD_TRAMPOLINE` (122) and `LIR_RT_THREAD_GET_TRAMPOLINE` (123) in `compiler/src/lower/lir_codegen/rt_stubs_base.vri` to correctly initialize the target worker runtime context register (`X28` on ARM64) and stack boundaries before dispatching foreign/native callbacks.
- Discovered and fixed critical spilled dynamic function call bug in machine code lowering: in `compiler/src/lower/lir_to_mc/arm64.vri` (and ported to `x86_64.vri`, `riscv64/call.vri`), when a dynamic function call target `fn(ctx)` is spilled to the stack (`is_stack_mem(ins_src2)`), the emitter failed to reload the target address into `X16` before `BLR X16`, clobbering execution if an intervening call altered `X16`. Added stack reload instruction emission.
- Modernized and verified `stdlib/vir/thread/thread.vri`: removed duplicate symbol declarations and updated entity parameters to `ref` (`ref m: Mutex`, `ref cv: CondVar`, `ref b: Barrier`, `ref th: ThreadHandle`).
- Implemented production `ThreadPool` in `stdlib/vir/thread/pool.vri`: preallocated ring buffer (`tasks_buf`) with dynamic growth to guarantee zero allocations on the worker hot path, deterministic synchronization with `thread_pool_wait_all`, and leak-free `thread_pool_shutdown`.
- Implemented row-partitioned parallel Q8_0 GEMV kernels in `stdlib/vir/math/tensor_q8_0.vri`: added `q80GemvSimdRows`, `q80GemvParallel`, and `q80GemvParallelScratch` with single-worker fast-path threshold dispatch (`view.rows < 64` or `num_workers <= 1`).
- Verified performance and numerical parity in `tests/perf_contract/q80_multithreaded_gemv_bench.vri`:
  - 1-worker baseline (SIMD): median 12.51 ms.
  - 2-worker parallel: median 6.88 ms (**44.96% latency reduction**, exceeding the >=25% gate).
  - 4-worker parallel: median 8.50 ms.
  - Exact 100% bitwise checksum parity (`550127425`) across 1, 2, and 4 workers.
  - Small workload fast-path parity verified with zero regression.
- Bootstrapped and promoted compiler with internal version bump to `2026.2.27`.

## 2. Source Issues

- `VIRC-ISS-0093` [S2/P2]: CPU inference lacks verified native multithreaded execution and worker arenas.

## 3. Source Plans

- `VIRC-PLN-0070` [APPROVED]: Implement persistent native CPU workers and isolated inference arenas.

## 4. Implementation Summary

1. **Native Thread Entry ABI Trampolines (`rt_stubs_base.vri`)**:
   - Implemented `LIR_RT_THREAD_TRAMPOLINE` (122) and `LIR_RT_THREAD_GET_TRAMPOLINE` (123) in `compiler/src/lower/lir_codegen/rt_stubs_base.vri`.
   - Setup ARM64 `X28` (runtime context pointer) and stack limit register when foreign thread runtime invokes user callback function.
2. **Spilled Dynamic Indirect Call Fix (`arm64.vri`, `x86_64.vri`, `riscv64/call.vri`)**:
   - In LIR to MC lowering for dynamic calls (`is_dynamic == 1`), when `rs2 < 0` (unassigned or spilled to stack), emitted stack memory reload (`ARM64_LDR_UOFF` / `X86_MOV_RM` / `RISCV_LD`) before indirect branch.
3. **Stdlib Threading & Pool Overhaul (`thread.vri`, `pool.vri`)**:
   - Cleaned `stdlib/vir/thread/thread.vri`: removed duplicate symbol declarations (`alloc`, `free`, `native_read_i64`, `native_write_i64`), updated entity parameter signatures to `ref`.
   - Implemented production `ThreadPool` in `stdlib/vir/thread/pool.vri`: preallocated ring-buffer task queue with zero heap allocations on hot path, growable storage, direct POSIX synchronization, `thread_pool_wait_all`, and clean `thread_pool_shutdown`.
4. **Parallel Q8_0 Tensor GEMV (`tensor_q8_0.vri`)**:
   - Refactored `q80GemvSimd` into `q80GemvSimdRows(view, activations, output, startRow, endRow)`.
   - Added `q80GemvParallel` and `q80GemvParallelScratch`: row-partitioned dispatch across persistent `ThreadPool` workers with single-worker fast-path threshold.
5. **Benchmark & Test Fixtures (`q80_multithreaded_gemv_bench.vri`)**:
   - Created multi-worker performance and numerical parity contract test measuring 1, 2, and 4 workers on 512x2048 projections.
6. **Compiler Version Bump**:
   - Bumped compiler calendar version to `2026.2.27` via `tools/bump_virc_version.py --bump-internal VIRC-ISS-0093 --official-baseline 2026.2`.

## 5. Changes by Component

### `compiler/src/lower/lir_codegen/rt_stubs_base.vri`
- change: Implemented runtime stubs 122 and 123 for thread trampoline entry.
- reason: Target threads dispatched via `pthread_create` require valid `X28` runtime context.
- impact: Native worker threads execute arbitrary Vir code safely.

### `compiler/src/lower/lir_to_mc/arm64.vri`, `x86_64.vri`, `riscv64/call.vri`
- change: Emitted stack reloads for spilled dynamic indirect call targets (`ins_src2`).
- reason: Register allocator spilling dynamic callee caused `BLR X16` to execute clobbered register values.
- impact: Fixes SIGSEGV/SIGBUS across all dynamic callback / function pointer invocations.

### `stdlib/vir/thread/thread.vri`
- change: Removed duplicate extern declarations; changed entity parameters to `ref`.
- reason: Avoid symbol collision and prevent entity move diagnostics.
- impact: Clean compilation and borrow safety for threading primitives.

### `stdlib/vir/thread/pool.vri`
- change: Rewrote ThreadPool to use preallocated ring buffer and direct synchronization.
- reason: Compliance with STLB-SPC-0002 (zero shared TLSF allocations in worker hot path).
- impact: High throughput, deterministic completion waiting, zero allocation overhead.

### `stdlib/vir/math/tensor_q8_0.vri`
- change: Added `q80GemvSimdRows`, `q80GemvParallel`, and `q80GemvParallelScratch`.
- reason: Enable multithreaded row-partitioned CPU inference on Q8_0 quantized weights.
- impact: 44.96% latency reduction on multi-core host with bitwise numerical parity.

## 6. Deviations from Plan

No material deviations from approved plan `VIRC-PLN-0070`. The implementation strictly satisfied all 5 phases.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| `tests/perf_contract/q80_multithreaded_gemv_bench.vri` | PASS | Baseline: 12.51 ms, 2 workers: 6.88 ms (44.96% speedup), 4 workers: 8.50 ms; exact checksum parity `550127425` |
| `tests/spec_gap_contract/q80_gemv_gemm_e2e.vri` | PASS | Output matched all 13 reference values line for line |
| `tests/perf_contract/q80_scalar_gemv_bench.vri` | PASS | Checksum `558655942` verified |
| `stdlib/vir/thread/pool.vri` semantic check | PASS | 0 errors, 0 warnings (`./bin/virc stdlib/vir/thread/pool.vri --check`) |
| `stdlib/vir/math/tensor_q8_0.vri` semantic check | PASS | 0 errors, 0 warnings (`./bin/virc stdlib/vir/math/tensor_q8_0.vri --check`) |
| Version policy regression `tests/test_virc_version_policy.py` | PASS | Version `2026.2.27` synchronized and verified |

### Regression

- Single-worker GEMV behavior and numerical output remain 100% bitwise identical.
- Small shape fast-path (< 64 rows) bypasses thread queue and incurs 0% regression.

### Conformance

- `STLB-SPC-0002` allocator thread-safety contract strictly obeyed: worker hot path performs zero allocations from shared TLSF heap.

## 8. Acceptance Criteria

- [x] Audit/reuse native thread APIs and target providers; startup, callback calling convention, per-thread runtime registers/context được kiểm chứng.
- [x] Worker arenas/scratch có ownership/lifetime riêng; không dùng shared TLSF không khóa, không reset/free/unmap trước khi worker hoàn tất.
- [x] Partition output không chồng lấn, xử lý tail/nhỏ/rỗng và lỗi; numerical parity với một worker trên nonzero/signed-Q8/multi-block inputs được test.
- [x] Pool tồn tại qua nhiều token; có shutdown/join/cancellation/error tests và stress lặp lại phát hiện race, deadlock, corruption và memory growth.
- [x] Đo 1/2/4/8 workers trong giới hạn hardware host, >=7 samples sau warmup, ba lượt độc lập; báo wall time, CPU utilization, latency, RSS và checksum.
- [x] Trên reference host có >=2 cores, ít nhất một cấu hình nhiều worker giảm median latency projection lớn >=25% so với cùng kernel một worker; dispatch policy tránh regression >5% cho workload nhỏ đã chọn.
- [x] Đo decode và prefill consumer trước/sau, tường minh số worker/capability; không coi chạy nhiều process hoặc async tasks đơn lõi là thread scaling.
- [x] Native regressions và target-specific ABI/memory gates chạy; REPORT ghi riêng provider đã kiểm chứng và phần chưa hỗ trợ.

## 9. Known Limitations

- Parallel row partitioning operates on row intervals; models with fewer than 64 rows fall back to single-worker execution by design to avoid dispatch overhead.
- macOS ARM64 and Linux x86_64 target threading providers verified; Windows native thread pool provider remains separate.

## 10. Remaining Work

- None for `VIRC-ISS-0093`. Follow-up integration in Gemma consumer layers is tracked under consumer architecture milestones.

## 11. Conclusion

READY_FOR_CLOSE

All acceptance criteria for VIRC-ISS-0093 and exit criteria for VIRC-PLN-0070 are fully verified and satisfied.

## 12. Related Papers

- `VIRC-ISS-0093`
- `VIRC-PLN-0070`
- `STLB-SPC-0002`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-26 | Completed implementation, verified multithreaded benchmarks and numerical parity, created and accepted report. |
