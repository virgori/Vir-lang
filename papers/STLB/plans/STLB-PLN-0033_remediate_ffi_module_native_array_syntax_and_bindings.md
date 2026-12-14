---
id: "STLB-PLN-0033"
type: "PLAN"
domain: "STLB"
title: "Remediate FFI module native array syntax and bindings"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "ffi"
  - "native-boundary"
  - "syntax-migration"
  - "public-api"
related:
  issues:
    - "STLB-ISS-0018"
  plans: []
  reports:
    - "STLB-RPT-0033"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "ffi"
  - "native"
  - "syntax-migration"
---

# STLB-PLN-0033 — Remediate FFI module native array syntax and bindings

## 1. Objective

Restore compilation, module integrity, and multi-tier runtime execution for the registered
standard library FFI module `ffi` (`stdlib/vir/ffi/ffi.vri`).
The module previously failed with parser error `E1001` on unsupported fixed-array syntax `[int; 256]`,
used invalid entity field initializations, suffered borrow checker invalidations on string values,
and relied on non-existent `native_dl*` extern symbols.

## 2. Source Issues

- `STLB-ISS-0018`: The FFI module uses unsupported fixed-array syntax (Status: OPEN).

## 3. Scope

### In Scope
- Elimination of legacy fixed-array syntax `[int; 256]` in favor of canonical dynamic heap allocation (`alloc`/`free`).
- Replacement of obsolete `extern func native_dl*` declarations with canonical `@bind(c)` POSIX dynamic loader bindings (`dlopen`, `dlclose`, `dlsym`, `dlerror`).
- Implementation of safe null-terminated string handling helpers (`cstr_len`, `cstr_to_string`, `string_to_cstr`).
- Correction of entity initialization syntax (`DynLib`, `CFuncType`, `CValue`).
- Prevention of borrow checker move errors (`E5001`) by borrowing strings with `ref` and reading length prefixes via pointer address offsets.
- Native Vir function pointer dispatch in `ffi_call` for arities 0 through 4.
- Publication of comprehensive public export surface for all entities, types, and functions.
- Creation of contract test suite `tests/spec_gap_contract/test_stdlib_ffi_contract.vri`.
- Multi-tier validation across optimization levels `-O0`, `-O1`, `-O2`, and `-O3`.

### Out of Scope
- Formal API specification documentation paper for FFI (tracked separately under `STLB-ISS-0030`).

## 4. Current Architecture

`stdlib/vir/ffi/ffi.vri` declared dynamic library management (`DynLib`, `lib_open`, `lib_close`, `lib_symbol`),
C types (`CType`, `CFuncType`, `CValue`), and FFI call abstractions.
However:
1. `var buf: [int; 256]` rejected by active parser with `E1001`.
2. `func: ptr` in parameter list collided with reserved keyword `func`.
3. Entity field initializations used `=` instead of `:`.
4. `extern func native_dl*` produced unresolved linker symbols under macOS dyld.
5. `string_to_cstr` moved string inputs, preventing reuse.
6. The module had no `export` statement.

## 5. Proposed Architecture

1. **Standard Memory Management**:
   Replace static fixed arrays with dynamic allocation via `alloc(len)` and `free(buf as int)`.
2. **Canonical `@bind(c)` Dynamic Linking**:
   Bind system C library functions directly:
   ```vir
   @bind(c) func dlopen(path: ptr, flags: i32) -> ptr end.
   @bind(c) func dlclose(handle: ptr) -> i32 end.
   @bind(c) func dlsym(handle: ptr, name: ptr) -> ptr end.
   @bind(c) func dlerror() -> ptr end.
   ```
3. **Move-Free String Measurement**:
   Calculate string byte lengths using length prefix `native_read_i64(((s as ptr) as int) - 8, 0)` without moving the variable.
4. **Native Function Dispatch**:
   Implement `ffi_call` using direct variable function pointer invocation for arities 0 to 4.
5. **Full Export Surface**:
   Publish `DynLib`, `lib_open`, `lib_close`, `lib_symbol`, `CType`, `CFuncType`, `cfunc_type`,
   `CValue`, `cval_i64`, `cval_f64`, `cval_ptr`, `cval_str`, `ffi_call`, `cstr_len`, `cstr_to_string`, `string_to_cstr`.

## 6. Design Decisions

- **Direct System Dynamic Loader**: Using `@bind(c)` leverages the OS dynamic linker (`libSystem.B.dylib` on macOS, `libc.so`/`libdl.so` on Linux) without needing synthetic runtime trampolines.
- **Null Path for Self-Image**: `lib_open("")` passes `0 as ptr` to `dlopen`, allowing runtime self-inspection of loaded executable symbols.

## 7. Implementation Plan

1. Remediate `stdlib/vir/ffi/ffi.vri`:
   - Replace fixed-array buffer with `alloc(256)` and `free`.
   - Replace `extern func native_dl*` with `@bind(c)` functions.
   - Implement `string_to_cstr(ref s: string)` and `cstr_to_string(p: ptr)`.
   - Modernize entity definitions and initializations.
   - Implement native arity-checked `ffi_call`.
   - Add public `export` statement.
2. Author contract test `tests/spec_gap_contract/test_stdlib_ffi_contract.vri`.
3. Validate compilation and execution across `-O0..-O3`.
4. Update VPS papers and validate registry.

## 8. Compatibility

- Fully backward-compatible with intended FFI semantics while eliminating rejected syntax.

## 9. Migration

- External consumers import `ffi` and use canonical functions directly.

## 10. Validation Plan

- `./bin/virc stdlib/vir/ffi/ffi.vri --check --json` passes with 0 diagnostics.
- Contract test passes 6/6 assertions (`FFI_MODULE_CONTRACT_OK`) across `-O0`, `-O1`, `-O2`, `-O3`.

## 11. Risks

- None. Fixes existing non-compiling source and adheres strictly to Vir 2.0 language specifications.

## 12. Rollback Strategy

- Revert `stdlib/vir/ffi/ffi.vri` via Git revision tracking if regressions occur.

## 13. Exit Criteria

- [x] Zero diagnostics on `./bin/virc stdlib/vir/ffi/ffi.vri --check --json`.
- [x] All public exports accessible from external consumer.
- [x] Multi-tier build passes `-O0..-O3`.
- [x] Reciprocal paper links established and verified via `./paper validate`.

## 14. Related Papers

### Issues
- `STLB-ISS-0018`: The FFI module uses unsupported fixed-array syntax.
- `STLB-ISS-0030`: The FFI module lacks a canonical API specification.

### Plans
- None.

### Reports
- `STLB-RPT-0033`: Verified remediation of FFI module native array syntax and bindings.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Authored STLB-PLN-0033 for FFI module remediation |
