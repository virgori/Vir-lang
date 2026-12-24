---
id: "BCH-RPT-0001-20261218"
type: "REPORT"
domain: "BCH"
title: "Initial 19-benchmark cross-language baseline on Apple M2"
status: "ACCEPTED"
created: "2026-12-18"
updated: "2026-12-18"
owners:
  - "compiler"
components:
  - "benchmarks"
  - "papers/BCH"
related:
  issues:
    - "BCH-ISS-0001"
  plans: []
  reports: []
supersedes: null
superseded_by: null
tags:
  - "benchmark"
  - "baseline"
  - "apple-m2"
  - "arm64"
  - "degraded-power-mode"
---

# BCH-RPT-0001-20261218 — Initial 19-benchmark cross-language baseline on Apple M2

## 1. Executive Summary

Báo cáo lịch sử đầu tiên ghi nhận kết quả khảo sát 19 bài benchmark đa ngôn ngữ (`BCH-001`–`BCH-019`: `Vir` vs `C`, `C++`, `Rust`, `Go`) trên Apple M2 trong các phiên đo ngày 2026-12-16 và 2026-12-17 (từ `virc 2026.2.79` đến `virc 2026.2.89`), qua đó đã phát hiện và mở chuỗi issue tối ưu `VIRC-ISS-0157`–`0160` và `VIRC-ISS-0168`–`0173`.

**Cảnh báo môi trường (`DEGRADED_POWER_MODE`)**: Toàn bộ số liệu trong đợt khảo sát lịch sử này được đo khi host macOS đang bật **Low Power Mode (`lowpowermode = 1`)** và trải qua nhiều phiên bản `virc` (`2026.2.83`–`2026.2.89`). Số liệu đủ mạnh để bắt các nút thắt lớn (đã xác minh bằng assembly `-O3 -S`), nhưng **KHÔNG** dùng để kết luận chênh lệch nhỏ dưới 15%; đợt đo chuẩn sạch trên `virc 2026.2.93+` với `lowpowermode = 0` được theo dõi tại `BCH-ISS-0001`.

## 2. Environment

| Field | Value |
|---|---|
| Host CPU | Apple M2 (`arm64-apple-darwin27.2.0`) |
| OS / Arch | macOS ARM64 |
| Power State / Low Power Mode | `DEGRADED_POWER_MODE` (`pmset lowpowermode = 1`) |
| `virc` versions measured | `2026.2.83` (`BCH-001`..`007`), `2026.2.86` (`BCH-010`), `2026.2.87` (`BCH-003`), `2026.2.89` (`BCH-004`, `BCH-008`, `BCH-009`, `BCH-011`..`019`) |
| `clang` / `clang++` version | Apple clang 21.0.0 (`-O3`, `-std=c++20`) |
| `rustc` version | `rustc 1.94.0` (`-C opt-level=3`) |
| `go` version | `go1.26.1 darwin/arm64` (`go build`) |
| Suite standardization revision | `12e9cf69` (`virc 2026.2.93` hiện có sẵn cho lần đo sạch tiếp theo) |

## 3. Methodology & Compliance

- Tuân thủ đặc tả thuật toán `BCH-SPC-0002` và quy tắc xác minh oracle `BCH-SPC-0001` §6: **19/19 bài khớp oracle** trên cả 5 ngôn ngữ (`BCH-006` Mandelbrot trong dung sai `±1` pixel do FMA).
- Mỗi bài chạy `1–2` lượt warmup + `5–10` lượt đo xen kẽ (interleaved), xếp hạng theo **Median (ms)**.
- **Ngoại lệ môi trường ghi nhận tường minh**: `lowpowermode = 1` vi phạm điều kiện nguồn sạch của `BCH-SPC-0001` §3 (đã gắn nhãn `DEGRADED_POWER_MODE` và mở `BCH-ISS-0001`).

## 4. Results Summary

| Code | Benchmark (`virc` ver) | Vir (`-O3`) | C (`-O3`) | C++ (`-O3`) | Rust (`-O3`) | Go | Ratio (Vir / Best) |
|---|---|---:|---:|---:|---:|---:|---:|
| `BCH-001` | Sieve 50M (`2.83`) | 206.90 ms | **170.21 ms** | 174.84 ms | 213.66 ms | 193.14 ms | 1.22x |
| `BCH-002` | MatMul `f64 1024²` — `tensor ><` (`2.83`) | **76.62 ms** *(28.0 GFLOP/s)* | 162.53 ms | 162.77 ms | 163.59 ms | 340.93 ms | **1.00x** 🏆 |
| `BCH-002` | MatMul `f64 1024²` — manual `i-k-j` (`2.83`) | 176.21 ms *(12.2 GFLOP/s)* | **162.53 ms** | 162.77 ms | 163.59 ms | 340.93 ms | 1.08x |
| `BCH-003` | Recursive `fib(40)` (`2.87`) | 367.68 ms | **311.68 ms** | 331.77 ms | 351.44 ms | 383.78 ms | 1.18x |
| `BCH-004` | Binary Trees `d=18` — default (`2.89`) | **373.61 ms** *(33.4 MB)* | 910.99 ms *(17.5 MB)* | 1012.40 ms *(17.5 MB)* | 1080.43 ms *(17.7 MB)* | 1105.10 ms *(39.1 MB)* | **1.00x** 🏆 *(1.85x vs C custom arena 202.0 ms)* |
| `BCH-005` | Quicksort 5M `int64` (`2.83`) | 406.93 ms | 329.53 ms | **329.27 ms** | 336.61 ms | 351.09 ms | 1.24x |
| `BCH-006` | Mandelbrot `4000²` (`2.83`) | 1036.44 ms | **744.93 ms** | 746.99 ms | 819.67 ms | 769.65 ms | 1.39x |
| `BCH-007` | Hash Table 10M ops (`2.83`) | 73.42 ms | 51.50 ms | **49.97 ms** | 52.19 ms | 62.24 ms | 1.47x |
| `BCH-008` | Fannkuch-redux `n=10` (`2.89`) | 175.06 ms | 158.52 ms | **158.17 ms** | 174.50 ms | 159.84 ms | 1.11x |
| `BCH-009` | N-Body 5M steps (`2.89`) | 269.39 ms | **134.19 ms** | 134.27 ms | 195.18 ms | 215.56 ms | 2.01x |
| `BCH-010` | CRC32 64MB×8 (`2.86`) | **1228.89 ms** *(417 MB/s)* | 1347.39 ms | 1341.19 ms | 1335.39 ms | 1366.99 ms | **1.00x** 🏆 |
| `BCH-011` | SHA-256 1M blocks (`2.89`) | 651.32 ms *(98.3 MB/s)* | 253.90 ms | **250.76 ms** | 269.15 ms | 259.12 ms | 2.60x |
| `BCH-012` | Spectral Norm `N=2000` (`2.89`) | 1227.04 ms | 199.61 ms | 200.67 ms | **156.22 ms** | 203.36 ms | 7.85x *(6.15x vs C)* |
| `BCH-013` | Collatz 5M (`2.89`) | 1056.77 ms | 763.07 ms | 761.74 ms | **761.28 ms** | 852.52 ms | 1.39x |
| `BCH-014` | Word Count 32MB (`2.89`) | 235.67 ms | 113.63 ms | **113.23 ms** | 130.34 ms | 152.93 ms | 2.08x |
| `BCH-015` | Dijkstra 200k nodes (`2.89`) | 47.21 ms | 25.56 ms | **25.16 ms** | 26.46 ms | 36.87 ms | 1.88x |
| `BCH-016` | Bytecode VM 16-op (`2.89`) | 197.41 ms | 110.88 ms | **110.21 ms** | 113.84 ms | 151.08 ms | 1.79x |
| `BCH-017` | Raytracer `entity Vec3` (`2.89`) | 76.87 ms | 13.68 ms | **12.98 ms** | 14.67 ms | 16.88 ms | 5.92x |
| `BCH-018` | 2D Jacobi Stencil `512²` (`2.89`) | 45.43 ms *(tiled: 45.34)* | 16.00 ms | **15.94 ms** | 22.08 ms | 60.08 ms | 2.85x |
| `BCH-019` | STREAM Triad 4.8GB (`2.89`) | 114.66 ms *(41.9 GB/s)* | 108.74 ms | 107.92 ms | **106.81 ms** *(44.9 GB/s)* | 169.89 ms *(28.3 GB/s)* | 1.07x |

## 5. Analysis & Findings

- `CONFIRMED` (Tiến bộ vượt bậc `2026.2.79` → `2026.2.89`):
  - `BCH-002` manual `i-k-j` tăng **7.93x** (`1398 ms → 176 ms`); `tensor ><` đạt **28.0 GFLOP/s** (`76.6 ms`, #1, vượt Clang/Rust `2.12x`).
  - `BCH-006` Mandelbrot tăng **4.42x** (`4581 ms → 1036 ms`).
  - `BCH-003` Fib(40) tăng **1.95x** (`719 ms → 368 ms`, `1.18x` vs C kể cả với stack-guard).
  - `BCH-009` N-Body tăng **1.76x** (`475 ms → 269 ms`), `BCH-008` Fannkuch tăng **1.24x** (`216 ms → 175 ms`, ngang Rust).
  - `BCH-019` STREAM Triad đạt **41.9 GB/s** (`1.07x` vs Rust/C/C++, vượt Go `1.48x`) nhờ NEON `v2d`.
  - `BCH-004` Binary Trees `arena:` đứng #1 ở mô hình mặc định (`373.6 ms`, `33.4 MB` Peak RSS), nhanh hơn C `malloc/free` `2.44x` và Go GC `2.96x`.
  - Compile time `virc` đạt `~27–44 ms` (#1, ngang Go, nhanh hơn Rust `3.6x` và C++ `9.9x`), binary `16.2 KB` (#1).
- `CONFIRMED` (6 cụm nút thắt còn lại đã mở `VIRC-ISS-0168`..`0173` kèm bằng chứng `-O3 -S`):
  - `BCH-012` Spectral Norm (`7.85x`): `fmov d↔x` trên PHI `sum = 0.0`, `scvtf`, `ldr x + fmov` (`VIRC-ISS-0169`) và không inline `evalA` (`VIRC-ISS-0170`).
  - `BCH-017` Raytracer `entity Vec3` (`5.92x`): thiếu SROA cho `entity` nhỏ sau inlining, fastpath bump-arena hằng `#32` chưa constant-fold, và thiếu gộp `[base, #imm]` (`VIRC-ISS-0172`).
  - `BCH-018` 2D Jacobi Stencil (`2.85x`): thiếu vector hóa cây biểu thức nhiều load và 2D stencil tiling (`VIRC-ISS-0173`).
  - `BCH-011` SHA-256 (`2.60x`): thiếu `uxtw` / `ror w`, CFG vụn sau inlining, spill biến vòng trong (`VIRC-ISS-0168`).
  - `BCH-013`/`015` Collatz & Dijkstra (`1.39x` / `1.88x`): layout vòng lặp top-tested nhảy 3 nhánh, `cset` đoản mạch bị spill stack, thiếu `tst`/`csinc` (`VIRC-ISS-0171`).

## 6. Known Limitations

- Toàn bộ số liệu tổng hợp từ nhiều phiên bản `virc` (`2026.2.83`–`2026.2.89`) trong điều kiện `pmset lowpowermode = 1` (`DEGRADED_POWER_MODE`).
- Chưa đo trên `linux-x86_64` hoặc các bài đa luồng/JSON parsing thực tế.

## 7. Follow-up Issues

- `BCH-ISS-0001` — Chạy lại toàn bộ 19 bài ở trạng thái `lowpowermode = 0` trên `virc 2026.2.93+` và mở rộng suite.
- `VIRC-ISS-0168`, `VIRC-ISS-0169`, `VIRC-ISS-0170`, `VIRC-ISS-0171`, `VIRC-ISS-0172`, `VIRC-ISS-0173` — Các issue tối ưu trình biên dịch rút ra từ đợt benchmark này.

## 8. Conclusion

BASELINE_RECORDED

## 9. Related Papers

### Specifications

- `BCH-SPC-0001`
- `BCH-SPC-0002`

### Issues

- `BCH-ISS-0001`

## 10. Revision History

| Date | Change |
|---|---|
| 2026-12-18 | Ghi nhận báo cáo baseline đầu tiên `BCH-RPT-0001-20261218` cho bộ 19 benchmark chuẩn trên Apple M2 (đánh dấu `DEGRADED_POWER_MODE` và liên kết `BCH-ISS-0001`). |
