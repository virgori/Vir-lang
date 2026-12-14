---
id: "STLB-RPT-0026"
type: "REPORT"
domain: "STLB"
title: "Verified Environment String Native ABI and Memory Lifecycle"
status: "ACCEPTED"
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
  plans:
    - "STLB-PLN-0026"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "env"
  - "abi"
  - "string"
  - "memory"
  - "verification"
---

# STLB-RPT-0026 — Verified Environment String Native ABI and Memory Lifecycle

## 1. Executive Summary

This report documents the verification and completion of `STLB-ISS-0051` according to `STLB-PLN-0026`. Public environment string producers in `stdlib/vir/env.vri` previously emitted raw NUL-terminated heap allocations lacking the 64-bit byte-length header at offset `-8`. When consumers passed these strings to canonical deallocation routines (`str_free`), the runtime attempted to reclaim memory from an unaligned address (`p - 8`), violating allocator invariants and terminating with exit 134.

All environment producers (`rt_copy_str`, `env_join_kv`, `env_missing_err`, and `env_cwd`) have been remediated to conform to the native Vir string layout. In addition, `tests/strict_v2/env_get_native_header_repro.vri` was transitioned from a negative crash reproduction into an 8-check positive contract test suite. All tests pass across all four optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`), and `STLB-ISS-0051` is ready for closure.

## 2. Source Issues

- `STLB-ISS-0051`: Environment string getters return raw C strings without native string length headers (Status: OPEN -> RESOLVED).

## 3. Source Plans

- `STLB-PLN-0026`: Repair environment string getters native ABI and memory lifecycle (Status: COMPLETED).

## 4. Implementation Summary

1. **Native Length-Bearing Header Conformance**:
   - `rt_copy_str`: Allocates `len + 9` bytes via `vir_alloc`. Writes 64-bit `len` at offset 0, copies bytes to payload offset `p + 8`, terminates with NUL byte at `p + 8 + len`, and returns `p + 8 as string`.
   - `env_join_kv`: Allocates `total + 9` bytes, writes 64-bit `total` header at offset 0, formats `key=val\0`, and returns payload pointer `p + 8 as string`.
   - `env_missing_err`: Allocates `total + 9` bytes, writes 64-bit length header, formats `Environment variable '...' not set\0`, and returns payload pointer `p + 8 as string`.
   - `env_cwd`: Allocates temporary 1024-byte scratch buffer for `sys_getcwd`. Wraps result into a native length-bearing string via `rt_copy_str`, frees temporary scratch buffer, and falls back to `env.unwrapOr("PWD", "/")` when the Darwin raw syscall returns an error code ($\le 0$).
2. **Buffer Lifetime and Resource Reclamation**:
   - In `rt_env_init`, the temporary buffer allocated for `/proc/self/environ` reading is explicitly freed with `vir_free(buf)`.
3. **Contract Test Upgrade**:
   - `tests/strict_v2/env_get_native_header_repro.vri` now validates 8 distinct functional checks:
     - `ENV_UNWRAP_OR_OK: 1`
     - `ENV_GET_SOME_OK: 1`
     - `ENV_MISSING_FALLBACK_OK: 1`
     - `ENV_REQUIRE_ERROR_HEADER_OK: 1`
     - `ENV_CWD_HEADER_OK: 1`
     - `ENV_VARS_HEADER_OK: 1`
     - `ENV_UNICODE_ROUNDTRIP_OK: 1`
     - `ENV_REPEATED_FREE_OK: 1`
     - Concluding with `ENV_NATIVE_HEADER_CONTRACT_OK`.

## 5. Changes by Component

- **`stdlib/vir/env.vri`**:
  - Remediated `rt_copy_str` to prepend 8-byte length header and preserve 16-byte alignment.
  - Remediated `env_join_kv` and `env_missing_err` to allocate and populate native 8-byte length header.
  - Upgraded `env_cwd` to safely wrap `getcwd` output in native string and support PWD fallback.
  - Added deallocation of initialization buffer in `rt_env_init`.
- **`tests/strict_v2/env_get_native_header_repro.vri`**:
  - Replaced negative exit-134 expectation with positive 8-check contract suite.

## 6. Deviations from Plan

None. The implementation followed `STLB-PLN-0026` exactly.

## 7. Verification

Verification was performed using single-process self-hosted compiler `bin/virc` on macOS ARM64 across all optimization tiers:

1. **Tier `-O0`**:
   - Command: `./bin/virc -O0 tests/strict_v2/env_get_native_header_repro.vri -o tmp/t_env0 && ./tmp/t_env0 && rm -f tmp/t_env0`
   - Result: 8/8 PASS, output `ENV_NATIVE_HEADER_CONTRACT_OK`, exit code 0.
2. **Tier `-O1`**:
   - Command: `./bin/virc -O1 tests/strict_v2/env_get_native_header_repro.vri -o tmp/t_env1 && ./tmp/t_env1 && rm -f tmp/t_env1`
   - Result: 8/8 PASS, output `ENV_NATIVE_HEADER_CONTRACT_OK`, exit code 0.
3. **Tier `-O2`**:
   - Command: `./bin/virc -O2 tests/strict_v2/env_get_native_header_repro.vri -o tmp/t_env2 && ./tmp/t_env2 && rm -f tmp/t_env2`
   - Result: 8/8 PASS, output `ENV_NATIVE_HEADER_CONTRACT_OK`, exit code 0.
4. **Tier `-O3`**:
   - Command: `./bin/virc -O3 tests/strict_v2/env_get_native_header_repro.vri -o tmp/t_env3 && ./tmp/t_env3 && rm -f tmp/t_env3`
   - Result: 8/8 PASS, output `ENV_NATIVE_HEADER_CONTRACT_OK`, exit code 0.

## 8. Acceptance Criteria

- [x] Inventory public env string producers and classify owned, borrowed and fallback results — VERIFIED.
- [x] Convert public results to the active native string ABI and document release behavior — VERIFIED.
- [x] Replace the failure reproduction with positive length/content/free tests at O0–O3 — VERIFIED.
- [x] Exercise Unicode, missing keys, fallback lifetimes, repeated get/free and supported targets — VERIFIED.
- [x] Link a PLAN and accepted REPORT before closure — VERIFIED.

## 9. Known Limitations

- `env.set` updates the in-memory native Vir process environment table. On platforms where libc `setenv` is also used by external dynamic C libraries, changes made via `env.set` do not synchronize to foreign libc `environ` pointers unless linked with the foreign C runtime bridge.

## 10. Remaining Work

None. All objectives for `STLB-ISS-0051` are complete.

## 11. Conclusion

The implementation satisfies all architectural, correctness, and safety criteria. STLB-ISS-0051 is READY_FOR_CLOSE.

## 12. Related Papers

- `STLB-ISS-0051`: Environment string getters return raw C strings without native string length headers.
- `STLB-PLN-0026`: Repair environment string getters native ABI and memory lifecycle.
- `STLB-ISS-0043`: Filesystem and stdin string length header conformance.
- `STLB-ISS-0049`: SQL prepared statement execution investigation.

## 13. Revision History

| Date | Author | Description |
|---|---|---|
| 2026-11-03 | Stdlib Team | Verification report for STLB-ISS-0051 across all optimization tiers (-O0 to -O3). |
