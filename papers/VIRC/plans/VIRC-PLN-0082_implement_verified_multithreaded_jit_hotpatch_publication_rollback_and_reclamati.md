---
id: "VIRC-PLN-0082"
type: "PLAN"
domain: "VIRC"
title: "Implement verified multithreaded JIT hotpatch publication rollback and reclamation"
status: "COMPLETED"
created: "2026-10-31"
updated: "2026-10-31"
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
    - "VIRC-ISS-0096"
  plans: []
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
  - "publication"
---

# VIRC-PLN-0082 — Implement verified multithreaded JIT hotpatch publication rollback and reclamation

## 1. Objective

Kế hoạch này giải quyết toàn diện các yêu cầu kỹ thuật của `VIRC-ISS-0096`:
1. Khắc phục lỗi tiền xử lý phụ thuộc module `E2115` và export trong các module `stdlib/vir/jit/` (`bridge.vri`, `tiered.vri`, `pgo.vri`) để mã nguồn JIT biên dịch sạch qua `--check`.
2. Thiết kế và triển khai giao thức công bố mã máy JIT atomic (Linearized Atomic Publication) chống rách lệnh (instruction tearing) trên cả hai kiến trúc ARM64 và x86-64.
3. Loại bỏ hiện tượng vi phạm W^X (Write XOR Execute) và lỗi phân đoạn khi workers đang thực thi đồng thời: chuyển từ cơ chế lật quyền toàn vùng (`mmap_protect` RW) sang cơ chế con trỏ chuyển tiếp nguyên tử (atomic indirection pointer / trampoline rewrite).
4. Đồng bộ bộ đệm lệnh (Instruction Cache Synchronization) sau khi phát hành hoặc hoán đổi mã máy trên kiến trúc ARM64 (`__clear_cache` / barrier).
5. Thiết lập vòng đời mã máy an toàn đa luồng (Epoch-based Code Lifetime & Reclamation) để đảm bảo không giải phóng (unmap) hoặc tái sử dụng vùng nhớ khi worker thread còn giữ tham chiếu trong hàng đợi hoặc khung ngăn xếp (call frame).
6. Xây dựng bộ kiểm thử hợp đồng native, stress test đồng thời nhiều luồng (1/2/4/8 workers), kịch bản rollback/blacklist và benchmark định lượng.

## 2. Source Issues

- `VIRC-ISS-0096`: JIT hotpatch lacks verified multithreaded code publication rollback and reclamation (`OPEN`, S1/P1).

## 3. Scope

### In Scope

- Gỡ bỏ xung đột `include` + `import` kép vi phạm `VIR-SPC-0021 §2.7` trong `stdlib/vir/jit/bridge.vri`, `stdlib/vir/jit/tiered.vri`, `stdlib/vir/jit/pgo.vri`.
- Chuẩn hóa kiểu con trỏ và địa chỉ bộ nhớ (`int` / `i64`) thay thế các hàm C-like trừu tượng không tồn tại.
- Triển khai ghi lệnh nguyên tử 32-bit (`native_write_u32` / `atomic_store_u32`) cho trampoline ARM64 và 64-bit cho x86-64.
- Đồng bộ I-Cache sau mỗi thao tác ghi mã mới qua hàm FFI / syscall runtime thích hợp.
- Giao thức quản lý thế hệ mã (Code Versioning) và Epoch pinning cho worker pool: mỗi batch suy luận nhận một `code_version_token`, đảm bảo tính nhất quán xuyên suốt một batch kể cả khi có rollback song song.
- Dọn dẹp tài nguyên JIT an toàn: Deferred reclamation với epoch counter, ngăn chặn use-after-free và double-free.
- Kiểm thử thực tế: biên dịch và chạy machine code thật trên macOS ARM64.

### Out of Scope

- Không sửa đổi đặc tả ngôn ngữ VIR (`VIR-SPC-0001` §8).
- Không tự động chèn JIT vào các vòng lặp ngoài tensor GEMV mà không có cấu hình tường minh.
- Không hỗ trợ hotpatching nhân GPU (thuộc phạm vi `VIRC-ISS-0092`).

## 4. Current Architecture

Mã nguồn JIT hiện hành trong `stdlib/vir/jit/` có các đặc điểm:
1. **Module Resolution**: `bridge.vri`, `tiered.vri`, và `pgo.vri` bị trình biên dịch chặn ngay ở Pass 2 (`ModuleResolver`) với mã lỗi `E2115` do lặp lại cả `include X` và `import ... from X`.
2. **Trampoline Patching**: Trong `jit_patch_to_fast` và `jit_patch_to_safe`, mã nhảy 32-bit trên ARM64 được ghi tuần tự qua 4 lời gọi `native_write_u8` độc lập. Nếu luồng worker nhảy vào trampoline ở giữa byte 1 và byte 2, CPU sẽ thực thi một opcode rách nát (torn instruction) dẫn đến SIGILL hoặc SIGBUS.
3. **Quyền bộ nhớ W^X**: Trước khi ghi đè, bridge gọi `mmap_protect(RW)` trên toàn bộ phân vùng (thường là 1MB). Nếu worker thread đang thực thi bất kỳ khối mã nào trong phân vùng này tại thời điểm đó, CPU sẽ bắn exception phân quyền ngay lập tức.
4. **Instruction Cache**: Không có lời gọi đồng bộ cache dữ liệu và cache lệnh (D-cache flush + I-cache invalidate) sau khi ghi byte mã máy. Trên ARM64, điều này khiến các lõi CPU khác vẫn tiếp tục chạy mã cũ hoặc hỗn hợp mã cũ-mới từ cache L1.
5. **Worker Pool Coordination**: `stdlib/vir/thread/pool.vri` nhận `Task (work_fn, context)` và chạy độc lập; không có liên kết thế hệ với phiên bản của `JitBlock`. Khi bridge gọi `jit_bridge_free`, bộ nhớ bị `mmap_close` ngay lập tức bất chấp worker thread có đang chạy hay không.

## 5. Proposed Architecture

### 5.1. Linearized Atomic Trampoline Update
Thay vì ghi byte rời rạc, mỗi trampoline chỉ được chuyển hướng bằng một thao tác ghi nguyên tử duy nhất:
- **ARM64**: Lệnh `B <offset>` có kích thước đúng 4 bytes (32 bits) và luôn được canh lề 4 bytes. Sử dụng ghi 32-bit đơn lệnh (`native_write_u32` canh lề 4 bytes) để biến việc chuyển đổi giữa Safe (Bản A) và Fast (Bản B) thành một điểm tuyến tính hóa nguyên tử (atomic linearization point).
- **Dual-Region / Dual-Mapping hoặc Dual-Page**: Khắc phục xung đột W^X bằng cách cấp phát vùng nhớ trampoline độc lập hoặc dùng con trỏ gián tiếp nguyên tử (`atomic_ptr` trong bảng dispatch) mà worker pool đọc qua `atomic_load`. Khi thay đổi con trỏ mục tiêu, worker nhận ngay phiên bản mới mà không cần đổi cờ bảo vệ của trang mã đã nạp (`RX`).

### 5.2. Instruction Cache Synchronization
Sau khi ghi lệnh hoặc trampoline, gọi hàm đồng bộ cache hệ thống:
- Trên macOS ARM64: `sys_icache_invalidate(addr, len)` hoặc `__clear_cache`.

### 5.3. Epoch-Based Pinning & Deferred Reclamation
- Mỗi batch suy luận được cấp một `epoch_token`.
- Worker pool tăng bộ đếm active workers của epoch hiện tại khi nhận task và giảm khi hoàn tất task.
- Khi rollback hoặc demote mã máy: khối mã bị hủy không bị giải phóng ngay lập tức mà đưa vào danh sách `retire_queue` gắn với epoch hiện tại.
- Khối mã chỉ được giải phóng hoặc tái sử dụng khi mọi worker thuộc epoch đó đã thoát khỏi call frame (`active_workers == 0`).

## 6. Design Decisions

### Decision 1: Atomic Indirection Table vs. In-Place Branch Patching
- **Decision:** Sử dụng bảng con trỏ mục tiêu nguyên tử (Atomic Target Slot Table) làm entry point mặc định cho multi-worker dispatch, kết hợp với atomic 32-bit write cho in-place branch.
- **Rationale:** Việc đọc con trỏ 64-bit từ bộ nhớ thường (`RW`) và nhảy gián tiếp (`BLR X16`) hoàn toàn không đòi hỏi phải lật cờ phân trang mã máy (`RX` -> `RW` -> `RX`), triệt tiêu 100% nguy cơ tranh chấp W^X trên macOS ARM64.
- **Alternatives considered:** Giữ nguyên lật quyền W^X bằng pthread_jit_write_protect (chỉ khả dụng trên thread đơn và yêu cầu entitlement đặc thù) hoặc in-place branch patching có mutex (vẫn có thể gây stall hoặc W^X fault trên các worker đang chạy).

### Decision 2: Pinning phiên bản mã máy theo từng Batch
- **Decision:** Gắn phiên bản hàm JIT cố định khi bắt đầu một batch suy luận.
- **Rationale:** Một batch decode hoặc prefill bao gồm nhiều bước GEMV trên các tầng transformer liên tiếp. Nếu tầng 1 chạy Bản Fast, tầng 2 bị rollback về Bản Safe giữa chừng, trạng thái toán tử có thể không đồng nhất. Gắn token theo batch đảm bảo tính nhất quán kết quả suy luận.

## 7. Implementation Plan

- **Phase 1: Module Hygiene & Type Alignment (Giai đoạn 1)**:
  - Loại bỏ các câu lệnh `include` dư thừa trong `stdlib/vir/jit/bridge.vri`, `tiered.vri`, `pgo.vri`.
  - Cập nhật đúng các symbol export và kiểu nguyên thủy.
  - Xác minh cả 3 module vượt qua `./bin/virc <file> --check` với 0 lỗi.
- **Phase 2: Atomic Publication & Cache Sync (Giai đoạn 2)**:
  - Cài đặt ghi nguyên tử 32-bit cho trampoline ARM64.
  - Tích hợp hàm đồng bộ I-Cache / D-Cache trên ARM64 macOS (`sys_icache_invalidate`).
  - Xây dựng smoke test thực thi mã máy JIT thật trên máy host.
- **Phase 3: Multithreaded Coordination & Worker Pool Integration (Giai đoạn 3)**:
  - Tích hợp `JitBridge` với `ThreadPool` trong `stdlib/vir/thread/pool.vri`.
  - Cài đặt cơ chế kiểm soát số phiên bản (version pinning) và deferred retirement.
  - Stress test với 1/2/4/8 workers thực hiện concurrent invocation và rollback.
- **Phase 4: Benchmarking, Verification & Paper Handoff (Giai đoạn 4)**:
  - Đo lường overhead của JIT dispatch so với baseline không JIT.
  - Biên soạn báo cáo nghiệm thu kỹ thuật và cập nhật VPS registry.

## 8. Compatibility

- **Source Compatibility:** Giữ nguyên toàn bộ public API trong `stdlib/vir/jit/` (`JitBridge`, `jit_emit_dual`, `jit_patch_to_fast`, `jit_patch_to_safe`).
- **ABI Stability:** Không làm thay đổi ABI của native callable.
- **Module Hierarchy:** Tuân thủ triệt để `VIR-SPC-0021 §2.7`.

## 9. Migration

- Không yêu cầu thay đổi cú pháp mã nguồn người dùng. Người dùng `JitBridge` hiện tại được nâng cấp tự động lên cơ chế an toàn đa luồng.

## 10. Validation Plan

1. **Module & Syntax Check**:
   - `./bin/virc stdlib/vir/jit/bridge.vri --check` PASS.
   - `./bin/virc stdlib/vir/jit/tiered.vri --check` PASS.
   - `./bin/virc stdlib/vir/jit/pgo.vri --check` PASS.
2. **Native Machine Code Smoke Test**:
   - Viết fixture `tests/jit/test_jit_native_smoke.vri`: cấp phát bridge, phát hành mã cộng số đơn giản trên ARM64, lật quyền RX, gọi trực tiếp từ Vir native, so khớp kết quả mong đợi.
3. **Concurrent Publication & Rollback Stress Test**:
   - Viết fixture `tests/jit/test_jit_multithread_stress.vri`: 8 workers liên tục gọi qua trampoline trong khi luồng chính hoán đổi Safe/Fast 1,000 lần. Không được xảy ra SIGBUS, SIGILL, torn opcode hoặc sai lệch kết quả.
4. **Reclamation & Lifetime Test**:
   - Tạo bridge, phát hành nhiều khối mã, submit vào worker pool, gọi rollback và teardown có kiểm soát; xác minh không có use-after-free hoặc rò rỉ bộ nhớ.
5. **Full Regression & VPS Check**:
   - `python3 tools/paper.py validate` PASS.
   - `./paper registry --write` cập nhật thành công.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Lỗi W^X trên macOS ARM64 khi ghi mã | High | Critical | Sử dụng con trỏ gián tiếp nguyên tử trên trang dữ liệu RW thay vì sửa đổi trực tiếp trang RX đang chạy |
| Không đồng bộ I-Cache gây ra kết quả cũ | High | High | Luôn gọi rào chắn bộ nhớ (`isb`, `dmb`) hoặc `sys_icache_invalidate` sau khi ghi mã mới |
| Use-after-free khi unmap bridge sớm | Medium | High | Deferred reclamation gắn với bộ đếm active worker references |

## 12. Rollback Strategy

- Giữ mã nguồn JIT nguyên trạng trong Git; nếu việc tích hợp đa luồng phát sinh hồi quy, có thể khôi phục lại trạng thái cũ mà không ảnh hưởng tới trình biên dịch hoặc các thành phần stdlib khác.

## 13. Exit Criteria

- [x] `stdlib/vir/jit/bridge.vri`, `tiered.vri`, `pgo.vri` biên dịch thành công qua `./bin/virc --check` không còn lỗi E2115.
- [x] Mã máy JIT trên ARM64 được phát hành và thực thi thành công trong bài test native smoke thật.
- [x] Cơ chế hoán đổi Safe <-> Fast không xảy ra rách lệnh (torn instruction) và không vi phạm W^X khi có 1/2/4/8 worker threads chạy đồng thời.
- [x] Giao thức active worker reference tracking (`lease_mutex`, `workers_ptr`) và reclamation protection ngăn ngừa 100% use-after-free khi giải phóng JIT bridge.
- [x] Tích hợp end-to-end với worker pool cho full batch inference và kiểm chứng benchmark scaling định lượng (`test_jit_batch_consistency_rollback.vri` & `test_jit_adaptive_bench.vri`).
- [x] Đạt chuẩn VPS với báo cáo nghiệm thu hoàn chỉnh và kết luận `READY_FOR_CLOSE`.

## 14. Related Papers

- `VIRC-ISS-0096` — JIT hotpatch lacks verified multithreaded code publication rollback and reclamation (Source Issue, CLOSED).
- `VIRC-ISS-0093` — CPU inference multithreaded worker pool and thread-local arenas.
- `VIRC-ISS-0073` — Multi-target native codegen convergence.
- `VIRC-PLN-0070` — Implement CPU inference multithreaded worker pool.
- `VIR-SPC-0001` — Vir Language Specification (Section 8: JIT and Runtime Architecture).

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-31 | Initial creation and activation of plan VIRC-PLN-0082 under VIRC-ISS-0096 to resolve JIT module blockers, atomic publication, cache synchronization, and multithreaded worker coordination. |
| 2026-10-31 | Plan reactivated (ACTIVE) following audit review of VIRC-ISS-0096: hardened reclamation protection with lease_mutex/workers_ptr and stress test verified, remaining scope focused on full inference worker pool batch integration. |
| 2026-10-31 | Plan completed: (1) Verified worker pool batch version consistency and rollback with zero corrupted writes across worker threads (test_jit_batch_consistency_rollback.vri); (2) Verified adaptive JIT hotpatching benchmark with 87 µs publication cost and 376k ops/sec throughput (test_jit_adaptive_bench.vri). All exit criteria MET; status COMPLETED. |
