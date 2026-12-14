---
id: "STLB-PLN-0026"
type: "PLAN"
domain: "STLB"
title: "Repair environment string getters native ABI and memory lifecycle"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "env"
  - "string"
  - "native-abi"
related:
  issues:
    - "STLB-ISS-0051"
  plans: []
  reports:
    - "STLB-RPT-0026"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "env"
  - "abi"
  - "string"
  - "memory"
---

# STLB-PLN-0026 — Repair environment string getters native ABI and memory lifecycle

## 1. Objective

Ensure that all public environment string producers in `stdlib/vir/env.vri` conform to the active Vir native string ABI. Specifically, all returned string payloads must include a 64-bit byte-length header at offset `-8` and a trailing NUL sentinel byte, and must be safely reclaimable via `str_free` without triggering memory corruption or alignment panics (exit 134).

## 2. Source Issues

- `STLB-ISS-0051`: Environment string getters return raw C strings without native string length headers.

## 3. Scope

### In Scope
- Full audit and remediation of all string-producing routines in `stdlib/vir/env.vri`: `rt_copy_str`, `env_join_kv`, `env_missing_err`, `env_cwd`, and public wrappers (`env.get`, `env.unwrapOr`, `env.vars`, `env.cwd`, `env.require`).
- Preserving ownership semantics: values returned from `get`, `vars`, `cwd`, and error messages are newly allocated owned strings with native headers. Missing key fallbacks preserve caller-provided string references.
- Upgrading `tests/strict_v2/env_get_native_header_repro.vri` from a negative reproduction into a comprehensive positive contract test verifying length consistency, Unicode handling, missing-key fallbacks, and deallocation across `-O0` to `-O3`.

### Out of Scope
- Internal raw environment tables during initialization (`/proc/self/environ` reading buffer).
- Modifying compiler string representation or runtime heap layout.

## 4. Current Architecture

Vir native strings require that string pointers reference character data immediately preceded by an 8-byte integer header at `ptr - 8` containing the byte length. Functions such as `str_byte_len` and `str_free` in `stdlib/vir/str/legacy.vri` rely on this layout. Previously, `rt_copy_str`, `env_join_kv`, `env_missing_err`, and `env_cwd` in `stdlib/vir/env.vri` allocated raw byte buffers via `vir_alloc(len + 1)` and returned raw C-string pointers cast to `string`. When callers passed these values to `str_free`, `free(data - 8)` received an unaligned pointer, causing `heap_free` to abort with exit 134.

## 5. Proposed Architecture

1. **Canonical Header Allocation Pattern**:
   For any string of length `L`:
   - Allocate `p = vir_alloc(L + 9)`.
   - Write length: `native_write_i64(p, 0, L)`.
   - Set payload pointer: `data = p + 8`.
   - Copy bytes into `data[0..L-1]`.
   - Write terminator: `native_write_u8(data, L, 0)`.
   - Return `data as string`.
2. **Buffer Lifecycle in `env_cwd`**:
   Allocate scratch buffer `tmp_buf = vir_alloc(1024)` for `getcwd` syscall. Read length via `rt_str_len(tmp_buf)`, clone into length-bearing native string via `rt_copy_str`, free `tmp_buf`, and return native string.
3. **Deterministic Error and Variable Pairs**:
   Update `env_join_kv` and `env_missing_err` to follow the canonical header allocation pattern.

## 6. Design Decisions

- Retain 16-byte alignment invariant: `vir_alloc` returns a 16-byte aligned pointer `p`. When length is stored at `p` and payload is `p + 8`, calling `free(payload - 8)` passes `p` to `heap_free`, perfectly preserving 16-byte allocator alignment.
- Darwin syscall compatibility: Raw Darwin XNU `sys_getcwd` (syscall 296) returns `-14` on Mach-O without libc runtime wrappers. `env_cwd` falls back to `env.unwrapOr("PWD", "/")` when the syscall returns $\le 0$.

## 7. Implementation Plan

1. Verify `rt_copy_str` in `stdlib/vir/env.vri` allocates `len + 9`, writes `len` at offset 0, and returns `p + 8`.
2. Update `env_join_kv` in `stdlib/vir/env.vri` to allocate `total + 9`, write `total` at offset 0, and return `p + 8`.
3. Update `env_missing_err` in `stdlib/vir/env.vri` to allocate `total + 9`, write `total` at offset 0, and return `p + 8`.
4. Update `env_cwd` in `stdlib/vir/env.vri` to wrap `getcwd` output in `rt_copy_str` and free scratch buffer.
5. In `rt_env_init`, free temporary read buffer `buf` upon completion.
6. Replace `tests/strict_v2/env_get_native_header_repro.vri` with a positive validation suite.

## 8. Compatibility

100% backward compatible. Consumers calling standard string methods (`len`, `str_byte_len`, `str_concat`, `str_free`) will no longer experience crashes or corrupt reads.

## 9. Migration

No code migration required for client applications. All public `env` module APIs remain identical in signature while fixing memory safety and ABI compliance.

## 10. Validation Plan

1. Compile and execute `tests/strict_v2/env_get_native_header_repro.vri` across optimization levels `-O0`, `-O1`, `-O2`, and `-O3`.
2. Verify that `str_byte_len(value as string)` equals actual C-string length for all returned environment strings.
3. Verify that calling `str_free(value as string)` completes cleanly without exit 134.
4. Verify Unicode variable names and values (`UTF-8` multibyte sequences).
5. Run full test suite to guarantee zero regressions.

## 11. Risks

- **Risk**: Double free if callers free both `fallback` and the returned string.
- **Mitigation**: Document that fallbacks are returned as-is (borrowed/literal) when keys are missing.

## 12. Rollback Strategy

If regressions occur in environment variable parsing, changes in `stdlib/vir/env.vri` can be reverted via git commit checkout without affecting any other stdlib modules.

## 13. Exit Criteria

- [x] Inventory public env string producers and classify owned, borrowed, and fallback results.
- [x] Convert public results to the active native string ABI with documented release behavior.
- [x] Replace the failure reproduction with positive length, content, and `str_free` tests across `-O0..-O3`.
- [x] Exercise Unicode, missing keys, fallback lifetimes, repeated get/free, and supported targets.
- [x] Link a completed PLAN and accepted REPORT before closure.

## 14. Related Papers

### Issues
- `STLB-ISS-0051` — Environment string getters return raw C strings without native string length headers.
- `STLB-ISS-0043` — Filesystem and stdin string length header conformance.
- `STLB-ISS-0049` — SQL prepared statement execution investigation.

### Reports
- `STLB-RPT-0026` — Verified Environment String Native ABI and Memory Lifecycle.

## 15. Revision History

| Date | Author | Description |
|---|---|---|
| 2026-11-03 | Stdlib Team | Initial authored implementation plan for STLB-ISS-0051. |
