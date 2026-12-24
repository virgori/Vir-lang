---
id: "BCH-ISS-0001"
type: "ISSUE"
domain: "BCH"
title: "Capture clean-power baseline and expand suite coverage for cross-platform and concurrency benchmarks"
status: "OPEN"
severity: "S3"
priority: "P2"
created: "2026-12-18"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "benchmarks"
  - "papers/BCH"
related:
  issues: []
  plans: []
  reports:
    - "BCH-RPT-0001-20261218"
    - "BCH-RPT-0002-20261221"
supersedes: null
superseded_by: null
tags:
  - "benchmark"
  - "baseline"
  - "power-mode"
  - "coverage"
---

# BCH-ISS-0001 — Capture clean-power baseline and expand suite coverage for cross-platform and concurrency benchmarks

## 1. Summary

Đợt đo baseline đầu tiên (`BCH-RPT-0001-20261218`) được thực hiện trong trạng thái macOS đang bật **Low Power Mode (`lowpowermode = 1`)**, khiến một số bài có độ lệch chuẩn cao (`±20–50 ms`) do scheduler chuyển dịch giữa nhân P-core và E-core trên Apple M2. Đồng thời, bộ `BCH-001`–`BCH-019` hiện mới phủ các bài đơn luồng lõi và mới đo trên `macos-arm64`; cần chạy lại 1 baseline sạch ở chế độ nguồn AC + tắt Low Power Mode trên `virc 2026.2.93+` và mở rộng thêm các nhóm còn thiếu theo lý thuyết (JSON/CSV parser, đa luồng/concurrency, cold startup & error-path overhead, và chạy đối chứng trên `linux-x86_64`).

## 2. Context

Bộ benchmark chuẩn 19 bài đã được chuẩn hóa dưới `benchmarks/suite/` theo `BCH-SPC-0001` và `BCH-SPC-0002`, kèm runner `benchmarks/run.py` có kiểm tra tự động `pmset -g` (`lowpowermode`). Trình biên dịch cũng đã tiến từ `virc 2026.2.79` → `2026.2.89` → `2026.2.93` trong quá trình tối ưu hàng loạt `VIRC-ISS-0157`..`0173`.

## 3. Expected Behavior

- Có ít nhất một báo cáo `BCH-RPT-<NNNN>-<YYYYMMDD>` ở trạng thái `ACCEPTED` được đo trên máy cắm nguồn AC với `lowpowermode = 0`, chạy trọn 19 bài (`BCH-001`–`BCH-019`) cùng một phiên bản `virc` cố định, độ lệch chuẩn ổn định (`CV < 3%` trên đa số bài).
- Mở rộng `BCH-SPC-0002` và `benchmarks/suite/` thêm các nhóm: `JSON/CSV` parsing (stdlib), `concurrency / multi-threaded compute`, và `cold startup + error-path overhead`.
- Hỗ trợ chạy và xuất báo cáo `BCH-RPT` trên cả `linux-x86_64` ngoài `macos-arm64`.

## 4. Actual Behavior

- `BCH-RPT-0001-20261218` tổng hợp kết quả đo ban đầu qua các bản `virc 2026.2.83`–`2026.2.89` khi `lowpowermode = 1` đang bật trên máy Apple M2.
- Chưa có bài benchmark chuẩn hóa cho nhóm JSON parsing thực tế, đa luồng/concurrency, và cold startup / error-path.

## 5. Reproduction

```sh
pmset -g | grep lowpowermode
./benchmarks/run.py --all
```

Khi `lowpowermode = 1`, `benchmarks/run.py` sẽ dừng ở bước preflight để ngăn ghi nhận số liệu nhiễu vào báo cáo chính thức (trừ khi truyền `--allow-low-power`).

## 6. Evidence

- `CONFIRMED` (`pmset -g`, 2026-12-18): `lowpowermode 1` đang bật trên host Apple M2 trong các phiên đo trước.
- `OBSERVED` (`BCH-RPT-0001-20261218`): cùng bản C `fib(40)` dao động từ `279.8 ms` (`SD ±0.33 ms`) lên `311.7 ms` (`SD ±24.7 ms`) giữa các lần đo khi Low Power Mode can thiệp.

## 7. Scope

### Affected

- `benchmarks/run.py` và `benchmarks/REGISTRY.yaml`
- `papers/BCH/specs/BCH-SPC-0002_*` (khi bổ sung bài mới)
- `papers/BCH/reports/` (báo cáo baseline sạch mới trên `virc 2026.2.93+`)

### Not affected / Unknown

- Các `VIRC-ISS-*` đã mở về codegen/optimizer của trình biên dịch (vẫn độc lập và có bằng chứng assembly `-O3 -S` xác nhận).

## 8. Impact

Thiếu baseline đo ở trạng thái `lowpowermode = 0` trên cùng một phiên bản `virc` làm giảm độ tin cậy khi so sánh chênh lệch nhỏ (`5–15%`) giữa `virc` và `clang`/`rustc`/`go`.

## 9. Preliminary Analysis

- `CONFIRMED`: Runner `benchmarks/run.py` đã tích hợp bước kiểm tra `pmset -g` theo `BCH-SPC-0001` §3.
- `OBSERVED`: Chỉ cần tắt Low Power Mode (`sudo pmset -a lowpowermode 0` hoặc tắt trong System Settings → Battery) và chạy `./benchmarks/run.py --all --emit-report` để tạo ngay báo cáo `BCH-RPT-0002-<YYYYMMDD>` sạch trên `virc 2026.2.93+`.

## 10. Acceptance Criteria

- [ ] Chạy trọn bộ `BCH-001`–`BCH-019` với `lowpowermode = 0` trên cùng một phiên bản `virc` và phát hành báo cáo `BCH-RPT-<NNNN>-<YYYYMMDD>` hợp lệ qua `./paper validate`.
- [ ] Bổ sung tối thiểu 2 bài mới thuộc nhóm còn thiếu (JSON parsing / concurrency / startup-error overhead) vào `BCH-SPC-0002` và `benchmarks/suite/`.
- [ ] Xác minh `benchmarks/run.py --smoke` chạy xanh không lỗi trên môi trường macOS ARM64 (và kiểm tra tương thích Linux x86-64).

## 11. Related Papers

### Specifications

- `BCH-SPC-0001`
- `BCH-SPC-0002`

### Reports

- `BCH-RPT-0001-20261218`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-18 | Mở `BCH-ISS-0001` để theo dõi đợt đo baseline sạch (`lowpowermode = 0`) trên `virc 2026.2.93+` và mở rộng nhóm bài benchmark còn thiếu. |
| 2026-12-21 | Linked BCH-RPT-0002-20261221 |
