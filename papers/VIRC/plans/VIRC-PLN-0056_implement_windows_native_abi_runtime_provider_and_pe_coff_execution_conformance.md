---
id: "VIRC-PLN-0056"
type: "PLAN"
domain: "VIRC"
title: "Implement Windows native ABI runtime provider and PE/COFF execution conformance"
status: "ACTIVE"
created: "2026-10-14"
updated: "2026-10-15"
owners:
  - "VIRC"
components:
  - "target-model"
  - "x86-64-codegen"
  - "arm64-codegen"
  - "windows-abi"
  - "windows-runtime"
  - "pe-coff"
  - "cross-target-ci"
related:
  issues:
    - "VIRC-ISS-0071"
  plans: []
  reports:
    - "VIRC-RPT-0073"
supersedes: null
superseded_by: null
tags:
  - "windows"
  - "win64"
  - "x86-64"
  - "arm64"
  - "abi"
  - "runtime"
  - "pe-coff"
---

# VIRC-PLN-0056 — Implement Windows native ABI runtime provider and PE/COFF execution conformance

## 1. Objective

Triển khai hoàn chỉnh hỗ trợ nền tảng Windows cho trình biên dịch tự lưu trữ Vir (`virc`) cho hai kiến trúc chuẩn:
- `windows-x86_64` (kiến trúc x86-64, Microsoft x64 Calling Convention, Win32 Kernel32 provider, PE32+ format);
- `windows-arm64` (kiến trúc ARM64, Windows on ARM64 ABI, Win32 Kernel32 provider, PE32+ format).

Kế hoạch này giải quyết dứt điểm các thiếu hụt được xác định trong `VIRC-ISS-0071`:
1. Kết nối pipeline LIR sang MCModule/EncodedModule tuân thủ chuẩn ABI của từng kiến trúc Windows (shadow space 32 bytes, phân bổ thanh ghi tham số `RCX/RDX/R8/R9` trên x64, bảo lưu `X18` trên ARM64, quy tắc callee-save nonvolatile).
2. Xây dựng runtime provider native `WindowsKernel32` chuẩn hóa cho quá trình khởi tạo (process startup), thoát tiến trình (`ExitProcess`), xuất nhập chuỗi (`GetStdHandle`, `WriteFile`), và cấp phát bộ nhớ ảo/arena (`VirtualAlloc`, `VirtualFree`), loại bỏ hoàn toàn rò rỉ mã syscall Linux/Darwin.
3. Mở rộng bộ phát sinh nhị phân PE/COFF (`pe.vri`) để phát sinh đầy đủ cấu trúc PE32+ chuẩn: section `.text` cho mã máy và section `.rdata` chứa bảng định vị thư viện nhập (Import Directory Table), bảng tra cứu nhập (Import Lookup Table - ILT), bảng địa chỉ nhập (Import Address Table - IAT), các chuỗi Hint/Name cho `KERNEL32.dll`, cùng thư mục dữ liệu Data Directory hợp lệ.
4. Xây dựng bộ kiểm thử native verification xác thực cấu trúc PE, disassembly mã máy và kiểm chứng fail-closed.

## 2. Source Issues

- `VIRC-ISS-0071` — Windows backends lack end-to-end native ABI runtime and PE/COFF conformance (Primary owner).
- `VIRC-ISS-0073` / `VIRC-PLN-0055` — Native backend optimization & machine code emission convergence prerequisite (Shared canonical machine-code pipeline boundary).

## 3. Scope

### In Scope

- Target spec legalization và capability gating cho `windows-x86_64` và `windows-arm64`.
- Hạ lệnh LIR sang mã máy MCModule theo chuẩn gọi Microsoft x64 ABI (`Windows_AMD64`):
  - 4 thanh ghi tham số nguyên đầu tiên: `RCX`, `RDX`, `R8`, `R9`.
  - Cấp phát bắt buộc 32 bytes shadow space (home space) ngay trên đỉnh stack trước mỗi lệnh gọi.
  - Vị trí tham số stack thứ 5 trở đi bắt đầu tại `RSP + 32`.
  - Bảo toàn tập thanh ghi nonvolatile (callee-saved: `RBX`, `RBP`, `RDI`, `RSI`, `R12`, `R13`, `R14`, `R15`, `XMM6..XMM15`).
  - Căn chỉnh stack 16-byte tại thời điểm phát lệnh `call`.
- Hạ lệnh LIR sang mã máy MCModule theo chuẩn Windows ARM64 ABI (`Windows_ARM64`):
  - Phân bổ tham số nguyên qua `X0..X7`.
  - Bảo lưu thanh ghi nền tảng `X18` (TEB pointer; cấm bộ phân bổ thanh ghi dùng cho mục đích chung).
  - Bảo toàn callee-saved: `X19..X28`, `FP(X29)`, `LR(X30)`, `D8..D15`.
- Xây dựng Windows runtime stubs trong `compiler/src/lower/lir_to_mc/` và runtime provider:
  - `ExitProcess`: gọi gián tiếp qua IAT hoặc qua import stub.
  - `WriteFile` & `GetStdHandle`: I/O console cho các intrinsic print.
  - `VirtualAlloc` & `VirtualFree`: cấp phát bộ nhớ trang cho allocator/arena runtime.
- Mở rộng trình phát PE/COFF trong `compiler/src/backend/pe.vri`:
  - Phát sinh section `.text` (mã máy thực thi) và section `.rdata` (dữ liệu chỉ đọc, IAT, imports).
  - Thiết lập Data Directory[1] (`IMAGE_DIRECTORY_ENTRY_IMPORT`) và Data Directory[12] (`IMAGE_DIRECTORY_ENTRY_IAT`).
  - Hỗ trợ ImageBase cố định `0x00400000` với cờ `DYNAMIC_BASE` và `NX_COMPAT`.
- Bộ kiểm thử native `tests/windows_conformance/` kiểm chứng cấu trúc nhị phân, bảng import, headers và disassembly mà không phụ thuộc Python.

### Out of Scope

- FreeBSD target backend (được quản lý độc lập tại `VIRC-ISS-0072`).
- Windows 32-bit (x86), ARM64EC, UWP, và driver chế độ kernel.
- Yêu cầu runner Windows vật lý bắt buộc trong môi trường host macOS; các bài kiểm tra thực thi native trên runner Windows được đánh dấu `BLOCKED` (chờ runner) thay vì báo giả `PASS`, trong khi kiểm tra cấu trúc nhị phân và disassembly cross-target được kiểm chứng 100%.

## 4. Current Architecture

- `compiler/src/target/target_spec.vri`:
  Đã khai báo các hằng enum `TargetOS.Windows`, `TargetABI.Windows_AMD64`, `TargetABI.Windows_ARM64`, `RuntimeProvider.WindowsKernel32`, `ObjectFormat.PE_COFF`. Tuy nhiên hàm `target_spec_is_supported` trả về `0` cho mọi target Windows:
  ```vir
  if o == TargetOS.Windows do
      out 0
  end
  ```
- `compiler/src/lower/lir_to_mc/x86_64.vri`:
  Hạ lệnh gọi hàm cố định theo System V AMD64 (`RDI, RSI, RDX, RCX, R8, R9`), không có khái niệm shadow space 32 bytes, và coi `RDI/RSI` là volatile thay vì callee-saved.
- `compiler/src/lower/lir_to_mc/arm64.vri`:
  Chưa bảo vệ thanh ghi `X18` khi mục tiêu là Windows ARM64.
- `compiler/src/backend/pe.vri`:
  Chỉ tạo duy nhất một section `.text` thô sơ; toàn bộ 16 Data Directories đều để trống (zeroes). Không có Import Directory Table, không có IAT, không có liên kết tới `KERNEL32.dll`.
- `compiler/src/main/driver/pipeline/step_backend.vri`:
  Đã kết nối `pe_from_encoded_module` và `pe_write_to_file` khi `final_fmt == ObjectFormat.PE_COFF`, nhưng do PE writer thiếu IAT và runtime stubs chỉ phát sinh syscall Linux/Darwin, nhị phân sinh ra sẽ crash ngay khi được nạp vào Windows OS.

## 5. Proposed Architecture

```text
                    +---------------------------+
                    |     LIR Functions & CFG   |
                    +---------------------------+
                                  |
               +------------------+------------------+
               |                                     |
    [TargetOS.Windows & x86_64]           [TargetOS.Windows & ARM64]
               |                                     |
  +---------------------------+         +---------------------------+
  | Win64 Calling Convention: |         | WinARM64 Calling Conv:    |
  | - Args: RCX, RDX, R8, R9  |         | - Args: X0..X7            |
  | - 32-byte Shadow Space    |         | - X18 Reserved (TEB)      |
  | - Callee-save: RDI, RSI,..|         | - Callee-save: X19..X28,..|
  +---------------------------+         +---------------------------+
               |                                     |
               +------------------+------------------+
                                  |
                    +---------------------------+
                    | WindowsKernel32 Stubs:    |
                    | - ExitProcess             |
                    | - GetStdHandle / WriteFile|
                    | - VirtualAlloc            |
                    +---------------------------+
                                  |
                    +---------------------------+
                    |       MCModule & IR       |
                    |  (Single Canonical Path)  |
                    +---------------------------+
                                  |
                    +---------------------------+
                    |     mc_encode_module      |
                    +---------------------------+
                                  |
                    +---------------------------+
                    |  pe_from_encoded_module   |
                    |  - .text: machine code    |
                    |  - .rdata: IAT, Imports,  |
                    |    Hint/Name, KERNEL32    |
                    |  - DataDirectory[1, 12]   |
                    +---------------------------+
                                  |
                    +---------------------------+
                    |    PE32+ Executable (.exe)|
                    +---------------------------+
```

## 6. Design Decisions

### Decision 1: Shared Canonical Machine Pipeline Reuse
**Decision:** Tái sử dụng 100% đường ống đơn nhất `virc_backend_build_mc_module` -> `mc_encode_module` -> `pe_from_encoded_module` đã được hội tụ trong `VIRC-PLN-0055`, tuyệt đối không tạo bộ phát sinh nhị phân song song hay đường tắt LIR-to-bytes.
**Rationale:** Bảo toàn tính toàn vẹn của cấu trúc backend đã kiểm chứng, tránh phân kỳ giữa mã máy thực thi và mã assembly.
**Alternatives considered:** Viết một bộ phát PE riêng biệt nạp trực tiếp LIR. Bị bác bỏ vì vi phạm nguyên tắc hội tụ `VIRC-ISS-0073`.

### Decision 2: Win32 KERNEL32 Provider via Static Import Table
**Decision:** Thay vì phát sinh raw NT syscalls (vốn thay đổi qua từng phiên bản Windows và không được Microsoft hỗ trợ chính thức), Vir Windows runtime sử dụng trực tiếp các hàm chuẩn được nạp qua bảng nhập (Import Table) từ `KERNEL32.dll`: `ExitProcess`, `GetStdHandle`, `WriteFile`, `VirtualAlloc`, `VirtualFree`.
**Rationale:** Đảm bảo khả năng tương thích 100% trên mọi phiên bản Windows từ Windows 7 / Windows Server 2008 R2 tới Windows 11 và Windows Server 2025.
**Alternatives considered:** Hardcode số hiệu syscall của ntdll.dll (như `NtTerminateProcess`, `NtWriteFile`). Bị bác bỏ vì số hiệu syscall trên Windows không ổn định giữa các bản cập nhật hệ điều hành.

### Decision 3: Shadow Space và Callee-Save Legalization trong LIR-to-MC
**Decision:** Trong `compiler/src/lower/lir_to_mc/x86_64.vri`, khi target ABI là `TargetABI.Windows_AMD64`, mỗi lời gọi hàm được cấp phát 32 bytes shadow space trên stack của caller, và vị trí tham số trên stack bắt đầu từ offset 32 bytes. Thanh ghi `RDI` và `RSI` được đưa vào tập nonvolatile cần lưu giữ nếu bị hàm thay đổi.
**Rationale:** Đúng chuẩn kỹ thuật Microsoft x64 Calling Convention. Nếu không có 32 bytes shadow space, callee biên dịch bằng MSVC hoặc Win32 API sẽ ghi đè lên frame stack của caller.

### Decision 4: X18 Platform Register Isolation cho Windows ARM64
**Decision:** Trong `compiler/src/lower/lir_to_mc/arm64.vri`, khi target ABI là `TargetABI.Windows_ARM64`, thanh ghi `X18` bị cô lập hoàn toàn khỏi danh sách thanh ghi khả dụng cho bộ cấp phát thanh ghi.
**Rationale:** Trên Windows ARM64, `X18` trỏ tới TEB (Thread Environment Block). Bất kỳ việc ghi đè nào lên `X18` sẽ gây sập tiến trình ngay lập tức khi xảy ra chuyển đổi luồng hoặc ngắt.

## 7. Implementation Plan

### Phase 0 — Baseline Freeze & Probing Lock-in
- files/modules: `tests/windows_conformance/`
- changes: Đóng băng baseline hiện tại: ghi nhận kết quả fail-closed `target runtime is not supported` cho `windows-x86_64` và `windows-arm64`. Tạo kịch bản kiểm thử nền tảng.
- dependencies: None
- expected result: Xác nhận baseline fail-closed rõ ràng.

### Phase 1 — Calling ABI Legalization (x86-64 & ARM64)
- files/modules:
  - `compiler/src/lower/lir_to_mc/x86_64.vri`
  - `compiler/src/lower/lir_to_mc/arm64.vri`
  - `compiler/src/lower/lir_to_mc/common.vri`
- changes:
  - Bổ sung `x86_mc_arg_reg_win64`: tham số 0..3 dùng `RCX(1), RDX(2), R8(8), R9(9)`.
  - Điều chỉnh tính toán stack frame và call sequence cho Win64: cấp phát 32 bytes shadow space trước lệnh call.
  - Xử lý callee-save cho Win64: bảo toàn `RDI` và `RSI`.
  - Cô lập thanh ghi `X18` trên Windows ARM64.
- dependencies: Phase 0
- expected result: Lời gọi hàm sinh ra đúng thứ tự thanh ghi và bố cục stack của Microsoft x64 và Windows ARM64.

### Phase 2 — Windows Kernel32 Runtime Provider Stubs
- files/modules:
  - `compiler/src/lower/lir_to_mc/x86_64.vri`
  - `compiler/src/lower/lir_to_mc/arm64.vri`
  - `compiler/src/rt/io.vri`
- changes:
  - Sinh mã máy cho `MIR_INTR_PRINT`, `print_str`, `exit` sử dụng lời gọi gián tiếp qua bảng IAT của `ExitProcess`, `GetStdHandle`, `WriteFile`.
  - Triệt tiêu mọi lệnh `syscall` Linux/Darwin khi biên dịch cho `TargetOS.Windows`.
- dependencies: Phase 1
- expected result: Các intrinsic I/O và tiến trình chuyển hướng tới các hàm Kernel32.

### Phase 3 — PE/COFF Emitter Enhancement (.rdata, IAT, Imports)
- files/modules:
  - `compiler/src/backend/pe.vri`
- changes:
  - Xây dựng cấu trúc section `.rdata` chứa:
    - Bảng Import Directory Table (20 bytes cho KERNEL32 + 20 bytes null terminator).
    - Bảng Import Lookup Table (ILT) và Import Address Table (IAT) với RVAs trỏ tới Hint/Name entries.
    - Chuỗi Hint/Name cho `ExitProcess`, `GetStdHandle`, `WriteFile`, `VirtualAlloc`, `VirtualFree`.
    - Chuỗi tên DLL `"KERNEL32.dll\0"`.
  - Cập nhật PE Optional Header:
    - DataDirectory[1] = RVA và kích thước của Import Table.
    - DataDirectory[12] = RVA và kích thước của IAT.
    - `NumberOfSections = 2` (`.text` và `.rdata`).
    - Tính toán lại `SizeOfImage` và các trường căn chỉnh file/section.
- dependencies: Phase 2
- expected result: File `.exe` sinh ra có 2 section hợp lệ, bảng import hiển thị rõ ràng trên `objdump -p`.

### Phase 4 — Driver Integration & Selective Capability Ungating
- files/modules:
  - `compiler/src/target/target_spec.vri`
  - `compiler/src/main/driver/args.vri`
  - `compiler/src/main/driver/pipeline/step_backend.vri`
- changes:
  - Cập nhật `target_spec_is_supported` để cho phép `windows-x86_64` và `windows-arm64` sau khi toàn bộ pipeline đã sẵn sàng.
  - Đồng bộ `compiler/generated/virc.vri`.
- dependencies: Phase 3
- expected result: `bin/virc tests/vri/test_add.vri --target windows-x86_64 -o test.exe` thực thi thành công, tạo ra file PE32+ `.exe` hợp lệ.

### Phase 5 — Native Verification & Disassembly Inspection
- files/modules:
  - `tests/windows_conformance/test_windows_conformance_gates.sh`
- changes:
  - Viết kịch bản kiểm thử tự động kiểm tra headers PE qua `objdump -p` và `file`.
  - Kiểm tra disassembly qua `objdump -d` xác nhận thanh ghi `RCX, RDX, R8, R9` và shadow space `sub rsp, 32`.
  - Đánh dấu kiểm thử thực thi native runner là `BLOCKED` (nếu không có Windows host), không tạo false positive.
- dependencies: Phase 4
- expected result: 100% các bài kiểm tra cấu trúc và phân tích disassembly pass.

### Phase 6 — Self-Hosting Fixed-Point & Paper Governance
- files/modules:
  - `papers/VIRC/reports/VIRC-RPT-0073_...md`
  - `papers/VIRC/issues/VIRC-ISS-0071_...md`
  - `papers/VIRC/plans/VIRC-PLN-0056_...md`
- changes:
  - Tạo báo cáo xác minh `VIRC-RPT-0073`.
  - Xác nhận tính toàn vẹn fixed-point của compiler.
  - Chạy `./paper validate`.
- dependencies: Phase 5
- expected result: Hệ thống tài liệu quản trị VPS hoàn toàn hợp lệ.

## 8. Compatibility

- Toàn bộ các target hiện có (`macos-arm64`, `linux-x86_64`, `linux-riscv64`, `wasm32-wasi-p1`) được bảo toàn tuyệt đối, không có bất kỳ thay đổi nào về hành vi hay phân bổ thanh ghi.
- Quá trình cross-compilation từ macOS sang Windows x64 và Windows ARM64 sinh ra đúng mã máy mà không phụ thuộc vào công cụ bên ngoài.

## 9. Migration

Không yêu cầu migration cho mã nguồn người dùng. Cờ `--target windows-x86_64` và `--target windows-arm64` chuyển từ trạng thái từ chối fail-closed sang biên dịch thành công tạo file `.exe`.

## 10. Validation Plan

- Kiểm thử nhận diện định dạng: `file` nhận diện đúng `PE32+ executable (console) x86-64` và `PE32+ executable Aarch64`.
- Kiểm thử cấu trúc PE: `objdump -p` xác nhận sự hiện diện của `KERNEL32.dll` và các hàm nhập `ExitProcess`, `WriteFile`, `GetStdHandle`.
- Kiểm thử phân giải lệnh: `objdump -d` xác nhận mã máy x86-64 tuân thủ thứ tự truyền tham số qua `RCX, RDX` và cấp phát shadow space.
- Kiểm thử hồi quy: chạy `./run_tests.sh min` và `./bin/vir-pass-check` đảm bảo không gây hồi quy trên self-hosted compiler.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Lệch địa chỉ RVA giữa header và raw data trong section `.rdata` | Thấp | Cao (Windows loader từ chối nạp PE) | Căn chỉnh nghiêm ngặt kích thước file theo `PE_FILE_ALIGN` (512) và RVA theo `PE_SEC_ALIGN` (4096). |
| Tràn shadow space hoặc sai lệch alignment stack 16-byte trước lệnh call Win64 | Trung bình | Cao (Crash ngẫu nhiên trong API Windows) | Tính toán kích thước frame luôn cộng 32 bytes shadow space và bù padding để đảm bảo `RSP % 16 == 0` tại thời điểm call. |
| Thiếu runner Windows vật lý trong môi trường host | Cao | Trung bình | Tuân thủ tiêu chuẩn `VIRC-ISS-0071`: kiểm chứng cấu trúc nhị phân bằng `objdump`, đánh dấu trạng thái thực thi runner là `BLOCKED`, không báo giả `PASS`. |

## 12. Rollback Strategy

Nếu có bất kỳ lỗi hồi quy nào ảnh hưởng tới các target hiện có hoặc vi phạm kiến trúc, hoàn nguyên các thay đổi trong `target_spec_is_supported` để khóa lại cờ `TargetOS.Windows` về chế độ fail-closed, sau đó revert tuần tự các commit cô lập của từng phase.

## 13. Exit Criteria

- [ ] `VIRC-PLN-0056` hoàn thành tất cả các mục tiêu và chuyển sang trạng thái `COMPLETED`.
- [x] `windows-x86_64` hạ lệnh gọi hàm theo đúng Microsoft x64 Calling Convention (RCX, RDX, R8, R9, 32-byte shadow space, callee-save RDI/RSI).
- [x] `windows-arm64` cô lập an toàn thanh ghi nền tảng `X18`.
- [x] Trình phát PE (`pe.vri`) phát sinh hợp lệ cả 4 section `.text`, `.rdata`, `.pdata`, `.reloc` với Import Table, IAT hoàn chỉnh cho `KERNEL32.dll`, exception unwind metadata, và base relocations.
- [x] `target_spec_is_supported` cho phép biên dịch mục tiêu Windows được kích hoạt.
- [x] `tests/windows_conformance/` kiểm chứng toàn diện PE headers, imports, và disassembly.
- [ ] Runner vật lý cho Windows on ARM hoàn thành thực thi và xác nhận exit code chuẩn xác.
- [x] Triển khai siêu dữ liệu `.pdata`/`.xdata` unwind và relocations cho định dạng PE/COFF.
- [x] Không có hồi quy trên bộ test toàn diện (`run_tests.sh min/full`, `vir-pass-check`, `paper validate`).
- [ ] Báo cáo xác minh `VIRC-RPT-0073` được nghiệm thu và chấp nhận.

## 14. Related Papers

- `VIRC-ISS-0071` — Primary owner issue
- `VIRC-PLN-0055` — Backend convergence architecture prerequisite
- `VIR-SPC-0024` — Multi-platform backend architecture specification
- `VIRC-ISS-0072` — FreeBSD backend issue

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-14 | Initial implementation plan created and activated for VIRC-ISS-0071. |
| 2026-10-14 | Completed initial cross-compilation and x64 execution phases; plan remains ACTIVE pending Windows on ARM runner, .pdata/.xdata unwind metadata, and relocations. |
| 2026-10-15 | Implemented PE/COFF .pdata, .xdata, and .reloc base relocations; validated via objdump -h, -p, -u; updated test gates to fail-closed reporting BLOCKED for missing runners; verified stage2/stage3 fixed point. Plan remains ACTIVE pending native Windows on ARM execution. |
| 2026-10-15 | Corrected ARM64 symbol/label fixups, mirrored frame teardown, `_start` teardown, and `.xdata` generation with explicit scope records for all epilogues. Added direct-target and raw unwind-record gates. Fixed point converges at SHA-256 `cf68a4367f3eab8a9c20ff0bdd2922e4bb766abae1baf23d2cd637e2c514318f`; plan remains ACTIVE because physical Windows execution is unavailable in the current run and Windows on ARM evidence is still mandatory. |
| 2026-10-15 | Reconnected the physical `vir-windows` AMD64 runner and reran Gate 7 against the current artifact: x64 PASS with exit code 15 and matching local/remote SHA-256; ARM64 remains BLOCKED. Plan remains ACTIVE pending Windows on ARM execution. |
