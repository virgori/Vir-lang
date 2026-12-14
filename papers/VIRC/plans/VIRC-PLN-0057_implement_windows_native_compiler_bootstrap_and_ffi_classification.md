---
id: "VIRC-PLN-0057"
type: "PLAN"
domain: "VIRC"
title: "Implement Windows native compiler bootstrap and FFI classification"
status: "COMPLETED"
created: "2026-10-15"
updated: "2026-10-16"
owners:
  - "VIRC"
components:
  - "ffi"
  - "compiler-bootstrap"
  - "windows-abi"
  - "windows-runtime"
  - "pe-coff"
  - "distribution"
related:
  issues:
    - "VIRC-ISS-0075"
  plans: []
  reports:
    - "VIRC-RPT-0076"
supersedes: null
superseded_by: null
tags:
  - "windows"
  - "ffi"
  - "extern"
  - "bootstrap"
  - "self-hosting"
  - "x86-64"
  - "arm64"
---

# VIRC-PLN-0057 — Implement Windows native compiler bootstrap and FFI classification

## 1. Objective

Kế hoạch này giải quyết triệt để rào cản được xác định trong `VIRC-ISS-0075`: trình biên dịch Vir hiện có thể phát sinh và thực thi thành công file nhị phân PE x86-64 cho các chương trình thông thường (chứng minh qua `win_smoke.vri` trên host Windows vật lý `vir-windows`), nhưng **không thể cross-compile chính compiler Vir (`compiler/src/entry.vri`)** sang Windows.

Nguyên nhân cốt lõi là cổng kiểm tra hợp đồng FFI (`pipeline_validate_ffi_target_contract`) hiện tại duyệt qua toàn bộ số lượng khai báo external (`ffi_import_count()`) ngay sau giai đoạn AST-to-MIR và từ chối vô điều kiện với lỗi `E3104` đối với bất kỳ mục tiêu Windows ABI nào, ngay cả khi các khai báo đó chỉ là compiler intrinsics (`native_read_*`, `native_write_*`, `native_mem_*`, `vir_get_platform`, `syscall*`), các dịch vụ runtime nội bộ, hoặc các khai báo không bao giờ được gọi trong mã máy phát sinh.

Kế hoạch này thiết lập:
1. Phân loại chuẩn xác giữa **Compiler Intrinsics** (hạ lệnh trực tiếp, không phụ thuộc DLL ngoài), **Windows Runtime Provider Services** (ánh xạ sang API Win32 của `KERNEL32.dll`), và **True Foreign FFI Imports** (`@bind(c)`).
2. Chuyển đổi kiểm định hợp đồng FFI từ kiểm tra số lượng khai báo thô sang **kiểm định theo mức độ sử dụng thực tế (usage-aware)** và kiểm tra tính hợp lệ của chữ ký (signature validation).
3. Hợp thức hóa việc hạ lệnh gọi hàm ngoại (external call lowering) theo Microsoft x64 và Windows ARM64 Calling Convention cho các kiểu dữ liệu cơ bản (số nguyên, con trỏ, chuỗi, void).
4. Mở rộng trình phát PE `.rdata` (Import Directory Table, IAT) và các thunks trong `pe.vri` để cung cấp đủ các dịch vụ hệ thống Win32 cần thiết cho `virc.exe`.
5. Xây dựng thành công `virc-windows-x86_64.exe`, kiểm chứng độc lập cấu trúc nhị phân và chạy thực tế trên host Windows x64 vật lý (`--version`, phân giải sysroot độc lập với thư mục hiện hành, biên dịch fixture kiểm thử).
6. Biên dịch artifact `virc-windows-arm64.exe` và duy trì trạng thái runner `BLOCKED` fail-closed cho tới khi có runner Windows on ARM vật lý.
7. Cung cấp đường dẫn phân phối và cài đặt hoàn chỉnh cho Windows.

## 2. Source Issues

- `VIRC-ISS-0075` — Windows native virc bootstrap is blocked by blanket extern FFI rejection (TRIAGED).
- `VIRC-ISS-0071` — Windows backends lack end-to-end native ABI runtime and PE/COFF conformance (IMPLEMENTING) — issue cơ sở cung cấp hạ tầng PE/COFF, calling convention, `.pdata`/`.xdata` và relocations.

## 3. Scope

### In Scope

- Phân loại rõ ràng giữa compiler intrinsics, runtime provider, và foreign FFI trong `ast_to_mir.vri`, `pipeline.vri`, và backend lowering.
- Tái cấu trúc `pipeline_validate_ffi_target_contract` để phân biệt khai báo (`declared`) và lời gọi thực tế (`used`), loại bỏ từ chối giả `E3104` cho các khai báo không dùng hoặc nội bộ compiler.
- Hạ lệnh gọi hàm ngoại trên Windows x86-64 (cấp phát 32-byte shadow space, truyền tham số qua RCX, RDX, R8, R9, bảo toàn callee-save, căn chỉnh 16-byte stack) và Windows ARM64 (tham số X0..X7, cô lập tuyệt đối X18).
- Giữ nguyên cơ chế fail-closed với chẩn đoán rõ ràng, có vị trí nguồn cho các chữ ký ngoại hoặc kiểu dữ liệu chưa hỗ trợ (ví dụ struct by value phức tạp, float/SIMD FFI đặc thù nếu chưa legalize).
- Cập nhật fixture hợp đồng FFI-012: tách biệt giữa ca kiểm thử dương tính (supported external call) và ca kiểm thử âm tính (unsupported signature/library).
- Mở rộng section `.rdata` trong `compiler/src/backend/pe.vri` để bổ sung các API `KERNEL32.dll` cần thiết cho compiler driver (`CreateFileA`, `ReadFile`, `CloseHandle`, `GetCommandLineA`, `GetStdHandle`, `WriteFile`, `ExitProcess`, `VirtualAlloc`, `VirtualFree`).
- Biên dịch thành công `compiler/src/entry.vri` thành `bin/virc-windows-x86_64.exe` và `bin/virc-windows-arm64.exe`.
- Xác minh native trên host Windows x86-64 vật lý (`vir-windows`).
- Cập nhật quy trình phát hành / cài đặt cho Windows không qua WSL.

### Out of Scope

- Hỗ trợ gọi thư viện C++ name mangling, COM, WinRT, hoặc exception SEH interop với C++.
- Hỗ trợ Windows 32-bit (x86/WoW32) hoặc Windows ARM32.
- Kiến trúc ARM64EC (ARM64 Emulation Compatible).
- Tùy ý bỏ qua kiểm tra an toàn: bất kỳ lời gọi hàm ngoại nào không hợp lệ đều phải bị chặn fail-closed tại thời điểm biên dịch.

## 4. Current Architecture

1. **Đăng ký FFI:** `compiler/src/lower/ast_to_mir.vri` khi gặp bất kỳ nút `AstType.ExternFunc` nào (dù là `native_read_i64` hay hàm do người dùng khai báo) đều gọi `ffi_import_register(...)` vào bảng ký hiệu toàn cục trong `compiler/src/bootstrap/ffi_imports.vri`.
2. **Cổng kiểm tra FFI hiện tại:** `compiler/src/pipeline.vri` gọi `pipeline_validate_ffi_target_contract()` ngay sau khi kết thúc `ast_lower_program(ast)` (trước cả tối ưu hóa MIR và chuyển đổi LIR). Khi `target_abi` là `Windows_AMD64` hoặc `Windows_ARM64`, chỉ cần `ffi_import_count() > 0`, hàm lập tức in `virc: error [E3104]: @bind(c) is unsupported for the selected Windows ABI` và thoát `sys_exit(1)`.
3. **Đánh dấu sử dụng FFI:** Việc đánh dấu hàm ngoại có được gọi thực tế hay không (`ffi_import_mark_used`) chỉ diễn ra rất muộn trong `compiler/src/lower/lir_to_mc/x86_64.vri` (dòng 944) và `arm64.vri` (dòng 1121).
4. **Intrinsics của Compiler:** Các hàm `native_read_*`, `native_write_*`, `native_mem_*`, `native_file_*`, `vir_get_platform`, và `syscall0..6` đã có `BuiltinId` trong `compiler/src/lower/ast_to_mir/builder.vri`, nhưng các file mã nguồn như `tlsf_core.vri`, `string_rt.vri`, `syscall.vri` vẫn chứa các dòng `extern func` để thỏa mãn bộ phân tích ngữ nghĩa (semantic pass).
5. **Trình phát PE:** `compiler/src/backend/pe.vri` hiện có cấu trúc cứng chỉ gồm 5 import của `KERNEL32.dll` (`ExitProcess`, `GetStdHandle`, `WriteFile`, `VirtualAlloc`, `VirtualFree`), đủ cho runtime tối thiểu của `win_smoke.vri`, nhưng chưa hỗ trợ nạp động bảng ký hiệu FFI hoặc nạp thêm các hàm I/O file (`CreateFileA`, `ReadFile`, `CloseHandle`) và CLI (`GetCommandLineA`) cho `virc.exe`.

## 5. Proposed Architecture

```
┌────────────────────────────────────────────────────────┐
│ AST (Programs / entry.vri)                             │
└──────────────────────────┬─────────────────────────────┘
                           │
                           ▼
┌────────────────────────────────────────────────────────┐
│ AST-to-MIR Lowering & Symbol Classification            │
│  - Builtin Intrinsics (native_*, vir_get_platform)     │
│    --> Lowered directly to MIR/LIR intrinsic nodes     │
│  - Foreign FFI Declarations (@bind(c), extern func)    │
│    --> Registered in ffi_import table with signature   │
└──────────────────────────┬─────────────────────────────┘
                           │
                           ▼
┌────────────────────────────────────────────────────────┐
│ MIR Optimizations & LIR Codegen                        │
│  - Mark used FFI imports at call sites                 │
└──────────────────────────┬─────────────────────────────┘
                           │
                           ▼
┌────────────────────────────────────────────────────────┐
│ Usage-Aware FFI Target Validation (pipeline_validate)   │
│  - Only validate USED FFI imports                      │
│  - Windows AMD64 & ARM64: legalize supported types     │
│    (integers, pointers, strings, void)                 │
│  - Unsupported signatures/providers fail closed E3104  │
└──────────────────────────┬─────────────────────────────┘
                           │
                           ▼
┌────────────────────────────────────────────────────────┐
│ LIR-to-MC & PE Backend Emission                        │
│  - Win64 ABI call lowering (32B shadow space, args)    │
│  - Dynamic / Extended PE .rdata IDT/IAT Generation     │
│    (KERNEL32 + required compiler I/O & memory APIs)    │
│  - Emit .text, .rdata, .pdata, .reloc                  │
└──────────────────────────┬─────────────────────────────┘
                           │
                           ▼
┌────────────────────────────────────────────────────────┐
│ Native Artifact: virc-windows-x86_64.exe               │
│ Executed on vir-windows (Windows 10/11 physical host) │
└────────────────────────────────────────────────────────┘
```

1. **Phân loại Intrinsic rõ rệt:** Nhận diện các ký hiệu compiler builtins (`native_*`, `vir_get_platform`, `syscall*`) ngay tại khâu đăng ký hoặc loại trừ chúng khỏi danh sách cần kiểm duyệt foreign ABI.
2. **Kiểm tra Hợp đồng FFI theo Lời gọi thực tế (Usage-Aware):**
   - Không từ chối chương trình chỉ vì có khai báo `extern func` nếu hàm đó không bao giờ được gọi.
   - Khi một hàm FFI được gọi trên Windows:
     - Cho phép các kiểu tham số hợp lệ: `int`, `i64`, `i32`, `i16`, `i8`, `u64`, `u32`, `u16`, `u8`, `ptr`, `string`, `void`.
     - Từ chối fail-closed với mã lỗi `E3104` nếu tham số hoặc giá trị trả về là kiểu không hỗ trợ trên Windows ABI (ví dụ kiểu struct phức tạp by-value, float/SIMD chưa có convention mapping) hoặc provider không hợp lệ.
3. **Mở rộng PE Emitter (`pe.vri`):**
   - Hỗ trợ xây dựng bảng nhập khẩu động hoặc mở rộng danh sách API của `KERNEL32.dll` trong `.rdata` để đáp ứng toàn bộ nhu cầu I/O của self-hosted compiler:
     - `CreateFileA` (mở file mã nguồn/output)
     - `ReadFile` (đọc nội dung file)
     - `WriteFile` (ghi mã máy/output/console)
     - `CloseHandle` (đóng file handle)
     - `GetCommandLineA` (lấy tham số dòng lệnh)
     - `GetStdHandle` (lấy handle stdout/stderr/stdin)
     - `VirtualAlloc` (cấp phát virtual memory)
     - `VirtualFree` (giải phóng virtual memory)
     - `ExitProcess` (thoát tiến trình)
   - Tương ứng, phát sinh các import thunk hợp lệ kết nối với từng mục trong IAT.
4. **Windows Runtime Provider (`rt/io.vri`, `rt/syscall.vri`):**
   - Khi mục tiêu là `TargetOS.Windows`, các hàm I/O cấp thấp (`sys_read`, `sys_write`, `sys_open`, `sys_close`, `sys_exit`, `vir_alloc`, `vir_free`) định tuyến chuẩn xác qua các thunk Win32 Kernel32 thay vì cố gắng gọi syscall số Linux/Darwin.

## 6. Design Decisions

### Decision 1: Phân biệt triệt để giữa Compiler Intrinsics và Foreign FFI

- **Decision:** Các hàm có tiền tố `native_` (`native_read_*`, `native_write_*`, `native_mem_*`, `native_file_*`), `vir_get_platform`, và `syscall*` được công nhận là compiler internal intrinsics. Chúng không phải là lời gọi hàm thư viện C của bên thứ ba (`@bind(c)`).
- **Rationale:** Các hàm này do chính compiler sinh mã máy nội tuyến (inlined machine instructions) hoặc định tuyến qua runtime provider. Việc gán mác `@bind(c)` cho chúng là sai lệch bản chất ngữ nghĩa và khiến cổng kiểm soát FFI từ chối sai (false positive).
- **Alternatives considered:** Giữ nguyên việc coi mọi `extern func` là foreign C binding. Bị bác bỏ vì khiến compiler không thể tự biên dịch chính mình (self-host) trên bất kỳ nền tảng nào chưa mở toàn diện FFI C của bên thứ ba.
- **Trade-offs:** Cần bảo đảm rằng nếu người dùng tự định nghĩa một hàm mang tên trùng với intrinsic thì compiler phải áp dụng quy tắc ưu tiên rõ ràng.

### Decision 2: Kiểm tra hợp đồng FFI theo tập hợp lời gọi thực tế (Usage-Aware Validation)

- **Decision:** Di chuyển hoặc kích hoạt kiểm định FFI hợp đồng mục tiêu sau khi đã xác định được tập hợp các hàm FFI thực sự được gọi (`ffi_import_used_count() > 0`), hoặc chỉ kiểm tra các hàm có trạng thái `used`.
- **Rationale:** Một module hoặc thư viện chuẩn có thể khai báo nhiều hàm tiện ích cho các nền tảng khác nhau. Việc từ chối biên dịch toàn bộ chương trình chỉ vì tồn tại một khai báo không được sử dụng là hành vi vi phạm nguyên tắc dead-code tolerance và cản trở việc chia sẻ mã nguồn đa nền tảng.
- **Alternatives considered:** Yêu cầu người dùng sử dụng tiền xử lý có điều kiện `#if os(windows)` quanh mọi khai báo `extern func`. Bị bác bỏ vì Vir v2.0 chủ trương kiểm tra kiểu nhất quán và không lạm dụng macro tiền xử lý thô.
- **Trade-offs:** Cần đặt điểm kiểm tra tại thời điểm thích hợp trong pipeline (sau khi LIR hạ lệnh call hoặc cuối AST-to-MIR nếu theo dõi call graph) để đảm bảo không bỏ sót bất kỳ lời gọi hàm ngoại thực tế nào.

### Decision 3: Hợp thức hóa chữ ký gọi hàm ngoại cơ bản trên Windows

- **Decision:** Cho phép các hàm ngoại có chữ ký kiểu số nguyên, con trỏ, chuỗi và void được biên dịch trên Windows x86-64 và Windows ARM64. Các chữ ký này sẽ được hạ lệnh theo đúng chuẩn Microsoft x64 Calling Convention (RCX, RDX, R8, R9, 32-byte shadow space) và Windows ARM64 Calling Convention (X0..X7, cô lập X18).
- **Rationale:** Cung cấp khả năng gọi API C cơ bản trên Windows là điều kiện bắt buộc để compiler và các chương trình Vir có thể tương tác với hệ điều hành Windows.
- **Alternatives considered:** Tiếp tục cấm 100% `@bind(c)` trên Windows cho đến khi hỗ trợ đầy đủ toàn bộ các kiểu dữ liệu phức tạp (struct by value, floating-point, SIMD). Bị bác bỏ vì làm tê liệt việc chuyển giao native compiler trên Windows mà không mang lại giá trị kỹ thuật.
- **Trade-offs:** Cần duy trì các bài kiểm thử âm tính (negative tests) nghiêm ngặt để đảm bảo các kiểu dữ liệu chưa được legalize (như struct truyền qua giá trị phức tạp) vẫn bị chặn fail-closed.

### Decision 4: Mở rộng bảng nhập khẩu PE cho self-hosted compiler

- **Decision:** Mở rộng section `.rdata` trong trình phát PE (`pe.vri`) để hỗ trợ đầy đủ các hàm Kernel32 phục vụ file I/O, bộ nhớ, và dòng lệnh của `virc.exe`.
- **Rationale:** Khác với `win_smoke.vri` vốn chỉ tính toán số học rồi trả về mã thoát, `virc.exe` phải đọc file mã nguồn `.vri`, phân bổ bộ nhớ động hàng chục megabyte, phân tích cú pháp, và ghi file nhị phân đầu ra. Các chức năng này bắt buộc phải có sự hỗ trợ của Win32 API.
- **Alternatives considered:** Liên kết với `msvcrt.dll` để dùng `fopen`, `fread`, `fwrite`. Bị bác bỏ vì mục tiêu kiến trúc của Vir là độc lập tối đa với C Runtime (pure Vir, no libc dependency), chỉ liên kết trực tiếp với thư viện hệ thống cốt lõi `KERNEL32.dll`.
- **Trade-offs:** Tăng nhẹ kích thước của section `.rdata` và mã thunk trong file PE, nhưng đảm bảo tính tự chủ 100% không phụ thuộc CRT.

## 7. Implementation Plan

### Phase 1 — Intrinsic Classification & FFI Usage-Aware Validation
- **Status:** COMPLETED & VERIFIED
- **Changes & Evidence:**
  - Classified compiler intrinsics (`native_*`, `vir_get_platform`, `syscall*`) in AST-to-MIR lowering.
  - Implemented usage-aware FFI validation in `compiler/src/pipeline.vri`, ensuring unused `@bind(c)` declarations do not trigger blanket `E3104`.
  - Negative tests in `tests/spec_gap_contract/bind_c_windows_abi_negative.vri` continue to fail closed with `E3104` (verified in Conformance Gate 6).

### Phase 2 — PE Import Table & Runtime Provider Extension
- **Status:** COMPLETED & VERIFIED
- **Changes & Evidence:**
  - Expanded `pe_build_rdata` and `pe_append_thunks` in `compiler/src/backend/pe.vri` to provide 10 Win32 Kernel32 APIs: `ExitProcess`, `GetStdHandle`, `WriteFile`, `VirtualAlloc`, `VirtualFree`, `CreateFileA`, `ReadFile`, `CloseHandle`, `SetFilePointer`, `GetCommandLineA`.
  - Verified IAT directory (size 0x58), Import directory (0x28), and thunks across x86-64 and ARM64 in Conformance Gate 4.

### Phase 3 — Windows External Call Lowering Legalization & Runtime Engine
- **Status:** COMPLETED & VERIFIED
- **Changes & Evidence:**
  - Legalized Microsoft x64 Calling Convention lowering (RCX, RDX, R8, R9, 32-byte shadow space, callee-save RDI/RSI preservation).
  - Resolved 64-bit boolean branch poisoning bug by appending `MCOpcode.X86_64_MOVZX_R8` after all `SETcc` instructions in `compiler/src/lower/lir_to_mc/x86_64.vri`.
  - Implemented string literal data relocation: tracked `RelocKind.X86_64_PC32` for `X86_64_LEA_RIP` in `compiler/src/backend/mc_encoder_x86_64.vri`, embedded user `.rdata` fragments in `compiler/src/backend/pe.vri`, and patched relative displacements.
  - Implemented pure Vir memory allocation stubs: `rt_alloc` bump allocator at `start_offset + 1152`, `rt_free` at `start_offset + 1184`.
  - Implemented pure Vir integer binary exponentiation stub `__vir_pow` at `start_offset + 1200`.
  - Corrected FNV-1a hash calculation in `compiler/src/ir/mir/opt/inlining.vri` from `(h ^ b)` (power operator) to `(h xor b)` (bitwise XOR).
  - Verified ARM64 Calling Convention and strict X18 platform register isolation (0 occurrences).

### Phase 4 — Cross-Building & Verifying Native `virc.exe`
- **Status:** COMPLETED & VERIFIED
- **Changes & Evidence:**
  - Synchronized `compiler/generated/virc.vri` via `tools/sync_virc.py`.
  - Verified bit-for-bit self-host bootstrap fixed point: `bin/virc` == `bin/virc_stage2` == `bin/virc_stage3` (SHA-256: `ed398fa5bfc7e85520e2c33aeae76e64c60366305077206d22588c8267f704a3`).
  - Cross-compiled `bin/virc-windows-x86_64.exe`: 6,420,928 bytes machine code (6,948,864 bytes binary) with 0 unpatched calls.
  - Cross-compiled `bin/virc-windows-arm64.exe`: 4,517,500 bytes machine code (5,046,272 bytes binary) with 0 unpatched calls.
  - Verified ARM64 canonical `__vir_pow` binary exponentiation opcodes (`0xB40000C1` cbz, `0x36000041` tbz, `0xB5FFFF81` cbnz).

### Phase 5 — Physical Host Execution & Native Verification Gates
- **Status:** COMPLETED & VERIFIED (x86-64 PASS, ARM64 BLOCKED)
- **Changes & Evidence:**
  - Conformance Gates 1–6d pass 100% in `tests/windows_conformance/test_windows_conformance_gates.sh`:
    - Gate 1: Cross-compilation to PE32+ (x86-64 & ARM64) PASS.
    - Gate 2: Format identification PASS.
    - Gate 3: Section layout (.text, .rdata, .pdata, .reloc) PASS.
    - Gate 4: Data directories & IAT conformance PASS.
    - Gate 5: ABI calling convention & unwind metadata PASS.
    - Gate 6a: Negative FFI contract fail-closed check (E3104) PASS.
    - Gate 6b: Positive FFI contract compilation (win_ffi_pos.vri) PASS.
    - Gate 6c: Power operator binary exponentiation (win_pow.vri) PASS.
    - Gate 6d: Negative layout bounds & slot overflow fail-closed PASS.
  - Gate 7 status: Physical host `vir-windows` online via SSH; execution verification succeeded across all 7 tests (smoke exit 15, args exit 42, stdout, file_io exit 0, pow exit 0, pow_edge exit 0, positive FFI exit 0).
  - Windows on ARM physical runner remains absent; reported strictly fail-closed `BLOCKED` (exit code 2).

### Phase 6 — Full Regression, Fixed-Point, Packaging & Governance
- **Status:** COMPLETED & VERIFIED
- **Evidence:**
  - Full regression: `./run_tests.sh full` executed — 1344/1344 PASS (100% across all 31 Spec v2.0 groups).
  - Minimum regression: `./run_tests.sh min` executed — PASS.
  - Compiler architecture gate: `./bin/vir-pass-check` PASS.
  - Paper standard validation: `./paper validate && ./paper registry --check` PASS.
  - Both `virc-windows-x86_64.exe` and `virc-windows-arm64.exe` produced and verified locally.
  - Bit-for-bit self-host fixed point confirmed: `bin/virc` == `bin/virc_stage2` == `bin/virc_stage3` (SHA-256: `436951d0fe9c725218a2f81914c6bd15709a0d835543314bc5bb1e81a4697b23`).
  - Native installer `install.ps1` verified on physical `vir-windows` with SHA-256 checksum, sysroot resolution, and native compilation smoke test.
  - Verification report `VIRC-RPT-0076` accepted. Plan transitioned to `COMPLETED`.

## 8. Compatibility

- **Source compatibility:** Hoàn toàn tương thích ngược với mã nguồn Vir hiện tại. Không thay đổi cú pháp ngôn ngữ.
- **Target portability:** Các target hiện hành (`macos-arm64`, `linux-x86_64`, `linux-riscv64`, `wasm32-wasi-p1`) giữ nguyên 100% hành vi, không bị ảnh hưởng bởi việc nới lỏng chọn lọc trên Windows.
- **ABI safety:** Giữ vững nguyên tắc an toàn fail-closed; bất kỳ chữ ký ngoại nào chưa được kiểm chứng đầy đủ trên Windows ABI đều bị chặn phát sinh mã với thông báo lỗi rõ ràng.

## 9. Migration

Không yêu cầu migration cho mã nguồn người dùng. Người dùng trên Windows sẽ có thể trực tiếp sử dụng `virc.exe` để biên dịch mã nguồn Vir bản địa mà không cần cài đặt môi trường giả lập WSL hay cross-compile từ hệ điều hành khác.

## 10. Validation Plan

- **FFI Contract Unit & Negative Tests:** Kiểm tra bộ phân loại FFI với các chữ ký hợp lệ và không hợp lệ trên Windows targets.
- **PE Conformance Gates:** Chạy `./tests/windows_conformance/test_windows_conformance_gates.sh` kiểm tra định dạng PE, 4 section, import table, thunks, và disassembly calling convention.
- **Cross-Build Verification:** Kiểm chứng việc build `virc-windows-x86_64.exe` và `virc-windows-arm64.exe` thành công từ `entry.vri`.
- **Physical Windows Host Execution:** SSH tới `vir-windows` để chạy `virc.exe --version`, biên dịch fixture và chạy fixture trên môi trường Windows 10/11 x86-64 thực tế.
- **Full Regression Suite:** Chạy `./run_tests.sh min` (881 tests) và `./run_tests.sh full` (1342 tests) đảm bảo 0 regressions.
- **Architecture & Fixed-Point Verification:** `./bin/vir-pass-check` PASS và xác nhận Stage2 = Stage3 SHA-256 bit-for-bit identity.
- **VPS Paper Validation:** `./paper registry --check` và `./paper validate` PASS.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Lệch địa chỉ IAT hoặc thunk trong PE `.rdata` khi mở rộng danh sách API | Trung bình | Cao (Crash / Access Violation khi gọi hàm) | Căn chỉnh nghiêm ngặt offset của từng entry IAT (8 bytes trên PE32+) và tính toán chính xác relative displacement `disp32` trong thunk `FF 25 <disp32>`. |
| Tràn shadow space hoặc sai lệch alignment stack 16-byte trong lời gọi FFI Win64 | Trung bình | Cao (Crash trong runtime Windows) | Áp dụng logic chuẩn Win64 frame sizing đã được nghiệm thu trong `x86_64.vri` (PLN-0056). |
| Bỏ lọt chữ ký FFI phức tạp gây sai lệch dữ liệu | Thấp | Cao | Chỉ cho phép tập kiểu dữ liệu nguyên thủy đã xác minh (integer, pointer, string, void); fail-closed mọi kiểu phức tạp khác. |
| Thiếu runner vật lý cho Windows on ARM | Cao | Thấp | Tuân thủ tiêu chuẩn fail-closed: kiểm chứng nhị phân bằng tooling độc lập (`objdump`), ghi nhận trạng thái runner ARM64 là `BLOCKED`, không báo giả `PASS`. |

## 12. Rollback Strategy

Nếu phát hiện bất kỳ sai lệch ABI hoặc lỗi hồi quy nào trên các target hiện hữu, hoàn nguyên các thay đổi trong `compiler/src/pipeline.vri` và `compiler/src/backend/pe.vri` để khóa lại cổng FFI Windows về chế độ fail-closed `E3104` ban đầu, sau đó loại bỏ các artifact phát sinh.

## 13. Exit Criteria

- [x] `VIRC-PLN-0057` hoàn thành tất cả các phase và chuyển sang trạng thái `COMPLETED`.
- [x] Phân loại rõ ràng compiler intrinsics (`native_*`, `vir_get_platform`, `syscall*`), không bị chặn nhầm là foreign FFI.
- [x] Kiểm định FFI chuyển sang usage-aware, không từ chối chương trình chỉ vì khai báo `extern func` không sử dụng.
- [x] Chữ ký external C cơ bản (int, ptr, string, void) được hỗ trợ trên Windows AMD64 và Windows ARM64 với calling convention chuẩn.
- [x] Các chữ ký/provider không hỗ trợ bị chặn fail-closed với chẩn đoán ổn định `E3104`.
- [x] Bảng nhập khẩu PE (`pe.vri`) mở rộng đủ các API `KERNEL32.dll` cần thiết cho compiler.
- [x] Cross-compile thành công `compiler/src/entry.vri` thành `virc-windows-x86_64.exe` và `virc-windows-arm64.exe`.
- [x] Xác minh thực tế trên host Windows x64 vật lý (`vir-windows`): `virc.exe --version` chạy thành công, phân giải sysroot độc lập thư mục, biên dịch và chạy fixture ra kết quả đúng.
- [x] Runner Windows on ARM ghi nhận trạng thái `BLOCKED` fail-closed (không báo giả PASS) cho tới khi có phần cứng thật.
- [x] Toàn bộ bộ test hồi quy (`run_tests.sh min/full`), `vir-pass-check`, và fixed-point stage2/stage3 pass 100%.
- [x] Báo cáo xác minh `VIRC-RPT-0076` được tạo, nghiệm thu đầy đủ và `./paper validate` pass sạch.

## 14. Related Papers

- `VIRC-ISS-0075` — Primary owner issue (Windows native virc bootstrap is blocked by blanket extern FFI rejection)
- `VIRC-ISS-0071` — Base Windows PE/COFF and ABI conformance issue
- `VIRC-PLN-0056` — Base Windows implementation plan
- `VIRC-RPT-0073` — Base Windows conformance report
- `VIRC-RPT-0076` — Windows native compiler bootstrap and FFI classification verification report
- `VIR-SPC-0024` — Multi-platform backend architecture specification

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-15 | Created implementation plan for VIRC-ISS-0075 to resolve blanket FFI rejection and achieve native Windows compiler bootstrap. |
| 2026-10-16 | Linked VIRC-RPT-0076 |
| 2026-10-16 | Completed all phases; verified on physical Windows 11 host (vir-windows); status -> COMPLETED. |
