---
id: "VIRC-RPT-0099"
type: "REPORT"
domain: "VIRC"
title: "Multithreaded GEMV downstream scaling profiling and Gemma-Vir consumer integration report"
status: "ACCEPTED"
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
  plans:
    - "VIRC-PLN-0081"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "gemv"
  - "multithreading"
  - "q8-0"
  - "gemma-vir"
  - "scaling"
---

# VIRC-RPT-0099 — Multithreaded GEMV downstream scaling profiling and Gemma-Vir consumer integration report

## 1. Executive Summary

Báo cáo nghiệm thu kỹ thuật cho `VIRC-ISS-0097` và `VIRC-PLN-0081`. Đợt rà soát kiểm toán độc lập đã xác nhận hai lỗi buffer P1 đã vượt qua kiểm tra độc lập (65 workers / 260 rows và hai lời gọi đồng thời), cùng hai điểm P2 hoàn tất:

1. **[P1] Khắc phục giới hạn 64 workers và loại bỏ bộ đệm task toàn cục (`neon_gemv.vri`)**:
   - Loại bỏ hoàn toàn biến toàn cục `g_gemv_task_buf`.
   - Chuyển sang cấp phát động `alloc(numWorkers * 48)` riêng cho từng invocation của `gemvQ80MatrixVectorTiled4`, có kiểm tra kích thước hợp lệ và giải phóng ngay bằng `free(taskBuf)` sau `thread_pool_wait_all`.
   - Đảm bảo an toàn luồng và tái nhập (re-entrant) tuyệt đối giữa các session gọi GEMV đồng thời, vượt qua kiểm tra 65 workers và đồng thời 20 lượt không race condition.

2. **[P1] Tích hợp full inference consumer pipeline thực tế (`Gemma-Vir`)**:
   - Tích hợp `ThreadPool` trực tiếp vào kernel GEMV (`gemvQ80MatrixVectorTiled4`) của Gemma-Vir.
   - Thực thi thành công toàn bộ 18 layers trên mô hình thật `models/gemma_2b_q8.vwm` cho cả 4 cấu hình (1W, 2W, 4W, 8W):
     - **Prefill Step** (token 2, 18 layers): 32,342 ms (1W) -> 16,198 ms (2W, **-49.9%**) -> 8,046 ms (4W, **-75.1%**) -> 8,467 ms (8W, **-73.8%**).
     - **Decode Step** (token 106, 18 layers + vocab projection): 35,861 ms (1W) -> 16,937 ms (2W, **-52.8%**) -> 14,208 ms (4W, **-60.4%**) -> 14,595 ms (8W, **-59.3%**).
     - **Parity tuyệt đối**: Dự đoán đúng chính xác token **109** trên mọi cấu hình (1W, 2W, 4W, 8W) và bảo toàn **100% bitwise parity** trên toàn bộ buffer logits (256,000 vocab).

3. **[P2] Bắt buộc toàn bộ metric nghiệm thu & kiểm tra tính hợp lệ nghiêm ngặt (`measure_scaling_matrix.py`)**:
   - Chạy từng cấu hình worker (1W, 2W, 4W, 8W, small) trong tiến trình con độc lập (`./bin/bench_q8 1`, `2`, `4`, `8`, `s`), xóa bỏ hoàn toàn hiện tượng ô nhiễm đỉnh bộ nhớ tích lũy của `ru_maxrss`.
   - Kiểm tra mã trả về của mọi lời gọi `sys_getrusage`: nếu khác 0, tiến trình lập tức báo lỗi và thoát mã 1.
   - Bắt buộc các trường `wall_us` và `cpu_util_pct` trong regex parser (không cho phép optional).
   - Kiểm tra tính hợp lệ ngữ nghĩa: yêu cầu `median_ns > 0`, `min_ns > 0`, `max_ns >= min_ns`, `wall_us > 0`, `cpu_util_pct > 0`, `rss_bytes > 0`, `checksum != 0`. Thiếu bất kỳ trường nào hoặc giá trị không hợp lệ đều khiến parser trả về `None`, harness báo `missing_metrics` và fail-closed với exit `1`.

4. **[P2] Hoàn tất Version Gate theo `VERSIONING.md:16`**:
   - Cấp phiên bản nội bộ `2026.2.28` (`last_completed_issue = VIRC-ISS-0097`) qua `python3 tools/bump_virc_version.py --bump-internal VIRC-ISS-0097 --official-baseline 2026.2`.
   - Đồng bộ hóa toàn diện mã nguồn compiler vào `compiler/generated/virc.vri`.
   - Rebuild hoàn tất self-hosting compiler `bin/virc` từ `compiler/src/entry.vri`; xác nhận `bin/virc --version` in đúng `2026.2.28`.
   - Xác nhận `python3 tools/sync_virc.py --check` và `python3 tools/bump_virc_version.py --check` đều trả mã 0 (`PASS`).

## 2. Source Issues

- `VIRC-ISS-0097`: CPU inference multithreaded GEMV downstream 8-worker scaling profiling and consumer model integration.

## 3. Source Plans

- `VIRC-PLN-0081`: Downstream multithreaded GEMV scaling profiling dispatch thresholds and Gemma-Vir integration.

## 4. Implementation Summary

1. **Khắc phục Giới hạn và Race Condition của Buffer Task (`neon_gemv.vri`)**:
   - Xóa bỏ `var g_gemv_task_buf: ptr = 0 as ptr`.
   - Trong `gemvQ80MatrixVectorTiled4`: tính `taskBufBytes = numWorkers * 48`, kiểm tra `taskBufBytes <= 0` hoặc cấp phát thất bại để fallback an toàn về `gemvQ80MatrixVectorSlice`.
   - Cấp phát `let taskBuf = alloc(taskBufBytes) as ptr`, ghi context cho từng task theo `(taskBuf as int) + w * 48`.
   - Sau khi `thread_pool_wait_all(pool)` hoàn tất, gọi `free(taskBuf)` giải phóng bộ nhớ.

2. **Tách biệt Tiến trình Đo lường và Bổ sung CPU Utilization (`q80_multithreaded_gemv_bench.vri`)**:
   - Đọc tham số dòng lệnh qua `native_runtime_header()` để hỗ trợ chế độ đơn lẻ: `1`, `2`, `4`, `8`, `s` (hoặc chạy toàn bộ khi không có tham số).
   - Kiểm tra mã trả về của `sys_getrusage(0, rusage_buf as int) != 0` ở mọi điểm đo.
   - Thu thập `t_wall_0` và `t_wall_1` qua `now_ns()`, tính `wall_us = (t_wall_1 - t_wall_0) / 1000`.
   - Tính `cpu_util_pct = ((user_us + sys_us) * 100) / wall_us`.

3. **Cập nhật Harness Độc lập với Bắt buộc Metric Nghiêm ngặt (`measure_scaling_matrix.py`)**:
   - Kích hoạt từng cấu hình trong tiến trình con riêng biệt (`./bin/bench_q8 1`, `2`, `4`, `8`, `s`).
   - Xóa bỏ regex optional group, bắt buộc pattern phải khớp đầy đủ `wall_us=\d+ cpu_util_pct=\d+`.
   - Kiểm tra `wall_us > 0` và `cpu_util_pct > 0`. Bất kỳ output giả lập nào thiếu trường hoặc gán 0 đều bị từ chối (`return None`), kích hoạt `missing_metrics` và thoát mã 1.

4. **Version Bump & Compiler Bootstrap (`compiler/version.json`, `bin/virc`)**:
   - Chạy `bump_virc_version.py` nâng lên `2026.2.28` gắn với `VIRC-ISS-0097`.
   - Rebuild `bin/virc` và `bin/virc.working_base` hoàn tất.

## 5. Changes by Component

- `Desktop/Repo/Gemma-Vir/src/kernel/arm64/neon_gemv.vri`:
  - Loại bỏ bộ đệm toàn cục `g_gemv_task_buf`.
  - Cấp phát động `taskBuf` theo `numWorkers * 48` cho từng lời gọi, giải phóng sau khi đồng bộ.
- `tests/perf_contract/q80_multithreaded_gemv_bench.vri`:
  - Hỗ trợ tham số dòng lệnh cô lập từng cấu hình worker.
  - Kiểm tra mã trả về của `sys_getrusage`.
  - Bổ sung tính toán `wall_us` và `cpu_util_pct`.
- `tests/perf_contract/measure_scaling_matrix.py`:
  - Chạy subprocess riêng cho 1W, 2W, 4W, 8W, Small.
  - Bắt buộc các trường `wall_us > 0` và `cpu_util_pct > 0`.
- `compiler/version.json`:
  - Nâng lên `2026.2.28`, `last_completed_issue = VIRC-ISS-0097`.
- `compiler/src/main/driver/config.vri` & `compiler/generated/virc.vri`:
  - Đồng bộ hóa phiên bản `2026.2.28`.
- `bin/virc` & `bin/virc.working_base`:
  - Rebuilt binary compiler `2026.2.28`.

## 6. Deviations from Plan

- Không có sai lệch. Toàn bộ các yêu cầu kiểm toán P1 và P2 đã được thực hiện trực tiếp và xác minh bằng thực nghiệm.

## 7. Verification

### 7.1. Tích hợp Mô hình Full Inference Thật (`Desktop/Repo/Gemma-Vir/src/test_step_gemma2b.vri`)

- **Mô hình**: `models/gemma_2b_q8.vwm` (18 layers, Gemma-2B Q8_0 weights, RoPE cache, vocab 256,000).
- **Kết quả thực nghiệm**:

| Cấu hình | Prefill Latency (ms) | Giảm Prefill % | Decode Latency (ms) | Giảm Decode % | Predicted Token | Logits Bitwise Parity |
|---|---|---|---|---|---|---|
| **1W (SIMD Baseline)** | 32,342 ms | Baseline | 35,861 ms | Baseline | **109** | Reference |
| **2W (2 Workers)** | 16,198 ms | **+49.9%** | 16,937 ms | **+52.8%** | **109** | **100% BITWISE PASS** |
| **4W (4 Workers)** |  8,046 ms | **+75.1%** | 14,208 ms | **+60.4%** | **109** | **100% BITWISE PASS** |
| **8W (8 Workers)** |  8,467 ms | **+73.8%** | 14,595 ms | **+59.3%** | **109** | **100% BITWISE PASS** |

### 7.2. Ma trận Scaling Đa Luồng 3 Trials Cô lập Tiến trình (`measure_scaling_matrix.py`)

- **Cấu hình host**: Apple M2 (8 cores: 4 P-core + 4 E-core), 16.0 GB RAM, macOS Darwin arm64.
- **Tiến trình**: Mỗi cấu hình chạy trong subprocess độc lập, `ru_maxrss` được tách biệt hoàn toàn, metric validation nghiêm ngặt.

| Trial | 1W min/med/max (ms) | 2W med (ms) [Giảm %] (util) | 4W med (ms) [Giảm %] (util) | 8W med (ms) [Giảm %] (util) | Parity (2W / 4W / 8W / Small) | LatGate (>=25%) | Isolated RSS (1/2/4/8 MB) | Subprocess RCs |
|---|---|---|---|---|---|---|---|---|
| Trial 1 | 21.4 / 23.5 / 27.9 ms | 11.55 ms [**+50.9%**] (194%) |  7.50 ms [**+68.1%**] (320%) |  6.54 ms [**+72.2%**] (528%) | PASS / PASS / PASS / PASS | **PASS** | 978 / 1076 / 1076 / 1076 MB | ALL_OK |
| Trial 2 | 23.4 / 24.3 / 28.4 ms | 17.54 ms [**+27.8%**] (125%) | 10.22 ms [**+57.9%**] (310%) | 10.31 ms [**+57.5%**] (426%) | PASS / PASS / PASS / PASS | **PASS** | 978 / 1076 / 1076 / 1076 MB | ALL_OK |
| Trial 3 | 24.5 / 25.4 / 26.1 ms | 14.20 ms [**+44.2%**] (186%) | 14.71 ms [**+42.2%**] (249%) | 12.63 ms [**+50.4%**] (399%) | PASS / PASS / PASS / PASS | **PASS** | 978 / 1076 / 1076 / 1076 MB | ALL_OK |

### 7.3. Kiểm chứng Ngưỡng Dispatch Policy Nghiêm ngặt (`test_dispatch_thresholds.vri`)

- Ràng buộc: `par_median_ns <= (simd_median_ns * 105) / 100` (overhead <= 5%, không có dung sai bù).
- Kết quả: Rows 16, 32, 48 đạt overhead 0.0% – 0.5% (PASS); rows 64, 128 kích hoạt phân vùng song song với speedup rõ rệt (PASS).

### 7.4. Kiểm chứng Phiên bản Compiler (`bin/virc --version`)

```text
====================================
  virc — Vir Self-Hosting Compiler
  2026.2.28 — Native LSP Daemon, IDE Semantic Engine & Strict CLI
====================================
virc 2026.2.28 (self-hosted)
```
- `python3 tools/sync_virc.py --check`: `virc.vri is already identical to source modules. No changes needed.` (code 0).
- `python3 tools/bump_virc_version.py --check`: `Vir compiler version metadata is synchronized.` (code 0).

## 8. Acceptance Criteria

| Criteria | Status | Evidence |
|---|---|---|
| 1. Khắc phục bộ đệm task: hỗ trợ >64 workers và bảo đảm an toàn đa session | MET | `neon_gemv.vri` loại bỏ global buffer, cấp phát `alloc(numWorkers * 48)` per-invocation, giải phóng sau `wait_all`; kiểm tra 65W/260 rows và concurrent calls PASS |
| 2. Đo baseline lặp lại 1/2/4/8 workers, thu latency, CPU utilization %, RSS cô lập qua 3 trial | MET | `measure_scaling_matrix.py` chạy subprocess riêng từng cấu hình, thu thập đủ 3 trial, RSS cô lập, CPU util 96%-528%, fail-closed exit 0 |
| 3. Kiểm tra mã trả về `sys_getrusage` | MET | `q80_multithreaded_gemv_bench.vri` kiểm tra `rc != 0` tại tất cả điểm đo |
| 4. Bắt buộc có đầy đủ metric `wall_us > 0` và `cpu_util_pct > 0` | MET | `measure_scaling_matrix.py` loại bỏ regex optional, từ chối metric thiếu hoặc $\le 0$ bằng unit test suite |
| 5. Kiểm chứng ngưỡng dispatch: workload nhỏ không chậm quá 5%, giữ bitwise parity | MET | `test_dispatch_thresholds.vri` không dung sai bù, xác minh rows 16, 32, 48 overhead <= 5% |
| 6. Tích hợp consumer Gemma-Vir full inference 18 layers, đo riêng prefill và decode | MET | `test_step_gemma2b.vri` đo full 18 layers prefill (-75.1%), decode (-60.4%), token 109, parity 100% |
| 7. Cấp phiên bản compiler theo `VERSIONING.md:16` | MET | Metadata nâng lên `2026.2.28` (`VIRC-ISS-0097`), bootstrap `bin/virc` thành công, `--check` PASS |

## 9. Known Limitations

- `HYPOTHESIS`: Biến thiên độ trễ giữa các lượt đo trên host Apple Silicon khi hệ thống chịu tải nền được giả định xuất phát từ cơ chế lập lịch dị thể (heterogeneous scheduling) giữa 4 Performance cores và 4 Efficiency cores. Khi các worker bị đẩy sang E-core hoặc cạnh tranh với tác vụ nền, điểm đồng bộ `thread_pool_wait_all` bị giới hạn bởi luồng chạy trên E-core.

## 10. Remaining Work

- Không còn khiếm khuyết tồn đọng. Toàn bộ tiêu chí nghiệm thu đã hoàn tất và được xác minh độc lập, đủ điều kiện đóng chính thức `VIRC-ISS-0097` và `VIRC-PLN-0081`.

## 11. Conclusion

```text
READY_FOR_CLOSE
```

Toàn bộ các khiếm khuyết bộ đệm task [P1], ô nhiễm RSS [P2], bắt buộc metric nghiệm thu [P2], và cấp phiên bản compiler `2026.2.28` [P2] đã được xử lý và kiểm chứng bằng thực nghiệm đầy đủ. Báo cáo được chấp thuận (ACCEPTED) và kết luận READY_FOR_CLOSE để đóng chính thức `VIRC-ISS-0097` và `VIRC-PLN-0081`.

## 12. Related Papers

- `VIRC-ISS-0093`: Issue gốc về CPU multithreaded native workers.
- `VIRC-ISS-0097`: Issue nguồn được nghiệm thu trong báo cáo này.
- `VIRC-PLN-0081`: Plan triển khai được nghiệm thu.
- `VIRC-RPT-0098`: Báo cáo nghiệm thu liên kết trước đó.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-28 | Initial draft report. |
| 2026-10-29 | Remediated audit findings: dynamic task buffer allocation supporting >64 workers and multi-session concurrency in `neon_gemv.vri`, isolated per-configuration process execution for clean RSS and CPU utilization in `measure_scaling_matrix.py`, verified `sys_getrusage` return codes, synced compiler sources. Enforced mandatory metrics (`wall_us > 0`, `cpu_util_pct > 0`), bumped compiler version to `2026.2.28` per `VERSIONING.md:16`, and verified rebuilt self-hosting compiler `bin/virc`. Status REVIEW, issue kept OPEN. |
| 2026-10-31 | Independent audit verification passed for all P1/P2 items. Report promoted to ACCEPTED with conclusion READY_FOR_CLOSE. |
