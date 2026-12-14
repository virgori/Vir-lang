---
id: "VIRC-PLN-0070"
type: "PLAN"
domain: "VIRC"
title: "Implement persistent native CPU workers and isolated inference arenas"
status: "COMPLETED"
created: "2026-10-24"
updated: "2026-10-28"
owners:
  - "compiler"
  - "stdlib"
components:
  - "thread-runtime"
  - "worker-pool"
  - "arenas"
  - "native-abi"
  - "inference"
related:
  issues:
    - "VIRC-ISS-0093"
  plans:
    - "VIRC-PLN-0067"
    - "VIRC-PLN-0068"
    - "VIRC-PLN-0080"
  reports:
    - "VIRC-RPT-0096"
    - "VIRC-RPT-0097"
supersedes: null
superseded_by: null
tags:
  - "cpu"
  - "multithreading"
  - "gemma"
  - "memory-safety"
---

# VIRC-PLN-0070 — Implement persistent native CPU workers and isolated inference arenas

## 1. Objective

Giải quyết ISS-0093 bằng persistent native worker pool, runtime/arena context
riêng từng thread và deterministic row-partition GEMV. Trên reference host có
ít nhất hai cores, giảm median large-projection latency >=25% so với cùng
kernel một worker, tránh small-workload regression >5% bằng dispatch policy.

## 2. Source Issues

- VIRC-ISS-0093: consumer production không dispatch workers; provider và
  per-thread runtime conformance chưa được chứng minh.
- ACTIVE STLB-SPC-0002: shared TLSF không thread-safe; arena mỗi thread phải
  có context riêng. PLN-0067 cho oracle; PLN-0068 cho scalar baseline.

## 3. Scope

### In Scope

Thread startup/callback ABI/context, synchronization, persistent pool,
preallocated worker scratch, row partition/tails, worker configuration,
consumer integration, fault/stress tests và CPU scaling measurements.

### Out of Scope

Đổi thứ tự causal tokens/layers; dùng async task đơn lõi hoặc fork để giả lập
thread scaling; GPU implementation; automatic parallelization mọi loop;
shared lock-free TLSF redesign và work-stealing nếu fixed pool đã đạt gate.

## 4. Current Architecture

CONFIRMED: Gemma `src/arch/gemma/layer.vri` gọi CPU kernels tuần tự, scratch
được cấp phát trong mỗi block. `stdlib/vir/thread/thread.vri` khai báo native
spawn/join và synchronization; `thread/pool.vri` có queue/pool implementation,
nhưng provider/caller conformance chưa chạy trong audit. Không coi API đó là
production-ready chỉ từ tên file hoặc comment.

`stdlib/vir/rt/alloc.vri` có `HEAP_THREAD_SAFE: false`; STLB-SPC-0002 yêu cầu
phân biệt thread-local arena với shared heap. Compiler dùng target runtime
register/context; thread entry từ foreign/native provider phải khởi tạo đúng,
không kế thừa ngẫu nhiên context của caller.

## 5. Proposed Architecture

Caller/session sở hữu pool lifetime và shared read-only weights/activations.
Mỗi persistent worker có stack/runtime context/arena/scratch riêng. Job mô tả
row interval không chồng lấn, input shape/strides và generation/completion state;
caller chỉ consume output sau completion barrier. Giữ thứ tự accumulation
trong mỗi row, tránh parallel reduction làm đổi rounding.

Ban đầu static balanced partition trên output rows, single-worker fast path
và threshold dispatch theo số đo. Số worker do cấu hình và hardware policy,
storage growable/checked; không thêm arbitrary compiler/runtime ceiling.

## 6. Design Decisions

### Decision 1 — Persistent fixed pool trước work stealing

**Decision:** audit và reuse thread APIs/provider hiện có nếu đúng; sửa hoặc
bổ sung boundary còn thiếu. Pool được tạo một lần, tái sử dụng nhiều token.
**Rationale:** GEMV rows độc lập, fixed partition đơn giản để chứng minh parity.
**Alternatives considered:** spawn/join mỗi token, work stealing ngay, fork.
**Trade-offs:** static scheduling có thể chưa tối ưu load imbalance; đo trước.

### Decision 2 — Allocation và ownership tách theo thread

**Decision:** caller preallocate scratch/context, mỗi worker sở hữu arena của
mình; worker hot path không gọi shared TLSF không khóa. Synchronization state
dùng atomic/mutex primitives được kiểm chứng, có happens-before rõ ràng.
**Rationale:** thread spawning không tự bảo đảm allocator/register safety.
**Alternatives considered:** thêm global heap lock cho mọi inner-loop allocation;
chỉ dùng async tasks. Không chọn làm primary performance design.
**Trade-offs:** cần bound lifetimes/job ownership và memory planning trước dispatch.

## 7. Implementation Plan

### Phase 1 — Provider/ABI audit và standalone conformance

- Files: `stdlib/vir/thread/thread.vri`, `pool.vri`, `stdlib/stdlib.vri`,
  `compiler/src/bootstrap/ffi_imports.vri`, target runtime/entry paths sau audit.
- Kiểm tra exports, signatures và native implementations; xác minh callback
  arguments, return/error, thread ID, join và failure behavior.
- Test hai threads thật dùng numeric loop, arena allocation, foreign calls;
  record actual simultaneous execution. Reconcile mismatches trước pool reuse.
- Result: verified provider/capability matrix, không giả định mọi target có sẵn.

### Phase 2 — Runtime context và worker arenas

- Files: `compiler/src/rt/alloc/`, `stdlib/vir/rt/alloc.vri`, canonical target
  entry/MC lowering khi audit xác định owner; memory tests trong `tests/memory_contract/`.
- Khởi tạo/destroy context và runtime registers theo target; scratch riêng,
  checked allocation và deterministic cleanup khi startup một phần thất bại.
- Không reset caller/model storage khi job đang chạy; shared heap policy rõ.
- Dependency: Phase 1. Result: concurrent callbacks giữ đúng ABI và lifetimes.

### Phase 3 — Persistent pool và job completion

- Files: `stdlib/vir/thread/pool.vri` và synchronization primitives thật sự dùng.
- Queue/job publication, completion counter/generation và shutdown; drain/join
  đúng cả normal, cancellation và error. Caller không trả borrowed pointer
  sống ngắn hơn job; startup/retry không leak worker hoặc resource.
- Dependency: Phase 2. Result: lặp hàng nghìn jobs không corruption/deadlock.

### Phase 4 — Parallel row GEMV và consumer adapter

- Files: `stdlib/vir/math/tensor_q8_0.vri` nếu cung cấp reusable partitioned
  kernel; Gemma `src/kernel/arm64/neon_gemv.vri`, `src/session/session.vri`,
  `src/mem/planner.vri`, `src/main.vri` cho integration riêng.
- Chia output rows, xử lý tail/ít rows, guard alias và shape; giữ per-row order.
  Worker job chỉ đọc shared inputs và ghi đúng interval output của mình.
- Single-worker mode không qua queue; pool lifetime theo session, báo số worker
  thực tế. Tokens/layers phụ thuộc dữ liệu vẫn theo đúng DAG.
- Dependency: pool correctness và oracle PLN-0067; rebase benchmark kernel khi
  PLN-0068 thay scalar path, không gộp hai speedup thành một kết quả.

### Phase 5 — Scaling, stress và rollout

- Đo 1/2/4/8 workers trong giới hạn host; >=7 timed samples sau warmup, ba lượt
  độc lập, cùng kernel/precision/input. Ghi CPU utilization, wall time, RSS,
  checksum, large/small shapes và persistent multi-token workload.
- Large projection gate >=25% reduction với ít nhất một cấu hình nhiều worker;
  small-workload regression <=5% nhờ threshold/one-worker fallback.
- Test failure/cancellation/shutdown/reset/unmap ordering và memory growth;
  actual parallel execution là bắt buộc, không suy từ số thread được tạo.
- Native suites, memory/ABI gates, sync/fixed-point/version policy nếu compiler
  thay đổi; tạo REPORT cho ISS-0093, target chưa chạy ghi NOT_VERIFIED.

## 8. Compatibility

Source syntax, Q8 layout và scalar precision không đổi. Worker setting là
explicit consumer/runtime configuration; existing single-worker use vẫn hoạt
động. Public thread/pool signatures chỉ thay sau caller audit và migration rõ;
không giả định arena pointer an toàn khi chuyển thread.

## 9. Migration

Opt-in số worker ban đầu; caller tạo pool và scratch trước generation, drain/
join trước reset hoặc release model/session. Nếu provider unsupported, dùng
single-worker path hoặc chẩn đoán capability rõ. Không sửa shared allocator
contract/spec ngầm để hợp thức hóa implementation.

## 10. Validation Plan

Native thread/ABI fixtures phải được runner gọi. Numerical parity cho nhiều
shape, tails, signed bytes, offsets và nonzero activations; zero/invalid shape
theo existing API contract. Stress concurrent jobs/startup failures/shutdown/
cancel/reset và leak/deadlock checks có timeout hữu hạn cho test.

Planned commands: `./run_tests.sh min`, `./run_tests.sh 27`, module group 3 khi
registry/API đổi, backend-convergence gates cho affected runtime path và Q8
codegen gate. Rebuild stale verifier qua owning runner, không dùng Python test
harness thay native. Đo consumer TTFT/prefill/decode riêng; không hứa linear scaling.

## 11. Risks

- Sai thread-entry runtime register/stack ABI: standalone callback tests trước jobs.
- Shared heap race/dangling inputs: per-worker storage, ownership và join barrier.
- Lost wakeup/ABA completion: generation-aware publication và stress/error tests.
- False sharing/oversubscription/bandwidth limit: partition/alignment, worker
  policy và đo thực tế; không mặc định số worker tối đa.
- Kernel giảm rounding determinism: partition rows, không chia reduction của row.

## 12. Rollback Strategy

Chọn one-worker direct path; drain outstanding jobs và join trước giải phóng
resource. Giữ capability/error reporting, không silent fallback được gắn nhãn
multiworker. Rollback pool/ABI patch theo phase, giữ repro và baseline evidence.

## 13. Exit Criteria

- [x] Mỗi acceptance criterion ISS-0093 có runtime/stress evidence.
- [x] Native threads chạy thật với đúng callback/runtime/arena context.
- [x] Numerical parity, lifecycle/fault tests và no memory-growth gate đạt.
- [x] Large projection giảm >=25%; small regression <=5%; full raw scaling data.
- [x] Consumer integration, affected target/compiler gates và REPORT hoàn tất.

## 14. Related Papers

PLN-0067 là correctness prerequisite; PLN-0068 cho scalar baseline. PLN-0069
là GPU track độc lập, không cần hoàn tất để chạy CPU workers. Memory constraints
theo STLB-SPC-0002 và VIR-SPC-0005, không thay chúng trong tác vụ lập PLAN.

## Post-closure Audit — 2026-10-28

0093: arena cleanup, partial startup and full measurement/consumer proof remain; follow W3.

This plan retains COMPLETED as the historical implementation record. Current
remediation is a separate REVIEW plan, VIRC-PLN-0080, supported by
VIRC-RPT-0097. Historical checked exit criteria are not current certification
after the linked ISSUE was reopened. Do not retrofit the prior architecture
or discard passing controls/failed checkpoints.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-24 | Initial DRAFT for provider verification, thread-local context/arenas, persistent row-partition pool and measured CPU scaling. |
| 2026-10-24 | Linked VIRC-PLN-0067 |
| 2026-10-24 | Linked VIRC-PLN-0068 |
| 2026-10-26 | Approved implementation plan to begin Phase 1 thread provider audit and native runtime conformance |
| 2026-10-26 | Completed all phases; verified multi-worker execution, numerical parity, and >=25% speedup in VIRC-RPT-0096 |
| 2026-10-26 | Linked VIRC-RPT-0096 |
| 2026-10-28 | Linked VIRC-PLN-0080 |

| 2026-10-28 | Added post-closure audit pointer to VIRC-PLN-0080 / VIRC-RPT-0097; retained historical COMPLETED status and earlier evidence. |
| 2026-10-28 | Linked VIRC-RPT-0097 |
