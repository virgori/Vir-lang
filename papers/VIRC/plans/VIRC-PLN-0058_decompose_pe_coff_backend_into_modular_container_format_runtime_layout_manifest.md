---
id: "VIRC-PLN-0058"
type: "PLAN"
domain: "VIRC"
title: "Decompose PE/COFF backend into modular container format, runtime layout manifest, unwind metadata, and architecture stubs"
status: "COMPLETED"
created: "2026-10-15"
updated: "2026-10-15"
owners:
  - "VIRC"
components:
  - "pe-coff"
  - "object-writer"
  - "windows-runtime"
  - "windows-abi"
  - "x86-64-codegen"
  - "arm64-codegen"
  - "compiler-architecture"
related:
  issues:
    - "VIRC-ISS-0076"
    - "VIRC-ISS-0071"
    - "VIRC-ISS-0073"
    - "VIRC-ISS-0075"
  plans: []
  reports:
    - "VIRC-RPT-0075"
supersedes: null
superseded_by: null
tags:
  - "modularization"
  - "god-file"
  - "pe-coff"
  - "windows"
  - "runtime-stubs"
  - "unwind"
---

# VIRC-PLN-0058 — Decompose PE/COFF backend into modular container format, runtime layout manifest, unwind metadata, and architecture stubs

## 1. Objective

Kế hoạch này giải quyết triệt để rủi ro kiến trúc và kỹ thuật được định danh trong `VIRC-ISS-0076`: module `compiler/src/backend/pe.vri` hiện là một "god-file" nguyên khối dài 2.390 dòng, tích tụ quá nhiều trách nhiệm không đồng nhất — bao gồm cấu trúc file nhị phân PE/COFF, tạo bảng nhập khẩu IAT/ILT/IDT, sinh metadata gỡ lỗi ngoại lệ `.pdata`/`.xdata` cho cả hai kiến trúc x86-64 và ARM64, phát sinh toàn bộ mã máy khởi động tiến trình Win32, syscall routing, memory allocator, console I/O, và thuật toán lũy thừa nhị phân `__vir_pow`.

Mục tiêu cốt lõi:
1. **Phân rã trách nhiệm rõ rệt**: Tách `pe.vri` thành các submodule chuyên biệt: Layout manifest tượng trưng, Import `.rdata`, Exception unwind `.pdata`/`.xdata`, Base relocations `.reloc`, và các bộ sinh stub theo từng kiến trúc (`stubs_x86_64.vri`, `stubs_arm64.vri`).
2. **Xóa bỏ các hằng số ma thuật trùng lặp (Duplicated Magic Offsets)**: Thiết lập một layout manifest duy nhất (`pe/layout.vri`) định nghĩa vị trí, kích thước slot, và offset của từng runtime helper; chia sẻ trực tiếp với `mc_encoder_x86_64.vri` và `mc_encoder_arm64.vri`.
3. **Cơ chế Fail-Closed kiểm soát kích thước slot**: Mỗi stub builder phải tự động kiểm tra biên trần (bounds check) của slot được cấp phát; bất kỳ sự tràn byte nào vượt quá kích thước slot phải kích hoạt lỗi biên dịch fail-closed ngay lập tức thay vì âm thầm ghi đè hoặc làm lệch entry point của helper kế tiếp.
4. **Bảo toàn 100% tính tương đương hành vi và bit-for-bit**: Quá trình phân rã không làm thay đổi ngữ nghĩa, cấu trúc PE phát sinh, hoặc mã máy; bảo đảm đạt điểm cố định tự lưu trữ (fixed point bootstrap) và vượt qua toàn bộ các bộ gate kiểm thử.

## 2. Source Issues

- `VIRC-ISS-0076` — PE/COFF backend is a monolithic god file with coupled format runtime and architecture responsibilities (TRIAGED).
- `VIRC-ISS-0071` — Windows backends lack end-to-end native ABI runtime and PE/COFF conformance (IMPLEMENTING).
- `VIRC-ISS-0073` — Native MC/encoder/object-writer convergence owner (IMPLEMENTING).
- `VIRC-ISS-0075` — Windows native virc bootstrap is blocked by blanket extern FFI rejection (IMPLEMENTING).

## 3. Scope

### In Scope

- Tách `compiler/src/backend/pe.vri` thành 7 modules có ranh giới đơn nhiệm rõ ràng:
  1. `compiler/src/backend/pe/layout.vri`: Quản lý manifest bố cục tượng trưng (symbolic layout manifest) của Windows runtime helpers, bảng ký hiệu, và các hàm tra cứu offset dùng chung cho PE writer và MC encoders.
  2. `compiler/src/backend/pe/rdata.vri`: Phát sinh các cấu trúc dữ liệu IAT, ILT, IDT, tên DLL, bảng tên hàm Win32, và relocation target slot cho `KERNEL32.dll`.
  3. `compiler/src/backend/pe/unwind.vri`: Phát sinh bảng ngoại lệ `.pdata` và dữ liệu unwind `.xdata` (x86-64 UNWIND_INFO và ARM64 unwind opcodes kèm explicit epilogue scopes).
  4. `compiler/src/backend/pe/reloc.vri`: Phát sinh thư mục `.reloc` (Base Relocations) và giải quyết các relocation dữ liệu trong `.text` (`X86_64_PC32`).
  5. `compiler/src/backend/pe/stubs_x86_64.vri`: Phát sinh toàn bộ mã máy khởi động và runtime helpers cho x86-64 (`_start`, `rt_arg_count`, `rt_get_arg`, `rt_print_str`, IAT thunks, `rt_syscall`, `rt_alloc`, `rt_free`, `__vir_pow`).
  6. `compiler/src/backend/pe/stubs_arm64.vri`: Phát sinh toàn bộ mã máy khởi động và runtime helpers cho ARM64 (`_start`, `rt_arg_count`, `rt_get_arg`, `rt_print_str`, IAT thunks, `rt_syscall`, `rt_alloc`, `rt_free`, `__vir_pow`).
  7. `compiler/src/backend/pe.vri`: Facade mỏng điều phối cấp phát `PeBuilder`, định vị section, ghi headers (DOS, COFF, Optional, Section headers), và tuần tự hóa file thực thi.
- Cập nhật `mc_encoder_x86_64.vri` và `mc_encoder_arm64.vri` để tra cứu offset qua layout manifest tượng trưng thay vì dùng các số cố định `+1152`, `+1216`, `+1248`.
- Đăng ký đầy đủ các module mới vào `compiler/module.list` và `compiler/src/entry.vri`.
- Đồng bộ hóa mã nguồn phát sinh `compiler/generated/virc.vri` qua `tools/sync_virc.py`.
- Kiểm chứng điểm cố định tự lưu trữ (fixed point bootstrap `stage2 == stage3`).
- Kiểm chứng toàn bộ bộ kiểm thử Windows Conformance Gate (`test_windows_conformance_gates.sh`), `vir-pass-check`, và full regression suite (`./run_tests.sh full`).

### Out of Scope

- Thay đổi ngữ nghĩa ngôn ngữ Vir, quy ước gọi hàm Windows ABI, hoặc cú pháp FFI.
- Thay đổi cấu trúc container ELF, Mach-O, hoặc WebAssembly.
- Chuyển đổi mã máy runtime stubs sang IR bậc cao (Q-IR / LIR) trong đợt này (thuộc phạm vi dài hạn của `VIRC-ISS-0073`).
- Thêm phụ thuộc libc hoặc MSVCRT ngoài `KERNEL32.dll`.

## 4. Current Architecture

Hiện tại, `compiler/src/backend/pe.vri` đảm nhiệm toàn bộ quy trình phát sinh PE:
- **Dòng 139–365**: `pe_build_rdata` trộn lẫn cả việc xây dựng Import Table của Win32 KERNEL32 với việc tạo cấu trúc dữ liệu nhị phân `.xdata`.
- **Dòng 366–550**: Xây dựng mảng bytecode unwind x86-64 và ARM64 trực tiếp bên trong logic `.rdata`.
- **Dòng 551–720**: Chứa các hàm phân tích hàm, phát hiện epilogue ARM64, xây dựng thư mục `.pdata` và `.reloc`.
- **Dòng 771–1996**: `pe_append_thunks` dài tới 1.226 dòng, phát sinh mã máy thô của cả hai kiến trúc hoàn toàn độc lập nhưng lại nằm chung trong một hàm duy nhất.
- **Dòng 1997–2364**: `pe_emit` tính toán kích thước, vá relocation và phát sinh các header DOS/COFF/PE32+.

Các offset `+256`, `+272`, `+304`, `+384`, `+480`, `+544`, `+1152`, `+1216`, `+1248` bị lặp lại ở 3 file khác nhau:
- `compiler/src/backend/pe.vri`
- `compiler/src/backend/mc_encoder_x86_64.vri`
- `compiler/src/backend/mc_encoder_arm64.vri`

Khi một hàm runtime thay đổi kích thước, lập trình viên buộc phải tính nhẩm và sửa thủ công ở cả 3 file nguồn, đồng thời nguy cơ tràn slot không có bất kỳ cơ chế kiểm soát biên nào cảnh báo trước khi binary bị crash trên máy đích.

## 5. Proposed Architecture

```
                                  ┌───────────────────────────────┐
                                  │   compiler/src/backend/pe     │
                                  │   (Facade: pe.vri)            │
                                  └───────────────┬───────────────┘
                                                  │
          ┌───────────────────────┬───────────────┼───────────────────────┐
          ▼                       ▼               ▼                       ▼
┌──────────────────┐    ┌──────────────────┐ ┌─────────┐    ┌───────────────────────────┐
│  pe/layout.vri   │    │   pe/rdata.vri   │ │pe/reloc │    │      pe/unwind.vri        │
│  Symbolic Layout │    │  IAT/ILT/IDT/Name│ │ .reloc  │    │  .pdata & .xdata builder  │
│  Manifest        │    │  Directory Gen   │ │ Builder │    │  (x86-64 & ARM64 scopes)  │
└─────────┬────────┘    └──────────────────┘ └─────────┘    └───────────────────────────┘
          │
          ├───────────────────────────────────────┐
          ▼                                       ▼
┌─────────────────────────────────┐   ┌─────────────────────────────────┐
│    pe/stubs_x86_64.vri          │   │    pe/stubs_arm64.vri           │
│    _start, IAT, syscall, alloc, │   │    _start, IAT, syscall, alloc, │
│    free, pow (Bounds checked)   │   │    free, pow (Bounds checked)   │
└─────────────────────────────────┘   └─────────────────────────────────┘
          ▲                                       ▲
          │                                       │
┌─────────┴───────────────────────┐   ┌───────────┴─────────────────────┐
│ mc_encoder_x86_64.vri           │   │ mc_encoder_arm64.vri            │
│ (queries pe_stub_offset)        │   │ (queries pe_stub_offset)        │
└─────────────────────────────────┘   └─────────────────────────────────┘
```

## 6. Design Decisions

### Decision 1: Bố cục tượng trưng thống nhất (`pe/layout.vri`)
- **Decision:** Tạo `compiler/src/backend/pe/layout.vri` làm nguồn chân lý duy nhất (Single Source of Truth) định nghĩa toàn bộ hằng số slot offset, slot size, và hàm `pe_stub_offset_for_symbol(arch, sym_name, start_offset)`.
- **Rationale:** Xóa bỏ hoàn toàn việc nhân bản các số nguyên cố định (`1152`, `1216`, `1248`) trong `pe.vri`, `mc_encoder_x86_64.vri` và `mc_encoder_arm64.vri`.
- **Alternatives considered:** Giữ nguyên các hằng số phân tán. Bị bác bỏ vì đã gây ra lỗi lệch offset và crash trong các phiên làm việc trước.

### Decision 2: Tách biệt Module Sinh Stub theo Kiến trúc với Kiểm tra Tràn Biên Tự động
- **Decision:** Tách `pe_append_thunks` thành `pe_append_stubs_x86_64` trong `pe/stubs_x86_64.vri` và `pe_append_stubs_arm64` trong `pe/stubs_arm64.vri`. Mỗi hàm thành phần kiểm tra độ dài mã máy phát sinh với kích thước slot quy định; nếu vượt quá giới hạn slot, in lỗi chẩn đoán rõ ràng và thoát với exit code 1.
- **Rationale:** Đảm bảo tính độc lập giữa hai kiến trúc, thu hẹp kích thước mỗi file xuống dưới 600 dòng, và ngăn ngừa triệt để lỗi tràn slot làm hỏng các helper lân cận.
- **Alternatives considered:** Giữ hai kiến trúc chung một file nhưng dùng `if arch == ARCH_X86_64`. Bị bác bỏ vì không giải quyết được vấn đề god-file.

### Decision 3: Tách biệt Thư mục Nhập khẩu (`rdata.vri`) và Thư mục Ngoại lệ (`unwind.vri`)
- **Decision:** Tách việc tạo bảng IAT/IDT/Names thành `pe/rdata.vri` và việc tính toán metadata unwind (`.pdata`, `.xdata`) thành `pe/unwind.vri`.
- **Rationale:** PE Import Directory là cấu trúc phụ thuộc Win32 OS loader; trong khi Exception Unwind Metadata phụ thuộc cấu trúc frame của hàm và kiến trúc CPU. Hai mối quan tâm này không được phép trộn lẫn.

### Decision 4: Giữ nguyên Facade `pe.vri` đảm bảo tính ổn định của Driver
- **Decision:** `pe.vri` đóng vai trò module facade xuất các API cấp cao `pe_from_encoded_module`, `pe_emit`, `pe_write_file`. File này chỉ chứa logic container cấp cao và include các submodule.
- **Rationale:** Giữ nguyên giao diện công khai với pipeline của compiler (`entry.vri`, `driver_pipeline_step_backend.vri`), loại bỏ rủi ro xáo trộn driver.

## 7. Implementation Plan

### Phase 1 — Symbolic Layout Manifest & MC Encoder Decoupling
- **files/modules:**
  - `compiler/src/backend/pe/layout.vri`
  - `compiler/src/backend/mc_encoder_x86_64.vri`
  - `compiler/src/backend/mc_encoder_arm64.vri`
  - `compiler/module.list`
  - `compiler/src/entry.vri`
- **changes:**
  - Tạo `pe/layout.vri` định nghĩa hằng số và API tra cứu offset `pe_stub_offset_for_symbol`.
  - Cập nhật `mc_encoder_x86_64.vri` và `mc_encoder_arm64.vri` gọi API này thay vì hardcode.
  - Đồng bộ `tools/sync_virc.py`, kiểm chứng fixed point.
- **dependencies:** Không có.
- **expected result:** MC Encoders không còn chứa hằng số offset cố định; test min pass 100%.

### Phase 2 — Extract PE Import & Data Directories (`pe/rdata.vri`)
- **files/modules:**
  - `compiler/src/backend/pe/rdata.vri`
  - `compiler/src/backend/pe.vri`
  - `compiler/module.list`
  - `compiler/src/entry.vri`
- **changes:**
  - Chuyển logic tạo IAT, ILT, IDT, names table và relocation slot sang `pe/rdata.vri`.
  - Gọi từ `pe.vri`.
- **dependencies:** Phase 1.
- **expected result:** `pe.vri` giảm 300 dòng; Gate 4 (Import & IAT Directory) pass 100%.

### Phase 3 — Extract Exception Unwind Subsystem (`pe/unwind.vri`)
- **files/modules:**
  - `compiler/src/backend/pe/unwind.vri`
  - `compiler/src/backend/pe.vri`
  - `compiler/module.list`
  - `compiler/src/entry.vri`
- **changes:**
  - Chuyển `pe_detect_functions`, `pe_arm64_collect_epilogs`, `pe_build_pdata`, và logic sinh `.xdata` (x86-64 UNWIND_INFO & ARM64 unwind opcodes) sang `pe/unwind.vri`.
- **dependencies:** Phase 2.
- **expected result:** `pe.vri` giảm tiếp 400 dòng; Gate 5 (Unwind metadata) pass 100%.

### Phase 4 — Extract Architecture-Specific Runtime Stubs
- **files/modules:**
  - `compiler/src/backend/pe/stubs_x86_64.vri`
  - `compiler/src/backend/pe/stubs_arm64.vri`
  - `compiler/src/backend/pe.vri`
  - `compiler/module.list`
  - `compiler/src/entry.vri`
- **changes:**
  - Tách 1.226 dòng của `pe_append_thunks` thành hai hàm chuyên biệt theo kiến trúc có bounds check fail-closed tự động.
- **dependencies:** Phase 3.
- **expected result:** `pe.vri` giảm hơn 1.200 dòng, còn dưới 400 dòng; Windows Conformance Gates 1..6c pass 100%.

### Phase 5 — Extract Base Relocation & Container Finishing
- **files/modules:**
  - `compiler/src/backend/pe/reloc.vri`
  - `compiler/src/backend/pe.vri`
  - `compiler/module.list`
  - `compiler/src/entry.vri`
- **changes:**
  - Tách `pe_build_reloc` và các logic patch relocation sang `pe/reloc.vri`.
  - Hoàn thiện facade `pe.vri`.
- **dependencies:** Phase 4.
- **expected result:** Cấu trúc phân rã hoàn tất và đồng bộ; `pe.vri` trở thành module facade tinh gọn.

### Phase 6 — Full Verification, Bootstrap Fixed-Point & Paper Governance
- **files/modules:**
  - `papers/VIRC/plans/VIRC-PLN-0058_...md`
  - `papers/VIRC/issues/VIRC-ISS-0076_...md`
  - `papers/VIRC/reports/VIRC-RPT-0075_...md`
- **changes:**
  - Kiểm chứng fixed-point stage2 == stage3 bit-for-bit.
  - Chạy toàn bộ test suites (`run_tests.sh min`, `run_tests.sh full`, `vir-pass-check`, `test_windows_conformance_gates.sh`).
  - Kiểm tra `paper validate` và đồng bộ `papers/REGISTRY.yaml`.
  - Soạn thảo báo cáo nghiệm thu `VIRC-RPT-0075` và đóng `VIRC-ISS-0076`.
- **dependencies:** Phase 1..5.
- **expected result:** Nghiệm thu thành công việc phân rã PE backend.

## 8. Compatibility

- **Source Compatibility**: Giữ nguyên toàn bộ giao diện công khai `PeBuilder`, `pe_from_encoded_module`, `pe_emit`, `pe_write_file`.
- **Binary Compatibility**: Mã máy phát sinh và bố cục PE byte-for-byte hoàn toàn tương thích với các phiên bản trước.
- **Compiler Compatibility**: Quá trình self-host bootstrap duy trì bit-for-bit identity giữa các thế hệ compiler.

## 9. Migration

Không yêu cầu migration đối với mã nguồn người dùng vì đây là tái cấu trúc nội bộ trình biên dịch (compiler internal refactoring).

## 10. Validation Plan

1. **Bootstrap Fixed-Point**: `bin/virc` == `bin/virc_stage2` == `bin/virc_stage3` (SHA-256 đối chiếu bit-for-bit).
2. **Windows Conformance Gates**: `./tests/windows_conformance/test_windows_conformance_gates.sh` (Gates 1..6c PASS 100%, Gate 7 báo cáo chính xác trạng thái runner vật lý).
3. **Compiler Architecture Gate**: `./bin/vir-pass-check` PASS (không vi phạm ranh giới module, không tạo vòng lặp phụ thuộc).
4. **Full Regression Suite**: `./run_tests.sh full` (toàn bộ 1.344 bài test PASS 100%).
5. **Paper Governance**: `./paper validate && ./paper registry --check` PASS (toàn bộ papers đồng bộ).

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Lệch offset runtime stubs trong quá trình phân tách module | Medium | High | Dùng chung `pe/layout.vri` cho cả PE writer và MC encoders; kiểm tra biên slot tự động tại compile-time |
| Thay đổi thứ tự include gây lỗi symbol không xác định | Low | Medium | Đăng ký rõ ràng trong `compiler/module.list` và `compiler/src/entry.vri` theo đúng thứ tự phụ thuộc |
| Phá vỡ fixed point self-host bootstrap | Low | High | Biên dịch đa tầng qua `sync_virc.py` và kiểm chứng SHA-256 stage2 == stage3 ở từng phase |

## 12. Rollback Strategy

Nếu quá trình phân rã module gây ra lỗi hồi quy không thể kiểm soát hoặc làm sai lệch mã máy phát sinh, hoàn nguyên về snapshot của `compiler/src/backend/pe.vri` và khôi phục các hằng số offset trong `mc_encoder_x86_64.vri` và `mc_encoder_arm64.vri`. Toàn bộ các submodule mới dưới `compiler/src/backend/pe/` có thể được gỡ bỏ khỏi `module.list` và `entry.vri` mà không ảnh hưởng tới các thành phần khác của trình biên dịch.

## 13. Exit Criteria

- [x] `compiler/src/backend/pe.vri` được phân rã thành công thành các submodule đơn nhiệm dưới `compiler/src/backend/pe/`; file `pe.vri` đóng vai trò facade mỏng không vượt quá 500 dòng code (hiện tại: 472 dòng).
- [x] Bố cục tượng trưng thống nhất (`pe/layout.vri`) được đưa vào sử dụng, loại bỏ 100% các hằng số ma thuật trùng lặp trong `mc_encoder_x86_64.vri` và `mc_encoder_arm64.vri`.
- [x] Cơ chế tự động kiểm tra biên slot (compile-time bounds check) trong các module sinh stub hoạt động chuẩn xác, fail-closed ngay lập tức khi phát hiện nguy cơ tràn byte.
- [x] Bảng nhập khẩu (`pe/rdata.vri`) và dữ liệu ngoại lệ unwind (`pe/unwind.vri`) được tách biệt hoàn toàn khỏi logic tuần tự hóa file PE.
- [x] Toàn bộ các bài kiểm thử trong `tests/windows_conformance/test_windows_conformance_gates.sh` (Gates 1..6c) duy trì kết quả PASS 100%.
- [x] Compiler architecture gate `./bin/vir-pass-check` đạt PASS sạch (không vi phạm ranh giới module, không phụ thuộc vòng lặp).
- [x] Bộ kiểm thử hồi quy toàn diện `./run_tests.sh full` đạt PASS 100% (toàn bộ 1.344 bài kiểm thử qua 31 nhóm Spec v2.0).
- [x] Điểm cố định tự lưu trữ (self-host fixed point) được bảo toàn: `bin/virc` == `bin/virc_stage2` == `bin/virc_stage3` đạt SHA-256 bit-for-bit identity.
- [x] Báo cáo nghiệm thu `VIRC-RPT-0075` được tạo và nghiệm thu hợp lệ; issue `VIRC-ISS-0076` được đóng chính thức theo chuẩn VPS.

## 14. Related Papers

### Issues
- `VIRC-ISS-0076` — PE/COFF backend is a monolithic god file with coupled format runtime and architecture responsibilities (RESOLVED)
- `VIRC-ISS-0071` — Windows backends lack end-to-end native ABI runtime and PE/COFF conformance (IMPLEMENTING)
- `VIRC-ISS-0073` — Native MC/encoder/object-writer convergence owner (IMPLEMENTING)
- `VIRC-ISS-0075` — Windows native virc bootstrap is blocked by blanket extern FFI rejection (IMPLEMENTING)

### Plans
- `VIRC-PLN-0056` — Implement Windows native ABI runtime provider and PE/COFF execution conformance (ACTIVE)
- `VIRC-PLN-0057` — Implement Windows native compiler bootstrap and FFI classification (DRAFT)

### Reports
- `VIRC-RPT-0075` — Decompose PE/COFF backend into modular components verification report (ACCEPTED)

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-15 | Created implementation plan for VIRC-ISS-0076 to decompose monolithic pe.vri backend into modular format, runtime layout manifest, unwind, and architecture stub components. |
| 2026-10-15 | Completed all 6 phases; verified with fixed-point bootstrap, pass-check, Windows conformance gates 1..6c, full test suite 1344/1344 PASS, and accepted VIRC-RPT-0075. |
