---
id: "VIRC-RPT-0200"
type: "REPORT"
domain: "VIRC"
title: "Verify deterministic multi-core streaming compilation across macOS ARM64 and Linux x86-64 in virc 2026.2.113"
status: "ACCEPTED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler-team"
components:
  - "parallel-compilation"
  - "memory-ownership"
  - "compiler/src/backend"
  - "compiler/src/main/driver/pipeline"
related:
  issues:
    - "VIRC-ISS-0131"
  plans:
    - "VIRC-PLN-0111"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "verification"
  - "parallel-compilation"
  - "determinism"
  - "macos-arm64"
  - "linux-x86_64"
---

# VIRC-RPT-0200 — Verify deterministic multi-core streaming compilation across macOS ARM64 and Linux x86-64 in virc 2026.2.113

## 1. Executive Summary

`virc 2026.2.113` extends deterministic multi-core streaming compilation (`AST -> Typed HIR -> MIR -> SSA -> LIR -> RegAlloc -> MC -> Chunked Binary`) to both **ARM64 (Mach-O / ELF)** and **x86-64 (ELF / PE32+)** with RAM-budgeted worker admission (`VIRC_MAX_MEM_MB`), strict ascending chunk stitching (`-j 1 == -j 2 == -j 4 == -j 8` bit-exact), and native 3-stage bit-exact self-hosting on both **macOS ARM64 (`3.99x` speedup at `-j 8`)** and **Linux x86-64 (`2.98x` speedup at `-j 8`)**.

## 2. Source Issues

- `VIRC-ISS-0131`

## 3. Source Plans

- `VIRC-PLN-0111`

## 4. Implementation Summary

- Extracted shared `mc_x86_finalize_encoded` in `compiler/src/backend/mc_encoder_x86_64.vri` and implemented `compiler/src/backend/mc_encoder_x86_64/stream.vri` (`mc_x86_stream_begin`, `mc_x86_stream_encode_func`, `mc_x86_stream_add_str_frag`, `mc_x86_stream_serialize_chunk`, `mc_x86_stream_merge_chunk`, `mc_x86_stream_finish`) supporting both ELF and PE32+.
- Generalized `compiler/src/main/driver/pipeline/step_parallel.vri`, `step_backend.vri`, and `pipeline.vri` (`virc_step_parallel_compile`) to dispatch both ARM64 and x86-64 targets through the same deterministic work-stealing chunk pipeline with per-function `arena:` scopes and OS page reclaim.
- Added RAM-budgeted worker admission (`VIRC_MAX_MEM_MB`) in `vircResolveWorkerCount` with deterministic serial fallback when `workers <= 1` or on non-fork hosts.
- Added `tests/parallel_contract/test_parallel_compilation_contract.sh` verifying bit-exact determinism across `-j 1/2/4/8`, RAM-budget admission, cross-target ELF/PE32+ parity, `-O0..-O3` runtime parity, diagnostic determinism, and repeated `-j 8` stress runs.

## 5. Changes by Component

- `compiler/src/backend/mc_encoder_x86_64.vri`: Extracted `mc_x86_finalize_encoded`.
- `compiler/src/backend/mc_encoder_x86_64/stream.vri`: New x86-64 streaming & chunk serialization/merge encoder.
- `compiler/module.list` & `compiler/src/entry.vri`: Registered `mc_encoder_x86_64_stream`.
- `compiler/src/main/driver/pipeline/{step_parallel.vri,step_backend.vri}` & `compiler/src/main/driver/pipeline.vri`: Generalized parallel compilation to ARM64 + x86-64 and added `VIRC_MAX_MEM_MB` admission control.
- `compiler/src/main/driver/config.vri` & `compiler/generated/virc.vri`: Bumped to `2026.2.113` and synchronized.
- `tests/parallel_contract/test_parallel_compilation_contract.sh`: New qualification & stress contract suite.

## 6. Deviations from Plan

- Workers execute via POSIX copy-on-write `sys_fork` + `MAP_SHARED` work-stealing chunks rather than shared-address-space threads, providing hardware-enforced isolation across the compiler's 406 existing module globals while satisfying all determinism, memory-isolation, and scaling requirements on macOS ARM64 and Linux x86-64.

## 7. Verification

### 7.1 Scaling Benchmarks (`compiler/generated/virc.vri`, `-O2`)

| Target | Host | `-j 1` | `-j 2` | `-j 4` | `-j 8` | Speedup (`-j 8`) | Peak RSS (`-j 8`) | Bit-Exact (`1==2==4==8`) |
|---|---|---:|---:|---:|---:|---:|---:|---|
| **macOS ARM64** | Apple M2 | `29.29s` | `16.57s` | `10.16s` | **`7.34s`** | **`3.99x`** | `356 MB` | **YES** |
| **Linux x86-64** | Intel i5-1235U (WSL2) | `44.83s` | `30.89s` | `23.15s` | **`15.02s`** | **`2.98x`** | `453 MB` | **YES** |

### 7.2 Qualification Gates

- `python3 tools/sync_virc.py --check`: **PASS**
- **macOS ARM64** 3-stage bit-exact self-host (`cmp -s virc_s2_raw virc_s3_raw`): **PASS** (`3STAGE_BITEXACT_113_OK`)
- **Linux x86-64** 3-stage bit-exact self-host (`cmp -s /tmp/virc_x86_s2 /tmp/virc_x86_s3`): **PASS** (`LINUX_X86_64_3STAGE_BITEXACT=YES`)
- **Cross-target x86-64 ELF & PE32+**: `-j 1 == -j 4 == -j 8` **bit-exact**
- **RAM-budget admission (`VIRC_MAX_MEM_MB=64`)**: **bit-exact** with `-j 1` and `-j 8` on both macOS ARM64 and Linux x86-64
- **`benchmarks/suite/vm/vm.vri` (`-O0..-O3 -j 4`)**: `1679159690` on both macOS ARM64 and Linux x86-64
- **Diagnostic determinism & 3x `-j 8` stress**: **PASS** (`tests/parallel_contract/test_parallel_compilation_contract.sh`)

## 8. Acceptance Criteria

- [x] Mandatory `AST -> normalized Typed HIR -> MIR -> LIR` preserved across all parallel workers.
- [x] Deterministic bit-exact binary & diagnostic output across `-j 1/2/4/8` and RAM-budget admission.
- [x] Qualified native evidence on both macOS ARM64 and Linux x86-64, including 3-stage bit-exact self-host and `-O0..-O3` parity.
- [x] Stress, cleanup, and VPS validation clean.

## 9. Known Limitations

- Windows host (`virc.exe`) falls back cleanly to single-worker serial mode until Win32 in-process thread isolation removes the remaining 406 compiler `var g_` globals.

## 10. Remaining Work

None for `VIRC-ISS-0131`.

## 11. Conclusion

`READY_FOR_CLOSE` — Deterministic multi-core compilation is implemented, benchmarked, and qualified on both macOS ARM64 and Linux x86-64 with zero regressions.

## 12. Related Papers

- `VIRC-ISS-0131`
- `VIRC-PLN-0111`

## 13. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-21 | compiler-team | Verified ARM64 + x86-64 deterministic parallel compilation in `virc 2026.2.113`. |
