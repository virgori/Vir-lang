---
id: "VIRC-ISS-0070"
type: "ISSUE"
domain: "VIRC"
title: "Windows and FreeBSD backends lack end-to-end implementation and conformance"
status: "REJECTED"
severity: "S1"
priority: "P1"
created: "2026-10-12"
updated: "2026-10-13"
owners:
  - "VIRC"
components:
  - "target-model"
  - "x86-64-codegen"
  - "arm64-codegen"
  - "windows-backend"
  - "freebsd-backend"
  - "runtime-providers"
  - "pe-coff"
  - "elf"
  - "cross-target-ci"
related:
  issues:
    - "VIRC-ISS-0014"
    - "VIRC-ISS-0071"
    - "VIRC-ISS-0072"
  plans: []
  reports: []
supersedes: null
superseded_by: "VIRC-ISS-0072"
tags:
  - "windows"
  - "freebsd"
  - "backend"
  - "abi"
  - "runtime"
  - "pe-coff"
  - "elf"
  - "cross-compilation"
---

# VIRC-ISS-0070 — Windows and FreeBSD backends lack end-to-end implementation and conformance

## 1. Summary

VIR chưa có đường backend production end-to-end cho Windows và FreeBSD.

Windows đã có hai target metadata `windows-x86_64` và `windows-arm64`, nhưng cả
hai bị capability gate từ chối trước lowering. Thiếu Windows ABI lowering,
runtime provider hoàn chỉnh và PE import/unwind path đã được audit chi tiết tại
`VIRC-ISS-0014`.

FreeBSD chưa xuất hiện trong target OS model, runtime-provider model, host
platform model, target parser, CLI target list, backend tests hoặc kiến trúc
target chuẩn tắc. Compiler hiện báo `unknown target` cho các tên probe FreeBSD;
các tên probe này chỉ dùng để chứng minh chưa có target resolution, không được
coi là tên canonical đã phê duyệt.

Issue này là issue điều phối cho việc đưa cả hai họ backend lên trạng thái có thể
compile, link, kiểm tra độc lập và chạy native. Nó không thay thế
`VIRC-ISS-0014`; toàn bộ tiêu chí Windows chuyên biệt vẫn do issue đó quản lý.

Issue được đưa về trạng thái terminal `REJECTED` ngày 2026-10-13 vì scope ghép
hai platform tạo dependency và closure gate không độc lập. Windows nay do
`VIRC-ISS-0071` quản lý; phần FreeBSD độc lập được supersede bởi
`VIRC-ISS-0072`. Metadata `superseded_by` trỏ tới successor của phần công việc
mới mà issue này đã mở, còn quan hệ với Windows successor được giữ trong
`related.issues` và lịch sử này.

## 2. Context

Audit được thực hiện ngày 2026-10-12 trên working tree tại HEAD
`40746bb560b52cba2f57ffa6adb1bc3d6d4471cd`. Working tree có nhiều thay đổi chưa
commit; evidence dưới đây mô tả source và `bin/virc` được quan sát tại thời điểm
audit, không khẳng định một release đã xuất bản.

`VIR-SPC-0024` định nghĩa kiến trúc backend trực giao và hai profile Windows,
nhưng hiện chưa định nghĩa FreeBSD. Vì vậy implementation FreeBSD MUST có một
revision chuẩn tắc xác định canonical target profile, architecture scope,
calling ABI, runtime provider, object format và assembly dialect trước khi
capability được bật.

`VIRC-ISS-0014` đã ghi nhận khoảng trống Windows x86-64/ARM64 ở ABI, startup,
runtime, imports/IAT, relocations và unwind metadata. Issue hiện tại chỉ gom
dependency đó vào một mục tiêu platform-backend chung và mở nhánh FreeBSD chưa
được theo dõi trước đây.

## 3. Expected Behavior

- Mỗi Windows target chỉ được đánh dấu supported sau khi thỏa toàn bộ acceptance
  criteria của `VIRC-ISS-0014` trên architecture tương ứng.
- Một revision của `VIR-SPC-0024` định nghĩa profile FreeBSD canonical trước khi
  compiler nhận profile đó là supported.
- Target resolution tách architecture, OS, calling ABI, runtime provider,
  object format, assembly dialect, pointer width và stack alignment; không dùng
  host target làm fallback.
- Windows dùng đúng Windows AMD64 hoặc Windows ARM64 ABI, PE/COFF và
  Win32/Kernel32 provider; không emit Linux/Darwin syscall stubs.
- FreeBSD dùng ABI, runtime boundary và artifact contract được SPEC phê duyệt;
  không được coi ELF hoặc System V spelling là bằng chứng đủ cho OS support.
- Startup, argument/environment ingestion, process exit, byte I/O, virtual
  memory, error normalization, external symbols và FFI hoạt động qua đúng
  runtime provider của target.
- Executable/object/assembly outputs cùng bắt nguồn từ legalized lowering và giữ
  cùng call/data-layout semantics.
- Mỗi target có negative gates, structural validation và native execution
  evidence; thiếu runner là `BLOCKED`, không phải `PASS`.

## 4. Actual Behavior

### 4.1. Windows được nhận diện nhưng bị từ chối

`compiler/src/target/target_spec.vri` tạo `windows-x86_64` và
`windows-arm64`, gán Windows calling ABI, `WindowsKernel32` và `PE_COFF`.
`target_spec_is_supported()` sau đó trả 0 cho mọi `TargetOS.Windows`, nên CLI
phát `target runtime is not supported` và không tạo artifact.

Chi tiết về production ABI lowering, PE imports/IAT, relocation, unwind và
runner gap được quản lý tại `VIRC-ISS-0014` và không được chép lại thành một
Windows issue thứ hai ở đây.

### 4.2. FreeBSD chưa có target identity

Không có FreeBSD value trong `TargetOS`, `RuntimeProvider` hoặc runtime
`Platform`. Không có target factory, parser branch, CLI entry, syscall adapter,
allocator page policy, object/link contract hay target test cho FreeBSD trong
các đường source được audit.

Vì parser không resolve được target, các probe FreeBSD dừng ở `unknown target`
trước semantic/backend lowering.

### 4.3. Runtime và artifact paths đang gắn với OS hiện có

`compiler/src/rt/syscall.vri` chỉ khai báo platform macOS, Linux, RISC-V Linux
và Wasm. `compiler/src/rt/alloc/mmap_core.vri` chỉ phân biệt Linux với fallback
macOS cho mapping flags/page policy. Dùng các path này cho FreeBSD bằng cách
coi nó là Linux hoặc fallback macOS sẽ vi phạm runtime-provider boundary.

ELF writer hiện mô tả Linux executable/startup assumptions. Việc FreeBSD cũng
dùng ELF không tự động chứng minh entry, OS ABI, dynamic-linking, relocations,
notes/metadata hoặc runtime behavior phù hợp FreeBSD.

## 5. Reproduction

Từ repository root:

```sh
audit_dir=$(mktemp -d /tmp/vir-win-freebsd-audit.XXXXXX)

./bin/virc tests/vri/test_add.vri --target windows-x86_64 \
  -q -o "$audit_dir/windows-x86_64.out"
./bin/virc tests/vri/test_add.vri --target windows-arm64 \
  -q -o "$audit_dir/windows-arm64.out"
./bin/virc tests/vri/test_add.vri --target freebsd-x86_64 \
  -q -o "$audit_dir/freebsd-x86_64.out"
./bin/virc tests/vri/test_add.vri --target freebsd-arm64 \
  -q -o "$audit_dir/freebsd-arm64.out"

find "$audit_dir" -maxdepth 1 -type f -print

rg -n -i 'freebsd' compiler papers tests \
  -g '*.vri' -g '*.md' -g '*.yaml' -g '*.tsv' -g '*.sh'
```

Observed result ngày 2026-10-12:

- `windows-x86_64`: exit 1, `target runtime is not supported`;
- `windows-arm64`: exit 1, `target runtime is not supported`;
- hai FreeBSD probe: exit 1, `unknown target`;
- không có output artifact;
- search FreeBSD không tìm thấy target/backend/runtime/test contract trong các
  tree được audit trước khi issue này được tạo.

## 6. Evidence

- CONFIRMED: target model có Windows OS, hai Windows ABI,
  `WindowsKernel32`, `PE_COFF` và hai Windows factories.
- CONFIRMED: support gate từ chối mọi Windows target trước codegen.
- CONFIRMED: `VIRC-ISS-0014` là issue chuyên biệt đang `TRIAGED` cho Windows
  native ABI/runtime/PE imports.
- CONFIRMED: source target/runtime model được audit không có FreeBSD OS,
  provider, platform, factory hoặc parser branch.
- CONFIRMED: CLI help liệt kê 8 target hiện có và không có FreeBSD.
- CONFIRMED: FreeBSD probes fail ở target parsing; không có artifact.
- CONFIRMED: runtime syscall/allocator platform switches hiện chỉ có macOS,
  Linux, Linux RISC-V và Wasm cases; fallback không phải FreeBSD contract.
- OBSERVED: ELF writer có machine support cho x86-64, ARM64 và RISC-V nhưng mô
  tả startup/runtime là Linux-specific.
- HYPOTHESIS: instruction selection và phần lớn ELF encoding có thể dùng chung
  cho FreeBSD trên architecture được chọn, trong khi OS ABI, startup, syscalls,
  libc/dynamic linking và runner phải có owner riêng.
- NOT_VERIFIED: architecture FreeBSD đầu tiên, canonical target names, minimum
  FreeBSD version, raw-syscall versus libc policy, static/dynamic linking policy,
  TLS/unwind strategy và availability của native runners.

## 7. Scope

### Affected

- Windows x86-64 và Windows ARM64 delivery dependency qua `VIRC-ISS-0014`;
- FreeBSD target architecture/profile definition và implementation;
- target parsing, host detection và capability validation;
- x86-64/ARM64 lowering cho những profile được phê duyệt;
- Windows PE/COFF và FreeBSD artifact/link contract;
- runtime startup, syscalls or system libraries, allocator backing, I/O,
  process, environment, time và error normalization;
- external symbols, FFI, assembly emission và cross-compilation;
- native Windows/FreeBSD runners, structural validation và regression suites.

### Not affected / Unknown

- Issue không thay đổi cú pháp hoặc source-level semantics của VIR.
- Linux, macOS, RISC-V Linux, Wasm và các target hiện có không được phép regress.
- Windows 32-bit, ARM64EC, UWP, Windows kernel mode và FreeBSD 32-bit không nằm
  trong scope nếu không có SPEC revision riêng.
- Issue không mặc định chọn raw syscall, libc, CRT, static linking hay dynamic
  linking cho FreeBSD; đây là quyết định kiến trúc cần được duyệt.
- Issue không mặc định hai hệ điều hành phải được enable cùng một lúc. Mỗi target
  MUST giữ fail-closed cho đến khi gate riêng của nó pass.
- Việc packaging/release SDK ngoài compiler backend cần ISSUE riêng nếu phát
  sinh thay đổi độc lập.

## 8. Impact

Windows là target được nhận diện nhưng không thể tạo chương trình; FreeBSD chưa
được nhận diện. Người dùng không thể cross-compile hoặc chạy native VIR trên hai
họ nền tảng này, và shared backend paths không có evidence rằng ABI, runtime,
memory hay FFI semantics được bảo toàn ngoài các OS hiện có.

Severity `S1` phản ánh việc thiếu hoàn toàn production backend cho các platform
được yêu cầu và hai Windows targets đã hiện diện trong target model. Fail-closed
behavior hiện tại ngăn artifact sai, nên issue không phải sự cố silent
miscompilation đang xảy ra. Priority `P1` thể hiện mục tiêu platform enablement
tiếp theo nhưng không cho phép bỏ qua SPEC/runtime/native-runner gates.

## 9. Preliminary Analysis

- CONFIRMED: chỉ xóa Windows support gate là không an toàn; lowering và runtime
  vẫn chưa thỏa contract được ghi tại `VIRC-ISS-0014`.
- CONFIRMED: không thể triển khai FreeBSD như một alias Linux vì target model
  yêu cầu OS, provider và ABI dimensions tách biệt.
- CONFIRMED: `VIR-SPC-0024` phải được revision trước khi FreeBSD profile trở
  thành target chuẩn tắc.
- HYPOTHESIS: shared architecture lowering có thể phục vụ Windows/FreeBSD sau
  khi ABI legalization tách khỏi object writer và runtime provider.
- HYPOTHESIS: FreeBSD có thể tái sử dụng phần ELF writer, nhưng entry/runtime,
  OS ABI metadata và system boundary cần validation riêng.
- NOT_VERIFIED: một PLAN chung hay hai PLAN theo platform sẽ cho dependency và
  rollback tốt hơn; issue không áp đặt lựa chọn đó.

## 10. Acceptance Criteria

- [ ] Có linked PLAN phân rã Windows dependency và FreeBSD work thành phase có
  owner, prerequisite, compatibility, rollback và native-runner gates rõ ràng.
- [ ] `VIRC-ISS-0014` được giải quyết bằng accepted REPORT cho từng Windows
  architecture trước khi architecture đó được đánh dấu supported.
- [ ] `VIR-SPC-0024` được revision và review để định nghĩa canonical FreeBSD
  profile(s), architecture scope, ABI, runtime provider, format và dialect trước
  khi support gate FreeBSD được bật.
- [ ] Target parser, CLI, host/cross-target selection và capability matrix nhận
  đúng canonical profiles, reject invalid combinations và không fallback host.
- [ ] Windows call/frame/runtime/PE paths thỏa toàn bộ acceptance criteria của
  `VIRC-ISS-0014`; không có Linux/Darwin syscall hoặc ABI leakage.
- [ ] Mỗi FreeBSD architecture được enable có call/return, register, stack,
  varargs, aggregate, floating-point và unwind behavior được kiểm tra theo ABI
  đã phê duyệt.
- [ ] FreeBSD startup, arguments/environment, allocator backing, I/O, process
  exit, time và error normalization dùng đúng provider; không dùng Linux/macOS
  constants hoặc fallback branch ngầm.
- [ ] PE/COFF và FreeBSD artifact paths được parser/disassembler độc lập kiểm tra
  về machine type, sections, symbols, relocations, imports/dynamic metadata,
  entry và unwind information khi áp dụng.
- [ ] Assembly output cho từng enabled target được assembler/toolchain tương ứng
  chấp nhận và giữ cùng semantics với binary path.
- [ ] `@bind(c)`, external symbols và runtime imports resolve theo target ABI;
  unsupported libraries/symbols fail closed với diagnostic và không có artifact.
- [ ] Memory contract có positive/negative coverage cho ownership, graph
  promotion, nested arenas, early exits, cleanup, heap/page allocation và
  optimization-level parity trên từng backend được enable.
- [ ] Windows x64, Windows on ARM và FreeBSD native runners chạy end-to-end
  fixtures cho architecture tương ứng; runner absence được báo `BLOCKED`.
- [ ] Mỗi target vẫn fail closed cho đến khi exact ABI/runtime/artifact/native
  execution gate pass; structural header success không được tính là backend
  conformance.
- [ ] Generated-source sync, module graph, self-host fixed point, full regression
  và cross-target negative suite pass; accepted REPORT ánh xạ evidence tới từng
  acceptance criterion trước khi issue được đóng.

## 11. Related Papers

### Issues

- `VIRC-ISS-0014` — source issue chuyên biệt cho Windows x86-64/ARM64 ABI,
  runtime provider và PE import/unwind support.
- `VIRC-ISS-0009` — đã tách architecture, OS, ABI và object format, đồng thời
  thiết lập fail-closed behavior cho target chưa hoàn chỉnh.
- `VIRC-ISS-0071` — issue độc lập cho Windows x64 và Windows ARM64.
- `VIRC-ISS-0072` — FreeBSD-only successor của issue phối hợp này.

### Plans

- Chưa có; PLAN sẽ được tạo sau khi FreeBSD target contract và runner scope được
  duyệt.

### Reports

- `VIRC-RPT-0018` — evidence lịch sử rằng Windows targets bị fail closed thay vì
  emit foreign runtime.

### Specifications

- `VIR-SPC-0024` — kiến trúc backend đa nền tảng; cần revision để thêm FreeBSD
  canonical profile trước implementation enablement.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-12 | Opened coordinated Windows and FreeBSD backend implementation issue from current target/runtime source audit and direct compiler probes |
| 2026-10-12 | Advanced to OPEN and linked the existing Windows-specific source issue VIRC-ISS-0014 |
| 2026-10-12 | Linked VIRC-ISS-0014 |
| 2026-10-13 | Rejected mixed-platform scope; split Windows into VIRC-ISS-0071 and superseded FreeBSD ownership with VIRC-ISS-0072. |
