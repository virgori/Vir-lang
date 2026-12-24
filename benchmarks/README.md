# Vir Cross-Language Benchmark Suite (`benchmarks/`)

Bộ benchmark chuẩn hóa so sánh hiệu năng trình biên dịch **`virc` (`-O3`)** với **C (`clang -O3`)**, **C++ (`clang++ -O3`)**, **Rust (`rustc -C opt-level=3`)**, và **Go (`go build`)**, được quản trị trực tiếp dưới chuẩn **VIR Paper Standard (VPS v1.2.0 — miền `BCH`)**.

## Tài liệu chuẩn trong VPS (`papers/BCH/`)

| Tài liệu | Vai trò | Đường dẫn |
|---|---|---|
| **`BCH-SPC-0001`** | Quy tắc môi trường, công bằng, xác minh oracle, thống kê và quy cách báo cáo | [BCH-SPC-0001](../papers/BCH/specs/BCH-SPC-0001_cross_language_benchmark_methodology_environment_and_reporting_rules.md) |
| **`BCH-SPC-0002`** | Đặc tả chuẩn 19 thuật toán (`BCH-001`–`BCH-019`) và output oracle | [BCH-SPC-0002](../papers/BCH/specs/BCH-SPC-0002_canonical_cross_language_benchmark_algorithm_specifications.md) |
| **`BCH-ISS-0001`** | Theo dõi đợt đo clean-power (`lowpowermode = 0`) & mở rộng suite | [BCH-ISS-0001](../papers/BCH/issues/BCH-ISS-0001_capture_clean_power_baseline_and_expand_suite_coverage_for_cross_platform_and_co.md) |
| **`BCH-RPT-0001-20261218`** | Báo cáo baseline lịch sử 19 bài đầu tiên trên Apple M2 | [BCH-RPT-0001-20261218](../papers/BCH/reports/BCH-RPT-0001-20261218_initial_19_benchmark_cross_language_baseline_on_apple_m2.md) |

## Cấu trúc thư mục

```text
benchmarks/
├── README.md              # Tài liệu hướng dẫn này
├── REGISTRY.yaml          # Sổ đăng ký máy đọc được cho BCH-001..BCH-019 và legacy
├── run.py                 # Bộ chạy chuẩn: preflight, compile, verify oracle, đo xen kẽ, sinh BCH-RPT
├── suite/                 # 19 bài benchmark chuẩn đa ngôn ngữ (mỗi bài có module.list riêng)
│   ├── sieve/             # BCH-001
│   ├── matmul/            # BCH-002 (manual i-k-j, tensor **, tensor ><)
│   ├── fib/               # BCH-003
│   ├── bintrees/          # BCH-004 (arena:, C custom arena, malloc/free, Box, GC + Peak RSS)
│   ├── qsort/             # BCH-005
│   ├── mandelbrot/        # BCH-006
│   ├── hashtable/         # BCH-007
│   ├── fannkuch/          # BCH-008
│   ├── nbody/             # BCH-009
│   ├── crc32/             # BCH-010
│   ├── sha256/            # BCH-011
│   ├── spectral/          # BCH-012
│   ├── collatz/           # BCH-013
│   ├── wordcount/         # BCH-014
│   ├── dijkstra/          # BCH-015
│   ├── vm/                # BCH-016
│   ├── raytrace/          # BCH-017 (entity Vec3 / SROA)
│   ├── stencil/           # BCH-018 (default & --enable-loop-tiling-phase2)
│   └── stream/            # BCH-019 (STREAM Triad)
├── count-billion/         # Legacy microbenchmark (giữ nguyên tương thích)
└── virgex-regex/          # Legacy Virgex benchmark (giữ nguyên tương thích)
```

Binary biên dịch và JSON kết quả thô được đặt tại `.benchmarks/` (đã nằm trong `.gitignore`).

## Cách chạy (`benchmarks/run.py`)

Chạy từ thư mục gốc repository:

```sh
# 1. Kiểm tra tính toàn vẹn của REGISTRY.yaml và toàn bộ mã nguồn
./benchmarks/run.py --validate-registry

# 2. Chạy smoke test nhanh toàn bộ 19 bài (biên dịch + xác minh output khớp 100% giữa 5 ngôn ngữ)
./benchmarks/run.py --smoke

# 3. Chạy chọn lọc theo tên hoặc theo nhóm (integer, fp, simd, bitwise, branch, memory, recursion, datastruct, text, abstraction)
./benchmarks/run.py --bench sieve,matmul,sha256
./benchmarks/run.py --category fp

# 4. Chạy trọn bộ 19 bài và tự động sinh báo cáo VPS BCH-RPT-<NNNN>-<YYYYMMDD>
./benchmarks/run.py --all --emit-report --report-title "Clean-power Apple M2 baseline on virc 2026.2.93"
```

### Cảnh báo nguồn điện (`BCH-SPC-0001` §3)
- Trên macOS, `run.py` tự kiểm tra `pmset -g` (`lowpowermode`). Nếu máy đang bật **Low Power Mode**, chế độ đo chính thức sẽ từ chối chạy để tránh nhiễu P-core/E-core.
- Hãy tắt Low Power Mode và cắm sạc trước khi đo báo cáo chính thức. Chỉ truyền `--allow-low-power` khi cần chạy thử nhanh (báo cáo sẽ tự gắn nhãn `DEGRADED_POWER_MODE`).

## Quy trình thêm bài benchmark mới

1. Cập nhật đặc tả thuật toán và oracle vào `BCH-SPC-0002` (tăng phiên bản `minor`, ghi `Revision History`).
2. Thêm thư mục `benchmarks/suite/<slug>/` đầy đủ 5 ngôn ngữ + `module.list` (tên module dùng `camelCase`/lowercase, không dùng `snake_case`).
3. Đăng ký bài mới vào `benchmarks/REGISTRY.yaml` với mã `BCH-0XX` kế tiếp.
4. Chạy `./benchmarks/run.py --validate-registry && ./benchmarks/run.py --smoke --bench <slug>` và `./paper validate`.
