---
id: "VIRC-ISS-0093"
type: "ISSUE"
domain: "VIRC"
title: "CPU inference lacks verified native multithreaded execution and worker arenas"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-10-24"
updated: "2026-11-12"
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
    - "VIRC-ISS-0090"
    - "VIRC-ISS-0091"
    - "VIRC-ISS-0092"
    - "VIRC-ISS-0096"
    - "VIRC-ISS-0097"
    - "VIRC-ISS-0105"
  plans:
    - "VIRC-PLN-0070"
    - "VIRC-PLN-0080"
  reports:
    - "VIRC-RPT-0096"
    - "VIRC-RPT-0097"
    - "VIRC-RPT-0098"
supersedes: null
superseded_by: null
tags:
  - "gemma"
  - "cpu"
  - "multithreading"
  - "allocator-safety"
---

# VIRC-ISS-0093 — CPU inference lacks verified native multithreaded execution and worker arenas

## 1. Summary

**Current audit — 2026-10-28: REOPENED.** Successful native thread arena không có cleanup path; partial startup chưa xử lý lỗi đầy đủ. Benchmark hiện chạy được nhưng warning-only threshold, approximate checksum, stress/consumer/per-target evidence chưa đủ cho các AC đã đánh dấu xong.
Bằng chứng mới: VIRC-RPT-0097 (F3–F5 / W3); hướng xử lý: VIRC-PLN-0080.
Các checkpoint bên dưới được giữ như lịch sử, không phải current closure certification.

CONFIRMED: production Gemma-Vir inference gọi scalar GEMV tuần tự, không có
worker dispatch. Stdlib có `thread`/`thread.pool`, nhưng sự tồn tại API không
chứng minh provider và per-thread arena/ABI khởi tạo an toàn cho code do virc
sinh. Cần đường native CPU đa luồng có numerical parity và scaling evidence.

## 2. Context

Primary owner VIRC là native thread entry/ABI, runtime context và compiler
arena contract; STLB phối hợp worker/synchronization APIs. Contract ACTIVE
`STLB-SPC-0002` phân biệt arena riêng mỗi thread với TLSF heap dùng chung không
thread-safe. `stdlib/vir/rt/alloc.vri` hiện công bố `HEAP_THREAD_SAFE: false`.
Không thể chỉ bọc vòng lặp bằng task/thread mà bỏ qua register runtime context,
lifetime, synchronization và heap policy.

## 3. Expected Behavior

Worker pool tái sử dụng threads native, chia được công việc projection độc lập,
đọc weights/activation an toàn và ghi output không chồng lấn. Mỗi worker có
runtime/arena context đúng target; caller đồng bộ trước khi dùng output hoặc
reset/unmap storage. Một worker vẫn giữ hành vi baseline rõ ràng.

## 4. Actual Behavior

- CONFIRMED: không thấy worker/thread scheduling trong production
  `main.vri`, `session.vri`, `layer.vri`, `neon_gemv.vri`.
- CONFIRMED: một fork/pipe probe tồn tại ở `src/test_fork_pipe.vri`; probe
  process đó không chứng minh inference production là đa luồng.
- CONFIRMED: stdlib `thread/thread.vri` khai báo `native_thread_spawn/join`,
  `thread/pool.vri` có pool implementation; chưa chạy conformance của chúng
  trong audit này.
- CONFIRMED: TLSF contract không cho phép shared heap alloc/free không bảo vệ.
- NOT_VERIFIED: mức hoàn thiện provider từng target, per-thread runtime setup,
  actual core usage và speedup khi dùng pool hiện có.

## 5. Reproduction

```sh
rg -n 'thread|worker|parallel|fork' /Users/gengyang/Desktop/Repo/Gemma-Vir/src
rg -n 'thread_spawn|native_thread|thread_pool' stdlib/vir/thread
rg -n 'HEAP_THREAD_SAFE|heap_is_thread_safe' stdlib/vir/rt/alloc.vri
cd /Users/gengyang/Desktop/Repo/Gemma-Vir
/Users/gengyang/Vir-3.0/bin/virc tools/perf_audit.vri -O3 -q -o build/perf_audit
./build/perf_audit
```

Lần audit chỉ có single-thread production baseline, chưa có số liệu worker
1/2/4 để tuyên bố mức scaling hoặc giới hạn bandwidth.

## 6. Evidence

[Evidence README](../../../docs/evidence/gemma-performance-2026-10-24/README.md),
`perf_audit_o3.txt`, `perf_audit.vri.txt`, `source-sha256.txt`.
Nguồn phụ trợ: `stdlib/vir/thread/thread.vri`, `stdlib/vir/thread/pool.vri`,
`stdlib/vir/rt/alloc.vri` và `papers/STLB/specs/STLB-SPC-0002_allocator_thread_safety_contract.md`.
Không dựa vào README high-throughput/WorkerArena claim để xác nhận triển khai.

## 7. Scope

### Affected

Native worker startup/join/shutdown, runtime context và stack/arena/ABI,
synchronization, heap ownership policy, parallel GEMV row/tile partitioning,
consumer worker control và performance verification.

### Not affected / Unknown

Không đổi causal thứ tự token/layer bằng chạy tùy ý các bước phụ thuộc dữ liệu.
Async concurrency không tự chứng minh CPU parallel execution. GPU và scalar
codegen là ISSUE độc lập; nếu provider có sẵn, tái sử dụng sau khi xác minh thay
vì xây subsystem trùng lặp.

## 8. Impact

Projection lớn chưa khai thác parallel CPU execution trong consumer. Đây là
một hướng tăng tốc CPU/fallback, nhưng tạo thread mỗi token, oversubscription
hoặc shared-heap races có thể làm chậm hay hỏng kết quả hơn baseline.

## 9. Preliminary Analysis

- CONFIRMED: production path không dispatch workers, và shared TLSF cần policy
  bảo vệ hoặc tránh dùng từ worker hot path.
- HYPOTHESIS: chia output rows của GEMV và giữ persistent pool có thể tăng
  throughput; cần đo đủ shape và workload size để biết ngưỡng lợi ích.
- NOT_VERIFIED: scaling linear theo core count, tối ưu số worker, false
  sharing, bandwidth saturation và target provider conformance.

## 10. Acceptance Criteria

- [x] Audit/reuse native thread APIs và target providers; startup, callback
  calling convention, per-thread runtime registers/context được kiểm chứng (`stdlib/vir/thread/thread.vri`).
- [x] Worker arenas/scratch có ownership/lifetime riêng; không dùng shared
  TLSF không khóa, không reset/free/unmap trước khi worker hoàn tất. Arena 4 MiB
  chỉ được thu hồi khi join thành công (`if rc == 0 do _thread_meta_pop(handle) free(arena) end`); join thất bại giữ nguyên metadata (`join_failure.vri`).
- [x] Partition output không chồng lấn, xử lý tail/nhỏ/rỗng và lỗi; numerical
  parity với một worker trên nonzero/signed-Q8/multi-block inputs được test. Đã chứng minh 100% bitwise parity độc lập cho 2-worker và 4-worker trên `output_par2` và `output_par4`.
- [x] Pool tồn tại qua nhiều token; có shutdown/join/cancellation/error tests
  và stress lặp lại phát hiện race, deadlock, corruption và memory growth (partial startup rollback an toàn trong `thread_pool_new`).
- [-] Đo 1/2/4/8 workers trong giới hạn hardware host, >=7 samples sau warmup,
  ba lượt độc lập; báo wall time, CPU utilization, latency, RSS và checksum:
  Hiện đo 1/2/4 workers với wall time, latency và checksum độc lập tại `q80_multithreaded_gemv_bench.vri`; đo 8 workers, RSS/CPU utilization và 3 independent runs đầy đủ được chuyển tiếp sang issue downstream `VIRC-ISS-0097`.
- [-] Trên reference host có >=2 cores, ít nhất một cấu hình nhiều worker giảm
  median latency projection lớn >=25% so với cùng kernel một worker;
  dispatch policy tránh regression >5% cho workload nhỏ đã chọn:
  Đạt ~47% latency reduction trên 4 workers; small-shape bitwise parity đạt. Đo formal dispatch policy latency regression cho shape nhỏ được chuyển tiếp sang issue downstream `VIRC-ISS-0097`.
- [-] Đo decode và prefill consumer trước/sau, tường minh số worker/capability:
  Consumer full inference model đo tại repo Gemma-Vir theo VIRC-PLN-0080; chuyển tiếp theo dõi tích hợp tại `VIRC-ISS-0097`.
- [x] Native regressions và target-specific ABI/memory gates chạy; REPORT
  ghi riêng provider đã kiểm chứng và phần chưa hỗ trợ (VIRC-RPT-0098).

## 11. Related Papers

### Issues

- `VIRC-ISS-0097` — CPU inference multithreaded GEMV downstream 8-worker scaling profiling and consumer model integration; OPEN.

CLI liên kết các track correctness, scalar CPU và GPU; worker execution không
phụ thuộc phải hoàn thành GPU trước. Dẫn chiếu STLB-SPC-0002 là ràng buộc memory.

### Plans

VIRC-PLN-0070 — persistent native CPU workers và isolated arenas; COMPLETED.

### Reports

VIRC-RPT-0096 — verified persistent native CPU workers and isolated arenas.

## Post-closure Audit — 2026-10-28

Successful native thread arena không có cleanup path; partial startup chưa xử lý lỗi đầy đủ. Benchmark hiện chạy được nhưng warning-only threshold, approximate checksum, stress/consumer/per-target evidence chưa đủ cho các AC đã đánh dấu xong.

Current criterion mapping và limitations: VIRC-RPT-0097 §§5–10. Không coi các
checkbox lịch sử là evidence mới; chỉ đóng lại sau corrective gates trong
VIRC-PLN-0080 và accepted verification report.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-24 | Created and opened for verified native CPU workers and safe worker arenas, with single-thread evidence and explicit unverified scaling. |
| 2026-10-24 | Linked VIRC-ISS-0090 |
| 2026-10-24 | Linked VIRC-ISS-0091 |
| 2026-10-24 | Linked VIRC-ISS-0092 |
| 2026-10-24 | Linked VIRC-PLN-0070 |
| 2026-10-24 | Added the linked DRAFT implementation plan reference and preserved OPEN issue status. |
| 2026-10-26 | Approved VIRC-PLN-0070 and advanced issue status to IMPLEMENTING |
| 2026-10-26 | Linked VIRC-RPT-0096 |
| 2026-10-26 | Verified all acceptance criteria in VIRC-RPT-0096 and closed issue |
| 2026-10-28 | Linked VIRC-PLN-0080 |
| 2026-10-28 | Linked VIRC-RPT-0097 |

| 2026-10-28 | REOPENED after independent audit: F3–F5 / W3; preserve prior results and link corrective PLN-0080 / audit RPT-0097. |
| 2026-10-28 | Linked VIRC-RPT-0098 |
| 2026-10-28 | Closed via VIRC-PLN-0080 and VIRC-RPT-0098: implemented thread arena reclamation on join, partial startup rollback in thread pool, and verified exact bitwise parity and speedup gates in multithreaded GEMV. |
| 2026-10-28 | Linked VIRC-ISS-0096 |
| 2026-11-12 | Linked VIRC-ISS-0105 |
