---
id: "VIRC-PLN-0081"
type: "PLAN"
domain: "VIRC"
title: "Downstream multithreaded GEMV scaling profiling dispatch thresholds and Gemma-Vir integration"
status: "COMPLETED"
created: "2026-10-28"
updated: "2026-10-31"
owners:
  - "compiler"
  - "stdlib"
components:
  - "native-thread-runtime"
  - "worker-pool"
  - "q8-0"
  - "gemv"
related:
  issues:
    - "VIRC-ISS-0097"
  plans: []
  reports:
    - "VIRC-RPT-0099"
supersedes: null
superseded_by: null
tags:
  - "gemv"
  - "multithreading"
  - "q8-0"
  - "gemma-vir"
  - "scaling"
---

# VIRC-PLN-0081 — Downstream multithreaded GEMV scaling profiling dispatch thresholds and Gemma-Vir integration

## 1. Objective

Giải quyết toàn diện các yêu cầu nghiệm thu của `VIRC-ISS-0097`: phân định nguyên nhân gây biến thiên độ trễ (nhiễu host Apple M2 vs hồi quy hiệu năng nội tại), đo lường ma trận scaling đầy đủ 1/2/4/8 workers với CPU utilization và RSS, kiểm chứng ngưỡng dispatch policy để đảm bảo không suy giảm hiệu năng >5% trên ma trận nhỏ, và tích hợp kiểm chứng thực tế bước prefill/decode trên mô hình consumer Gemma-Vir.

## 2. Source Issues

- `VIRC-ISS-0097`: CPU inference multithreaded GEMV downstream 8-worker scaling profiling and consumer model integration.

## 3. Scope

### In Scope

- Ghi nhận đầy đủ bằng chứng trái chiều (bao gồm các lượt FAIL của latency gate) trong ISS-0097, Plan và Report.
- Nâng cấp benchmark suite / harness để đo 1, 2, 4, 8 workers trên CPU 8-core (Apple M2: 4 P-core + 4 E-core) với output buffer độc lập cho từng cấu hình luồng.
- Đo 3 lượt chạy độc lập trên cùng một binary đã biên dịch, ghi nhận cấu hình phần cứng, tải nền, Wall-clock latency (median, min, max), CPU time (user/sys), RSS đỉnh và checksum bitwise.
- Phân tích và kiểm chứng ngưỡng dispatch policy: kiểm tra các shape nhỏ (rows = 16, 32, 48 < 64) để xác minh overhead không vượt quá 5% so với baseline SIMD đơn luồng, duy trì 100% bitwise parity.
- Tích hợp và đo lường thực tế trên consumer repo Gemma-Vir (`/Users/gengyang/Desktop/Repo/Gemma-Vir`), tách biệt giữa bước prefill và bước decode.

### Out of Scope

- An toàn đa luồng cho JIT code publication / hotpatch (thuộc phạm vi riêng của `VIRC-ISS-0096`).
- Thay đổi định dạng lưu trữ Q8_0 hoặc pipeline hạ cấp AST-to-MIR.
- Đánh giá trên các kiến trúc không phải ARM64 macOS.

## 4. Current Architecture

- `stdlib/vir/math/tensor_q8_0.vri`: `q80GemvParallel` phân chia hàng tĩnh (`rowsPerWorker = rows / numWorkers`) và submit công việc cho `ThreadPool`. Ngưỡng kích hoạt song song hiện tại là `view.rows >= 64` và `numWorkers > 1`; nếu nhỏ hơn, kernel tự động chuyển sang fast-path đơn luồng `q80GemvSimdRows`.
- `stdlib/vir/thread/pool.vri`: `ThreadPool` khởi tạo số worker cố định gắn với các pthread native, sử dụng task queue và condition variable để dispatch.
- `tests/perf_contract/q80_multithreaded_gemv_bench.vri`: Hiện đo baseline (1 worker), 2 workers và 4 workers với ma trận 512x2048, nhưng chưa đo 8 workers, chưa đo CPU/RSS, và kiểm tra độ trễ 2-worker chỉ dựa trên 1 lượt đo đơn lẻ dẫn đến việc bắt gặp kết quả FAIL khi có nhiễu host.

## 5. Proposed Architecture

1. **Benchmarking Harness đa chiều**:
   - Cung cấp runner script hoặc mở rộng benchmark ghi nhận thông tin `sysctl hw.ncpu`, trạng thái CPU, đo đạc thông qua `/usr/bin/time -l` và `getrusage` để lấy `ru_maxrss`, `ru_utime`, `ru_stime`.
   - Bổ sung cấu hình 8-worker với buffer độc lập `output_par8`, xác nhận parity 100% với baseline.
   - Chạy 3 lượt đo liên tiếp trên cùng một binary, giữ nguyên dữ liệu gốc cho từng lượt (kể cả lượt không đạt target speedup).

2. **Kiểm chứng ngưỡng Dispatch**:
   - Khảo sát các kích thước ma trận từ nhỏ đến lớn: rows ∈ {16, 32, 48, 64, 96, 128}.
   - Xác nhận rằng với rows < 64, thời gian thực thi song song qua dispatch policy sai khác không quá 5% so với gọi trực tiếp `q80GemvSimd`.

3. **Tích hợp Consumer Gemma-Vir**:
   - Kết nối với `Desktop/Repo/Gemma-Vir` thông qua symlink stdlib đã có.
   - Đo thời gian bước prefill (nhiều tokens, ma trận kích thước lớn) và decode (1 token, GEMV nhiều tầng) để đánh giá lợi ích song song thực tế.

## 6. Design Decisions

### Decision 1: Giữ nguyên dữ liệu đo thực tế kể cả lượt FAIL
- **Rationale**: Theo VPS §2 và tiêu chuẩn đo lường nghiêm ngặt, biến thiên hiệu năng do OS scheduling (đặc biệt trên chip ARM big.LITTLE / P+E cores) là thuộc tính khách quan của hệ thống, không được loại bỏ để làm đẹp báo cáo.
- **Alternatives**: Chỉ lấy lượt chạy nhanh nhất (bị bác bỏ vì vi phạm tính trung thực khoa học).

### Decision 2: Khảo sát scaling 1/2/4/8 workers trên cùng binary
- **Rationale**: M2 có 8 cores (4P + 4E). Việc so sánh 2 worker (chỉ chạy P-core) vs 4 worker (full P-core) vs 8 worker (P-core + E-core) sẽ làm sáng tỏ nguyên nhân tại sao 4 worker hoặc 8 worker có thể bị suy giảm hiệu năng do E-core chậm hơn P-core.

## 7. Implementation Plan

### Phase 1 — Bổ sung bằng chứng trái chiều vào ISS & Plan
- Bổ sung dữ liệu 2 PASS / 1 FAIL vào `VIRC-ISS-0097`.
- Ban hành `VIRC-PLN-0081`.

### Phase 2 — Mở rộng Benchmark Harness & Đo đạc Scaling 1/2/4/8 workers
- Mở rộng `q80_multithreaded_gemv_bench.vri` hỗ trợ 8-worker với buffer `output_par8`.
- Xây dựng runner đo 3 lượt độc lập, ghi nhận CPU utilization, RSS và Wall-clock latency.

### Phase 3 — Khảo sát và kiểm chứng ngưỡng Dispatch Policy
- Viết test ma trận nhỏ (rows = 16, 32, 48, 64) đo overhead của dispatch policy so với baseline SIMD.
- Xác nhận độ sai khác overhead <= 5% và parity 100%.

### Phase 4 — Đo đạc tích hợp Consumer Gemma-Vir
- Chạy benchmark prefill và decode trên `Desktop/Repo/Gemma-Vir` với các mức worker khác nhau.
- Ghi nhận báo cáo tổng hợp.

## 8. Compatibility

- Hoàn toàn tương thích ngược với API hiện tại của `math.tensor_q8_0` và `thread.pool`.
- Không ảnh hưởng cú pháp hay ABI compiler.

## 9. Migration

Không yêu cầu migration.

## 10. Validation Plan

- 3 lượt đo lặp lại của benchmark 1/2/4/8 workers.
- Gate bitwise parity 100% trên cả 2, 4, 8 workers và small shape.
- Gate dispatch policy overhead <= 5% trên ma trận nhỏ.
- Đo kiểm prefill/decode trên Gemma-Vir.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| E-core gây chậm trễ cho 8-worker pool | Cao | Trung bình | Ghi nhận rõ đặc tính P/E core của Apple M2, kiến nghị cấu hình worker tối ưu (thường là số P-cores) |
| Nhiễu tải nền từ IDE/trình duyệt | Trung bình | Thấp | Ghi nhận snapshot tải máy (`top`/`uptime`) trước mỗi lượt đo |
| Thiếu bộ nhớ khi chạy mô hình Gemma-Vir | Thấp | Trung bình | Kiểm tra dung lượng RAM khả dụng trước khi chạy step inference |

## 12. Rollback Strategy

Các thay đổi chỉ giới hạn trong benchmark harness và kịch bản đo đạc consumer; không làm thay đổi core compiler IR hay lowering. Trong trường hợp benchmark mới có lỗi, rollback về kịch bản baseline trước đó qua Git.

## 13. Exit Criteria

- [x] 1. Bằng chứng trái chiều (bao gồm các lượt FAIL của latency gate) được duy trì trong VIRC-ISS-0097 và verification report.
- [x] 2. Thu thập đầy đủ dữ liệu đo lặp lại 3 lượt cho 1/2/4/8 workers trên Apple M2, bao gồm latency, CPU utilization, RSS và parity.
- [x] 3. Kiểm chứng ngưỡng dispatch policy: ma trận nhỏ không chậm quá 5% so với đơn luồng, duy trì 100% parity.
- [x] 4. Tích hợp Gemma-Vir hoàn tất đo đạc bước prefill và decode.
- [x] 5. Báo cáo nghiệm thu VIRC-RPT được tạo lập, liên kết hai chiều và `./paper validate` exit 0.

## 14. Related Papers

- `VIRC-ISS-0097`: Issue gốc yêu cầu đo scaling và consumer integration.
- `VIRC-PLN-0070`: Kế hoạch ban đầu về native CPU worker pool và inference arenas.
- `VIRC-PLN-0080`: Kế hoạch post-closure audit remediation.
- `VIRC-RPT-0098`: Báo cáo nghiệm thu liên kết trước đó.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-28 | Initial accepted plan for VIRC-ISS-0097 addressing scaling profiling and consumer integration. Status set to IMPLEMENTING. |
| 2026-10-28 | Linked VIRC-RPT-0099 |
| 2026-10-31 | Implementation and verification completed across all 5 exit criteria; plan promoted to COMPLETED. |
