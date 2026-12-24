---
id: "BCH-SPC-0002"
type: "SPEC"
domain: "BCH"
title: "Canonical Cross-Language Benchmark Algorithm Specifications"
version: "1.0.0"
language: "vi"
spec_class: "ALGORITHM"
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
  - "algorithms"
  - "oracle"
  - "specification"
---

# BCH-SPC-0002 — Canonical Cross-Language Benchmark Algorithm Specifications

## 1. Phạm vi

Đặc tả này định nghĩa chuẩn thuật toán, đầu vào mặc định, biến thể hợp lệ và **output oracle chuẩn** cho toàn bộ 19 bài benchmark tiêu chuẩn (`BCH-001` đến `BCH-019`) trong `benchmarks/suite/` (được lập chỉ mục tại `benchmarks/REGISTRY.yaml`), tuân thủ quy tắc đo của `BCH-SPC-0001`.

## 2. Danh mục chuẩn 19 bài benchmark (`BCH-001` – `BCH-019`)

| Mã | Slug | Nhóm kiểm thử | Đầu vào chuẩn (`argv[1]`) | Oracle đầu ra (`stdout`) | Sai số cho phép |
|---|---|---|---|---|---|
| `BCH-001` | `sieve` | Vòng lặp nguyên & ghi byte bước nhảy | `50000000` | `3001134\n72619548630277` | Exact |
| `BCH-002` | `matmul` | Đại số tuyến tính `f64`, SIMD, `tensor ** / ><` | `1024` | `16106091552\n15333\n15369` | Exact |
| `BCH-003` | `fib` | Đệ quy nhị phân, TCO/TRE, stack-guard | `40` | `102334155` | Exact |
| `BCH-004` | `bintrees` | Cấp phát/thu hồi cây nhị phân (`arena:` vs heap) | `18` | `1048575\n8126464\n8323072\n8372224\n8384512\n8387584\n8388352\n8388544\n8388592\n524287` | Exact |
| `BCH-005` | `qsort` | Sắp xếp chia để trị, nhánh & cache | `5000000` | `1\n216\n1074224344\n2147482972` | Exact |
| `BCH-006` | `mandelbrot` | Số thực `f64` scalar thuần, thanh ghi FPU | `4000` | `6358034` *(hoặc `6358035` không FMA)* | `±1` pixel |
| `BCH-007` | `hashtable` | Bảng băm open-addressing, truy cập ngẫu nhiên | `10000000` | `524288\n2621429987904` | Exact |
| `BCH-008` | `fannkuch` | Hoán vị, đảo mảng nhỏ, nhánh dày | `10` | `73196\n38` | Exact |
| `BCH-009` | `nbody` | Mô phỏng `f64`, `sqrt`, chia số thực | `5000000` | `-169075163\n-169083133` | Exact |
| `BCH-010` | `crc32` | Quét byte tuần tự, chuỗi phụ thuộc tra bảng | `8` | `2033052197` | Exact |
| `BCH-011` | `sha256` | Mật mã 32-bit bitwise, rotate, áp lực thanh ghi | `1000000` | `394436047\n1652673552\n573606844` | Exact |
| `BCH-012` | `spectral` | Tích ma trận–vector `f64`, `fdiv`, inlining | `2000` | `1274224152` | Exact |
| `BCH-013` | `collatz` | Nhánh khó đoán, if-conversion (`csel`/`csinc`) | `5000000` | `740438133\n596\n3732423` | Exact |
| `BCH-014` | `wordcount` | Quét văn bản ASCII, FNV-1a, so chuỗi & hash | `33554432` | `6101505\n42705\n4032` | Exact |
| `BCH-015` | `dijkstra` | Đồ thị thưa & binary min-heap, truy cập rời rạc | `200000` | `24473830\n175` | Exact |
| `BCH-016` | `vm` | Bytecode VM 16 opcode, Jump Table (`case`) | `10000000` | `1679159690` | Exact |
| `BCH-017` | `raytrace` | Raytracer `entity Vec3`, SROA & struct value | `1024` | `652620\n99516626` | Exact |
| `BCH-018` | `stencil` | 2D Jacobi Stencil 5 điểm `f64`, SIMD & tiling | `512` | `641563690` | Exact |
| `BCH-019` | `stream` | STREAM Triad `a[i] = b[i] + q*c[i]`, băng thông RAM | `10000000` | `7\n7` | Exact |

## 3. Quy chuẩn chi tiết từng bài toán

### 3.1 Nhóm vòng lặp nguyên, mảng và nhánh (`BCH-001`, `BCH-005`, `BCH-008`, `BCH-013`, `BCH-016`)
- **`BCH-001` (`sieve`)**: Sàng Eratosthenes mảng byte kích thước `N + 1` (`0` = nguyên tố, `1` = hợp số), đánh dấu từ `j = i * i` bước nhảy `i` cho `i * i <= N`; in số lượng và tổng 64-bit các số nguyên tố.
- **`BCH-005` (`qsort`)**: Sinh `N` số 64-bit bằng LCG `seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF` (seed khởi tạo `123456789`); sắp xếp bằng Hoare Quicksort in-place chọn pivot ở giữa, đệ quy nhánh ngắn trước; kiểm tra tính đơn điệu tăng và in `sorted`, `arr[0]`, `arr[N/2]`, `arr[N-1]`.
- **`BCH-008` (`fannkuch`)**: Thuật toán Fannkuch-redux chuẩn Benchmarks Game trên `n` phần tử `0..n-1`; in `checksum` luân phiên dấu và `maxFlips`.
- **`BCH-013` (`collatz`)**: Với mọi `start` từ `1` đến `N`, lặp `n = (n & 1 == 0) ? (n >> 1) : (3 * n + 1)` tới `1`; in `totalSteps`, `maxSteps`, `bestStart`.
- **`BCH-016` (`vm`)**: Máy ảo 16 thanh ghi 64-bit với đúng 16 opcode đặc (`0..15`: `HALT`, `LOADI`, `MOV`, `ADD`, `SUB`, `MUL`, `XOR`, `AND`, `OR`, `SHLI`, `SHRI`, `ANDI`, `INC`, `DEC`, `JZ`, `JNZ`) phân phối qua `case`/`switch`/`match`, chạy `iters` vòng lặp (~120M lệnh khi `iters = 10000000`); in `regs[2]`.

### 3.2 Nhóm số thực `f64`, đại số tuyến tính và SIMD (`BCH-002`, `BCH-006`, `BCH-009`, `BCH-012`, `BCH-017`, `BCH-018`, `BCH-019`)
- **`BCH-002` (`matmul`)**: Ma trận `f64` `N × N`, `A[i,j] = (3i + j) mod 7`, `B[i,j] = (i + 5j) mod 11`.
  - Bản tiêu chuẩn (`default`): vòng lặp `i-k-j` trên mảng phẳng.
  - Biến thể Vir native: `matmul_tensor.vri` (`tensor[f64; 1024, 1024]` với `**`) và `matmul_fma.vri` (với `><`).
  - Đơn vị thông lượng: `GFLOP/s = 2 * N^3 / seconds / 1e9`.
- **`BCH-006` (`mandelbrot`)**: Lưới `N × N` trên `[-1.5, 0.5] × [-1.0, 1.0]`, `maxIter = 50`, điều kiện thoát `zr² + zi² > 4.0`; in số điểm nằm trong tập. Cho phép sai lệch `±1` pixel giữa mã có/không có FMA contraction.
- **`BCH-009` (`nbody`)**: Hệ 5 thiên thể (Mặt Trời, Sao Mộc, Sao Thổ, Sao Thiên Vương, Sao Hải Vương) chuẩn Benchmarks Game, bước thời gian `dt = 0.01`, `steps = 5000000`; in `int64(energy * 1e9)` trước và sau mô phỏng.
- **`BCH-012` (`spectral`)**: Chuẩn phổ ma trận vô hạn `A(i,j) = 1 / ((i+j)(i+j+1)/2 + i + 1)`, 10 vòng `AtAv(u -> v)` và `AtAv(v -> u)`, in `int64(sqrt(vBv / vv) * 1e9)`.
- **`BCH-017` (`raytrace`)**: Dựng tia `N × N` với 4 hình cầu cố định và nguồn sáng khuếch tán, **bắt buộc dùng kiểu cấu trúc giá trị `Vec3(x, y, z: f64)`** (`entity Vec3` trong Vir, `struct Vec3` trong C/C++/Rust/Go) cùng các hàm `vecAdd`, `vecSub`, `vecScale`, `vecDot`, `vecNorm`, `hitSphere`; in `hitCount` và `totalShade`.
- **`BCH-018` (`stencil`)**: Lưới nhiệt 2D `N × N` (biên trên `100.0`, biên trái `50.0`), 200 bước Jacobi 5 điểm `dst[r,c] = 0.25 * (up + down + left + right)` với hoán đổi buffer `src/dst`; in `int64(checksum * 1000)`. Hỗ trợ biến thể Vir `stencil_tiled` biên dịch với `--enable-loop-tiling-phase2`.
- **`BCH-019` (`stream`)**: STREAM Triad `a[i] = b[i] + 3.0 * c[i]` trên `N` phần tử `f64` (`b=1.0`, `c=2.0`) lặp `20` lượt; in `a[0]` và `a[N-1]`. Đơn vị thông lượng: `GB/s = 20 * 3 * 8 * N / seconds / 1e9`.

### 3.3 Nhóm đệ quy, bộ nhớ, cấu trúc dữ liệu, văn bản và bitwise (`BCH-003`, `BCH-004`, `BCH-007`, `BCH-010`, `BCH-011`, `BCH-014`, `BCH-015`)
- **`BCH-003` (`fib`)**: Đệ quy nhị phân thuần `fib(n) = fib(n-1) + fib(n-2)` (`n <= 1 -> n`), không memoization.
- **`BCH-004` (`bintrees`)**: Binary Trees chuẩn Benchmarks Game (`minDepth = 4`, `maxDepth = 18`). Bắt buộc ghi nhận **Peak RSS (MB)** kèm thời gian chạy. Gồm các biến thể:
  - `vir` (`arena:` theo đúng thiết kế Vir), `c` (`malloc/free`), `cpp` (`new/delete`), `rust` (`Box`), `go` (GC).
  - Biến thể đối chiếu arena-vs-arena: `c_arena` (C tự viết bump arena).
- **`BCH-007` (`hashtable`)**: Bảng băm open-addressing tuyến tính `1,048,576` slot (load factor 0.5), `10,000,000` thao tác đếm khóa sinh bằng LCG (seed `987654321`, nhân Knuth `2654435761 >> 12`); in `distinctCount` và `weightedSum`.
- **`BCH-010` (`crc32`)**: CRC-32 IEEE (đa thức `0xEDB88320`) dùng bảng tra 256 phần tử trên buffer `64 MB` định trước chạy `passes` lượt (mặc định `8` lượt = `512 MB`); không dùng lệnh CRC phần cứng. Đơn vị: `MB/s`.
- **`BCH-011` (`sha256`)**: Chuẩn nén khối SHA-256 64 vòng trên `blocks` khối 64 byte (`1,000,000` khối = `64 MB`), không dùng lệnh SHA phần cứng; in `h0`, `h1`, `h7`. Đơn vị: `MB/s`.
- **`BCH-014` (`wordcount`)**: Sinh `32 MB` văn bản ASCII giả lập định trước (từ dài 3–6 ký tự `'a'..'h'`, LCG seed `135792468`), quét từng byte tách từ, băm FNV-1a 32-bit, so khớp slice bằng hàm `eqSlice` và đếm tần suất trong bảng băm `131,072` slot; in `wordCount`, `distinctCount`, `maxFreq`.
- **`BCH-015` (`dijkstra`)**: Đồ thị có hướng thưa `N` đỉnh, bậc ra `4` (`800,000` cạnh khi `N = 200000`, LCG seed `246813579`), tìm đường đi ngắn nhất từ đỉnh `0` bằng binary min-heap tự cài đặt; in `sumDist` và `maxDist`.

## 4. Các bài benchmark legacy giữ nguyên tương thích

Hai thư mục hiện có trước khi ban hành `BCH-SPC-0002` được giữ nguyên vị trí và đăng ký ở nhóm `legacy` trong `benchmarks/REGISTRY.yaml`:
- `benchmarks/count-billion/`
- `benchmarks/virgex-regex/`

## 5. Revision History

| Date | Version | Summary |
|---|---|---|
| 2026-12-18 | 1.0.0 | Ban hành đặc tả thuật toán và oracle chuẩn cho 19 bài benchmark `BCH-001`–`BCH-019`. |
