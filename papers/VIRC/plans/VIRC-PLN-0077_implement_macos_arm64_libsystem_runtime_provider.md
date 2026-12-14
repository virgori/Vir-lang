---
id: "VIRC-PLN-0077"
type: "PLAN"
domain: "VIRC"
title: "Implement macOS ARM64 LibSystem runtime provider"
status: "COMPLETED"
created: "2026-10-26"
updated: "2026-10-26"
owners:
  - "compiler"
components:
  - "target-model"
  - "arm64-codegen"
  - "darwin-runtime"
  - "mach-o"
  - "ffi"
related:
  issues:
    - "VIRC-ISS-0013"
  plans: []
  reports:
    - "VIRC-RPT-0092"
supersedes: null
superseded_by: null
tags:
  - "macos"
  - "arm64"
  - "libsystem"
  - "raw-syscall"
  - "runtime-provider"
  - "abi"
---

# VIRC-PLN-0077 — Implement macOS ARM64 LibSystem runtime provider

## 1. Objective

Triển khai đầy đủ phân nhánh hạ mã (lowering) và xuất nhị phân (emission) riêng biệt cho provider `RuntimeProvider.DarwinLibSystem` (`macos-arm64-libsystem`), phân biệt hoàn toàn với `RuntimeProvider.DarwinRawSyscall` (`macos-arm64`). Loại bỏ sự trùng lặp (byte-identical) giữa hai target bằng cách định tuyến các dịch vụ thời gian chạy tiêu chuẩn (standard runtime services: process startup, stack limit query, arena growth/allocation, console/file I/O, process exit, generic syscall) qua dynamic import stubs của `/usr/lib/libSystem.B.dylib` thay vì phát trực tiếp chỉ thị bẫy nhân Darwin `svc #0x80`. Đồng thời bảo toàn toàn vẹn hành vi và mã máy raw syscall của target `macos-arm64` cho môi trường bare-metal và bootstrap.

## 2. Source Issues

- `VIRC-ISS-0013`: macOS ARM64 LibSystem runtime provider is not distinct from raw syscalls (S1/P0).

## 3. Scope

### In Scope

- **Target Model & Module Metadata**:
  - Truyền `runtime_provider` từ `TargetSpec` vào `MCModule` và `EncodedModule` (`compiler/src/ir/mc/mc_module.vri`, `compiler/src/main/driver/pipeline/step_backend.vri`).
  - Phổ biến cờ toàn cục `g_lir_target_is_darwin_libsystem` trong hạ mã ARM64 (`compiler/src/lower/lir_codegen/types.vri`).
- **Khởi tạo và Đăng ký LibSystem Runtime Symbols**:
  - Tự động đăng ký và đánh dấu sử dụng các dynamic symbol của `/usr/lib/libSystem.B.dylib` (`write`, `exit`, `mmap`, `getrlimit`, `open`, `read`, `close`, `lseek`, `syscall`) khi target provider là `DarwinLibSystem` (`compiler/src/bootstrap/ffi_imports.vri`, `compiler/src/main/driver/pipeline/step_backend.vri`).
- **Hạ mã và Sinh máy ARM64 (`compiler/src/backend/mc_encoder_arm64.vri`)**:
  - Thêm helper phát lệnh gọi symbol động `arm64_emit_bl_symbol(cb, symbol)`.
  - Khối khởi động `_start`:
    - Thay thế bẫy raw `svc #0x80` của `mmap` (sys 197) bằng lệnh gọi stub `_mmap`.
    - Thay thế bẫy raw `svc #0x80` của `getrlimit` (sys 194) bằng lệnh gọi stub `_getrlimit`.
    - Thay thế bẫy raw `svc #0x80` của `exit` (sys 1) bằng lệnh gọi stub `_exit`.
- **Thư viện Runtime Stubs ARM64 (`compiler/src/lower/lir_codegen/rt_stubs_base.vri`, `compiler/src/lower/lir_codegen/calls.vri`)**:
  - Khi `g_lir_target_is_darwin_libsystem == 1`:
    - `emit_lir_rt_print_stub`, `emit_lir_rt_print_bool_stub`, `emit_lir_rt_print_float_stub`, `emit_lir_rt_print_str_stub`: định tuyến các thao tác ghi stdout qua stub `_write` thay vì phát BSD syscall 4 qua `svc #0x80`. Đảm bảo lưu và phục hồi thanh ghi liên kết `x30`.
    - `emit_lir_rt_alloc_stub`: khi mở rộng arena, gọi stub `_mmap` thay vì bẫy BSD syscall 197.
    - `emit_lir_rt_exit_stub`: gọi stub `_exit` thay vì bẫy BSD syscall 1.
    - `emit_lir_rt_stack_overflow_stub`: gọi stub `_write` và `_exit` thay vì `svc #0x80`.
    - `emit_arm64_open`, `emit_arm64_close`, `emit_arm64_read`, `emit_arm64_write`, `emit_arm64_lseek`: gọi các stub `_open`, `_close`, `_read`, `_write`, `_lseek`.
    - `emit_lir_rt_syscall_stub`: gọi stub `_syscall` với chuẩn khung ngăn xếp AAPCS64.
- **Mach-O Container Linking (`compiler/src/backend/macho.vri`)**:
  - Tận dụng `macho_emit_ffi` sinh đầy đủ bảng `__stubs`, `__la_symbol_ptr`, bind opcodes của dyld, `LC_LOAD_DYLIB /usr/lib/libSystem.B.dylib` cho `macos-arm64-libsystem`.
  - Bảo đảm target `macos-arm64` không dùng FFI giữ nguyên định dạng Mach-O tiêu chuẩn không có stubs dư thừa.
- **Kiểm chứng & Ngăn chặn Thoái lui (Regression & Verification Gates)**:
  - Kiểm tra disassembly chứng minh `macos-arm64-libsystem` có 0 lệnh `svc #0x80` cho các dịch vụ runtime đã chuyển đổi.
  - Kiểm tra cấu trúc `otool -L` và `otool -tvV`.
  - Chạy thực thi nhị phân native macOS ARM64 cho cả hai provider và so sánh kết quả logic.

### Out of Scope

- Không thay đổi hành vi của các target Linux (ELF), Windows (PE), Wasm.
- Không thay đổi provider mặc định của `macos-arm64` (vẫn là `DarwinRawSyscall`).
- Không hỗ trợ kiến trúc x86-64 trên macOS (vẫn fail closed).

## 4. Current Architecture

- `TargetSpec` có hai hàm factory riêng biệt: `make_target_macos_arm64()` gắn `RuntimeProvider.DarwinRawSyscall` và `make_target_macos_arm64_libsystem()` gắn `RuntimeProvider.DarwinLibSystem`.
- `MCModule` và `EncodedModule` trong `compiler/src/ir/mc/mc_module.vri` không lưu trữ `runtime_provider`.
- `compiler/src/lower/lir_to_mc/arm64.vri` và `compiler/src/backend/mc_encoder_arm64.vri` chỉ kiểm tra biến `g_lir_target_is_linux` hoặc so sánh với `TargetOS.Linux`. Mọi target non-Linux trên ARM64 đều rơi vào nhánh Darwin mặc định phát raw syscall với `x16` và `svc #0x80`.
- Do đó, cả hai target `macos-arm64` và `macos-arm64-libsystem` sinh nhị phân giống hệt nhau từng byte (byte-identical SHA-256) và cùng chứa các chỉ thị `svc #0x80`.

## 5. Proposed Architecture

```
                       ┌──────────────────────┐
                       │  parse_target_spec   │
                       └──────────┬───────────┘
                                  │
         ┌────────────────────────┴────────────────────────┐
         │                                                 │
   [macos-arm64]                                 [macos-arm64-libsystem]
   provider: DarwinRawSyscall                    provider: DarwinLibSystem
         │                                                 │
         ├────────────────────────┬────────────────────────┤
         │                        │                        │
  MCModule / EncodedModule   step_backend.vri         step_backend.vri
  stores runtime_provider    (no runtime FFI added)   registers LibSystem FFI:
         │                                            write, exit, mmap, getrlimit...
         │                                                 │
         ▼                                                 ▼
  mc_encoder_arm64.vri                       mc_encoder_arm64.vri
  - _start: raw syscalls                     - _start: bl _mmap, bl _getrlimit, bl _exit
  - rt_stubs: raw svc #0x80                  - rt_stubs: bl _write, bl _mmap, bl _exit
         │                                                 │
         ▼                                                 ▼
  macho_emit (direct)                        macho_emit_ffi (__stubs, __la_symbol_ptr)
  output: raw BSD traps                      output: zero raw svc #0x80 in migrated stubs
```

## 6. Design Decisions

### Decision 1: Quản lý danh mục runtime import qua bảng FFI hiện có
**Decision:** Tái sử dụng cơ chế đăng ký và sinh stub động của `compiler/src/bootstrap/ffi_imports.vri` và `compiler/src/backend/macho.vri` (`macho_emit_ffi`), tự động đăng ký 9 runtime symbol của LibSystem khi provider là `DarwinLibSystem`.
**Rationale:** Cơ chế này đã được chứng minh hoạt động hoàn hảo trên native macOS ARM64 (xác nhận qua `tests/spec_gap_contract/bind_c_external_runtime.vri`). Việc tái sử dụng tránh sinh thêm cơ chế nạp dylib song song hay sửa đổi cấu trúc Mach-O writer phức tạp.
**Trade-offs:** Bộ nhớ nhị phân tăng nhẹ (khoảng vài KB cho `__stubs` và `__la_symbol_ptr`), hoàn toàn phù hợp với tính chất của dynamic binary tiêu chuẩn trên macOS.

### Decision 2: Bảo tồn raw syscall cho `macos-arm64`
**Decision:** Giữ nguyên 100% logic raw syscall BSD cho `macos-arm64` (`DarwinRawSyscall`).
**Rationale:** Tránh gây thoái lui (regression) cho các công cụ nội bộ, bootstrap compiler và các bài test bare-metal đang dựa vào raw syscall.

### Decision 3: Bảo đảm khung ngăn xếp AAPCS64 khi gọi stub trong runtime
**Decision:** Tất cả các runtime stub gọi hàm ngoài qua lệnh `bl` (như `rt_print`, `rt_syscall`, `rt_alloc`) phải tạo khung ngăn xếp chuẩn (`stp x29, x30, [sp, #-16]!` hoặc vị trí stack offset đã cấp) để bảo toàn thanh ghi liên kết `x30`.
**Rationale:** Lệnh `bl` ghi đè `x30`. Nếu không lưu `x30`, lệnh `ret` cuối stub sẽ nhảy sai gây `EXC_BAD_ACCESS`.

## 7. Implementation Plan

### Phase 1 — Metadata & Target Spec Propagation
- **Files**: `compiler/src/ir/mc/mc_module.vri`, `compiler/src/lower/lir_codegen/types.vri`, `compiler/src/main/driver/pipeline/step_backend.vri`.
- **Changes**:
  - Mở rộng `MCModule` và `EncodedModule` để lưu trữ và truy vấn `runtime_provider`.
  - Khai báo biến toàn cục `g_lir_target_is_darwin_libsystem` trong `types.vri`.
  - Thiết lập giá trị cho các trường này trong `step_backend.vri` và `mc_encode_module_arm64`.
- **Expected Result**: Compiler backend nhận biết chính xác provider là `DarwinRawSyscall` hay `DarwinLibSystem`.

### Phase 2 — Runtime Imports Registration for LibSystem
- **Files**: `compiler/src/main/driver/pipeline/step_backend.vri`, `compiler/src/bootstrap/ffi_imports.vri`.
- **Changes**:
  - Khi target provider là `DarwinLibSystem`, gọi hàm tự động đăng ký và kích hoạt các import của `/usr/lib/libSystem.B.dylib` (`write`, `exit`, `mmap`, `getrlimit`, `open`, `read`, `close`, `lseek`, `syscall`).
- **Expected Result**: `ffi_import_used_count() > 0`, kích hoạt sinh stubs và bảng liên kết động trong Mach-O.

### Phase 3 — ARM64 Code Generation & Runtime Stubs Dispatch
- **Files**: `compiler/src/backend/mc_encoder_arm64.vri`, `compiler/src/lower/lir_codegen/rt_stubs_base.vri`, `compiler/src/lower/lir_codegen/calls.vri`.
- **Changes**:
  - Thêm helper `arm64_emit_bl_symbol(cb, sym)`.
  - Chuyển hướng `_start` mmap, getrlimit, exit sang gọi `arm64_emit_bl_symbol` khi provider là `DarwinLibSystem`.
  - Chuyển hướng `rt_print`, `rt_print_str`, `rt_print_bool`, `rt_print_float`, `rt_alloc`, `rt_exit`, `rt_stack_overflow`, `emit_arm64_{open,read,write,close,lseek}`, `emit_lir_rt_syscall_stub` sang gọi các stub LibSystem tương ứng khi `g_lir_target_is_darwin_libsystem == 1`.
  - Bảo đảm bảo toàn `x30` cho mọi stub có gọi `bl`.
- **Expected Result**: Binary sinh ra cho `macos-arm64-libsystem` không chứa `svc #0x80` trong các dịch vụ runtime đã chuyển đổi.

### Phase 4 — Verification & Target Matrix Disassembly Tests
- **Files**: Tạo test suite kiểm chứng cấu trúc và disassembly: `tests/darwin_runtime/test_macos_arm64_libsystem_contract.sh`.
- **Changes**:
  - Kiểm tra compile cùng 1 fixture dưới 2 target `macos-arm64` và `macos-arm64-libsystem`.
  - Xác nhận SHA-256 khác nhau (không còn byte-identical).
  - Xác nhận `otool -tvV` của `macos-arm64-libsystem` không chứa `svc #0x80`.
  - Xác nhận `otool -tvV` của `macos-arm64` tiếp tục chứa `svc #0x80`.
  - Thực thi cả hai binary trên macOS ARM64 và kiểm tra tính tương đương kết quả đầu ra.
  - Chạy toàn bộ `./run_tests.sh min`.
- **Expected Result**: 100% PASS trên tất cả các cổng kiểm chứng.

## 8. Compatibility

- **Source compatibility**: 100% tương thích mã nguồn Vir.
- **ABI & Native Interface**: Tuân thủ chuẩn Apple AAPCS64 calling convention và Mach-O dynamic binding ABI.
- **Bootstrap / Self-host**: Không làm thay đổi hành vi biên dịch bootstrap.

## 9. Migration

Không yêu cầu migration cho mã người dùng.

## 10. Validation Plan

- Biên dịch nhị phân với `--target macos-arm64` và kiểm tra lệnh trap `svc #0x80`.
- Biên dịch nhị phân với `--target macos-arm64-libsystem` và kiểm tra absence của `svc #0x80`.
- Kiểm tra tính hợp lệ của Mach-O load commands (`otool -L`, `otool -l`).
- Chạy test thực thi E2E cả hai target.
- Chạy toàn bộ bộ test `bash ./run_tests.sh min` (946+ tests).

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Clobber thanh ghi liên kết `x30` trong runtime stubs | Medium | High | Kiểm tra kỹ lưỡng stack frame và bảo đảm `x30` được lưu/khôi phục trên mọi đường mã gọi `bl`. |
| Thiếu symbol LibSystem cần thiết lúc nạp dyld | Low | High | Chỉ sử dụng các POSIX entry point tiêu chuẩn có sẵn trong `libSystem.B.dylib` qua nhiều thế hệ macOS. |

## 12. Rollback Strategy

Nếu phát sinh lỗi trong Mach-O dynamic loader, hoàn tác các thay đổi trên `mc_encoder_arm64.vri`, `rt_stubs_base.vri`, `calls.vri`, và `step_backend.vri` bằng git revert.

## 13. Exit Criteria

- [x] Phân nhánh `DarwinLibSystem` được kích hoạt riêng biệt trong backend.
- [x] Nhị phân `macos-arm64` và `macos-arm64-libsystem` không còn byte-identical.
- [x] Nhị phân `macos-arm64-libsystem` không phát `svc #0x80` trong các runtime stubs.
- [x] Kiểm chứng thực thi nhị phân native đạt 100% green.
- [x] Toàn bộ `./run_tests.sh min` đạt 100% PASS.
- [x] Sinh REPORT `VIRC-RPT-0092`, cập nhật registry và đóng `VIRC-ISS-0013`.

## 14. Related Papers

- `VIRC-ISS-0013`: macOS ARM64 LibSystem runtime provider is not distinct from raw syscalls.
- `VIRC-ISS-0009`: Native codegen conflates architecture OS ABI and object format.
- `VIRC-ISS-0014`: Windows targets lack native ABI runtime and PE import support.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-26 | Approved initial plan for macOS ARM64 LibSystem runtime provider implementation. |
| 2026-10-26 | Linked VIRC-RPT-0092 |
| 2026-10-26 | Implementation completed and verified; updated status to IMPLEMENTED. |
