---
id: "VIRC-PLN-0049"
type: "PLAN"
domain: "VIRC"
title: "Implement verified dense tensor SIMD lowering"
status: "COMPLETED"
created: "2026-10-12"
updated: "2026-10-12"
owners:
  - "compiler"
components:
  - "tensor"
  - "arm64"
  - "x86-64"
  - "wasm"
  - "tests"
related:
  issues:
    - "VIRC-ISS-0017"
  plans: []
  reports:
    - "VIRC-RPT-0066"
supersedes: null
superseded_by: null
tags:
  - "tensor"
  - "simd"
  - "neon"
  - "sse2"
  - "performance"
---

# VIRC-PLN-0049 — Implement verified dense tensor SIMD lowering

## 1. Objective

Implement and verify target-native SIMD lowering for dense `tensor[f64]`
matrix multiplication while preserving the existing scalar implementation as
the correctness fallback and as the implementation selected by `--no-simd`.

## 2. Source Issues

- VIRC-ISS-0017

## 3. Scope

### In Scope

- macOS ARM64 NEON `v2d` accumulation with even and odd column tails;
- Linux x86-64 SSE2 `v2d` accumulation with correct REX addressing for high
  registers;
- scalar fallback and `--no-simd` dispatch;
- exact runtime parity, target-scoped disassembly, reproducible performance
  probes, generated-bundle sync, version policy, and self-host fixed point;
- a stable Wasm unsupported diagnostic before artifact emission.

### Out of Scope

- integer, f32, bf16, and quantized tensor kernels;
- AVX/AVX-512 dispatch, because the implemented dtype is f64 and SSE2 is the
  current x86-64 baseline vector capability;
- Wasm simd128 implementation;
- packed Q8_0 storage and Gemma integration, tracked by VIRC-ISS-0003.

## 4. Current Architecture

Dense f64 matmul entered target runtime stubs that used scalar `fmadd d...` on
ARM64 and scalar `mulsd`/`addsd` on x86-64. `--no-simd` had no tensor-specific
effect. The Wasm backend rejected LIR op 25 without producing an artifact.

## 5. Proposed Architecture

Keep the ABI and row-major tensor layout unchanged. Within each target runtime
stub, select a vector microkernel only when SIMD is enabled and the target
baseline supports it. Process four output columns per inner iteration with two
two-lane accumulators, then a two-column vector tail and a scalar odd tail.
Retain the scalar kernel verbatim as fallback.

## 6. Design Decisions

### Decision 1 — Dtype-specific baseline kernels

**Decision:** use NEON f64 on ARM64 and SSE2 f64 on x86-64.

**Rationale:** the production path under test is `tensor[f64]`; NEON and SSE2
provide native two-lane f64 operations on the repository's supported native
baselines. AVX-512 DPBF16 is not semantically applicable to f64 operands.

**Alternatives considered:** AVX2/AVX-512 multiversioning and a target-neutral
vector IR pass.

**Trade-offs:** two-lane kernels leave performance available to later ISA
multiversioning but avoid introducing an unverified CPU feature detector.

### Decision 2 — Explicit scalar tails

**Decision:** retain vector pair and scalar odd-column tails.

**Rationale:** exact parity must hold for both even and odd output widths.

**Trade-offs:** slightly larger runtime stubs in exchange for deterministic
behavior without padding or out-of-bounds vector loads.

### Decision 3 — Wasm capability boundary

**Decision:** preserve the stable `E-WASM-UNSUPPORTED` failure before artifact
emission until a complete simd128 tensor lowering exists.

**Rationale:** emitting a partial or silently scalarized Wasm artifact would
misrepresent backend support.

## 7. Implementation Plan

### Phase 1 — ARM64 kernel

- files/modules: `compiler/src/lower/lir_codegen/rt_stubs_math/matmul.vri`;
- changes: four-column NEON f64 loop plus pair/scalar tails and feature gate;
- expected result: `fmla.2d` in SIMD artifacts and none under `--no-simd`.

### Phase 2 — x86-64 kernel

- files/modules: `compiler/src/lower/lir_codegen_x86/rt_stubs_math/tensor.vri`
  and `compiler/src/backend/codegen_x86.vri`;
- changes: four-column SSE2 loop and REX-safe `movupd` helpers;
- expected result: runnable Linux x86-64 ELF with `mulpd` only in SIMD mode.

### Phase 3 — Contracts and measurements

- files/modules: `tests/spec_gap_contract/tensor_f64_simd_edge.vri`, contract
  manifest, and `tests/perf_contract/tensor_f64_matmul_bench.vri`;
- changes: exact even/odd-tail oracle and reproducible 32x32x32 benchmark;
- expected result: O0-O3 parity, no-SIMD parity, structural instruction gates,
  measured speedup, bundle sync, and self-host fixed point.

## 8. Compatibility

- No source, parser, ABI, serialized-format, LSP, or public API changes.
- Dense f64 results remain exact for the integer-valued fixture.
- `--no-simd` now has an observable tensor-codegen effect while preserving
  output.

## 9. Migration

No migration required.

## 10. Validation Plan

- run AI contracts at O0-O3 with the native `vir-test` runner;
- compare SIMD and `--no-simd` stdout byte-for-byte on ARM64 and x86-64;
- inspect target artifacts for `fmla.2d`/`mulpd` and their absence in scalar
  controls;
- exercise both even and odd output-column tails;
- record eleven-sample median throughput after one warmup;
- verify Wasm diagnostic and absence of an output artifact;
- sync the generated compiler bundle, enforce version policy, and compare two
  successive self-host compiler stages.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Tail reads past row end | Medium | High | Separate vector-pair and scalar odd tails |
| x86 high-register address loses REX | Medium | High | Execute generated ELF under amd64 Linux and inspect disassembly |
| SIMD flag changes results | Low | High | Exact stdout comparison against `--no-simd` |
| Benchmark hides correctness regression | Low | Medium | Correctness contracts are mandatory and independent of throughput |

## 12. Rollback Strategy

Remove the target vector-kernel calls and keep the existing scalar emitters.
The ABI, tensor layout, and source surface are unchanged, so rollback requires
no data or source migration.

## 13. Exit Criteria

- [x] implementation completed;
- [x] focused and regression contracts pass;
- [x] acceptance criteria satisfied under the approved f64 capability matrix;
- [x] report generated;
- [x] linked issue moved to CLOSED after fixed-point verification.

## 14. Related Papers

- `VIRC-ISS-0017`
- `VIRC-RPT-0066`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-12 | Created and completed implementation plan |
| 2026-10-12 | Linked VIRC-RPT-0066 |
