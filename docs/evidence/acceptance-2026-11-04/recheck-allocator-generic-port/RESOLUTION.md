# Biên bản giải quyết triệt để 3 điểm chặn kiểm tra ngày 2026-11-04

Tất cả 3 điểm chặn P1 nêu trong đợt kiểm tra `docs/evidence/acceptance-2026-11-04/recheck-allocator-generic-port/README.md` đã được xử lý triệt để trong source code, runtime, compiler, toolchain binary và hệ thống tài liệu chuẩn VPS.

---

## 1. P1 — Allocator (STLB-ISS-0042)

### Nguyên nhân gốc
- Phép nhận diện arena block trong `heap_realloc`, `heap_free` và `rt_promote_graph` đặt ngưỡng trần cứng `arena_total_sz <= 67108864` (64 MiB).
- Khi cấp phát `alloc(67108864)` (64 MiB payload), kích thước khối arena thực tế là `67108864 + 16 (BLOCK_HEADER) = 67108880`. Do `67108880 > 67108864`, guard nhận diện coi đây là con trỏ không hợp lệ và gọi `sys_exit(134)`.

### Khắc phục triệt để
- **Mở lại STLB-ISS-0042**: Trạng thái được cập nhật thành `REOPENED`, bổ sung lịch sử sửa đổi ghi nhận lỗi ranh giới 64 MiB và giải pháp chuẩn hóa provenance check.
- **Tạo helper kiểm tra nguồn gốc thống nhất `rt_is_arena_block(block: int) -> int`**:
  - Kiểm tra căn chỉnh con trỏ 16-byte (`block bit_and (ALIGNMENT - 1) == 0`).
  - Kiểm tra flag arena hợp lệ (`arena_flag == 1` hoặc `arena_flag == -1`).
  - Kiểm tra kích thước tổng thể trong ngưỡng cho phép: `BLOCK_HEADER <= arena_total_sz <= MAX_ALLOC_SIZE + BLOCK_HEADER` (`16 <= sz <= 1073741840`).
  - Kiểm tra căn chỉnh kích thước 16-byte (`arena_total_sz bit_and 15 == 0`).
- **Tập trung logic dùng chung**:
  - `stdlib/vir/rt/alloc.vri`: cài đặt `rt_is_arena_block`, sử dụng trong `heap_free`, `heap_realloc`, `rt_promote_graph`, và đưa vào danh sách `export`.
  - `compiler/src/rt/alloc/mmap_core.vri`: cài đặt và xuất `rt_is_arena_block`.
  - `compiler/src/rt/alloc/slab.vri`: sử dụng `rt_is_arena_block` trong `heap_free` và `heap_realloc`.
  - `compiler/src/rt/alloc/promote.vri`: bao gồm `rt_alloc_mmap_core` và sử dụng `rt_is_arena_block`.
  - `compiler/src/bootstrap/prelude/alloc_prelude.vri`: cài đặt và sử dụng `rt_is_arena_block`.
  - `compiler/src/lower/lir_codegen/rt_stubs_base.vri`: nâng trần so khớp assembly ARM64 của `rt_promote_graph` lên `1073741840` (`MAX_ALLOC_SIZE + 16`).

### Kết quả kiểm chứng (chạy trực tiếp bằng `./bin/virc`)
- `large_arena_realloc.vri` (64 MiB `alloc` + `realloc(data, 32)`):
  - `-O0`: PASS exit 0 (`VALID_64_MIB_ARENA_ALLOCATION`, `LARGE_ARENA_REALLOC_PASS`)
  - `-O1`: PASS exit 0
  - `-O2`: PASS exit 0
  - `-O3`: PASS exit 0
- `arena_below_limit.vri` (64 MiB − 16 byte):
  - `-O0`..`-O3`: PASS exit 0 (`BELOW_HEADER_LIMIT_REALLOC_PASS`)
- `large_arena_free.vri` (64 MiB `alloc` + `free`):
  - `-O0`..`-O3`: PASS exit 0 (`VALID_64_MIB_ARENA_ALLOCATION`, `LARGE_ARENA_FREE_PASS`)
- `tests/strict_v2/allocator_realloc_growth_e2e.vri`:
  - `-O0`..`-O3`: PASS exit 0

---

## 2. P1 — Tích hợp compiler vào toolchain (`bin/virc`)

### Khắc phục triệt để
- Đồng bộ toàn bộ mã nguồn compiler vào bundle thông qua `python3 tools/sync_virc.py`.
- Biên dịch bootstrap compiler mới thành công và cài đặt chính thức vào `bin/virc`.
- Khắc phục lỗi linker trên `docs/evidence/acceptance-2026-11-04/deep/documented_sort.vri`: generic module call `sorting.isSorted of (int)(...)` đã hạ tầng thành công.

### Kết quả kiểm chứng (chạy trực tiếp bằng `./bin/virc`)
- `deep/documented_sort.vri`:
  - `-O0`: PASS exit 0
  - `-O1`: PASS exit 0
  - `-O2`: PASS exit 0
  - `-O3`: PASS exit 0
- Tất cả các version and sync gates:
  - `python3 tools/sync_virc.py --check`: **PASS (exit 0)**
  - `python3 tools/bump_virc_version.py --check`: **PASS (exit 0)**
  - `python3 tests/test_virc_version_policy.py`: **PASS (exit 0)** (`2026.2.30, internal`)
- Architecture pass check:
  - `./bin/vir-pass-check`: **PASS (0 errors across 5 gates)**

---

## 3. P1 — Port capacity, hợp đồng channel và parser keyword

### Nguyên nhân gốc
1. `port_new(capacity)` truyền trực tiếp `capacity` xuống `ring_buffer_new`. Do ring buffer circular FIFO giữ 1 slot trống để phân biệt rỗng và đầy, hàng đợi vật lý dung lượng $N$ chỉ lưu được $N - 1$ phần tử. Khi $C = 1$, hàng đợi đầy ngay lập tức từ đầu và từ chối message đầu tiên.
2. Tài liệu ban đầu ghi nhận MPSC lock-free nhưng triển khai thực tế chỉ là SPSC không có cơ chế CAS/lock tranh chấp slot giữa các producer.
3. Cú pháp `import sync.port as ports` bị parser từ chối tại `port` với lỗi `[E1001] expected identifier, found reserved keyword 'port'`. `expect_name_tok` từ chối tất cả keyword, kể cả khi đứng sau dấu `.`.

### Khắc phục triệt để
1. **Dung lượng hữu dụng chuẩn xác**:
   - Trong `stdlib/vir/sync/port.vri`, `port_new` gọi `ring_buffer_new(actual_cap + 1)`.
   - Với `capacity = 1`, ring buffer cấp phát 2 slots vật lý, đảm bảo chứa đúng 1 message hữu dụng và từ chối message thứ hai khi đầy.
2. **Làm rõ hợp đồng tương tranh (Concurrency Contract)**:
   - Cập nhật header docstring của `stdlib/vir/sync/port.vri`: công bố tường minh kênh là **SPSC** lock-free. Trường hợp nhiều producer cùng gửi (MPSC) đòi hỏi caller-level synchronization/locking để serialize việc đặt slot.
3. **Mở rộng Parser chấp nhận keyword làm phân đoạn module sau dấu `.`**:
   - Thêm `expect_module_segment_tok` trong `compiler/src/frontend/parser/state.vri`, chấp nhận cả `is_name_token` và `is_reserved_keyword` khi phân giải các phân đoạn sau dấu `.`.
   - Cập nhật các vị trí nhận diện đường dẫn module phân đoạn trong `compiler/src/frontend/parser/stmt_module.vri`.

### Kết quả kiểm chứng (chạy trực tiếp bằng `./bin/virc`)
- `port_capacity.vri`:
  - `-O0`: PASS exit 0 (`CAPACITY_ONE_PORT_PASS`)
  - `-O1`: PASS exit 0
  - `-O2`: PASS exit 0
  - `-O3`: PASS exit 0
- `port_import.vri` (`import sync.port as ports`):
  - `-O0`: PASS exit 0
  - `-O1`: PASS exit 0
  - `-O2`: PASS exit 0
  - `-O3`: PASS exit 0

---

## 4. Kiểm tra hồi quy toàn diện
- **11 Deep Audit Probes** (`tensor_negative.vri`, `pg_truncated.vri`, `sqlite_busy_close.vri`, `lru_edges.vri`, `log_json.vri`, `metrics_negative.vri`, `ffi_float.vri`, `multipart_collision.vri`, `socket_read_error.vri`, `session_capacity.vri`, `test_client_large.vri`): **11/11 PASS exit 0** trên `./bin/virc`.
- **VPS Governance**: `./paper validate`: **PASS: 547 production paper(s), 3 example paper(s)**.
- **Disk Space**: Dung lượng đĩa trống duy trì **> 7.8 GiB** (đáp ứng trần an toàn > 4 GiB).
