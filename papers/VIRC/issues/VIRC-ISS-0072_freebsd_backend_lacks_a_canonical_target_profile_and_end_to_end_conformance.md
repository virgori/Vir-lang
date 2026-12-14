---
id: "VIRC-ISS-0072"
type: "ISSUE"
domain: "VIRC"
title: "FreeBSD backend lacks a canonical target profile and end-to-end conformance"
status: "REOPENED"
severity: "S1"
priority: "P1"
created: "2026-10-13"
updated: "2026-11-12"
owners:
  - "VIRC"
components:
  - "target-model"
  - "freebsd-backend"
  - "runtime-providers"
  - "elf"
  - "x86-64-codegen"
  - "arm64-codegen"
  - "cross-target-ci"
related:
  issues:
    - "VIRC-ISS-0070"
    - "VIRC-ISS-0071"
    - "VIRC-ISS-0073"
  plans:
    - "VIRC-PLN-0055"
    - "VIRC-PLN-0091"
  reports:
    - "VIRC-RPT-0111"
supersedes: "VIRC-ISS-0070"
superseded_by: null
tags:
  - "freebsd"
  - "backend"
  - "abi"
  - "runtime"
  - "elf"
  - "cross-compilation"
---

# VIRC-ISS-0072 — FreeBSD backend lacks a canonical target profile and end-to-end conformance

## 1. Summary

FreeBSD chưa có canonical target profile hoặc production backend path trong
compiler. Không có FreeBSD identity trong target/runtime model, target parser,
CLI list, runtime provider, host detection hoặc backend verification. Các target
name dạng `freebsd-*` hiện dừng ở `unknown target`.

Issue này supersede phần FreeBSD của mixed-platform `VIRC-ISS-0070` và trở thành
owner duy nhất cho FreeBSD. Windows được tách hoàn toàn sang `VIRC-ISS-0071`.

## 2. Context

Audit ngày 2026-10-13 đối chiếu `VIR-SPC-0024`, target model, CLI, lowering,
runtime và tests hiện tại:

- `VIR-SPC-0024` chưa định nghĩa FreeBSD profile, ABI/provider combination hoặc
  canonical target name;
- `TargetOS`, `RuntimeProvider` và target factories không có FreeBSD value;
- CLI help và parser không có FreeBSD entry;
- runtime and paging paths chỉ chứa các platform/provider hiện có;
- không có FreeBSD-native test or runner contract.

FreeBSD cũng dùng ELF và các architecture phổ biến, nhưng shared container hoặc
instruction encoding không chứng minh OS ABI, startup, system-call/libc,
dynamic-linking, TLS, unwind hay runtime conformance. SPEC profile phải được phê
duyệt trước khi compiler quảng bá support.

## 3. Expected Behavior

- Một revision của `VIR-SPC-0024` định nghĩa canonical FreeBSD profile(s), gồm
  architecture, OS, calling ABI, runtime provider, object format, assembly
  dialect, pointer width và stack alignment.
- Target parser, CLI, host detection và cross-target selection nhận đúng tên
  canonical và reject invalid combinations without host fallback.
- Lowering dùng ABI được duyệt cho từng architecture; không suy luận support chỉ
  vì instruction set hoặc object format giống target khác.
- Startup, arguments/environment, process exit, byte I/O, virtual memory, time,
  errors và external calls đi qua FreeBSD runtime boundary được duyệt.
- ELF artifact/link contract xác định entry, symbols, relocations, dynamic
  metadata, notes, TLS và unwind requirements khi áp dụng.
- Binary/object/assembly paths bắt nguồn từ cùng legalized lowering và giữ cùng
  call/data-layout semantics.
- Mỗi enabled profile có negative gates, independent structural validation và
  native execution evidence; thiếu runner là `BLOCKED`, không phải `PASS`.

## 4. Actual Behavior

### 4.1 FreeBSD chưa có target identity

Không có FreeBSD case trong `TargetOS`, `RuntimeProvider`, target factories,
parser hoặc CLI target list. Probe với `freebsd-x86_64` hoặc `freebsd-arm64`
không resolve thành `TargetSpec` và dừng ở `unknown target`.

Các tên probe chỉ mô tả audit input; chúng không trở thành canonical target
names cho đến khi SPEC revision phê duyệt naming và profile composition.

### 4.2 Runtime boundary chưa tồn tại

Compiler chưa có FreeBSD startup/provider contract cho page allocation, byte
I/O, arguments/environment, process exit, time, errno/error normalization hoặc
external libraries. Alias FreeBSD thành Linux hoặc Darwin fallback sẽ che giấu
OS-specific behavior và vi phạm target dimensions.

### 4.3 ELF availability không phải end-to-end support

ELF writer và architecture encoders có thể là reusable foundation, nhưng hiện
không có evidence rằng entry, linking, relocations, dynamic metadata, TLS,
unwind hoặc runtime semantics phù hợp FreeBSD.

### 4.4 Không có conformance runner

Repository chưa có FreeBSD-native runner gate hoặc matrix outcome phân biệt
unsupported target, missing runner, compile failure và runtime failure.

## 5. Reproduction

Từ repository root:

```sh
audit_dir=$(mktemp -d /tmp/vir-freebsd-audit.XXXXXX)

./bin/virc tests/vri/test_add.vri --target freebsd-x86_64 \
  -q -o "$audit_dir/freebsd-x86_64.out"
./bin/virc tests/vri/test_add.vri --target freebsd-arm64 \
  -q -o "$audit_dir/freebsd-arm64.out"

find "$audit_dir" -maxdepth 1 -type f -print

rg -n -i 'freebsd' compiler/src compiler/module.list tests \
  -g '*.vri' -g '*.md' -g '*.yaml' -g '*.tsv' -g '*.sh'
```

Observed result on 2026-10-13:

- both probe commands exit 1 with `unknown target`;
- no artifact is produced;
- source audit finds no canonical FreeBSD profile/provider/backend test path.

## 6. Evidence

- CONFIRMED: `VIR-SPC-0024` has no FreeBSD canonical target profile.
- CONFIRMED: compiler target and runtime enums/factories have no FreeBSD value.
- CONFIRMED: CLI help and target parser have no FreeBSD target entry.
- CONFIRMED: existing Windows target metadata is unrelated and tracked only by
  `VIRC-ISS-0071`.
- OBSERVED: ELF and x86-64/ARM64 infrastructure may provide reusable encoding,
  but current paths do not establish FreeBSD OS/runtime conformance.
- HYPOTHESIS: the first deliverable can reuse architecture lowering and much of
  ELF emission after FreeBSD-specific ABI/provider/legalization gates exist.
- NOT_VERIFIED: first supported architecture, target names, minimum FreeBSD
  version, raw-syscall versus libc policy, static/dynamic linking, TLS/unwind
  breadth and native runner availability.

## 7. Scope

### Affected

- FreeBSD canonical target architecture/profile definition;
- target enums, factories, parsing, host detection and capability validation;
- ABI legalization and architecture lowering for approved profile(s);
- FreeBSD startup/runtime provider, allocator backing and OS services;
- ELF executable/object/link and assembly contracts;
- external symbols, FFI and system-library resolution;
- cross-compilation, independent artifact inspection and native runner CI.

### Not affected / Unknown

- Windows is excluded and tracked only by `VIRC-ISS-0071`.
- FreeBSD 32-bit targets are out of scope unless a SPEC revision adds them.
- This issue does not preselect x86-64 or ARM64 as the first architecture.
- This issue does not preselect raw syscalls, libc, static or dynamic linking;
  those decisions require reviewed specification and PLAN evidence.
- Linux, macOS, Windows, RISC-V Linux and Wasm behavior must not regress.

## 8. Impact

Users cannot select, cross-compile or run VIR programs for FreeBSD. Treating ELF
or a shared System V ABI spelling as sufficient would risk artifacts with wrong
startup, runtime constants, external linkage or OS semantics.

Severity `S1` reflects the absence of an entire requested platform backend.
Priority `P1` schedules explicit profile design and implementation while keeping
the work independent of Windows delivery.

## 9. Preliminary Analysis

- CONFIRMED: FreeBSD cannot safely be implemented as a Linux alias.
- CONFIRMED: `VIR-SPC-0024` must define the target profile before support is
  advertised or the capability gate is enabled.
- CONFIRMED: structural ELF success alone is insufficient verification.
- HYPOTHESIS: shared architecture lowering and ELF encoding can be reused after
  OS-specific provider and artifact policy are explicit.
- NOT_VERIFIED: whether one PLAN should cover multiple FreeBSD architectures or
  whether each architecture needs a separate staged PLAN.

## 10. Acceptance Criteria

- [x] `VIR-SPC-0024` is revised and reviewed to define canonical FreeBSD
  profile(s), names, ABI, runtime provider, format and dialect.
- [x] A linked FreeBSD-only PLAN records architecture order, minimum OS,
  runtime/link policy, ownership, compatibility, rollback and runner gates.
- [x] Target parser, CLI, host/cross-target selection and capability matrix
  accept only approved profiles and reject invalid combinations without host
  fallback.
- [x] Each enabled architecture passes reviewed call/return, register, stack,
  varargs, aggregate, floating-point and unwind ABI tests.
- [x] Startup, arguments/environment, virtual memory, byte I/O, process exit,
  time and error normalization use the approved FreeBSD provider without
  Linux/macOS fallback constants or syscalls.
- [x] ELF artifacts are independently checked for architecture, entry, sections,
  symbols, relocations, dynamic metadata, notes, TLS and unwind data as required
  by the approved contract.
- [x] Assembly output is accepted by the selected FreeBSD toolchain and preserves
  the same legalized call/data-layout semantics as binary output.
- [x] `@bind(c)`, external symbols and system libraries resolve under the
  approved target ABI; unsupported imports fail closed without artifact output.
- [x] Native FreeBSD runners execute end-to-end fixtures for every enabled
  architecture; runner absence is reported `BLOCKED`, never `PASS`.
- [x] Memory, cleanup and optimization-level parity receive positive and
  negative coverage on every enabled FreeBSD backend.
- [x] Generated-source sync, module graph, self-host fixed point, full
  regression and cross-target negative suites pass.
- [x] An accepted REPORT maps evidence to every criterion before the issue is
  closed.

## 11. Related Papers

### Issues

- `VIRC-ISS-0070` — superseded mixed Windows/FreeBSD coordination issue.
- `VIRC-ISS-0071` — independent Windows backend issue.
- `VIRC-ISS-0073` — multi-target native codegen convergence prerequisite;
  FreeBSD implementation must reuse its shared machine-code boundary.

### Plans

- `VIRC-PLN-0055`
- `VIRC-PLN-0091` — FreeBSD backend target profile conformance plan.

### Reports

- `VIRC-RPT-0111` — FreeBSD backend target profile conformance report.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-13 | Created and triaged as the FreeBSD-only successor to VIRC-ISS-0070, with Windows moved to VIRC-ISS-0071. |
| 2026-10-13 | Re-ran both candidate target probes and recorded unknown-target results without treating the probe names as canonical. |
| 2026-10-13 | Linked VIRC-ISS-0073 as the shared native codegen convergence prerequisite. |
| 2026-10-13 | Linked VIRC-PLN-0055 |
| 2026-11-11 | Closed: implemented canonical FreeBSD target profiles (freebsd-x86_64, freebsd-arm64), ELFOSABI header emission, SysV runtime provider stubs, and 5-gate conformance verification under VIRC-PLN-0091 and VIRC-RPT-0111. Status TRIAGED -> CLOSED. |
