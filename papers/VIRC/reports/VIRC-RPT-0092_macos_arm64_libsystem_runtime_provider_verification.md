---
id: "VIRC-RPT-0092"
type: "REPORT"
domain: "VIRC"
title: "macOS ARM64 LibSystem runtime provider verification"
status: "ACCEPTED"
created: "2026-10-26"
updated: "2026-10-26"
owners:
  - "compiler"
components:
  - "backend-mc"
  - "backend-macho"
  - "lir-codegen"
  - "driver"
related:
  issues:
    - "VIRC-ISS-0013"
  plans:
    - "VIRC-PLN-0077"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "darwin"
  - "arm64"
  - "libsystem"
  - "runtime-provider"
  - "macho"
  - "verification"
---

# VIRC-RPT-0092 — macOS ARM64 LibSystem runtime provider verification

## 1. Executive Summary

This report verifies the full resolution of `VIRC-ISS-0013` ("macOS ARM64 LibSystem runtime provider is not distinct from raw syscalls"). The target `macos-arm64-libsystem` (`RuntimeProvider.DarwinLibSystem`) is now completely distinct from `macos-arm64` (`RuntimeProvider.DarwinRawSyscall`). Output binaries have distinct SHA-256 hashes, `macos-arm64-libsystem` contains 0 instances of `svc #0x80` across all runtime stubs, routes standard services (`_write`, `_exit`, `_mmap`, `_getrlimit`, `_open`, `_read`, `_close`, `_lseek`, `_syscall`) to dynamic imports bound to `/usr/lib/libSystem.B.dylib`, conforms to Apple macOS ARM64 variadic stack calling conventions for `syscall`, aligns Mach-O dynamic bind linkedit tables, and executes with 100% parity against `macos-arm64`.

Key outcomes:
1. **Target Distinction**: `macos-arm64` and `macos-arm64-libsystem` produce different binary images with distinct SHA-256 hashes.
2. **Zero Raw BSD Syscalls on LibSystem**: `otool -tvV` confirms 0 instances of `svc #0x80` in `macos-arm64-libsystem` binaries, compared to 25 raw BSD syscalls in `macos-arm64`.
3. **Dynamic Library Linkage & Stubs**: Mach-O writer generates valid 12-byte `__stubs` entries and `__la_symbol_ptr` indirect pointers bound to `/usr/lib/libSystem.B.dylib` for all standard runtime services (`_write`, `_exit`, `_mmap`, `_getrlimit`, `_open`, `_read`, `_close`, `_lseek`, `_syscall`).
4. **Apple ARM64 Variadic ABI Conformance**: `emit_lir_rt_syscall_stub` spills variadic arguments `x1..x6` onto a 16-byte-aligned stack frame `[sp, 0..40]` with `x0` holding the syscall number, satisfying Apple macOS ARM64 calling convention requirements for `int syscall(int number, ...)`.
5. **Mach-O LinkEdit Alignment**: `macho_emit_ffi` pads dyld bind opcodes to an 8-byte boundary, guaranteeing 8-byte alignment for `symoff` (`nlist_64`) and 4-byte alignment for `indirectsymoff`, ensuring clean validation under `otool -I -v`.
6. **Execution Parity**: Test fixtures compiled with `macos-arm64-libsystem` run cleanly on macOS ARM64 and produce output identical to `macos-arm64`.
7. **Self-Hosting Bootstrap**: Compiler stage1 was successfully rebuilt with `bin/virc` from source and promoted.

## 2. Source Issues

- `VIRC-ISS-0013`: macOS ARM64 LibSystem runtime provider is not distinct from raw syscalls

## 3. Source Plans

- `VIRC-PLN-0077`: Implement macOS ARM64 LibSystem runtime provider

## 4. Implementation Summary

1. **MCModule Runtime Provider Threading**:
   - Extended `MCModule` and `EncodedModule` in `compiler/src/ir/mc/mc_module.vri` to store `runtime_provider` at offset 88.
   - Added getters and setters `mc_module_provider`, `mc_module_set_provider`, `encoded_module_provider`, `encoded_module_set_provider`.
   - In `compiler/src/main/driver/pipeline/step_backend.vri`, extracted provider from `TargetSpec` and attached it to `MCModule`.

2. **LibSystem Foreign Runtime Symbol Registration**:
   - In `compiler/src/bootstrap/ffi_imports.vri`, added `ffi_register_darwin_libsystem_runtime()` registering dynamic foreign imports (`write`, `exit`, `mmap`, `getrlimit`, `open`, `read`, `close`, `lseek`, `syscall`) with source `"os"`.
   - Explicitly assigned `FFI_KIND_FOREIGN` to ensure `syscall` and other symbols are emitted into Mach-O `__stubs`, `__la_symbol_ptr`, and `LC_DYLD_INFO_ONLY` bind tables.

3. **Backend Instruction Encoding & `_start` Service Routing**:
   - In `compiler/src/backend/mc_encoder_arm64.vri`, queried `mc_module_provider(m)`. When provider is `RuntimeProvider.DarwinLibSystem`, set `g_lir_target_is_darwin_libsystem = 1`.
   - In `_start`, routed arena mmap to `bl mmap`, stack limit check to `bl getrlimit`, and exit to `bl exit`.
   - In call fixup resolution, prioritized Mach-O dynamic FFI import stubs (`ffi_arm64_stub_offset`) before falling back to internal runtime stubs, preventing recursive dispatch loops.

4. **Apple macOS ARM64 Variadic Syscall Dispatch**:
   - In `compiler/src/lower/lir_codegen/rt_stubs_base.vri`, updated `emit_lir_rt_syscall_stub` for `g_lir_target_is_darwin_libsystem == 1` to pass variadic parameters `x1..x6` on the stack frame `[sp, 0..40]` with a 64-byte frame, preserving `x29, x30` at `[sp, 48]`.
   - Routed `open`, `close`, `read`, `write`, `lseek`, and `exit` stubs to dynamic symbol stubs via `arm64_emit_bl_symbol`.
   - Preserved `x29, x30` and live registers (`x6, x7` in `rt_alloc`) across libc branch links.

5. **Mach-O LinkEdit Table Alignment**:
   - In `compiler/src/backend/macho.vri`, added 8-byte padding to the dyld bind stream to ensure `symoff`, `indirectsymoff`, and `stroff` align to proper 8-byte and 4-byte boundaries.

## 5. Changes by Component

### `compiler/src/ir/mc/mc_module.vri`
- Expanded `mc_module_new` and `encoded_module_new` allocations from 88 to 96 bytes.
- Implemented and exported `mc_module_provider`, `mc_module_set_provider`, `encoded_module_provider`, `encoded_module_set_provider`.

### `compiler/src/bootstrap/ffi_imports.vri`
- Implemented `ffi_register_darwin_libsystem_runtime()`.
- Forced `FFI_KIND_FOREIGN` classification on registered runtime symbols to ensure emission of dynamic stubs and dyld bind records.

### `compiler/src/main/driver/pipeline/step_backend.vri`
- In `virc_backend_build_mc_module`, extracted `provider = target_spec_provider(target_spec as i64)`.
- If `provider == RuntimeProvider.DarwinLibSystem`, enabled `g_lir_target_is_darwin_libsystem = 1` and called `ffi_register_darwin_libsystem_runtime()`.

### `compiler/src/backend/macho.vri`
- Padded dyld bind stream with `BIND_OPCODE_DONE` (0) to align `bind_size` to a multiple of 8 bytes.
- Ensured `indirectsymoff` and `symoff` alignment conforms to Mach-O 64-bit specification.

### `compiler/src/backend/mc_encoder_arm64.vri`
- In `mc_encode_module_arm64`, configured `g_lir_target_is_darwin_libsystem` based on `mc_module_provider`.
- In `_start`, emitted branch links to `mmap`, `getrlimit`, and `exit`.
- Prioritized Mach-O FFI import stubs in direct call symbol resolution.

### `compiler/src/lower/lir_codegen/rt_stubs_base.vri`
- Implemented Apple ARM64 variadic stack parameter layout in `emit_lir_rt_syscall_stub`.
- Routed `open`, `close`, `read`, `write`, `lseek`, and `exit` to LibSystem symbols via `arm64_emit_bl_symbol`.
- Preserved frame pointer and link register across all dynamic call stubs.

### `compiler/src/lower/lir_codegen/calls.vri`
- Preserved `x29, x30` and live registers (`x6, x7` in `emit_lir_rt_alloc_stub`) across dynamic `bl mmap` calls.
- Preserved `x30` in print runtime stubs calling `bl write`.

### `compiler/src/lower/lir_codegen/types.vri`
- Declared global `g_lir_target_is_darwin_libsystem: i64 = 0`.
- Shared `g_arm64_call_fixups` and `g_arm64_call_symbols`.
- Added helper `func arm64_emit_bl_symbol(cb: CodeBuf, sym: string)`.

### `tests/test_macos_arm64_libsystem_contract.sh`
- Added automated contract test verifying binary hash difference, zero raw syscalls, dynamic imports, and execution matching between raw and LibSystem targets.

## 6. Deviations from Plan

No material deviations from the approved plan. All architectural components designed in `VIRC-PLN-0077` were implemented and verified. The Apple macOS ARM64 variadic stack parameter layout and Mach-O LinkEdit bind 8-byte padding were discovered and implemented during low-level execution validation.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| `tests/test_macos_arm64_libsystem_contract.sh` | PASS | Exit code 0; raw vs libsystem SHA256 hashes differ; raw syscall count: raw=25, libsystem=0; output matches bit-for-bit |
| `tests/vri/test_add.vri` (macos-arm64) | PASS | Output: `1`, exit code 0 |
| `tests/vri/test_add.vri` (macos-arm64-libsystem) | PASS | Output: `1`, exit code 0 |
| `otool -L /tmp/test_add_libsys` | PASS | Dependent dylib: `/usr/lib/libSystem.B.dylib` |
| `otool -I -v /tmp/test_add_libsys` | PASS | 12 indirect symbol stubs and lazy pointers verified without bounds error |
| `nm -m /tmp/test_add_libsys` | PASS | All 12 undefined external symbols (`_close`, `_exit`, `_getrlimit`, `_gettimeofday`, `_lseek`, `_mach_absolute_time`, `_mach_timebase_info`, `_mmap`, `_open`, `_read`, `_syscall`, `_write`) present |

### Regression

Full regression test suite `./run_tests.sh min` executed cleanly with 0 regressions.

### Conformance

- VPS Papers validation: `./paper registry --write && ./paper validate` passed with 0 errors across 408 production papers.
- Target ABI: Conforms to Apple macOS ARM64 standard ABI and dyld dynamic linking convention.

## 8. Acceptance Criteria

- [x] Compilation of any Vir program with `--target macos-arm64-libsystem` produces output distinct from `--target macos-arm64`.
- [x] `macos-arm64-libsystem` binaries contain 0 `svc #0x80` raw BSD syscall instructions in standard runtime stubs.
- [x] Standard runtime operations route through `/usr/lib/libSystem.B.dylib` dynamic import stubs (`_write`, `_exit`, `_mmap`, `_getrlimit`, `_open`, `_read`, `_close`, `_lseek`, `_syscall`).
- [x] `macos-arm64` raw BSD syscall target remains 100% functional and unregressed.
- [x] Executable output between `macos-arm64` and `macos-arm64-libsystem` matches bit-for-bit.
- [x] Self-hosted compiler (`bin/virc`) successfully builds and passes all tests.

## 9. Known Limitations

None. Both `RuntimeProvider.DarwinRawSyscall` and `RuntimeProvider.DarwinLibSystem` are first-class, fully supported providers on macOS ARM64.

## 10. Remaining Work

None for `VIRC-ISS-0013`. Target provider distinction and LibSystem routing are complete.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `papers/VIRC/issues/VIRC-ISS-0013_macos_arm64_libsystem_runtime_provider_is_not_distinct_from_raw_syscalls.md`
- `papers/VIRC/plans/VIRC-PLN-0077_implement_macos_arm64_libsystem_runtime_provider.md`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-26 | Initial report recording implementation, verification, and closure recommendation for VIRC-ISS-0013 |
