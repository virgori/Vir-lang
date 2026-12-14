---
id: "VIRC-ISS-0117"
type: "ISSUE"
domain: "VIRC"
title: "x86_64 LIR_RT_FREE stub clobbers RDI before forwarding non-arena pointers to vir_free"
status: "VERIFYING"
severity: "S1"
priority: "P1"
created: "2026-11-20"
updated: "2026-12-08"
owners:
  - "compiler"
components:
  - "backend"
  - "x86_64"
  - "allocator"
  - "runtime-stubs"
related:
  issues:
    - "STLB-ISS-0064"
    - "STLB-ISS-0065"
  plans:
    - "VIRC-PLN-0098"
  reports:
    - "STLB-RPT-0054"
supersedes: null
superseded_by: null
tags:
  - "x86_64"
  - "linux-x86_64"
  - "rt_free"
  - "allocator"
  - "codegen"
---

# VIRC-ISS-0117 — x86_64 LIR_RT_FREE stub clobbers RDI before forwarding non-arena pointers to vir_free

## 1. Summary

On x86_64 targets (`linux-x86_64`, `freebsd-x86_64`), the native `LIR_RT_FREE` runtime stub (`compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri:356-401`) subtracts `16` directly from `RDI` (`sub rdi, r10`) to inspect the bump-arena header, and then tail-jumps to `vir_free` when the pointer is not an arena block without restoring `RDI`. Every `free(p)` on a non-arena TLSF pointer (for example from `alloc_zeroed` or `realloc` in `stdlib/vir/core/alloc.vri`) passes `p - 16` to `vir_free`, causing `heap_free` to reject the corrupted header and abort with exit code `134`.

## 2. Context

Discovered during cross-target `linux-x86_64` verification of `STLB-ISS-0064` and `STLB-ISS-0065` (`AI-045`, `AI-046`, `AI-047`), which passed 100% on `macos-arm64`, `macos-arm64-libsystem`, and `linux-arm64` (`quizzman`) while aborting with exit code `134` at the first `free(...)` of an `alloc_zeroed`/`realloc` buffer on `linux-x86_64` (WSL2).

## 3. Expected Behavior

`LIR_RT_FREE` on x86_64 preserves the original user pointer in `RDI` (matching ARM64 `emit_lir_rt_free_stub` in `compiler/src/lower/lir_codegen/calls.vri:631`, which computes `sub x1, x0, #16` and leaves `x0` intact) so that non-arena pointers forwarded to `vir_free` receive the unmodified pointer `p`.

## 4. Actual Behavior

Disassembly of `LIR_RT_FREE` emitted by `bin/virc 2026.2.38` for `linux-x86_64`:

```asm
  4654d4:  49 c7 c2 10 00 00 00  mov    $0x10,%r10
  4654db:  4c 29 d7              sub    %r10,%rdi        # clobbers RDI = p - 16
  4654de:  48 8b 57 08           mov    0x8(%rdi),%rdx
  4654e2:  48 83 fa 01           cmp    $0x1,%rdx
  4654e6:  0f 85 24 00 00 00     jne    465510           # jumps to vir_free with RDI = p - 16
  ...
  465510:  e9 55 6f fb ff        jmp    41c46a <vir_free>
```

`vir_free` -> `heap_free(p - 16)` inspects bogus TLSF metadata and exits with `sys_exit(134)`.

## 5. Reproduction

```sh
./bin/virc tests/spec_gap_contract/test_ai_module_namespace_contract.vri --target linux-x86_64 -O0 -o /tmp/repro_x64 -q
# Run /tmp/repro_x64 on Linux x86_64 (WSL2):
# Prints lines 1..6 and aborts with exit code 134 inside quantizeLib.freeQuantized(q) -> free(q.data).
```

## 6. Evidence

- `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri:356-401` (`LIR_RT_FREE` mutates `X86_RDI` in place).
- `compiler/src/lower/lir_codegen/calls.vri:624-670` (ARM64 reference implementation computes `X1 = X0 - 16`, preserving `X0`).
- Live WSL2 Linux x86_64 (`6.18.58.1-microsoft-standard-WSL2`) execution + `objdump -d` disassembly showing `exit=134` on `AI-045`, `AI-046`, `AI-047` at `-O0` and `-O3`.

## 7. Scope

### Affected
- Standalone x86_64 ELF runtime stub `LIR_RT_FREE` (`linux-x86_64`, `freebsd-x86_64`) for any call to `free(p)` where `p` was allocated outside the bump arena (`alloc_zeroed`, `realloc`, `vir_alloc`).

### Not affected
- ARM64 targets (`macos-arm64`, `macos-arm64-libsystem`, `linux-arm64`): `X0` is already preserved in `calls.vri:631`.
- `windows-x86_64` PE stub (`pe/stubs_x86_64.vri`) uses its own PE stub table.

## 8. Impact

S1/P1: Any x86_64 Linux/FreeBSD program calling `free()` on memory returned by `alloc_zeroed` or `realloc` from `stdlib/vir/core/alloc.vri` deterministically aborts with exit code `134`. Blocks cross-target verification of `STLB-ISS-0064` and `STLB-ISS-0065` on `linux-x86_64`.

## 9. Preliminary Analysis

- CONFIRMED: `stub_emit.vri:364` clobbers `X86_RDI` instead of computing `hdr = RDI - 16` into a scratch register (`X86_RCX`).
- CONFIRMED: `mc_encoder_x86_64.vri:497-503` relies on `LIR_RT_FREE` ending with the 5-byte `jmp rel32` (`0xE9`) to `vir_free`, so preserving `RDI` via `X86_RCX` keeps the tail-jump layout intact.

## 10. Acceptance Criteria

- [x] `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri` preserves `X86_RDI` intact when computing the bump-arena header pointer (`X86_RCX = RDI - 16`) so non-arena pointers reach `vir_free` unmodified (shipped in self-hosted `./bin/virc 2026.2.40` and verified via `objdump -d` on `--target linux-x86_64`).
- [x] `mc_encoder_x86_64.vri` provider relocation invariant (`0xE9` tail jump at end of `LIR_RT_FREE`) remains valid (`420c5b: e9 f2 b7 ff ff jmp <vir_free>` verified in emitted ELF).
- [ ] A dedicated regression test verifying `free(alloc_zeroed(...))` and `free(realloc(...))` (plus arena `free(alloc(...))`) passes on `macos-arm64`, `linux-arm64`, and `linux-x86_64` at `-O0` and `-O3` (`ALLOC-FREE-001` registered in `tests/spec_gap_contract/manifest.tsv` and passing on `macos-arm64` and live `linux-arm64` via `tools/vir_linux_arm64_runner.sh` at `-O0`/`-O3`; awaiting live `linux-x86_64` execution while `vir-windows` WSL runner is offline).
- [ ] `AI-044`..`AI-049` pass 100% on `linux-x86_64` at `-O0` and `-O3` (`tools/sync_virc.py --check` already PASS on promoted `./bin/virc 2026.2.40`; awaiting live `linux-x86_64` execution).
- [ ] Accepted `VIRC-RPT` recorded before closure.

## 11. Related Papers

### Issues
- `STLB-ISS-0064` — surfaced during cross-target verification of `ai.quantize` and `ai.train`.
- `STLB-ISS-0065` — surfaced during cross-target verification of `ai.train` / `math.grad`.

### Plans
- `VIRC-PLN-0098`

### Reports
None allocated.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-20 | Opened from reproduced `exit=134` and `objdump -d` proof on `linux-x86_64` (`bin/virc 2026.2.38`). |
| 2026-11-20 | Linked `VIRC-PLN-0098`, `STLB-ISS-0064`, and `STLB-ISS-0065`. |
| 2026-11-20 | Linked STLB-RPT-0054 |
| 2026-11-28 | Implemented `X86_RCX = RDI - 16` fix in `stub_emit.vri`, verified `objdump -d` x86_64 machine code (`movq %rdi,%rcx; subq %r10,%rcx; jne ...; jmp vir_free`) on Stage-1 compiler, and registered `ALLOC-FREE-001`; `bin/virc` promotion blocked on pre-existing `VIR-PLN-0016` semantic Stage-2 self-host errors and live Linux x86_64 execution (`IMPLEMENTING`). |
| 2026-11-28 | Shipped fix in promoted self-hosted `./bin/virc 2026.2.40` (`sync_virc.py --check` PASS), re-verified `objdump -d` (`movq %rdi, %rcx; subq %r10, %rcx; jne ...; e9 jmp <vir_free>`) on `--target linux-x86_64` and `ALLOC-FREE-001` on `macos-arm64` `-O0`/`-O3`; moved to `VERIFYING` pending live `linux-x86_64` execution of `ALLOC-FREE-001` and `AI-044..049`. |
| 2026-12-08 | Verified `ALLOC-FREE-001` PASS on live `linux-arm64` (`tools/vir_linux_arm64_runner.sh` on `quizzman`) at `-O0` and `-O3` (`ARENA_OK: 1`, `ZEROED_OK: 1`, `REALLOC_OK: 1`, `ALLOC_FREE_FORWARDING_OK`); remains `VERIFYING` awaiting live `linux-x86_64` (`vir-windows` offline). |
