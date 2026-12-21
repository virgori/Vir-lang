---
id: "VIRC-PLN-0165"
type: "PLAN"
domain: "VIRC"
title: "Implement rt_port_create/send/recv on ELF and PE x86-64, add ELF x86-64 rt_write_bytes/slurp stubs, fix Linux ARM64 syscall numbers in 7 native test runners, and generalize FFI-008/raw-syscall/UFCS checks"
status: "COMPLETED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler-team"
components:
  - "compiler/src/lower/lir_codegen_x86"
  - "compiler/src/backend/pe"
  - "compiler/src/backend"
  - "tests"
related:
  issues:
    - "VIRC-ISS-0186"
  plans: []
  reports:
    - "VIRC-RPT-0195"
supersedes: null
superseded_by: null
tags:
  - "x86-64"
  - "arm64"
  - "pe"
  - "elf"
  - "ports"
---

# VIRC-PLN-0165 — Implement rt_port_create/send/recv on ELF and PE x86-64, add ELF x86-64 rt_write_bytes/slurp stubs, fix Linux ARM64 syscall numbers in 7 native test runners, and generalize FFI-008/raw-syscall/UFCS checks

## 1. Objective

Close `VIRC-ISS-0186` in `virc 2026.2.108` by implementing the missing x86-64 ELF and PE port and file-IO runtime stubs and fixing Linux ARM64/x86-64 cross-platform syscall and disassembler assumptions in the test suite.

## 2. Source Issues

- VIRC-ISS-0186

## 3. Scope

### In Scope

- ELF x86-64 `LIR_RT_PORT_CREATE/SEND/RECV`, `LIR_RT_WRITE_BYTES`, `LIR_RT_SLURP_LEN`, `LIR_RT_SLURP_FILE` stubs and `mc_x86_runtime_stub` dispatch.
- PE x86-64 `PE_STUB_PORT_CREATE/SEND/RECV` (`21888..22176`) stubs and `pe_stub_offset_for_symbol` dispatch.
- Cross-platform syscall selection in `test_adv_031_raw_write.vri`, `test_syscall.vri`, `bind_c_external_runtime.vri`, and 6 native Vir contract runners.
- GNU/LLVM cross-disassembler compatibility in `run_tests.sh` (`UFCS linux-x86_64 fn ptr spill`).

### Out of Scope

- Windows `@bind(c)` / Win32 thread runtime (subsequent issues).

## 4. Current Architecture

- ARM64 implements `rt_port_*` and `rt_write_bytes`/`slurp_*`; ELF x86-64 fell through to empty `ret`, and PE x86-64 lacked `rt_port_*`.

## 5. Proposed Architecture

- Both ELF and PE x86-64 use the canonical `[cap, count, head, tail, buf]` 48-byte ring-buffer port struct matching ARM64 `port_array.vri`, with branch-based wraparound (`idx + 1 == cap -> 0`).
- ELF x86-64 `rt_write_bytes` matches ARM64's `/dev/stdout` direct `write(1, ...)` fastpath.
- All test runners use `64/57/63` for Linux ARM64/RISC-V64 (`plat == 2 || plat == 4`) and `1/3/0` for Linux x86-64 (`plat == 3`).

## 6. Design Decisions

### Decision 1 — Branch wraparound for x86-64 port ring buffer

**Decision:** Advance `head`/`tail` with `inc; cmp idx, cap; jl skip; xor idx, idx` instead of `idiv`.

**Rationale:** Avoids division latency and division-by-zero traps while preserving exact modulo semantics for all `0 <= idx < cap`.

**Alternatives considered:** `cqo; idiv` matching ARM64 `sdiv/msub`.

**Trade-offs:** Slightly smaller and faster machine code.

## 7. Implementation Plan

### Phase 1 — x86-64 ELF & PE runtime stubs

- files/modules: `mc_encoder_x86_64.vri`, `lir_codegen_x86/rt_stubs_math/stub_emit.vri`, `pe/layout.vri`, `pe/stubs_x86_math.vri`, `pe/stubs_x86_64/runtime.vri`, `config.vri`
- changes: Emit `rt_port_*` (ELF & PE) and `rt_write_bytes/slurp_*` (ELF).
- dependencies: none
- expected result: `PORTCOMPAT-001..004` and `test_vir_pkg_native.vri` pass.

### Phase 2 — Cross-platform test & harness fixes

- files/modules: `tests/vri/test_adv_031_raw_write.vri`, `tests/test_syscall.vri`, `tests/vri/test_syscall.vri`, `tests/spec_gap_contract/bind_c_external_runtime.vri`, 6 native contract runners, `run_tests.sh`
- changes: Separate `plat == 2 || plat == 4` from `plat == 3` syscalls and accept GNU/LLVM objdump output.
- dependencies: Phase 1
- expected result: Linux ARM64 and Linux x86-64 contract tests pass.

## 8. Compatibility

- 100% ABI-compatible with ARM64 port layout and existing PE stub offsets (`<= 21888` unchanged).

## 9. Migration

No migration required.

## 10. Validation Plan

- 3-stage bit-exact self-host bootstrap (`virc 2026.2.108`) + `vm.vri -O0..-O3`.
- Cross-compile `windows-x86_64`, `linux-x86_64`, and `linux-arm64` binaries.
- Verify on `vir-windows` (Windows x86-64 + WSL2 Linux x86-64) and `quizzman` (Linux ARM64).

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Syscall clobber of `rcx`/`r11` in ELF file-IO stubs | Low | Medium | Save arguments in callee-saved `rbx`/`r12`/`r13` |

## 12. Rollback Strategy

Revert the single `VIRC-ISS-0186` commit and re-bootstrap.

## 13. Exit Criteria

- [x] implementation completed;
- [x] test suite passes;
- [x] acceptance criteria satisfied;
- [x] report generated;
- [x] linked issues moved to VERIFYING/RESOLVED.

## 14. Related Papers

- VIRC-ISS-0186
- VIRC-ISS-0185
- VIRC-RPT-0195

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Initial plan |
| 2026-12-21 | Completed and verified in VIRC-RPT-0195 |
| 2026-12-21 | Linked VIRC-RPT-0195 |
