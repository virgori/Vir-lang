---
id: "BCH-SPC-0001"
type: "SPEC"
domain: "BCH"
title: "Cross-Language Benchmark Methodology, Environment, and Reporting Rules"
version: "1.0.0"
language: "vi"
spec_class: "CONTRACT"
aliases: []
status: "ACTIVE"
created: "2026-12-18"
updated: "2026-12-18"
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
  - "methodology"
  - "governance"
  - "vps"
---

# BCH-SPC-0001 — Cross-Language Benchmark Methodology, Environment, and Reporting Rules

## 1. Mục đích và phạm vi

Đặc tả này quy định **chuẩn đo đạc, quy tắc công bằng, điều kiện môi trường, kiểm chứng kết quả (oracle) và quy cách báo cáo** cho toàn bộ bộ benchmark đa ngôn ngữ (`Vir` so với `C`, `C++`, `Rust`, `Go`) nằm tại `benchmarks/` và hệ thống tài liệu VPS thuộc miền `BCH`.

Mọi báo cáo `BCH-RPT-<NNNN>-<YYYYMMDD>` và mọi quyết định mở `VIRC-ISS` dựa trên số liệu benchmark **PHẢI** tuân thủ hợp đồng này.

## 2. Cấu trúc thư mục và phân tách trách nhiệm

```text
benchmarks/
├── README.md                  # Hướng dẫn vận hành, liên kết tới BCH-SPC-* và báo cáo mới nhất
├── REGISTRY.yaml              # Sổ đăng ký máy đọc được (machine-readable) của toàn bộ bài benchmark
├── run.py                     # Bộ chạy chuẩn (preflight, compile, verify oracle, đo xen kẽ, xuất JSON/BCH-RPT)
└── suite/
    └── <slug>/                # Mỗi bài benchmark một thư mục độc lập
        ├── module.list        # Đăng ký module Vir theo chuẩn vir-module-list
        ├── <slug>.vri         # Bản Vir chuẩn (cộng biến thể như <slug>_tensor.vri nếu có)
        ├── <slug>.c           # Bản C đối chứng
        ├── <slug>.cpp         # Bản C++ đối chứng
        ├── <slug>.rs          # Bản Rust đối chứng
        └── <slug>.go          # Bản Go đối chứng

papers/BCH/
├── specs/                     # BCH-SPC-NNNN (quy tắc đo và đặc tả thuật toán)
├── issues/                    # BCH-ISS-NNNN (lỗi harness, công bằng, thiếu coverage)
├── plans/                     # BCH-PLN-NNNN (kế hoạch mở rộng/cải tiến hệ thống benchmark)
└── reports/                   # BCH-RPT-NNNN-YYYYMMDD (báo cáo kết quả đo theo ngày)
```

Artifact biên dịch (`.benchmarks/build/`) và log thô (`.benchmarks/results/`) **KHÔNG ĐƯỢC** commit vào Git và phải nằm trong `.gitignore`.

## 3. Quy tắc môi trường và tiền kiểm (Environment Preflight)

Để đảm bảo độ lặp lại và tránh nhiễu lịch CPU (đặc biệt giữa nhân P-core và E-core trên Apple Silicon):

1. **Nguồn điện và chế độ tiết kiệm pin**:
   - Trên macOS, runner **PHẢI** kiểm tra `pmset -g` (`lowpowermode`) trước khi chạy đo chính thức.
   - Khi `lowpowermode = 1`, runner **PHẢI** từ chối chạy chế độ báo cáo chính thức (`official`), trừ khi người dùng truyền cờ tường minh `--allow-low-power` (và báo cáo sinh ra **PHẢI** gắn nhãn cảnh báo `DEGRADED_POWER_MODE` trong mục `Environment` và `Known Limitations`).
   - Khuyến nghị cắm nguồn AC và đóng ứng dụng nặng CPU trước khi đo.
2. **Siêu dữ liệu bắt buộc trong mọi báo cáo**:
   - Tên CPU (`machdep.cpu.brand_string` hoặc `/proc/cpuinfo`), OS/Arch (`uname -a`), trạng thái nguồn điện/Low Power Mode.
   - Phiên bản chính xác của toàn bộ trình biên dịch: `virc --version`, `clang --version`, `clang++ --version`, `rustc --version`, `go version`.
   - Mã commit Git (`git rev-parse --short HEAD`) và trạng thái dirty nếu có.

## 4. Quy tắc biên dịch (Compilation Policy)

Mọi ngôn ngữ tham gia so sánh ở mức tối ưu phát hành chuẩn (`-O3`):

| Ngôn ngữ | Lệnh biên dịch chuẩn | Ghi chú |
|---|---|---|
| **Vir** | `./bin/virc -O3 -q <src.vri> -o <out>` | Không truyền cờ ẩn đặc thù trừ khi ghi rõ là biến thể riêng (ví dụ `--enable-loop-tiling-phase2`) |
| **C** | `clang -O3 <src.c> -lm -o <out>` | Dùng libc/libm hệ thống chuẩn |
| **C++** | `clang++ -O3 -std=c++20 <src.cpp> -o <out>` | C++20 chuẩn |
| **Rust** | `rustc -C opt-level=3 <src.rs> -o <out>` | Không `unsafe` bỏ bounds-check trừ khi tách biến thể riêng |
| **Go** | `go build -o <out> <src.go>` | Bật tối ưu mặc định của Go toolchain |

- **Tách biệt thời gian biên dịch và thời gian chạy**: thời gian biên dịch (`compile_ms`) và kích thước binary (`size_bytes`) được đo và ghi riêng; **KHÔNG** gộp vào thời gian thực thi trừ bài benchmark `compile-time`.

## 5. Quy tắc công bằng thuật toán (Algorithmic Fairness)

1. **Chống constant-folding toàn cục**: Mọi bài benchmark **PHẢI** nhận tham số kích thước (`N`, `steps`, `blocks`, ...) qua đối số dòng lệnh (`argv[1]` / `get_arg(1)`) để trình biên dịch không thể tính trước kết quả lúc compile.
2. **Tương đương thuật toán**: Tất cả các ngôn ngữ ở cấu hình tiêu chuẩn (`default`) **PHẢI** cài đặt cùng một thuật toán, cùng độ phức tạp tiệm cận, cùng kiểu dữ liệu cơ sở (`i64`/`f64`/`u32`/`u8`), và cùng bộ sinh dữ liệu định trước (PRNG seed cố định) quy định trong `BCH-SPC-0002`.
3. **Biến thể đặc thù ngôn ngữ (`variants`)**:
   - Những đặc tính native của ngôn ngữ (như `tensor **`, `tensor ><`, hoặc `arena:` của Vir) **ĐƯỢC PHÉP** đo song song nhưng **PHẢI** ghi nhãn biến thể rõ ràng (`vir_tensor_fma`, `vir_arena`, `c_arena`) và đối chiếu tường minh với cả bản tương đương lẫn bản idiomatic của ngôn ngữ khác.
   - Không được trộn biến thể đặc thù với bản tiêu chuẩn mà không chú thích.

## 6. Quy tắc xác minh kết quả (Oracle Verification)

Trước khi bắt đầu bất kỳ vòng đo thời gian nào:

1. Runner **PHẢI** thực thi mọi binary với đối số đo và so sánh `stdout` (đã trim) với `expected_output` khai báo trong `benchmarks/REGISTRY.yaml` và `BCH-SPC-0002`.
2. Nếu có sai lệch:
   - Bài số nguyên / bitwise / đếm / cấu trúc dữ liệu: **BẮT BUỘC khớp từng bit (bit-exact)** — sai khác dù 1 đơn vị là **FAIL** và phải dừng bài đo đó ngay.
   - Bài số thực nhạy FMA contraction (như Mandelbrot `BCH-006`): chỉ được phép sai lệch trong dung sai `oracle_tolerance` đã khai báo tường minh trong `BCH-SPC-0002` và `REGISTRY.yaml` (ví dụ `±1` pixel biên trên 16 triệu pixel do FMA), và phải ghi chú rõ trong báo cáo.

## 7. Quy tắc lấy mẫu và thống kê (Measurement Protocol)

1. **Warmup**: Tối thiểu `1–2` lượt chạy làm nóng cho mỗi binary trước khi tính giờ (loại nhiễu cold cache / page fault lần đầu).
2. **Đo xen kẽ (Interleaved Execution)**: Thay vì chạy hết 10 lượt của ngôn ngữ A rồi mới sang ngôn ngữ B, runner **PHẢI** chạy theo vòng tròn xen kẽ (`for run in 1..R: for lang in langs: measure(lang)`) để san đều ảnh hưởng nhiệt (thermal throttling) và nhiễu nền hệ điều hành.
3. **Số lượt đo tối thiểu**:
   - Chế độ `--smoke`: `1` warmup + `1` lượt đo (chỉ xác minh harness & oracle, **KHÔNG** dùng để lập báo cáo chính thức).
   - Chế độ chính thức (`official`): tối thiểu `2` warmup + `7` lượt đo xen kẽ (khuyến nghị `10` lượt cho bài < 500 ms).
4. **Thống kê bắt buộc**:
   - **Chỉ số chính để xếp hạng và tính tỉ lệ (`Ratio`)**: **Median (ms)** (kháng nhiễu ngoại lai tốt hơn Mean).
   - **Chỉ số bổ trợ bắt buộc**: `Min (ms)`, `Max (ms)`, `Mean ± SD (ms)`, `Ratio = Median / Fastest_Median`, `Binary Size (KB/MB)`.
   - **Chỉ số miền chuyên biệt** (khi áp dụng): `GFLOP/s` (MatMul), `MB/s` (CRC32/SHA-256), `GB/s` (STREAM), `Peak RSS (MB)` (Binary Trees & bài kiểm tra bộ nhớ, đo qua `/usr/bin/time -l` trên macOS hoặc `/usr/bin/time -v` trên Linux).

## 8. Quy cách định danh và báo cáo trong VPS

Theo **VPS v1.2.0** (`papers/STANDARD.md`):

- **Đặc tả quy tắc & thuật toán**: `BCH-SPC-<NNNN>` (nằm tại `papers/BCH/specs/`).
- **Vấn đề về harness / công bằng / mở rộng suite**: `BCH-ISS-<NNNN>` (nằm tại `papers/BCH/issues/`).
- **Vấn đề tối ưu trình biên dịch phát hiện từ benchmark**: mở `VIRC-ISS-<NNNN>` (thuộc miền `VIRC`, không trùng lặp với `BCH-ISS`), kèm bằng chứng assembly `-O3 -S` và liên kết tới `BCH-RPT` tương ứng.
- **Báo cáo kết quả đo theo ngày**: **`BCH-RPT-<NNNN>-<YYYYMMDD>`** (nằm tại `papers/BCH/reports/`), với `<NNNN>` là mã số thứ tự tăng đơn điệu 4 chữ số và `<YYYYMMDD>` là ngày chạy ISO.
  - Mọi báo cáo `BCH-RPT` phải dùng mẫu `papers/templates/BCH_REPORT.md`, kết luận bằng đúng một nhãn chuẩn (`BASELINE_RECORDED`, `REGRESSION_DETECTED`, `READY_FOR_CLOSE`, `REQUIRES_FOLLOWUP`, `PARTIALLY_RESOLVED`, hoặc `FAILED_VERIFICATION`), và vượt qua `./paper registry --check` + `./paper validate`.

## 9. Revision History

| Date | Version | Summary |
|---|---|---|
| 2026-12-18 | 1.0.0 | Ban hành chuẩn phương pháp luận, quy tắc môi trường, xác minh oracle và quy cách báo cáo `BCH-RPT-<NNNN>-<YYYYMMDD>` theo VPS v1.2.0. |
