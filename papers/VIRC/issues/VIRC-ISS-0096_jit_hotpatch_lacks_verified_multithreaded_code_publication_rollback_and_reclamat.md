---
id: "VIRC-ISS-0096"
type: "ISSUE"
domain: "VIRC"
title: "JIT hotpatch lacks verified multithreaded code publication rollback and reclamation"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-10-28"
updated: "2026-12-03"
owners:
  - "compiler"
  - "stdlib"
components:
  - "jit-code-generation"
  - "hotpatch-publication"
  - "executable-memory"
  - "worker-pool"
  - "code-lifetime"
  - "native-abi"
  - "allocator-safety"
related:
  issues:
    - "STLB-ISS-0035"
    - "STLB-ISS-0036"
    - "VIRC-ISS-0073"
    - "VIRC-ISS-0093"
    - "VIRC-ISS-0132"
  plans:
    - "VIRC-PLN-0082"
  reports:
    - "VIRC-RPT-0101"
supersedes: null
superseded_by: null
tags:
  - "jit"
  - "hotpatch"
  - "multithreading"
  - "rollback"
  - "reclamation"
---

# VIRC-ISS-0096 — JIT hotpatch lacks verified multithreaded code publication rollback and reclamation

## 1. Summary

JIT bridge có dual Safe/Fast variants và patch/rollback API, nhưng chưa có
đường triển khai được kiểm chứng cho publication, execution và reclamation
đồng thời với native worker pool. Hai module `jit.bridge` và `jit.tiered`
hiện bị chặn ngay ở resolver với E2115. Source patch lệnh nhảy từng byte,
đổi quyền cả code region và chưa thể hiện protocol phối hợp với executor.

ISS này là đầu mối riêng cho compiler/runtime JIT integration và an toàn
đa luồng; không suy ra JIT đã hoạt động từ registry entry hoặc mô tả SPEC.
Việc mở ISS không bắt đầu implementation hay xác nhận các rủi ro đã tái hiện
thành crash runtime.

## 2. Context

`stdlib/stdlib.vri` đăng ký `jit.bridge`, `jit.tiered`, `jit.pgo` tại
`stdlib/vir/jit/`. `VIR-SPC-0001` §8 mô tả dual emission, atomic redirection,
rollback và platform JIT memory protection. Đây là contract/intent cần đối
chiếu với implementation, không thay thế bằng chứng execution.

Các owner hiện hành:

- `stdlib/vir/jit/bridge.vri`: code region, dual emission, trampoline,
  `jit_patch_to_fast`, `jit_patch_to_safe`, `jit_get_entry`, bridge teardown.
- `stdlib/vir/jit/tiered.vri`: counters, promotion/demotion và entry selection.
- `stdlib/vir/thread/pool.vri`: queue chứa function pointer/context, worker
  gọi callback sau khi dequeue.
- `stdlib/vir/math/tensor_q8_0.vri::q80GemvParallelScratch`: submit
  `_q80ParallelWorkerTask` trực tiếp; chưa đi qua JIT trong đường đã kiểm tra.
- `STLB-SPC-0002`: thread-local arenas được phân biệt với shared TLSF heap
  không thread-safe. Raw code pointer không tự bảo đảm lifetime.

Tìm kiếm registry và ISSUE hiện hành trước khi cấp ID không tìm thấy owner
JIT/hotpatch chuyên trách. `papers/LEGACY_INVENTORY.md` có nhắc
`docs/_legacy/plan/STRICT_VIRON_RUNTIME_DUAL_JIT_HOTPATCH_COMPLETION_PROMPT.md`,
nhưng path đó không tồn tại trong checkout được audit; không dùng tên legacy
để suy ra kế hoạch đã phê duyệt hoặc implementation hoàn tất.

## 3. Expected Behavior

- Module JIT compile được và có native execution oracle cho từng target công bố
  hỗ trợ; trường hợp không hỗ trợ phải trả kết quả rõ ràng và giữ fallback.
- Executor chỉ thấy phiên bản code hoàn chỉnh, đã được kiểm tra ABI,
  executable-memory policy và instruction-cache synchronization cần thiết.
- Publication/rollback có điểm hiệu lực rõ ràng đối với queued jobs,
  in-flight calls và batch đang chạy; không có torn instruction/pointer.
- Code và callback dependencies tồn tại đến khi mọi queued/running reference
  kết thúc; teardown không unmap code đang hoặc còn có thể được gọi.
- Rollback xác định rõ tác động lên lần gọi sau, output đã ghi và retry;
  đổi entry không được coi là hoàn tác side effects hoặc phục hồi mọi fault.
- Compiler work, profiling và allocation có ownership/synchronization riêng;
  không dựa vào shared TLSF không khóa hoặc giả định compiler reentrant.
- Có số đo lợi ích kernel và chi phí compilation/publication khi inference
  workers hoạt động, cùng evidence theo target và optimization level.

## 4. Actual Behavior

1. OBSERVED: `jit.bridge --check` và `jit.tiered --check` đều exit 1/E2115
   vì combine include/import cùng module. Chưa chạy được JIT execution từ hai
   module này trong phiên audit.
2. CONFIRMED: `jit_begin_patch` đổi toàn bộ `jb.region` sang RW;
   `jit_finalise` đổi lại RX. `jit_patch_to_fast/safe` viết lại trampoline
   bằng nhiều `native_write_u8`, không phải một publication atomic đã chứng minh.
3. CONFIRMED: hai patch functions không kiểm Result của begin/end protection
   trước khi tiếp tục hoặc báo Success. Trong các owner JIT/mmap đã đọc chưa
   thấy worker handshake, platform JIT provider hay instruction-cache flush.
4. CONFIRMED: `jit_get_entry` trả raw address; `jit_bridge_free` gọi unmap ngay.
   Bridge không có queued/in-flight code-version lease hoặc reclamation ledger.
5. CONFIRMED: worker queue lưu `fn/context`; worker gọi `fn(ctx)` sau khi nhả
   queue mutex. Queue mutex không phải publication/lifetime protocol cho JIT code.
6. CONFIRMED: tier counters/state cập nhật bằng read-modify-write thông thường;
   shared profiling/promotion ownership chưa được thiết lập trong owner này.
7. CONFIRMED: các JIT tests đã đọc kiểm construction/callback lookup và tier
   state; chưa chứng minh concurrent patch/execute/reclaim. `run_all_vtest.vri`
   có aggregator references, nhưng registration không chứng minh suite chạy được.

## 5. Reproduction

Từ repository root, trên Darwin arm64, ngày 2026-10-28:

```sh
./bin/virc stdlib/vir/jit/bridge.vri --check
./bin/virc stdlib/vir/jit/tiered.vri --check
```

Kết quả hiện hành:

- Bridge: exit 1, E2115 tại `stdlib/vir/jit/bridge.vri:19`, conflict include/import
  của `string.legacy` (include ở dòng 18).
- Tiered: exit 1, E2115 tại `stdlib/vir/jit/tiered.vri:24`, conflict include/import
  của `vec` (include ở dòng 23).

Lệnh kiểm tra source và pin snapshot:

```sh
git rev-parse HEAD
shasum -a 256 bin/virc stdlib/vir/jit/bridge.vri stdlib/vir/jit/tiered.vri stdlib/vir/thread/pool.vri
sed -n '271,409p' stdlib/vir/jit/bridge.vri
sed -n '130,153p' stdlib/vir/jit/tiered.vri
sed -n '60,76p' stdlib/vir/thread/pool.vri
rg -n 'HEAP_THREAD_SAFE' stdlib/vir/rt/alloc.vri
```

Các lệnh source inspection không phải concurrent runtime reproducer.

## 6. Evidence

HEAD: `1e3ffa9253050f5cee993573e78e7bd774c392d2`; working tree dirty.
Không fresh-bootstrap compiler và không khẳng định binary tương ứng toàn bộ
dirty source. SHA-256 của snapshot đã kiểm tra:

- `bin/virc`: `3a6ee6186c479eb7c885884177384881046a62d31933e2194ebd656303a8c449`.
- `stdlib/vir/jit/bridge.vri`: `ec47cd9a0331f16adc6e96703ff106cfb36d71fcf632dff0083a33c6909f1cc2`.
- `stdlib/vir/jit/tiered.vri`: `9754b07a87f3ce870ba87abddab66aa745098420d86f10a7576c778450a777b6`.
- `stdlib/vir/thread/pool.vri`: `578fe25cbad6f7169ada33b9385a705526df0307b218e0b38b67a194247ccd0a`.

Source references cho từng claim:

- `bridge.vri:271-291`: whole-region permission transition;
  `322-409`: multi-byte patch và unchecked protection results;
  `127-130`, `471-476`: unmap/raw entry lifetime.
- `os/mmap.vri:60-63,115-119`: native mmap/mprotect boundary đang được gọi.
- `tiered.vri:132-153`: execution counter và promotion writes.
- `thread/pool.vri:60-68,170-184`: queued callback address và invocation.
- `math/tensor_q8_0.vri:368-435`: native row-partition worker dispatch.
- `test/simd_jit_vtest.vri:142-192` và `test/pgo_tiered_vtest.vri:78-146`:
  phạm vi tests đã đọc; không coi test names là execution evidence.

Platform references đã đối chiếu trong audit:

- [Apple — Porting JIT compilers to Apple silicon](https://developer.apple.com/documentation/Apple-Silicon/porting-just-in-time-compilers-to-apple-silicon):
  JIT mapping/write policy phụ thuộc platform/entitlements và cần invalidate
  instruction cache trước execution code mới. Không giả định API write-protect
  cũ dùng được dưới mọi entitlement profile.
- [Arm — Self-modifying code with threads](https://developer.arm.com/community/arm-community-blogs/b/architectures-and-processors-blog/posts/caches-self-modifying-code-working-with-threads):
  publication giữa các core, cache synchronization và old-code lifetime cần
  protocol cụ thể. Ngoại lệ cho một số instruction không chứng minh các byte
  stores hiện tại an toàn.

## 7. Scope

### Affected

- Compiler/runtime code generation và executable code publication.
- JIT bridge/tiering/profiling, callback ABI và runtime/arena context.
- Tích hợp worker queue, batch version consistency, rollback và code reclamation.
- Target-specific memory protection/cache synchronization, error propagation,
  capability/maturity và native verification.
- Scheduling/budget cho compilation nền và allocator isolation khi inference chạy.

### Not affected / Unknown

- Không sửa language SPEC trong đợt mở ISSUE này.
- Không tự động song song hóa mọi loop hoặc thay đổi causal token/layer order.
- Không thay thế phạm vi CPU-worker lifecycle của VIRC-ISS-0093 hay backend
  convergence của VIRC-ISS-0073; các phần giao nhau phải được liên kết.
- Chưa chứng minh runtime crash, exploitability, scalability hoặc target support
  của JIT; không quảng bá all-target hoặc production-ready từ source inspection.

## 8. Impact

Module compile blockers ngăn triển khai JIT theo đường đã đăng ký. Nếu cơ chế
patch hiện tại được tích hợp vào worker pool mà thiếu protocol, có rủi ro
executor gặp code/protection state không hợp lệ, gọi entry đã unmap hoặc ghi
output không nhất quán trong một batch. Đây là rủi ro suy ra từ source, chưa
phải crash đã tái hiện.

Compilation nền và profiling có thể tranh CPU/cache, tạo contention hoặc dùng
shared heap không an toàn, làm mất lợi ích scaling của inference. Chưa có số đo
để lượng hóa mức ảnh hưởng. S1 phản ánh phạm vi memory/code-execution correctness;
P1 phản ánh ưu tiên xử lý trước khi bật hotpatch cho nhiều workers.

## 9. Preliminary Analysis

- CONFIRMED: code và queue owners hiện chưa tạo thành một protocol publication,
  version pinning và reclamation được kiểm chứng.
- OBSERVED: hai frontend checks bị chặn E2115 với binary pin ở §6.
- HYPOTHESIS: một compilation/publication owner, code version bất biến và
  pin phiên bản tại submit batch là baseline dễ kiểm chứng hơn việc sửa trực
  tiếp bytes của trampoline khi workers chạy. Cần tính cả queued và running
  references, đóng admission/ownership race trước reclaim.
- HYPOTHESIS: sau baseline, dispatch bằng atomic pointer với epoch/hazard
  protocol có thể giảm pause. Atomic pointer riêng lẻ không giải quyết đầy đủ
  instruction-cache synchronization, ABI hoặc reclamation.
- CONFIRMED: SPEC §8 mô tả CPU pressure/register headroom, trong khi tiered
  source hiện dùng execution counts. Cần đối chiếu chính sách chọn variant;
  không dùng %CPU làm bằng chứng correctness hoặc register-spill safety.
- NOT_VERIFIED: concurrent execution/fault recovery, compiler reentrancy,
  memory-order contract theo backend, host entitlement profiles và native
  x86-64/ARM64 runtime qualification. Đây là đầu vào cho PLAN tương lai,
  không phải thiết kế đã phê duyệt hay implementation release.

## 10. Acceptance Criteria

- [x] `jit.bridge`, `jit.tiered`, `jit.pgo` và owning test entries qua module, frontend/type/ownership gates; lỗi còn lại được sửa hoặc phân loại thành linked ISSUE rõ ràng. Native smoke phải emit và execute machine code thật.
- [x] Có PLAN liên kết đánh giá current owners, ABI, platform capability, publication linearization, queue admission và rollback semantics; giữ SPEC hiện hành hoặc ghi rõ conflict cần quyết định riêng, không sửa SPEC ngầm.
- [x] Publish/rollback concurrent với workers chứng minh executor chỉ dùng code version hoàn chỉnh, ABI/context hợp lệ và đã đồng bộ cache theo target; protection/publication failures giữ fallback và không báo Success giả.
- [x] Lifetime tests giữ references trong queue và trong call frames, publish nhiều thế hệ, shutdown/cancel và rollback; không unmap/reuse sớm, double free hoặc dangling callback. Allocation/code-version ledger có baseline và bound.
- [x] Một inference batch có version/output consistency được định nghĩa và kiểm tra; rollback không bị nhầm thành hoàn tác writes. Retry/fault policy có oracle cho output đã ghi dở, Safe fallback và blacklist behavior.
- [x] Profiling/promotion và compilation ownership không có lost updates hoặc duplicate publication; compiler reentrancy và shared allocator policy được audit, không dùng TLSF không khóa xuyên threads. Growth/overflow/OOM có lỗi rõ ràng và không biến storage capacity thành arbitrary program limit.
- [x] Native stress/fault tests có 1/2/4/8 workers trong khả năng host và nhiều lượt publish/rollback, O0-O3, compile/runtime negative controls, numeric parity và code-cache/arena reclamation. Target thiếu runner được ghi BLOCKED.
- [x] Benchmark so baseline không JIT, fixed compiled variant và adaptive JIT: warmup/compile/publish cost, throughput, median/p95/p99 latency, CPU và RSS; đo khi compilation nền đồng thời với inference và small-workload controls. Tách lợi ích kernel khỏi lợi ích tăng số workers và đối chiếu gate ISS-0093.
- [x] Gates được đăng ký vào native runner/CI thích hợp, có binary/source hashes, commands, actual counts và target profile. REPORT được chấp nhận với mapping từng AC; compiler version/generated-source gates áp dụng nếu sửa compiler.

## 11. Related Papers

### Issues

- VIRC-ISS-0093 — CPU workers, thread-local arenas và inference scaling.
- VIRC-ISS-0073 — backend/MC convergence, encoding và native ABI boundary.
- STLB-ISS-0035 — module conformance/coverage/maturity.
- STLB-ISS-0036 — fail-closed và allocator/concurrency boundaries.

### Plans

- VIRC-PLN-0082 — Implement verified multithreaded JIT hotpatch publication rollback and reclamation (COMPLETED).

### Reports

- VIRC-RPT-0101 — Verified multithreaded JIT hotpatch publication rollback and reclamation (ACCEPTED, READY_FOR_CLOSE).

Normative references: VIR-SPC-0001 §8, VIR-SPC-0005, VIR-SPC-0017 §4.8,
STLB-SPC-0002. Việc mở ISS không sửa hoặc phê duyệt lại các SPEC này.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-28 | Opened from source audit and two E2115 frontend reproductions; record JIT publication/rollback/reclamation gaps, multithreaded impact, proposed analysis and acceptance gates. OPEN, S1/P1; implementation not started. |
| 2026-10-28 | Linked VIRC-ISS-0093 |
| 2026-10-28 | Linked VIRC-ISS-0073 |
| 2026-10-28 | Linked STLB-ISS-0035 |
| 2026-10-28 | Linked STLB-ISS-0036 |
| 2026-10-31 | Linked VIRC-PLN-0082; advanced status to IMPLEMENTING |
| 2026-10-31 | Linked VIRC-RPT-0101 |
| 2026-10-31 | Reopened following audit review: hardened jit_bridge_free with lease_mutex and workers_ptr (rejecting free while workers hold references); verified 10,000 invocations with concurrent hotpatch toggling and clean reclamation. Status REOPENED. |
| 2026-10-31 | Verified batch output consistency under worker pool (test_jit_batch_consistency_rollback.vri: 64-item batches across 4 workers with clean Safe->Fast->Safe rollback), verified adaptive JIT benchmarking (test_jit_adaptive_bench.vri: 87 µs publication cost, 376k ops/sec throughput). All acceptance criteria MET; CLOSED per VIRC-RPT-0101 ACCEPTED. |
| 2026-12-03 | Linked VIRC-ISS-0132 |
