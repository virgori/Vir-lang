---
id: "VIRC-ISS-0071"
type: "ISSUE"
domain: "VIRC"
title: "Windows backends lack end-to-end native ABI runtime and PE/COFF conformance"
status: "TRIAGED"
severity: "S1"
priority: "P1"
created: "2026-10-13"
updated: "2026-10-13"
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
  plans:
    - "VIRC-PLN-0055"
  reports: []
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

- [ ] A linked PLAN defines phased x64/ARM64 delivery, minimum OS, DLL/CRT
  policy, ownership, compatibility, rollback and native-runner gates.
- [ ] Capability remains fail closed per architecture until that exact target
  passes ABI, runtime, artifact and native execution verification.
- [ ] Windows x64 lowering implements Microsoft x64 argument/return, 32-byte
  shadow space, alignment, callee-save and varargs behavior with direct tests.
- [ ] Windows ARM64 lowering implements reviewed argument/return/register/frame/
  SIMD behavior, including reserved-register handling, with direct tests.
- [ ] Startup, arenas, virtual memory, byte I/O and process exit use the approved
  Windows provider without Linux or Darwin syscall leakage.
- [ ] PE writer emits independently validated imports/IAT, relocations,
  ASLR/NX flags and unwind/exception metadata matching emitted functions.
- [ ] External calls have deterministic DLL/symbol resolution and stable
  diagnostics for unsupported imports.
- [ ] Production tests call real lowering and writer paths; copied ABI helpers
  or handcrafted PE bytes do not count as conformance evidence.
- [ ] Independent tooling validates architecture, sections, directories,
  imports, relocations, unwind data and architecture-specific disassembly.
- [ ] Windows x64 artifacts run on native Windows x64 and Windows ARM64
  artifacts run on Windows on ARM; absent runner is `BLOCKED`, never `PASS`.
- [ ] Target matrix distinguishes unsupported, blocked-no-runner and failed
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

- None; create a Windows-only implementation PLAN after ABI, runtime, PE and
  runner policy is reviewed.

### Reports

- None for this replacement issue.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-13 | Created and triaged as the Windows-only successor to VIRC-ISS-0014, separated from FreeBSD scope in VIRC-ISS-0070. |
| 2026-10-13 | Re-ran both production target probes and recorded fail-closed unsupported-runtime results. |
| 2026-10-13 | Linked VIRC-ISS-0073 as the shared native codegen convergence prerequisite. |
| 2026-10-13 | Linked VIRC-PLN-0055 |
