---
id: "VIRC-ISS-0116"
type: "ISSUE"
domain: "VIRC"
title: "Linux RISC-V 64 standalone ELF binary emission lacks complete instruction encoding, relocations, data segment, runtime stubs, and entry point"
status: "OPEN"
severity: "S1"
priority: "P2"
created: "2026-11-20"
updated: "2026-12-16"
owners:
  - "compiler"
components:
  - "riscv64-backend"
  - "mc-encoder"
  - "elf-backend"
related:
  issues:
    - "VIRC-ISS-0036"
    - "VIRC-ISS-0115"
  plans: []
  reports: []
supersedes: null
superseded_by: null
tags:
  - "riscv64"
  - "elf"
  - "backend"
  - "mc-encoder"
---

# VIRC-ISS-0116 — Linux RISC-V 64 standalone ELF binary emission lacks complete instruction encoding, relocations, data segment, runtime stubs, and entry point

## 1. Summary

Compiling Vir programs with `--target linux-riscv64` emits ELF binaries that crash immediately on execution with `SIGSEGV` (`SEGV_ACCERR`, exit code `139`) under `qemu-riscv64`. `compiler/src/backend/mc_encoder_riscv64.vri` currently implements only partial instruction encoding without correct store-operand mapping, branch/call/data relocations, `.data` sections, standalone runtime stubs, or a `_start` entry point.

## 2. Context

Existing `run_tests.sh` checks for `linux-riscv64` verify only `-S` assembly output (`mc_printer`) and isolated opcode-encoding unit checks (`closure_audit_riscv_opcodes.vri`). Cross-target runtime testing of 22 compiled `linux-riscv64` ELF binaries plus `tests/vri/test_add.vri` under `qemu-riscv64` on `quizzman` revealed `0/22 PASS` at both `-O0` and `-O3`.

## 3. Expected Behavior

Standalone `--target linux-riscv64` ELF executables should emit valid RV64D machine code, writable `.data` segments, resolved branches/calls/symbol addresses, standalone Linux RISC-V64 runtime stubs, and a `_start` entry point, executing cleanly under `qemu-riscv64` and real RISC-V64 Linux hosts.

## 4. Actual Behavior

Every compiled `linux-riscv64` binary exits with `rc=139` (`SIGSEGV`) at the very first memory write (`si_code=2 (SEGV_ACCERR)`, `si_addr=0x410034` on `test_add.vri`).

## 5. Reproduction

```sh
./bin/virc tests/vri/test_add.vri --target linux-riscv64 -O0 -q -o /tmp/rv_add
qemu-riscv64 /tmp/rv_add
```

Expected: exits `0` with matching stdout.
Actual: `Segmentation fault` (`rc=139`).

## 6. Evidence

- `CONFIRMED` (`readelf -h -l -S` on `rv_add`): Only 1 `PT_LOAD` segment (`0x410000`, `R E`) exists, with `Entry point address: 0x410000` (start of `__vir_global_init`, not `_start`) and no `.data` section.
- `CONFIRMED` (`qemu-riscv64 -strace ./rv_add`): `--- SIGSEGV {si_signo=SIGSEGV, si_code=2, si_addr=0x0000000000410034} ---`.
- `CONFIRMED` (`riscv64-linux-gnu-objdump -d ./rv_add`): `sd ra, 0(sp)` was encoded as `sd zero, 0(sp)`; `la t0, _vir_globals` was encoded as `auipc t0, 0x0` with no `.data` relocation; `jal` emitted self-loop `jal 0x410048`.
- `CONFIRMED` (`compiler/src/backend/mc_encoder_riscv64.vri:94-173, 216-249`): `RISCV_SD`/`SW`/`SH`/`SB` read `rs1`/`rs2` instead of `op0`/`op1` (`op0=val`, `op1=base`, `op2=imm`); `mc_encode_module_riscv64` emits only `.text`, hardcodes `encoded_module_set_entry(em, 0, entry_sym)`, and performs no label/call/data fixups or runtime stub emission.
- `OBSERVED`: 22/22 compiled `linux-riscv64` fixtures (`PACKEDGE`, `INTERPEDGE`, `DECLEDGE`, `PARAMEDGE`, `FFIEDGE-005`, `AI-001/003/006/008`, `TENSOR-MATMUL`) crashed with `rc=139` at both `-O0` and `-O3`.

## 7. Scope

### Affected

- `compiler/src/backend/mc_encoder_riscv64.vri`
- `compiler/src/backend/elf.vri` (RISC-V64 relocation support if needed)

### Not affected / Unknown

- `-S` assembly generation (`mc_printer/stubs_riscv.vri`) is separate and continues passing existing assembly checks.
- Linux x86_64 and Linux ARM64 runtime/FFI blockers are tracked separately in `VIRC-ISS-0115`.

## 8. Impact

`linux-riscv64` cannot currently produce runnable standalone ELF executables from `virc` without an external assembler/linker on `-S` output.

## 9. Preliminary Analysis

- `CONFIRMED`: `mc_encoder_riscv64.vri` is an incomplete binary encoder compared to `mc_encoder_arm64.vri` and `mc_encoder_x86_64.vri`. Completing native RISC-V64 ELF execution requires fixing S-type/B-type/J-type/LA encodings, label/call fixups, `.data` emission, standalone RISC-V64 machine-code runtime stubs, and `_start` entry initialization.
- `NOT_VERIFIED`: Execution of `-S` assembly assembled externally via `riscv64-linux-gnu-as`.

## 10. Acceptance Criteria

- [ ] `mc_encoder_riscv64.vri` correctly encodes S-type stores, branches, calls, `la` symbol references, `.data` sections, standalone runtime stubs, and `_start` entry point.
- [ ] `tests/vri/test_add.vri` and the core integer/packed/interpolation/matmul fixtures compile to `linux-riscv64` ELF and execute cleanly under `qemu-riscv64` at `-O0`..`-O3` matching `macos-arm64` golden stdout.
- [ ] Registered RISC-V64 execution gate added to `run_tests.sh` and verified cleanly.

## 11. Related Papers

### Issues

- `VIRC-ISS-0115`
- `VIRC-ISS-0073`

### Plans

- None yet

### Reports

- None yet

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-20 | Initial issue created from `qemu-riscv64` execution audit on `virc 2026.2.37`; separated from `VIRC-ISS-0115`. |
| 2026-12-16 | Linked VIRC-ISS-0036 |
