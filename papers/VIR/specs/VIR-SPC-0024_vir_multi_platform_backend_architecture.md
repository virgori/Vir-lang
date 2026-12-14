---
id: "VIR-SPC-0024"
type: "SPEC"
domain: "VIR"
title: "VIR Multi-Platform Backend Architecture"
status: "DRAFT"
version: "1.0.0"
language: "vi"
spec_class: "ARCHITECTURE"
aliases: []
created: "2026-10-12"
updated: "2026-10-12"
owners:
  - "VIR"
  - "VIRC"
components:
  - "target-model"
  - "native-backends"
  - "wasm-backend"
  - "runtime-providers"
  - "object-writers"
  - "assembly-emission"
related:
  issues: []
  plans: []
  reports: []
supersedes: null
superseded_by: null
tags:
  - "backend"
  - "target-architecture"
  - "abi"
  - "runtime-provider"
  - "assembly"
  - "webassembly"
---

# VIR-SPC-0024 — VIR Multi-Platform Backend Architecture

## 1. Mục đích

Đặc tả này định nghĩa kiến trúc chuẩn tắc cho hệ backend đa nền tảng của VIR:
cách một target được mô hình hóa, ranh giới giữa instruction backend, OS ABI,
runtime provider, object format, linker và assembly printer, cùng các hợp đồng
phải được bảo toàn giữa mọi target.

Đây là đặc tả kiến trúc, **không phải báo cáo tình trạng implement**. Việc một
profile xuất hiện trong ma trận chuẩn tắc không khẳng định compiler hiện tại đã
emit, link hoặc chạy được profile đó. Tình trạng triển khai, test, giới hạn và
evidence của từng target thuộc `VIRC-ISS`, `VIRC-PLN` và `VIRC-RPT`, không được
ghi vào paper này như một capability matrix theo thời điểm.

Đặc tả bao phủ các profile chuẩn:

- macOS ARM64 dùng raw syscall;
- macOS ARM64 dùng `libSystem`;
- Linux x86-64;
- Linux ARM64;
- Linux RISC-V 64, gồm capability RVV khi được bật;
- WebAssembly 32-bit với WASI Preview 1;
- Windows x86-64;
- Windows ARM64;
- FreeBSD x86-64;
- FreeBSD ARM64;
- assembly text sinh ra từ các backend tương ứng.

### 1.1. Quan hệ với các SPEC hiện có

- `VIR-SPC-0005` tiếp tục quản lý ownership, lifetime, arena và memory
  semantics. Backend MUST bảo toàn các semantics đó.
- `VIR-SPC-0007` tiếp tục quản lý ranh giới language/compiler/library và nguyên
  tắc runtime opt-in.
- `VIR-SPC-0009` tiếp tục quản lý kiến trúc multi-target/runtime tổng quát và
  các chi tiết syscall/runtime đã được chuẩn hóa ở đó.
- `VIR-SPC-0017` và `VIR-SPC-0018` tiếp tục quản lý ngữ nghĩa ngôn ngữ.
- Khi có xung đột về **taxonomy backend, target profile hoặc ranh giới giữa
  codegen/runtime/object writer**, paper tập trung này chi phối. Paper này không
  thay đổi cú pháp hay semantics của ngôn ngữ VIR.

## 2. Ngôn ngữ chuẩn tắc và phạm vi

Các từ **MUST**, **MUST NOT**, **SHOULD**, **SHOULD NOT** và **MAY** mang nghĩa
chuẩn tắc theo VPS.

Trong phạm vi:

- mô hình target và tên profile chuẩn;
- pipeline native, WebAssembly và assembly text;
- calling ABI, runtime provider, object/module format và linking boundary;
- data layout, stack, relocation, symbol và memory-contract invariants;
- capability discovery, diagnostics và fail-closed behavior;
- quy tắc thêm backend hoặc target profile mới.

Ngoài phạm vi:

- phần trăm hoàn thành hoặc danh sách file đã implement;
- roadmap, milestone, kế hoạch release hoặc ưu tiên triển khai;
- số syscall cụ thể, opcode encoding đầy đủ hoặc layout byte của từng object
  format;
- kết quả test/benchmark theo một revision compiler;
- lựa chọn scheduler, allocator policy hoặc thư viện ứng dụng cụ thể.

## 3. Mô hình target trực giao

Một backend target MUST được xác định bằng tích trực giao sau:

```text
Target profile =
    Architecture
  × Operating system / execution environment
  × Calling ABI
  × Runtime provider
  × Object or module format
  × Assembly dialect
  × Pointer width
  × Stack alignment
  × Target capabilities
```

Không thành phần nào được suy ra chỉ từ một thành phần khác nếu phép suy đó có
thể tạo ra nhiều kết quả hợp lệ. Ví dụ, `ARM64` không tự động đồng nghĩa với
macOS, AAPCS64 không tự động chọn ELF hay Mach-O, và PE/COFF không tự động chọn
Windows AMD64 thay vì Windows ARM64.

### 3.1. Các chiều chuẩn

| Chiều | Giá trị chuẩn trong phạm vi paper |
|---|---|
| Architecture | `ARM64`, `X86_64`, `RISCV64`, `Wasm32` |
| OS / environment | `Darwin`, `Linux`, `Windows`, `WASI_P1`, `FreeBSD` |
| Calling ABI | `AAPCS64`, `SysV_AMD64`, `RV64D`, `WasmMVP`, `Windows_AMD64`, `Windows_ARM64` |
| Runtime provider | `DarwinRawSyscall`, `DarwinLibSystem`, `LinuxSyscall`, `WindowsKernel32`, `WASIP1`, `FreeBSDSyscall` |
| Object/module format | `MachO`, `ELF`, `PE_COFF`, `Wasm` |
| Assembly dialect | Darwin assembly, GNU ELF, Intel x86, GNU RISC-V, WAT hoặc dialect được toolchain Windows tương ứng chấp nhận |
| Emit kind | executable, relocatable object, assembly text; Wasm binary và WAT là các sản phẩm tương ứng của pipeline Wasm |

`Emit kind` là lựa chọn đầu ra, không phải target architecture. Cụ thể, `asm`
MUST NOT được mô hình hóa như một architecture độc lập.

### 3.2. Host và target

Host chạy `virc` và target nhận output là hai khái niệm độc lập. Backend MUST
được cấu hình hoàn toàn từ target profile; nó MUST NOT dùng host OS, host
architecture hoặc host linker làm fallback ngầm.

Cross-compilation MUST tạo cùng target semantics với native compilation. Nếu
host không có assembler, linker hoặc SDK cần thiết cho một emit kind, compiler
MUST báo thiếu capability/toolchain thay vì đổi target.

### 3.3. Tên profile chuẩn

Các tên sau là canonical trong phạm vi đặc tả:

| Canonical target | Architecture | OS/env | Calling ABI | Runtime provider | Format |
|---|---|---|---|---|---|
| `macos-arm64` | ARM64 | Darwin | AAPCS64 | Darwin raw syscall | Mach-O |
| `macos-arm64-libsystem` | ARM64 | Darwin | AAPCS64 | Darwin `libSystem` | Mach-O |
| `linux-arm64` | ARM64 | Linux | AAPCS64 | Linux syscall | ELF |
| `linux-x86_64` | x86-64 | Linux | System V AMD64 | Linux syscall | ELF |
| `linux-riscv64` | RISC-V 64 | Linux | RV64D | Linux syscall | ELF |
| `wasm32-wasi-p1` | Wasm32 | WASI Preview 1 | Wasm MVP | WASI Preview 1 imports | Wasm |
| `windows-arm64` | ARM64 | Windows | Windows ARM64 | Win32/Kernel32 provider | PE/COFF |
| `windows-x86_64` | x86-64 | Windows | Windows AMD64 | Win32/Kernel32 provider | PE/COFF |
| `freebsd-x86_64` | x86-64 | FreeBSD | System V AMD64 | FreeBSD syscall | ELF |
| `freebsd-arm64` | ARM64 | FreeBSD | AAPCS64 | FreeBSD syscall | ELF |

Tên rút gọn hoặc alias MAY tồn tại ở CLI nhưng MUST resolve về đúng một profile
canonical trước khi lowering bắt đầu. `libsys` chỉ là cách gọi tắt trong trao
đổi; tên provider và profile chuẩn dùng `libSystem`.

## 4. Kiến trúc pipeline

### 4.1. Phần dùng chung, không phụ thuộc target

Lexer, parser, semantic analysis, ownership/borrow analysis và phần MIR không
phụ thuộc target MUST không chứa syscall number, object header, register vật
lý, relocation kiểu Mach-O/ELF/PE hay cú pháp assembler.

Target-specific lowering chỉ được bắt đầu sau khi:

1. source semantics đã được xác lập;
2. target profile đã resolve thành công;
3. capability cần cho emit kind đã được kiểm tra;
4. data layout và ABI của target đã được cố định.

### 4.2. Pipeline native

Các target ARM64, x86-64 và RISC-V 64 dùng kiến trúc logic sau:

```text
MIR target-neutral
  → target legalization
  → LIR có kiểu và kích thước thao tác đầy đủ
  → register allocation theo ABI
  → machine-instruction representation
  → binary encoder / object writer / assembly printer
  → executable, object hoặc assembly text
```

Instruction selection và register allocation MUST phụ thuộc architecture và
calling ABI, nhưng MUST NOT trực tiếp viết Mach-O, ELF hoặc PE/COFF headers.
Object writer MUST không tự phát minh instruction sequences để bù cho lowering
thiếu.

Machine-instruction representation MUST giữ đủ thông tin về operand width,
symbol, label, relocation và addend để binary encoder và assembly printer là
hai consumer tương đương về semantics.

### 4.3. Pipeline WebAssembly

WebAssembly là stack machine có structured control flow và MUST có nhánh
lowering riêng:

```text
MIR target-neutral
  → Wasm legalization
  → structured control representation
  → stackification
  → Wasm binary hoặc WAT
```

Native physical-register allocation, native syscall convention và native
object writer MUST NOT bị áp lên Wasm. Tương tác hệ thống của
`wasm32-wasi-p1` MUST đi qua imports/capabilities của WASI Preview 1 hoặc qua
imports được khai báo tường minh; backend MUST NOT giả lập syscall Linux trong
linear memory.

### 4.4. Assembly text

Assembly text là một emit kind dùng cùng legalized machine representation với
binary native. Với Wasm, WAT là textual form của pipeline Wasm.

Assembly printer MUST:

- giữ nguyên calling ABI, register assignment, symbol binding và relocation
  intent của binary path;
- chọn dialect từ target profile;
- không dùng dialect của host làm mặc định ngầm;
- phát output có thể được assembler/toolchain tương ứng tiêu thụ, hoặc báo
  diagnostic nếu dialect đó chưa được định nghĩa;
- không trở thành một lowering backend song song có semantics riêng.

## 5. Các ranh giới kiến trúc bắt buộc

### 5.1. Instruction backend và object writer

ARM64 lowering SHOULD được tái sử dụng cho Mach-O, ELF và PE/COFF sau khi ABI
đã legalize; x86-64 lowering SHOULD được tái sử dụng cho ELF và PE/COFF. Mọi
khác biệt về section, symbol table, imports, relocations, entry metadata và
container header thuộc object writer/linker.

Một object writer MUST chỉ nhận instruction/data/relocation đã hợp lệ cho
target. Nó MUST từ chối relocation hoặc section semantics không biểu diễn được
thay vì ghi artifact gần đúng.

### 5.2. OS ABI và runtime provider

OS không đồng nhất với runtime provider. Hai profile macOS ARM64 có cùng
architecture, calling ABI và object format nhưng khác runtime boundary:

- `macos-arm64` dùng Darwin raw syscall adapter;
- `macos-arm64-libsystem` dùng imported `libSystem` symbols và dynamic-linking
  metadata thích hợp.

Hai provider MUST cho cùng Vir-level semantics đối với các primitive chung,
nhưng MUST không âm thầm gọi lẫn nhau. Raw-syscall profile MUST không giả định
`libSystem`; `libSystem` profile MUST không nhúng raw syscall như fallback ẩn.

Linux profiles dùng Linux syscall adapter phù hợp architecture. Windows
profiles dùng Win32/Kernel32 provider và MUST không emit Linux syscall stubs.
WASI dùng import model của Wasm và MUST không giả định process model native.

### 5.3. Runtime API và normalization

Backend/runtime boundary MUST cung cấp các primitive chuẩn hóa tối thiểu cho:

- process entry và termination;
- byte I/O;
- virtual/linear memory acquisition và release hoặc growth;
- error/result normalization;
- external symbol/import resolution;
- time, environment hoặc process capabilities khi chương trình yêu cầu.

OS flags, syscall numbers, carry/error conventions, import ordinals và native
handles MUST kết thúc ở OS adapter/runtime provider. Chúng MUST không rò vào
language semantics, target-neutral MIR hoặc public allocator contract.

## 6. Hợp đồng theo backend family

### 6.1. ARM64

ARM64 backend MUST tách các biến thể ABI/runtime sau:

- Darwin AAPCS64 + Mach-O + raw syscall;
- Darwin AAPCS64 + Mach-O + `libSystem`;
- Linux AAPCS64 + ELF + Linux syscall;
- Windows ARM64 ABI + PE/COFF + Win32/Kernel32.

Một instruction encoding có thể dùng chung, nhưng prologue/epilogue, reserved
registers, unwind metadata, symbol decoration, relocation và external-call
sequence MUST theo đúng target profile.

### 6.2. x86-64

x86-64 backend MUST phân biệt ít nhất:

- System V AMD64 + ELF + Linux syscall;
- Windows AMD64 + PE/COFF + Win32/Kernel32.

Register arguments, shadow/home space, red-zone policy, callee-saved set,
stack alignment và unwind/import metadata MUST được chọn từ calling ABI, không
được suy từ architecture đơn thuần.

### 6.3. RISC-V 64 và RVV

Profile cơ sở `linux-riscv64` dùng RV64 calling ABI, ELF và Linux syscall
provider. RISC-V Vector (RVV) là capability của target, không phải OS hoặc
object format mới.

Backend MUST chỉ emit RVV khi capability đó được bật và toàn bộ instruction,
register, calling-boundary và save/restore requirements liên quan được thỏa.
Khi RVV không được bật, scalar lowering MUST vẫn đúng. Backend MUST NOT phát
RVV chỉ vì compiler host hỗ trợ vector hoặc vì một optimization có lợi về lý
thuyết.

### 6.4. WebAssembly

`wasm32-wasi-p1` MUST dùng pointer width 32-bit, linear memory, structured
control flow, Wasm module format và WASI Preview 1 import boundary.

Backend MUST định nghĩa rõ representation và lowering của:

- integer/floating-point widths;
- linear-memory address calculation;
- function/table references;
- traps và error translation;
- imports/exports;
- memory growth và allocator backing.

Native stack pointer, native object relocation và native syscall ABI MUST không
được giả định trong Wasm pipeline.

### 6.5. Windows

Windows x86-64 và Windows ARM64 là hai calling ABI riêng dù dùng chung
PE/COFF và runtime-provider family.

Windows backend MUST sở hữu rõ:

- PE/COFF sections, symbols, relocations và imports;
- entry/startup contract;
- ABI-specific call lowering và stack/unwind metadata;
- Win32/Kernel32 external boundary;
- assembly dialect/toolchain contract cho từng architecture.

Backend MUST NOT tạo PE/COFF container chứa startup, syscall hoặc calling
sequence của Linux/macOS.

## 7. Hợp đồng data layout, memory và call boundary

Mọi backend MUST bảo toàn cùng source-level ownership/lifetime semantics:

- move phải làm source binding mất hiệu lực theo language contract;
- borrow không được sống lâu hơn owner hoặc arena;
- promotion của owned graph phải bao phủ toàn bộ reachable graph;
- reset/release arena không được giữ lại borrow hoặc raw pointer như thể
  lifetime đã được kéo dài;
- cleanup cho resource ngoài memory phải giữ đúng control-flow semantics.

Target profile MUST định nghĩa tối thiểu:

- pointer width và endianness;
- scalar size/alignment và aggregate layout;
- stack alignment và frame contract;
- argument/return classification;
- caller/callee-saved register sets;
- spill-slot alignment;
- atomic width/capabilities;
- relocation width và addressability constraints.

Backend MUST không thay đổi language-visible layout theo optimization level.
Nếu một type hoặc operation không thể biểu diễn đúng trên target, compilation
MUST fail closed với diagnostic trước khi tạo artifact.

## 8. Capability và feature model

Capability như SIMD, NEON, SSE, RVV, atomics, bulk memory hoặc Wasm SIMD MUST
được mô hình hóa tách khỏi canonical target name trừ khi capability đó thay đổi
ABI hoặc artifact compatibility.

Một optimization MAY chọn fast path khi capability hiện diện, nhưng MUST có
lowering đúng không phụ thuộc capability hoặc phải phát diagnostic rõ ràng nếu
operation được khai báo là target-specific.

Capability MUST được quyết định từ target configuration hoặc explicit build
policy. Host CPU probing MUST NOT âm thầm thay đổi artifact cross-compiled.

## 9. Linking, symbols và FFI

Backend MUST phân biệt:

- symbol nội bộ;
- exported symbol;
- imported external symbol;
- local label;
- runtime intrinsic;
- relocatable reference.

`@bind(c)` MUST dùng C ABI của target profile, không dùng một C ABI toàn cục.
`@bind(asm)` MUST được validate theo architecture và dialect đích.
`@bind(wasm)` MUST hạ thành import/export contract của Wasm thay vì native
symbol call.

Internal linker và external toolchain MAY cùng tồn tại, nhưng cả hai MUST tiêu
thụ cùng target contract. Chuyển linker MUST không thay đổi calling ABI,
runtime provider hoặc source-level semantics.

## 10. Fail-closed và diagnostics

Compiler MUST từ chối trước khi ghi artifact khi gặp một trong các trường hợp:

- target profile không resolve được;
- architecture, ABI, runtime provider và object format không tương thích;
- emit kind không có đường lowering hợp lệ;
- operation/intrinsic không được backend biểu diễn đầy đủ;
- relocation, import, unwind hoặc entry contract không thể ghi đúng;
- required target capability bị thiếu;
- assembly dialect cho target chưa được định nghĩa.

Compiler MUST NOT:

- fallback sang host target;
- thay raw syscall bằng `libSystem` hoặc ngược lại mà không có lựa chọn tường
  minh;
- emit foreign syscall stubs trong Mach-O/ELF/PE/Wasm container;
- bỏ qua operation không hỗ trợ;
- quảng cáo artifact thành công chỉ vì container header hợp lệ.

Diagnostic SHOULD nêu canonical target, emit kind, capability còn thiếu và
stage từ chối.

## 11. Conformance và ranh giới evidence

Một implementation chỉ conform với profile khi có evidence độc lập cho toàn bộ
đường đi mà nó tuyên bố hỗ trợ:

1. target resolution và fail-closed negative cases;
2. ABI call/return, stack và register preservation;
3. typed loads/stores, scalar widths và aggregate layout;
4. runtime-provider boundary và error normalization;
5. object/module structure, symbols và relocations;
6. assembly hoặc disassembly inspection khi áp dụng;
7. execution trên target/runtime tương ứng;
8. ownership, arena, cleanup và optimization-level parity;
9. cross-host reproducibility cho cross-compilation.

Evidence MUST được ghi trong VIRC papers/tests theo revision. Không được sửa
SPEC này để biến implementation gap thành kiến trúc hợp lệ, và không được thêm
cột PASS/FAIL theo thời điểm vào ma trận target chuẩn tắc.

## 12. Mở rộng backend

Backend architecture mới MAY được thêm mà không thay đổi ngôn ngữ nếu nó:

- có canonical target profile không mơ hồ;
- định nghĩa đầy đủ mọi chiều ở §3;
- bảo toàn language, ownership và memory semantics;
- có lowering và runtime boundary fail-closed;
- không đưa OS/object-format knowledge vào target-neutral IR;
- định nghĩa conformance suite và evidence requirements;
- cập nhật version và Revision History của SPEC này khi thay đổi normative
  target matrix hoặc backend contract.

Target alias mới không cần revision normative nếu nó chỉ resolve về profile đã
có và không thay đổi semantics. Architecture, ABI, runtime provider hoặc format
mới là thay đổi normative.

## 13. Tương thích

- Việc tách `macos-arm64` và `macos-arm64-libsystem` là bắt buộc; hai profile
  không thay thế ngầm cho nhau.
- `asm`/WAT là emit kind; tooling cũ coi chúng là target riêng phải migrate về
  target profile cộng emit kind.
- Thêm capability không đổi ABI MAY tương thích ngược khi default vẫn giữ
  baseline profile.
- Thay calling ABI, pointer width, aggregate layout, runtime provider hoặc
  object format của một canonical target là breaking architectural change và
  cần version phù hợp hoặc profile mới.
- Implementation có thể chưa hoàn tất một profile DRAFT, nhưng MUST không mô tả
  artifact không conform là implementation của profile đó.

## 14. Revision History

| Date | Version | Change |
|---|---|---|
| 2026-10-12 | 1.0.0 | Mở đặc tả kiến trúc backend đa nền tảng; định nghĩa 8 target profile, pipeline native/Wasm/assembly, runtime-provider boundary và ranh giới rõ giữa kiến trúc với tình trạng implement |
