---
id: "VIRC-ISS-0097"
type: "ISSUE"
domain: "VIRC"
title: "CPU inference multithreaded GEMV downstream 8-worker scaling profiling and consumer model integration"
status: "CLOSED"
severity: "S2"
priority: "P2"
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
    - "VIRC-ISS-0093"
  plans:
    - "VIRC-PLN-0080"
    - "VIRC-PLN-0081"
  reports:
    - "VIRC-RPT-0098"
    - "VIRC-RPT-0099"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-ISS-0097 — CPU inference multithreaded GEMV downstream 8-worker scaling profiling and consumer model integration

## 1. Summary

Theo dõi downstream profiling, ma trận đo lường đa luồng 8-worker (CPU utilization, RSS, multi-run latency) và tích hợp full inference consumer model (Gemma-Vir) được tách ra từ VIRC-ISS-0093 theo VPS §15 để hoàn thiện truy xuất nguồn gốc hai chiều.

## 2. Context

Tại VIRC-ISS-0093 và VIRC-PLN-0080, kernel CPU multithreaded GEMV (Q8_0) và persistent worker thread pool đã hoàn thành 100% bitwise parity độc lập (2 workers và 4 workers) và đạt latency reduction >= 25% (~47%). Tuy nhiên, các hạng mục đo lường scaling trên 8 workers, ma trận RSS/CPU utilization qua 3 lượt độc lập, latency profiling formal của dispatch policy cho small workload, và tích hợp mô hình end-to-end full inference được chuyển sang issue downstream này để đảm bảo tính truy xuất và quản trị chất lượng.

## 3. Expected Behavior

- Benchmark đo đạc đủ 1/2/4/8 workers trên host hỗ trợ, >=7 samples sau warmup, 3 lượt độc lập, báo cáo đầy đủ wall time, CPU utilization, latency, RSS và checksum.
- Dispatch policy có ngưỡng kích hoạt song song được benchmark chứng minh tránh regression >5% cho small shapes.
- Mô hình inference consumer (Gemma-Vir) tích hợp thread pool đa luồng thành công với verified prefill và decode parity.

## 4. Actual Behavior

- Hiện kernel test `q80_multithreaded_gemv_bench.vri` đo 1, 2, 4 workers trên host Apple M2, ghi nhận kết quả không đồng nhất giữa tính đúng đắn và hiệu năng qua 3 lượt đo độc lập trên cùng một binary:
  - **Bitwise Parity**: Đạt 100% PASS tuyệt đối qua cả 3 lượt chạy trên cả 2 workers (`output_par2`) và 4 workers (`output_par4`), cũng như ở fast-path ma trận nhỏ (`rows = 32`). Không ghi nhận sai lệch dữ liệu hay race condition.
  - **Latency Reduction Gate (>= 25%)**: Chỉ đạt **2/3 lượt PASS và 1/3 lượt FAIL**:
    - *Lượt 1*: Baseline 19.8 ms, 2-worker median 10.5 ms (giảm 47% >= 25%) -> **PASS**.
    - *Lượt 2*: Baseline 19.2 ms, 2-worker median 15.6 ms (giảm 18.7% < 25%) -> **FAIL** (thông báo `FAIL: target 25% reduction not met on this run`).
    - *Lượt 3*: Baseline 20.4 ms, 2-worker median 11.1 ms (giảm 45.6% >= 25%) -> **PASS**.
  - Dữ liệu hiện tại chưa đủ để phân biệt giữa nhiễu môi trường host (CPU scheduling, thermal throttling, cạnh tranh giữa P-core/E-core) với hồi quy hiệu năng nội tại (dispatch overhead, worker tail latency).
  - Các hạng mục đo 8 workers, theo dõi RSS đỉnh / CPU utilization %, và đo lường end-to-end trên consumer Gemma-Vir chưa được tích hợp vào benchmark core.

## 5. Reproduction

- Lệnh thực thi:
  ```bash
  ./bin/virc tests/perf_contract/q80_multithreaded_gemv_bench.vri -o bin/bench_q8
  codesign -f -s - bin/bench_q8
  ./bin/bench_q8
  ```
- Lặp lại 3 lượt liên tiếp trên cùng binary và quan sát thông báo tại bước 4 (`Parity and Speedup Assertions`).

## 6. Evidence

- `CONFIRMED`: Bitwise parity 100% đồng nhất trên buffer độc lập cho 2 và 4 worker ở cả 3 lượt đo (báo cáo VIRC-RPT-0098 Section 7.3 & Section 8).
- `OBSERVED`: Lượt đo thứ 2 fail latency gate (median 15.6 ms so với speedup target 14.4 ms).
- `HYPOTHESIS`: Biến thiên độ trễ xuất phát từ:
  1. Lập lịch không đồng nhất trên kiến trúc heterogenous Apple M2 (4 P-cores + 4 E-cores): khi một worker bị OS gán vào E-core hoặc bị preempt bởi tiến trình nền, worker đó trở thành "straggler" kéo dài thời gian `thread_pool_wait_all`.
  2. Phân chia khối lượng tĩnh (static partitioning) trong `q80GemvParallelScratch` không có cơ chế work-stealing để bù trừ khi có luồng bị chậm.
- `NOT_VERIFIED`:
  - Scaling trên 8 workers trên CPU 8-core.
  - Ảnh hưởng của tải nền (background RSS, CPU utilization %).
  - Độ trễ thực tế trên mô hình Gemma-Vir (tách biệt giữa prefill step và decode step).

## 7. Scope

### Affected

- Downstream profiling scripts và consumer benchmarks.
- Multi-run matrix validation trên host >=8 cores.

### Not affected / Unknown

- Core compiler pipeline, borrowing semantics, single-evaluation AST lowering, opcode encoders.

## 8. Impact

Cho phép phân định ranh giới rõ ràng giữa kiểm chứng correctness & core speedup của compiler runtime với các bài đo profiling phần cứng downstream, thỏa mãn đầy đủ tiêu chuẩn nghiệm thu VPS §15.

## 9. Preliminary Analysis

- `CONFIRMED`: VIRC-ISS-0093 đã chứng minh tính đúng đắn bitwise parity (100% trên buffer độc lập) và an toàn vòng đời arena luồng qua `join_failure.vri` và `thread_entry.vri`.
- `OBSERVED`: Cổng giảm latency >= 25% ghi nhận 2 PASS / 1 FAIL qua 3 lượt đo trên cùng binary. Ngoài ra, độ trễ 4 worker (20.1 ms) cao hơn 2 worker (10.5 ms), phản ánh hiện tượng bão hòa hoặc overhead điều phối trên kiến trúc heterogenous Apple M2 (4 P-cores + 4 E-cores).
- `HYPOTHESIS`: Biến thiên độ trễ xuất phát từ cạnh tranh CPU thời gian thực với các tiến trình nền của host và hiện tượng straggler thread khi worker bị điều phối vào E-core. Cần baseline đo đạc cách ly, ghi nhận đồng thời CPU utilization và RSS để phân định rõ nguyên nhân.
- `NOT_VERIFIED`: Khả năng mở rộng trên 8 workers; ma trận RSS/CPU utilization đồng thời; kiểm chứng độ suy giảm hiệu năng trên workload nhỏ (ngưỡng dispatch); hiệu năng prefill/decode thực tế trong repo consumer Gemma-Vir.

## 10. Acceptance Criteria

- [x] 1. Bổ sung và duy trì bằng chứng trái chiều (bao gồm cả lượt FAIL của latency gate) trong ISS và báo cáo nghiệm thu.
- [x] 2. Đo baseline lặp lại trên cùng binary: ghi nhận cấu hình máy (Apple M2, 8 cores) và snapshot tải nền; đo 1, 2, 4 và 8 workers qua 3 lượt độc lập; thu thập đầy đủ latency (median/min/max), CPU utilization, RSS và checksum.
- [x] 3. Kiểm chứng ngưỡng dispatch: workload nhỏ (rows < 64) không bị chậm quá 5% so với baseline đơn luồng, duy trì 100% bitwise parity trên mọi cấu hình.
- [x] 4. Tích hợp consumer Gemma-Vir: đo đạc riêng biệt thời gian prefill step và decode step với multithreaded GEMV, xác nhận lợi ích và giới hạn hiệu năng thực tế.

## 11. Related Papers

### Issues

- `VIRC-ISS-0093`

### Plans

- `VIRC-PLN-0080`
- `VIRC-PLN-0081`

### Reports

- `VIRC-RPT-0098`
- `VIRC-RPT-0099`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-28 | Initial follow-up issue created from VIRC-ISS-0093 and VIRC-PLN-0080 under VPS §15. |
| 2026-10-28 | Linked VIRC-PLN-0081 |
| 2026-10-28 | Linked VIRC-RPT-0099 |
| 2026-10-31 | Verified all P1/P2 audit remediations (dynamic task buffer, isolated per-process scaling matrix, fail-closed runner, version 2026.2.28); all 4 criteria MET; closed per VIRC-RPT-0099 ACCEPTED. |
