---
id: "VIRC-PLN-0159"
type: "PLAN"
domain: "VIRC"
title: "Implement x86-64 atomic stubs, save x12 in ARM64 rt_promote_graph, add x86-64 FMA3 matmul_f64, trim pe.vri under 500 LOC, and preserve PackedDef entity fields"
status: "COMPLETED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "lower/lir_codegen"
  - "lower/lir_codegen_x86"
  - "backend/codegen_x86"
  - "backend/pe"
  - "ir/mc/mc_printer"
  - "rt/string_rt"
  - "semantic/typecheck"
  - "lower/ast_to_mir"
related:
  issues:
    - "VIRC-ISS-0180"
  plans: []
  reports:
    - "VIRC-RPT-0189"
supersedes: null
superseded_by: null
tags:
  - "x86_64"
  - "arm64"
  - "linux"
  - "atomics"
  - "arena"
  - "fma"
  - "packed"
---

# VIRC-PLN-0159 — Implement x86-64 atomic stubs, save x12 in ARM64 rt_promote_graph, add x86-64 FMA3 matmul_f64, trim pe.vri under 500 LOC, and preserve PackedDef entity fields

## 1. Objective

Resolve all 7 compiler/runtime defects tracked in `VIRC-ISS-0180` in `virc 2026.2.102`.

## 2. Source Issues

- `VIRC-ISS-0180`

## 3. Scope

### In Scope
- `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri`: Implement all 12 `LIR_RT_ATOMIC_{LOAD,STORE,ADD,SUB,CAS,EXCHANGE}{32,64}` x86-64 System V runtime stubs.
- `compiler/src/lower/lir_codegen/rt_stubs_base.vri`: Save and restore `x12` at `[sp, #8]` across the recursive `bl rt_promote_graph` call.
- `compiler/src/backend/codegen_x86.vri` & `compiler/src/lower/lir_codegen_x86/rt_stubs_math/tensor.vri`: Add `x86_emit_vfmadd231pd_xmm` (`0xB8`) and `x86_emit_vfmadd231sd_xmm` (`0xB9`), parameterize `emit_x86_matmul_f64_sse2_kernel(cb, use_fma)`, and dispatch via runtime `cpuid` leaf 1 (`FMA3 | OSXSAVE | AVX`).
- `compiler/src/backend/pe.vri` & `compiler/src/backend/pe/reloc.vri`: Extract `pe_append_and_resolve_data` into `pe/reloc.vri` so `pe.vri` stays `<= 500` LOC (447 LOC).
- `compiler/src/ir/mc/mc_printer/inst_arm64.vri` & `compiler/src/ir/mc/mc_printer/inst_arm64_hi.vri`: Use `reg_name_xzr` for `ARM64_FMOV_DX`, `ARM64_FMOV_XD`, `ARM64_SCVTF_DX`, `ARM64_FCVTZS_XD`, and `LDR_D_REG_LSL3`/`STR_D_REG_LSL3` index operand so register `31` prints as `xzr` instead of `sp`.
- `compiler/src/rt/string_rt.vri`: Raise `fat_str_*` header length ceiling from `10000000` (10 MB) / `1048576` (1 MB) to `1073741824` (1 GiB) so preprocessed `compiler/src/entry.vri` (`10,006,131` bytes) is handled as a valid fat string.
- `compiler/src/semantic/typecheck/type_str.vri` & `compiler/src/lower/ast_to_mir/layout/type_infer.vri`: Restrict bitfield `"int"` / `tdesc=0` shortcut to `AstType.RegisterDef` only (`mold`/`register`), preserving nested entity field types on `AstType.PackedDef` (`packed entity`).
- `compiler/src/main/driver/config.vri`: Bump version to `2026.2.102`.

### Out of Scope
- `run_tests.sh` host-target auto-detection and `virc.vri` sync (tracked next in `VIRC-ISS-0181`).

## 4. Current Architecture

See `VIRC-ISS-0180` §§1–6 for verified disassembly and reproduction traces.

## 5. Proposed Architecture

1. Emit exact x86-64 `mov`/`xchg`/`lock xadd`/`lock cmpxchg` sequences matching ARM64's return semantics (`ADD/SUB/EXCHANGE` return old value; `CAS` returns `1`/`0`).
2. Save `x12` alongside `x13` in the existing 16-byte stack frame around recursive `bl rt_promote_graph` on ARM64.
3. Dispatch `emit_lir_rt_matmul_f64_stub_x86` at runtime using `cpuid` leaf 1 (`ecx & 0x18001000 == 0x18001000`) to select single-rounding `vfmadd231pd`/`vfmadd231sd` with SSE2 fallback.
4. Move PE data-section appending into `pe/reloc.vri` to keep `pe.vri <= 500` LOC.
5. Limit the bitfield shortcut in `type_str.vri` and `type_infer.vri` to `AstType.RegisterDef`.

## 6. Design Decisions

### Decision 1 — Runtime CPUID FMA3 dispatch in x86-64 `rt_matmul_f64` / `rt_fma_f64`
**Decision:** Check `cpuid` leaf 1 `(AVX | OSXSAVE | FMA3)` once per matmul call and branch to FMA3 vs SSE2 kernel.
**Rationale:** Guarantees IEEE-754 single-rounding FMA automatically on all modern x86-64 CPUs without requiring `--enable-fma`, while remaining crash-free on pre-Haswell SSE2-only CPUs.
**Alternatives considered:** Software Dekker FMA in assembly (rejected: ~6x slower and much larger stub).
**Trade-offs:** Slightly larger `rt_matmul_f64` stub (~200 extra bytes), negligible binary size impact.

## 7. Implementation Plan

### Phase 1 — Apply all 5 surgical compiler fixes & bump to `2026.2.102`
- files/modules: `stub_emit.vri`, `rt_stubs_base.vri`, `codegen_x86.vri`, `tensor.vri`, `pe.vri`, `pe/reloc.vri`, `type_str.vri`, `type_infer.vri`, `config.vri`.
- changes: As specified in Scope.
- dependencies: None.
- expected result: All 5 defects resolved simultaneously.

## 8. Compatibility

- Full backward compatibility across macOS ARM64, Linux ARM64, Linux x86_64, and Windows x86_64.

## 9. Migration

No migration required.

## 10. Validation Plan

- 3-stage bit-exact self-host bootstrap on macOS ARM64 (`cmp -s ./bin/virc_s2 ./bin/virc_s3`).
- `vm.vri` `-O0..-O3` -> `1679159690`.
- `python3 tools/check_pass_architecture.py` -> `0 errors`.
- macOS ARM64: `./run_tests.sh 7` (`packed_nested_layout_e2e` PASS) and `./run_tests.sh 16` (`35/35` PASS).
- Linux ARM64 (`quizzman`): rebuild `virc 2026.2.102` and run `json_canonical_consumer_e2e.vri` & `json_compat_consumer_e2e.vri` -> `rc=0`.
- Linux x86_64 (WSL2 `vir-windows`): deploy `virc 2026.2.102` and run `test_48.vri`, `collections_vec_consumer_e2e.vri`, `fma_f64_cancellation_e2e.vri`, and `vir-test` build under default `-j 4` -> all `rc=0`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Wrong VEX3 byte in `vfmadd231pd`/`vfmadd231sd` | Low | High | Verify live on Intel i5-1235U with `fma_f64_cancellation_e2e.vri` and `matmul.vri` oracle. |
| `cpuid` clobbers `rbx`/`rcx`/`rdx` | Low | High | Explicitly `push`/`pop` `rbx`, `rcx`, `rdx` around `cpuid`; `pop` preserves `EFLAGS`. |

## 12. Rollback Strategy

Revert the dedicated commit for `VIRC-ISS-0180` and rebuild `./bin/virc` from `c0c6febe`.

## 13. Exit Criteria

- [x] implementation completed;
- [x] 3-stage bit-exact bootstrap passes on macOS ARM64;
- [x] `vir-pass-check`, `packed_nested_layout_e2e` (`G7`), and `G16` (`35/35`) pass;
- [x] `json_canonical_consumer_e2e` & `json_compat_consumer_e2e` pass on Linux ARM64 (`quizzman`);
- [x] `test_48`, `collections_vec_consumer_e2e`, `vir-test`, and `fma_f64_cancellation_e2e` pass on WSL2 `linux-x86_64`;
- [x] report `VIRC-RPT-0189` accepted and `VIRC-ISS-0180` closed in 1 dedicated local git commit.

## 14. Related Papers

- `VIRC-ISS-0180`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Approved plan for `VIRC-ISS-0180`. |
| 2026-12-21 | Linked VIRC-RPT-0189 |
