---
id: "VIRC-ISS-0178"
type: "ISSUE"
domain: "VIRC"
title: "x86-64 self-host cross-compilation O2 SIGSEGV in whole-program pipeline and O0 O(N^2) MC encoder stall"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "pipeline"
  - "ir/mir/opt"
  - "backend/mc_encoder_x86_64"
related:
  issues:
    - "VIRC-ISS-0179"
  plans:
    - "VIRC-PLN-0157"
  reports:
    - "VIRC-RPT-0187"
supersedes: null
superseded_by: null
tags:
  - "x86_64"
  - "sigsegv"
  - "performance"
  - "self-host"
  - "mc_encoder"
  - "regression"
---

# VIRC-ISS-0178 — x86-64 self-host cross-compilation O2 SIGSEGV in whole-program pipeline and O0 O(N^2) MC encoder stall

## 1. Summary

Cross-compiling the self-hosted compiler (`compiler/src/entry.vri`, `9075` functions) for `linux-x86_64` (and `windows-x86_64`) from `virc 2026.2.95` fails at both `-O2` and `-O0`:
1. **`-O2` crashes with `SIGSEGV` (`KERN_INVALID_ADDRESS at 0x0`)** around `MIR func 6325/9075` inside the whole-program `pipeline.vri` optimizer (which `x86_64` still uses instead of ARM64's `step_parallel.vri`).
2. **`-O0` stalls for `>2 minutes` at 100% CPU** after streaming all `9075` functions to MC (`virc: 9075 function(s) streamed to MC`), spending virtually all time in an `O(N²)` linear scan inside `mc_encoder_x86_64` / ELF linking.

## 2. Context

Discovered while attempting to build `virc 2026.2.95` native binaries for `vir-windows` (`windows-x86_64` and WSL2 `linux-x86_64`). Individual small-to-medium `.vri` programs cross-compile to `linux-x86_64` and `windows-x86_64` in `~38 ms`, proving the failures specifically hit large whole-program MIR optimization (`-O2`) and large `MCModule` encoding (`-O0`) at self-host scale (`9075` functions).

## 3. Expected Behavior

- `./bin/virc --target linux-x86_64 -O2 compiler/src/entry.vri -o /tmp/virc_linux_x86_64` and `--target windows-x86_64 -O2` complete without crashing and emit valid statically-linked ELF / PE32+ compiler binaries.
- `-O0` x86-64 encoding/linking of `9075` functions uses `O(N)` hash-indexed symbol/label lookup (matching `mc_encoder_arm64`) and finishes in seconds rather than stalling in `O(N²)`.

## 4. Actual Behavior

- `-O2`: Exits with code `139` (`SIGSEGV`, `EXC_BAD_ACCESS` at `0x0`, crash log `virc-2026-12-21-025306.ips`) during `MIR func ~6325/9075` in whole-program `pipeline.vri`.
- `-O0`: Streams all `9075` functions in ~10 seconds, then burns `>2m15s` at 99.3% CPU (`sample` shows 100% of samples stuck in `+0x5ba3e0` calling string compare `+0x11400`) without finishing.

## 5. Reproduction

```sh
# 1. -O2 SIGSEGV:
./bin/virc --target linux-x86_64 -O2 compiler/src/entry.vri -o /tmp/virc_linux_x86_64
# Exits 139 around MIR func 6325/9075

# 2. -O0 O(N^2) stall:
./bin/virc --target linux-x86_64 -O0 compiler/src/entry.vri -o /tmp/virc_linux_x86_64
# Streams 9075 funcs then hangs >2m in x86_64 MC encoding/linking
```

## 6. Evidence

- `CONFIRMED` (`virc 2026.2.95`, Apple M2):
  - Crash report `~/Library/Logs/DiagnosticReports/virc-2026-12-21-025306.ips`: `EXC_BAD_ACCESS / SIGSEGV / KERN_INVALID_ADDRESS at 0x0000000000000000`, top frames `+0x1d62d0`, `+0x218b54`, `+0x219418`, `+0x327fb0`.
  - `sample 40743 1` during `-O0` stall: 838/838 samples in `+0x5ba3e0..+0x5ba480` + `+0x11400` (`rt_streq` linear scan).
- `CONFIRMED`: Small programs (`25/25` test/benchmark files) cross-compile to `linux-x86_64` in `~38 ms` with zero crashes.

## 7. Scope

### Affected
- `compiler/src/pipeline.vri` and `compiler/src/ir/mir/opt/` (whole-program `-O2` path where all `9075` functions sit in `g_mir_opt_program`, e.g. `inlining.vri` / `sroa.vri`).
- `compiler/src/backend/mc_encoder_x86_64.vri` (replace `O(N²)` linear symbol/relocation lookup with `O(1)` hash table matching ARM64).

### Not affected
- `macos-arm64` and `linux-arm64` self-hosting (`step_parallel.vri` + `mc_encoder_arm64`, 14s per stage).

## 8. Impact

Prevents building fresh native `virc` (`2026.2.95+`) compiler executables for `linux-x86_64` and `windows-x86_64`, blocking full native test-suite runs on `vir-windows` (both Windows and WSL2 Debian).

## 9. Preliminary Analysis

- `HYPOTHESIS` (`-O2` SIGSEGV): `inlining.vri` / `sroa.vri` changes in `VIRC-ISS-0172` were only exercised at self-host scale through `step_parallel.vri` (which filters `vircParallelFuncHasPhis`); whole-program `pipeline.vri` passes all `9075` functions unfiltered into `g_mir_opt_program`, likely triggering a null-pointer dereference in multi-block inlining or entity SROA on a complex compiler function around `#6325`.
- `HYPOTHESIS` (`-O0` stall): `mc_encoder_x86_64.vri` performs a linear `O(N)` `rt_streq` scan over all `9075+` symbols per call/relocation site (`O(N²)` total).

## 10. Acceptance Criteria

- [x] `./bin/virc --target linux-x86_64 -O2 compiler/src/entry.vri -o /tmp/virc_linux_x86_64` and `--target windows-x86_64 -O2` succeed with 0 errors and produce runnable binaries on `vir-windows` (WSL2 Debian and native Windows).
- [x] `-O0` x86-64 self-host cross-compilation completes in `< 30s` (eliminating the `O(N²)` encoder/linker bottleneck).
- [x] Native `virc` on WSL2 `linux-x86_64` passes `--version` and compiles test programs cleanly.

## 11. Related Papers

### Issues
- `VIRC-ISS-0179` — x86-64 `-O3` runtime hangs and Windows PE `math.sqrt` gap.

### Plans
- `VIRC-PLN-0157` — Enable streaming lowering for large x86-64 builds and replace `O(N²)` symbol/label scans with `O(1)` hash maps.

### Reports
- `VIRC-RPT-0187` — Accepted verification report (`virc 2026.2.100`).

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Opened `VIRC-ISS-0178` from `virc 2026.2.95` x86-64 cross-compilation sweep with crash report (`virc-2026-12-21-025306.ips`) and `sample` profiling evidence. |
| 2026-12-21 | Linked VIRC-PLN-0157 |
| 2026-12-21 | Moved to `IMPLEMENTING` under `VIRC-PLN-0157`. |
| 2026-12-21 | Closed following `VIRC-RPT-0187` (`virc 2026.2.100`). |
| 2026-12-21 | Linked VIRC-RPT-0187 |
