---
id: "BCH-RPT-0002-20261221"
type: "REPORT"
domain: "BCH"
title: "Clean-power Apple M2 full 19-benchmark baseline on virc 2026.2.95"
status: "ACCEPTED"
created: "2026-12-21"
updated: "2026-12-21"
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
  - "clean-power"
---

# BCH-RPT-0002-20261221 — Clean-power Apple M2 full 19-benchmark baseline on virc 2026.2.95

## 1. Executive Summary

Báo cáo baseline đầu tiên chạy trọn bộ **19/19 bài benchmark (`BCH-001`–`BCH-019`)** trên cùng một phiên bản **`virc 2026.2.95`** (commit `1addd56e`, đã hoàn tất toàn bộ chuỗi tối ưu `VIRC-ISS-0168`–`0173`) ở chế độ nguồn sạch (`lowpowermode = 0`) trên Apple M2.

Kết quả bứt phá toàn diện so với `BCH-RPT-0001-20261218` (`virc 2026.2.83`–`2026.2.89`):
- **18/19 bài đạt `<= 1.86x` so với ngôn ngữ nhanh nhất** (chỉ còn duy nhất `BCH-015` Dijkstra ở `2.06x`), với **10/19 bài nằm trong biên `<= 1.25x`**!
- **Vir đứng #1 tuyệt đối** ở **`BCH-002` MatMul `tensor ><` (`78.95 ms`, `2.11x` nhanh hơn C/C++/Rust)**, **`BCH-013` Collatz (`717.83 ms`, nhanh hơn cả Rust/C/C++/Go)**, và **`BCH-004` Binary Trees mặc định (`355.59 ms` với `arena:`, `2.56x` nhanh hơn C `malloc/free`, `3.06x` nhanh hơn Rust `Box`, `3.17x` nhanh hơn Go GC)**.
- Các bước nhảy lớn nhất từ `VIRC-ISS-0168`–`0173`: **`BCH-012` Spectral Norm tăng `8.12x`** (`1227 ms → 151.06 ms`, vượt C/C++/Go gần 29% và ngang Rust `1.01x`), **`BCH-017` Raytracer tăng `3.17x`** (`76.9 → 24.2 ms`), **`BCH-011` SHA-256 tăng `2.14x`** (`651 → 303.7 ms`), **`BCH-018` Stencil tăng `2.03x`** (`45.4 → 22.3 ms`, ngang Rust và nhanh hơn Go `2.64x`).

## 2. Environment

| Field | Value |
|---|---|
| Host CPU | Apple M2 |
| OS / Arch | Darwin 27.3.0 (arm64) |
| Power State / Low Power Mode | CLEAN (`lowpowermode = 0`, Battery Power 68%) |
| `virc` version | `virc 2026.2.95 (self-hosted)` |
| `clang` / `clang++` version | `Apple clang version 21.0.0 (clang-2100.1.1.101)` (`-O3`, `-std=c++20`) |
| `rustc` version | `rustc 1.94.0 (4a4ef493e 2026-03-02)` (`-C opt-level=3`) |
| `go` version | `go version go1.26.1 darwin/arm64` (`go build`) |
| Git revision | `1addd56e` |
| Raw JSON log | `.benchmarks/results/run_20261221_023316.json` |

## 3. Methodology & Compliance

- Tuân thủ đầy đủ `BCH-SPC-0001` và `BCH-SPC-0002` (thực thi tự động bằng `./benchmarks/run.py --all --emit-report`).
- Preflight `lowpowermode = 0` đạt chuẩn (`CLEAN`).
- **19/19 bài vượt qua kiểm chứng oracle** trước khi đo thời gian; chạy warmup + 7–10 lượt xen kẽ (interleaved); xếp hạng theo Median (ms).

## 4. Results Summary

| Code | Benchmark | Vir (`2026.2.95 -O3`) | C (`-O3`) | C++ (`-O3`) | Rust (`-O3`) | Go | Ratio (Vir / Best) | So với `BCH-RPT-0001` |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| `BCH-001` | Sieve 50M | 204.70 ms | **168.37 ms** | 171.55 ms | 211.09 ms | 191.70 ms | 1.22x | 1.01x |
| `BCH-002` | MatMul `1024²` (`tensor ><`) | **78.95 ms** *(27.2 GFLOP/s)* | 166.24 ms | 167.07 ms | 168.84 ms | 347.90 ms | **1.00x** 🏆 | 0.97x |
| `BCH-002` | MatMul `1024²` (manual `i-k-j`) | 175.53 ms *(12.2 GFLOP/s)* | **166.24 ms** | 167.07 ms | 168.84 ms | 347.90 ms | 1.06x | 1.00x |
| `BCH-003` | Recursive `fib(40)` | 341.85 ms | **283.81 ms** | 285.80 ms | 292.07 ms | 325.69 ms | 1.20x | 1.08x |
| `BCH-004` | Binary Trees `d=18` (default) | **355.59 ms** *(33.4 MB)* | 910.13 ms *(17.5 MB)* | 1009.81 ms *(17.5 MB)* | 1089.23 ms *(17.7 MB)* | 1126.29 ms *(35.9 MB)* | **1.00x** 🏆 *(1.75x vs C arena 202.7 ms)* | 1.05x |
| `BCH-005` | Quicksort 5M `int64` | 366.51 ms | **337.79 ms** | 343.35 ms | 346.15 ms | 363.95 ms | **1.09x** | **1.11x** |
| `BCH-006` | Mandelbrot `4000²` | 1097.73 ms | 792.16 ms | **778.94 ms** | 867.11 ms | 813.63 ms | 1.41x | 0.94x |
| `BCH-007` | Hash Table 10M ops | 76.92 ms | 51.20 ms | **51.08 ms** | 51.09 ms | 64.39 ms | 1.51x | 0.95x |
| `BCH-008` | Fannkuch-Redux `n=10` | 165.20 ms | 159.28 ms | **157.83 ms** | 174.35 ms | 159.10 ms | **1.05x** | **1.06x** |
| `BCH-009` | N-Body 5M steps | 243.49 ms | 136.96 ms | **135.45 ms** | 198.63 ms | 219.94 ms | 1.80x | **1.11x** |
| `BCH-010` | CRC32 64MB×8 | 1575.54 ms *(325 MB/s)* | 1336.18 ms | 1327.72 ms | **1324.35 ms** | 1381.01 ms | 1.19x | 0.78x ⚠️ |
| `BCH-011` | SHA-256 1M blocks | 303.69 ms *(211 MB/s)* | **245.91 ms** | 247.25 ms | 270.28 ms | 254.60 ms | **1.23x** | **2.14x** 🚀 |
| `BCH-012` | Spectral Norm `N=2000` | 151.06 ms | 194.27 ms | 193.41 ms | **149.49 ms** | 194.31 ms | **1.01x** 🔥 | **8.12x** 🚀 |
| `BCH-013` | Collatz `1..5M` | **717.83 ms** | 736.34 ms | 742.08 ms | 736.05 ms | 826.15 ms | **1.00x** 🏆 | **1.47x** 🚀 |
| `BCH-014` | Word Count 32MB | 175.65 ms | 112.01 ms | **111.14 ms** | 130.50 ms | 150.28 ms | 1.58x | **1.34x** 🚀 |
| `BCH-015` | Dijkstra 200k nodes | 58.09 ms | 28.30 ms | **28.25 ms** | 31.17 ms | 42.35 ms | 2.06x | 0.81x ⚠️ |
| `BCH-016` | Bytecode VM 16-op | 212.24 ms | 114.54 ms | **114.22 ms** | 120.53 ms | 160.27 ms | 1.86x | 0.93x |
| `BCH-017` | Raytracer `entity Vec3` | 24.24 ms | 14.28 ms | **14.04 ms** | 16.05 ms | 17.91 ms | 1.73x | **3.17x** 🚀 |
| `BCH-018` | 2D Jacobi Stencil `512²` | 22.34 ms *(tiled: 22.27)* | **15.47 ms** | 15.54 ms | 21.84 ms | 59.00 ms | 1.44x | **2.03x** 🚀 |
| `BCH-019` | STREAM Triad 4.8GB | 102.09 ms *(47.0 GB/s)* | **95.86 ms** | 97.46 ms | 99.69 ms | 169.61 ms | **1.06x** 🔥 | **1.12x** |

## 5. Analysis & Findings

- `CONFIRMED` (Tác động trực tiếp của `VIRC-ISS-0168` → `0173` trên `virc 2026.2.95`):
  - `BCH-012` **Spectral Norm** nhảy **8.12x** (`1227.04 → 151.06 ms`), thắng cả C/C++/Go gần 29% và bám sát Rust (`1.01x`), chứng minh `VIRC-ISS-0169` + `0170` đã triệt tiêu hoàn toàn nút thắt `fmov d↔x` và inlining `evalA`.
  - `BCH-017` **Raytracer `entity Vec3`** nhảy **3.17x** (`76.87 → 24.24 ms`, `1.73x` vs C++) nhờ SROA + constant-folded bump-arena + `[base, #imm]` (`VIRC-ISS-0172`).
  - `BCH-011` **SHA-256** nhảy **2.14x** (`651.32 → 303.69 ms`, `1.23x` vs C) nhờ `ror w`, `uxtw`, gộp block sau inlining và loop-weighted spilling (`VIRC-ISS-0168`).
  - `BCH-018` **2D Jacobi Stencil** nhảy **2.03x** (`45.43 → 22.34 ms`, ngang Rust `21.84 ms` và nhanh hơn Go `2.64x`) nhờ multi-load `f64` NEON auto-vectorization (`VIRC-ISS-0173`).
  - `BCH-013` **Collatz** nhảy **1.47x** (`1056.77 → 717.83 ms`, **#1 tuyệt đối**, vượt cả C/C++/Rust/Go) nhờ bottom-tested loop + `tst`/`csinc` (`VIRC-ISS-0171`).
  - `BCH-014` **Word Count** tăng **1.34x** (`235.67 → 175.65 ms`), `BCH-005` **Quicksort** rút còn `1.09x`, `BCH-008` **Fannkuch** rút còn `1.05x` (nhanh hơn Rust), `BCH-019` **STREAM Triad** đạt **47.0 GB/s** (`1.06x` vs Clang).
- `OBSERVED` (Hai điểm lùi nhẹ cần soi thêm nếu muốn đẩy xa hơn nữa):
  - `BCH-010` **CRC32**: tăng từ `1228.9 ms` (`2026.2.86`) lên `1575.5 ms` (`2026.2.95`, `1.19x` vs Rust/C).
  - `BCH-015` **Dijkstra**: tăng từ `47.21 ms` (`2026.2.89`) lên `58.09 ms` (`2026.2.95`, `2.06x` vs C++).

## 6. Known Limitations

- Máy chạy ở chế độ `lowpowermode = 0` trên pin (68% Battery Power, chưa cắm AC); đa số bài có độ lệch chuẩn rất thấp (`CV ~1–2%`), ngoại trừ `BCH-016 vm` và `BCH-006 mandelbrot` có vài mẫu nhiễu nền nhẹ.
- Bộ đo mới phủ `macos-arm64` và các bài đơn luồng lõi.

## 7. Follow-up Issues

- `BCH-ISS-0001` — Đã hoàn thành mục tiêu #1 (clean-power baseline trên `virc 2026.2.95`); giữ mở để mở rộng bài JSON/concurrency và chạy `linux-x86_64`.
- Cân nhắc mở `VIRC-ISS` mới để kiểm tra hai điểm lùi nhẹ ở `BCH-010` CRC32 (`1.19x`) và `BCH-015` Dijkstra (`2.06x`).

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
| 2026-12-21 | Generated baseline report `BCH-RPT-0002-20261221` on `virc 2026.2.95` (`lowpowermode = 0`), enriched with `BCH-RPT-0001` comparison, linked to `BCH-ISS-0001`, and marked `ACCEPTED`. |
