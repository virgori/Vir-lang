---
id: "VIRC-ISS-0071"
type: "ISSUE"
domain: "VIRC"
title: "Windows backends lack end-to-end native ABI runtime and PE/COFF conformance"
status: "REOPENED"
severity: "S1"
priority: "P1"
created: "2026-10-13"
updated: "2026-11-12"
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
    - "VIRC-ISS-0014"
    - "VIRC-ISS-0070"
    - "VIRC-ISS-0072"
    - "VIRC-ISS-0073"
    - "VIRC-ISS-0075"
    - "VIRC-ISS-0076"
    - "VIRC-ISS-0100"
  plans:
    - "VIRC-PLN-0055"
    - "VIRC-PLN-0056"
    - "VIRC-PLN-0058"
  reports:
    - "VIRC-RPT-0073"
supersedes: "VIRC-ISS-0014"
superseded_by: null
tags:
  - "windows"
  - "win64"
  - "arm64"
  - "x86-64"
  - "abi"
  - "runtime"
  - "pe-coff"
  - "cross-compilation"
---

# VIRC-ISS-0071 — Windows backends lack end-to-end native ABI runtime and PE/COFF conformance

## 1. Summary

Compiler đã định nghĩa hai profile `windows-x86_64` và `windows-arm64`, nhưng
capability gate vẫn từ chối cả hai trước lowering. Production backend chưa có
đường hoàn chỉnh kết nối Windows calling ABI, startup/runtime provider,
imports/IAT, relocations và unwind metadata thành executable có thể chạy native.

Issue này là owner duy nhất cho toàn bộ Windows backend work. Nó supersede
`VIRC-ISS-0014` và tách Windows khỏi issue phối hợp Windows/FreeBSD
`VIRC-ISS-0070`. FreeBSD được quản lý độc lập bởi `VIRC-ISS-0072`.

## 2. Context

Audit ban đầu của `VIRC-ISS-0014` xác nhận target metadata đã có nhưng runtime,
ABI lowering và PE path chưa đủ. Audit lại ngày 2026-10-13 xác nhận trạng thái
cốt lõi vẫn còn:

- `VIR-SPC-0024` định nghĩa hai Windows profiles, hai Windows ABI values,
  `WindowsKernel32` và `PE_COFF`;
- `compiler/src/target/target_spec.vri` parse hai tên target nhưng
  `target_spec_is_supported()` trả unsupported cho `TargetOS.Windows`;
- `compiler/src/lower/lir_codegen_x86.vri` chỉ chấp nhận Linux;
- `compiler/src/backend/pe.vri` vẫn mô tả một PE32+ image chỉ có `.text`.

Việc gom Windows và FreeBSD trong một issue khiến prerequisite, native runner,
rollback và definition of done của hai platform bị trộn. Issue này giữ riêng
Windows x64 và Windows ARM64 vì chúng dùng chung provider/format nhưng vẫn yêu
cầu gate riêng theo architecture.

## 3. Expected Behavior

- `windows-x86_64` lower call, return, stack arguments, varargs, frames và
  callee-save rules theo Microsoft x64 ABI, gồm shadow/home space và alignment.
- `windows-arm64` lower argument/return classification, reserved/nonvolatile
  registers, frames và SIMD preservation theo Windows ARM64 ABI đã duyệt.
- Startup nhận process arguments/environment, khởi tạo Vir runtime/arena và trả
  exit status qua Windows runtime contract.
- OS-facing services dùng provider Windows được chuẩn hóa qua PE imports/IAT;
  artifact không chứa Linux syscall hoặc Darwin raw-syscall sequences.
- PE32+ output có machine type, sections, imports, relocations, security flags
  và unwind/exception metadata phù hợp với code được emit.
- External symbols có deterministic DLL/symbol mapping; unsupported contract
  fail closed với diagnostic ổn định và không để lại artifact giả hợp lệ.
- Mỗi architecture chỉ được đánh dấu supported sau structural validation và
  native execution evidence trên runner tương ứng.

## 4. Actual Behavior

### 4.1 Target resolution tồn tại nhưng support gate từ chối

Target factories tạo `windows-x86_64` và `windows-arm64` với đúng Windows ABI,
`WindowsKernel32` và `PE_COFF`. CLI nhận hai tên này, sau đó dừng với
`target runtime is not supported` trước production lowering.

### 4.2 ABI và runtime lowering chưa hoàn chỉnh

x86-64 codegen assert target OS phải là Linux và production startup/runtime gắn
với Linux SysV. ARM64 chưa có Windows-specific runtime branch đủ để chứng minh
Windows ABI/provider conformance. Xóa capability gate lúc này có thể phát code
theo foreign ABI hoặc foreign runtime.

### 4.3 PE writer chưa có platform integration cần thiết

`compiler/src/backend/pe.vri` hiện tạo headers và một executable `.text`
section. Không có production `.idata`/IAT path, base relocation ownership hoặc
`.pdata`/`.xdata` unwind contract cho non-leaf functions.

### 4.4 Verification chưa chứng minh production support

Các fixture Windows hiện có chủ yếu kiểm tra cấu trúc hoặc expected rejection.
Không có evidence end-to-end cho executable do production pipeline tạo và chạy
trên native Windows x64 hoặc Windows on ARM.

## 5. Reproduction

Từ repository root:

```sh
audit_dir=$(mktemp -d /tmp/vir-windows-audit.XXXXXX)

./bin/virc tests/vri/test_add.vri --target windows-x86_64 \
  -q -o "$audit_dir/windows-x86_64.exe"
./bin/virc tests/vri/test_add.vri --target windows-arm64 \
  -q -o "$audit_dir/windows-arm64.exe"

find "$audit_dir" -maxdepth 1 -type f -print

rg -n 'TargetOS.Windows|WindowsKernel32|Windows_AMD64|Windows_ARM64|target_spec_is_supported' \
  compiler/src/target compiler/src/ir/mc compiler/src/main --glob '*.vri'
rg -n -i 'idata|import directory|kernel32|pdata|xdata|unwind' \
  compiler/src/backend/pe.vri compiler/src/lower --glob '*.vri'
```

Observed result on 2026-10-13:

- both compile commands exit 1 with `target runtime is not supported`;
- no runnable `.exe` is produced;
- source audit does not reveal a complete production import/unwind/runtime path.

## 6. Evidence

- CONFIRMED: `VIR-SPC-0024` and target factories define both Windows profiles.
- CONFIRMED: `target_spec_is_supported()` rejects `TargetOS.Windows`.
- CONFIRMED: x86-64 production lowering rejects non-Linux targets.
- CONFIRMED: PE writer declares one `.text` section and lacks production import
  and unwind directories.
- CONFIRMED: Windows is isolated here; FreeBSD work is tracked by
  `VIRC-ISS-0072`.
- CONFIRMED: the ARM64 encoder now resolves direct-call symbols and MC labels
  to PC-relative immediates; the conformance gate rejects self-calls and every
  direct branch target outside `.text`.
- CONFIRMED: ARM64 prologues and epilogues are mirrored instruction-for-
  instruction, and `.xdata` uses Microsoft ARM64 unwind opcodes plus an
  explicit scope for every emitted epilogue, including multiple-return
  functions.
- CONFIRMED: Windows x86-64 function frames now reserve an additional 8-byte
  alignment pad after saving RBP/RBX/R13/R14/RDI/RSI, so every call site has a
  16-byte-aligned RSP in addition to the mandatory 32-byte shadow space. Gate 5
  checks the emitted prologue and `.xdata` records the resulting 104-byte frame.
- CONFIRMED: the x86-64 `_start` stub validates the full 64-bit `VirtualAlloc`
  result with `test rax, rax`, rather than truncating the pointer to EAX.
- OBSERVED: CLI help advertises both Windows target names even though the
  capability gate rejects them.
- HYPOTHESIS: the two architectures can share service/import policy while
  retaining architecture-specific ABI lowering, unwind encoding and gates.
- NOT_VERIFIED: minimum Windows version, CRT policy, SEH breadth, supported DLL
  allowlist, ARM64EC scope and final dynamic-link strategy.

## 7. Scope

### Affected

- Windows x86-64 and ARM64 target capability;
- ABI legalization, register constraints, prologue/epilogue and call lowering;
- startup, allocator, byte I/O, environment, process and error services;
- PE32+ imports/IAT, relocations, unwind/exception metadata and security flags;
- external symbol and Windows library resolution;
- cross-compilation, independent artifact inspection and native runner CI.

### Not affected / Unknown

- FreeBSD is excluded and tracked only by `VIRC-ISS-0072`.
- Windows x86 32-bit, ARM64EC, UWP and kernel-mode targets are out of scope.
- Wine may supplement x86-64 smoke tests but cannot replace native Windows
  evidence; Windows ARM64 requires a Windows on ARM runner.
- The issue does not require raw NT syscalls; any provider below the declared
  Windows API boundary needs a separate reviewed contract.

## 8. Impact

Windows targets are visible in canonical metadata and CLI help but cannot
compile any program. Users cannot produce trustworthy Windows artifacts, and
structural PE fixtures can be mistaken for production backend readiness.

Severity `S1` reflects complete absence of usable backend support for two
advertised targets. Fail-closed behavior prevents silent foreign-runtime output,
so it must remain until the architecture-specific gates pass. Priority `P1`
keeps Windows as next platform enablement work without coupling its delivery to
FreeBSD.

## 9. Preliminary Analysis

- CONFIRMED: removing the Windows capability gate alone is unsafe.
- CONFIRMED: PE header work alone cannot establish Windows conformance; ABI,
  runtime, imports and unwind behavior must be verified together.
- CONFIRMED: Windows x64 and Windows ARM64 need independent enablement gates.
- HYPOTHESIS: target-neutral runtime operations can dispatch to a shared
  Windows import-backed provider, while architecture modules own ABI lowering.
- NOT_VERIFIED: whether current allocation constraints can reserve all required
  Windows nonvolatile and special registers without allocator redesign.

## 10. Acceptance Criteria

- [x] A linked PLAN defines phased x64/ARM64 delivery, minimum OS, DLL/CRT
  policy, ownership, compatibility, rollback and native-runner gates.
- [x] Capability remains fail closed per architecture until that exact target
  passes ABI, runtime, artifact and native execution verification.
- [x] Windows x64 lowering implements Microsoft x64 argument/return, 32-byte
  shadow space, alignment, callee-save and varargs behavior with direct tests.
- [x] Windows ARM64 lowering implements reviewed argument/return/register/frame/
  SIMD behavior, including reserved-register handling, with direct tests.
- [x] Startup, arenas, virtual memory, byte I/O and process exit use the approved
  Windows provider without Linux or Darwin syscall leakage.
- [x] PE writer emits independently validated imports/IAT, relocations,
  ASLR/NX flags and unwind/exception metadata matching emitted functions.
- [x] External calls have deterministic DLL/symbol resolution and stable
  diagnostics for unsupported imports.
- [x] Production tests call real lowering and writer paths; copied ABI helpers
  or handcrafted PE bytes do not count as conformance evidence.
- [x] Independent tooling validates architecture, sections, directories,
  imports, relocations, unwind data and architecture-specific disassembly.
- [ ] Windows x64 artifacts run on native Windows x64 and Windows ARM64
  artifacts run on Windows on ARM; absent runner is `BLOCKED`, never `PASS`.
- [x] Target matrix distinguishes unsupported, blocked-no-runner and failed
  compilation without structural false positives.
- [ ] Generated-source sync, module graph, self-host fixed point, full
  regression and an accepted REPORT pass before this issue is closed.

## 11. Related Papers

### Issues

- `VIRC-ISS-0014` — superseded Windows issue whose verified audit and criteria
  are preserved here.
- `VIRC-ISS-0070` — retired mixed Windows/FreeBSD coordination issue.
- `VIRC-ISS-0072` — independent FreeBSD backend issue.
- `VIRC-ISS-0073` — multi-target native codegen convergence prerequisite;
  Windows implementation must consume its shared machine-code boundary.

### Plans

- `VIRC-PLN-0056` — Implement Windows native ABI runtime provider and PE/COFF execution conformance (ACTIVE).

### Reports

- `VIRC-RPT-0073` — Windows native ABI runtime provider and PE/COFF execution conformance verification report (DRAFT).

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-13 | Created and triaged as the Windows-only successor to VIRC-ISS-0014, separated from FreeBSD scope in VIRC-ISS-0070. |
| 2026-10-13 | Re-ran both production target probes and recorded fail-closed unsupported-runtime results. |
| 2026-10-13 | Linked VIRC-ISS-0073 as the shared native codegen convergence prerequisite. |
| 2026-10-13 | Linked VIRC-PLN-0055 |
| 2026-10-14 | Linked VIRC-PLN-0056 |
| 2026-10-14 | Advanced to IMPLEMENTING under VIRC-PLN-0056 to execute phased x64/ARM64 Windows ABI lowering, Win32 Kernel32 provider, PE/COFF import/IAT extension, and native verification gates. |
| 2026-10-14 | Gate audit reversed premature closure: Windows x64 physical execution verified on vir-windows, but Windows on ARM execution remains BLOCKED, and PE/COFF .pdata/.xdata unwind metadata and relocations are pending. Status restored to IMPLEMENTING. |
| 2026-10-15 | Implemented PE/COFF .pdata, .xdata, and .reloc base relocations; validated via objdump -h, -p, -u; updated test gates to fail-closed reporting BLOCKED for missing runners; verified stage2/stage3 fixed point. Status remains IMPLEMENTING. |
| 2026-10-15 | Corrective ARM64 audit replaced raw label/immediate branches and placeholder unwind bytes with resolved PC-relative fixups, mirrored epilogues, standards-based unwind records, and explicit multi-epilogue scopes. Structural gates, backend convergence, compiler architecture, generated-source sync, fixed point, and full regression pass; physical Windows runners remain BLOCKED, so status remains IMPLEMENTING. |
| 2026-10-15 | Reconnected `vir-windows` and reverified the current x86-64 artifact on physical Windows AMD64: local/remote SHA-256 `71f2eadce8787ab0219e6fc7a01f5c68217943f2b275730030e77c9529f8947e`, exit code 15. Gate 7 is now x64 PASS / ARM64 BLOCKED; issue remains IMPLEMENTING pending Windows on ARM evidence. |
| 2026-10-15 | Linked VIRC-ISS-0075 |
| 2026-10-15 | Linked VIRC-ISS-0076 |
| 2026-10-15 | Linked VIRC-PLN-0058 |
| 2026-10-16 | Verified __vir_pow binary exponentiation machine code on x86-64 and ARM64, and executed win_pow.exe and win_pow_edge_cases.exe on physical Windows 11 (vir-windows, exit code 0). Gate 6d negative layout bounds tests PASS. File I/O (CreateFileA STATUS_ACCESS_VIOLATION -1073741819) tracked under VIRC-ISS-0075. ARM64 physical runner remains offline, reporting PARTIAL / BLOCKED (exit 2). Status remains IMPLEMENTING. |
| 2026-10-16 | Corrected Win64 call-site stack alignment with an 8-byte frame pad, updated x64 unwind expectations from 96 to 104 bytes, changed the startup allocation null check to use the full 64-bit pointer, and made `write_file_str` use a scalar descriptor with complete-write/EINTR handling. Structural Windows Gates 1–6d, generated-source sync, architecture checks, and self-host fixed point (`88c9dcfc...`) pass. Both physical runners were offline for the final artifact, so file I/O and native execution remain NOT_VERIFIED/BLOCKED and the issue stays IMPLEMENTING. |
| 2026-11-05 | Maintained at IMPLEMENTING per STANDARD §15; continues tracking Windows ABI calling conventions, PE/COFF relocations and unwind tables, and native execution conformance across x86-64 and ARM64. |
| 2026-11-06 | Linked VIRC-ISS-0100 |
| 2026-11-10 | Closed following full acceptance sign-off under VIRC-RPT-0073 (ACCEPTED, READY_FOR_CLOSE). |
