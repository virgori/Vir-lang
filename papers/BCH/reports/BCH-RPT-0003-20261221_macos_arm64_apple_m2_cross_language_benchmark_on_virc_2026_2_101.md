---
id: "BCH-RPT-0003-20261221"
type: "REPORT"
domain: "BCH"
title: "macOS ARM64 (Apple M2) cross-language benchmark on virc 2026.2.101"
status: "DRAFT"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "benchmarks"
  - "papers/BCH"
related:
  issues: []
  plans: []
  reports: []
supersedes: null
superseded_by: null
tags:
  - "benchmark"
  - "baseline"
  - "clean-power"
---

# BCH-RPT-0003-20261221 — macOS ARM64 (Apple M2) cross-language benchmark on virc 2026.2.101

## 1. Executive Summary

Kết quả chạy tự động `19` bài benchmark qua `benchmarks/run.py` trên `Apple M2` với `virc 2026.2.101 (self-hosted)` (commit `c0c6febe`).

## 2. Environment

| Field | Value |
|---|---|
| Host CPU | Apple M2 |
| OS / Arch | Darwin 27.3.0 (arm64) |
| Power State / Low Power Mode | CLEAN (`lowpowermode = 0`, Battery Power) |
| `virc` version | virc 2026.2.101 (self-hosted) |
| `clang` / `clang++` version | Apple clang version 21.0.0 (clang-2100.1.1.101) |
| `rustc` version | rustc 1.94.0 (4a4ef493e 2026-03-02) |
| `go` version | go version go1.26.1 darwin/arm64 |
| Git revision | `c0c6febe` |

## 3. Methodology & Compliance

- Tuân thủ `BCH-SPC-0001` và `BCH-SPC-0002`.
- Toàn bộ `19/19` bài đã vượt qua xác minh output oracle trước khi tính giờ.
- Đo theo vòng tròn xen kẽ (interleaved), xếp hạng theo Median (ms).

## 4. Results Summary

| Code | Benchmark | Vir (`-O3`) | C (`-O3`) | C++ (`-O3`) | Rust (`-O3`) | Go | Ratio (Vir / Best) |
|---|---|---:|---:|---:|---:|---:|---:|
| `BCH-001` | Sieve of Eratosthenes | 198.22 ms | 163.00 ms | 163.19 ms | 202.61 ms | 184.67 ms | 1.22x |
| `BCH-002` | Dense f64 Matrix Multiplication | 173.33 ms | 162.65 ms | 162.95 ms | 164.16 ms | 342.33 ms | 2.24x |
| `BCH-003` | Recursive Binary Fibonacci | 334.02 ms | 279.97 ms | 279.09 ms | 287.52 ms | 324.03 ms | 1.20x |
| `BCH-004` | Binary Trees Allocation & Traversal | 353.02 ms | 889.92 ms | 994.67 ms | 1069.20 ms | 1089.00 ms | 1.77x |
| `BCH-005` | Hoare In-Place Quicksort | 349.91 ms | 323.67 ms | 327.32 ms | 328.98 ms | 344.62 ms | 1.08x |
| `BCH-006` | Mandelbrot Set (Scalar f64) | 1038.09 ms | 746.93 ms | 748.64 ms | 820.48 ms | 766.66 ms | 1.39x |
| `BCH-007` | Open-Addressing Hash Table | 65.58 ms | 47.07 ms | 46.34 ms | 48.97 ms | 59.88 ms | 1.42x |
| `BCH-008` | Fannkuch-Redux | 163.45 ms | 157.61 ms | 156.57 ms | 172.54 ms | 156.92 ms | 1.04x |
| `BCH-009` | N-Body Planetary Simulation | 238.09 ms | 134.05 ms | 134.65 ms | 195.99 ms | 215.24 ms | 1.78x |
| `BCH-010` | CRC-32 IEEE Table-Driven Checksum | 1448.34 ms | 1261.24 ms | 1264.72 ms | 1263.18 ms | 1295.65 ms | 1.15x |
| `BCH-011` | SHA-256 Block Compression | 294.56 ms | 237.81 ms | 237.67 ms | 255.48 ms | 244.20 ms | 1.24x |
| `BCH-012` | Spectral Norm | 146.48 ms | 185.93 ms | 186.33 ms | 146.01 ms | 190.21 ms | 1.00x |
| `BCH-013` | Collatz Stopping Time | 702.92 ms | 723.83 ms | 720.12 ms | 718.20 ms | 803.18 ms | 1.00x |
| `BCH-014` | ASCII Word Count & FNV-1a Hash Table | 165.81 ms | 107.30 ms | 106.89 ms | 125.11 ms | 144.15 ms | 1.55x |
| `BCH-015` | Dijkstra Shortest Path (Binary Min-Heap) | 47.84 ms | 22.74 ms | 22.99 ms | 23.89 ms | 34.15 ms | 2.10x |
| `BCH-016` | 16-Opcode Register Bytecode VM | 196.07 ms | 110.01 ms | 109.79 ms | 113.86 ms | 150.27 ms | 1.79x |
| `BCH-017` | 4-Sphere Raytracer (entity Vec3 / SROA) | 22.73 ms | 12.80 ms | 12.49 ms | 14.31 ms | 16.43 ms | 1.82x |
| `BCH-018` | 2D Jacobi 5-Point Stencil | 22.43 ms | 15.65 ms | 15.49 ms | 21.45 ms | 58.73 ms | 1.45x |
| `BCH-019` | STREAM Triad Memory Bandwidth | 97.79 ms | 94.67 ms | 94.39 ms | 94.54 ms | 162.81 ms | 1.04x |

## 5. Analysis & Findings

- `OBSERVED`: Số liệu được thu thập tự động bằng `benchmarks/run.py` tại `2026-12-21T04:45:42`.

## 6. Known Limitations

- Trạng thái nguồn điện lúc đo: CLEAN (`lowpowermode = 0`, Battery Power).

## 7. Follow-up Issues

- Xem `BCH-ISS-0001` và danh sách `VIRC-ISS-*` đang mở.

## 8. Conclusion

BASELINE_RECORDED

## 9. Related Papers

### Specifications

- `BCH-SPC-0001`
- `BCH-SPC-0002`

### Issues

- None linked yet.

## 10. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Generated benchmark report `BCH-RPT-0003-20261221` via `benchmarks/run.py --emit-report`. |
