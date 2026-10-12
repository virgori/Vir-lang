---
id: "VIRC-PLN-0002"
type: "PLAN"
domain: "VIRC"
title: "Implement production Q8_0 external tensor views and packed kernels"
status: "COMPLETED"
created: "2026-10-02"
updated: "2026-10-12"
owners:
  - "compiler"
  - "stdlib"
components:
  - "tensor"
  - "quantization"
  - "arm64"
  - "simd"
  - "external-storage"
  - "tests"
related:
  issues:
    - "VIRC-ISS-0003"
  plans: []
  reports:
    - "VIRC-RPT-0001"
supersedes: null
superseded_by: null
tags:
  - "q8-0"
  - "tensor-view"
  - "gemv"
  - "gemm"
  - "neon"
---

# VIRC-PLN-0002 — Implement production Q8_0 external tensor views and packed kernels

## 1. Objective

Deliver an auditable Q8_0 compiler/stdlib path for the canonical 40-byte packed
format: typed external-storage views, strict validation, scalar reference
kernels, SIMD-dispatched GEMV/GEMM, target fallback, and native evidence.
Borrowed bytes remain in place and are never unpacked as a whole.

## 2. Source Issues

- VIRC-ISS-0003 — Q8_0 tensor path lacks production storage and
  optimized kernels.

## 3. Scope

### In Scope

- canonical 40-byte blocks: little-endian f64 scale plus 32 signed int8 values;
- non-owning, read-only external storage metadata with bounds, shape, byte
  strides, alignment, storage kind, and a generation token;
- scalar GEMV/GEMM reference implementations;
- ARM64 SIMD dispatch through the verified Vir `flux` surface, with scalar
  fallback on unsupported or feature-disabled targets;
- stdlib registry integration, executable fixtures, and disassembly evidence.

### Out of Scope

- language syntax or language-specification changes;
- Q4/K-quants, activation quantization, or whole-model repacking;
- claiming `sdot`/`udot` before a native int8 dot-product lowering is proven;
- Gemma-Vir or any other application, model artifact, token parity, RSS,
  latency, or throughput;
- first-class packed IR metadata and compiler-directed dispatch, tracked by
  VIRC-ISS-0005.

## 4. Current Architecture

CONFIRMED on 2026-10-02:

- `math.tensor` owns dense f64 tensors and copies external input in
  `tensor_from_data`; it has no packed-storage descriptor.
- `ai.quantize` stores flat int8 values and separate scales, not Q8_0 blocks.
- the production compiler pipeline reports that legacy Q-IR is bypassed, so no
  packed Q8 metadata currently reaches a kernel dispatcher.
- repository contracts require f64 scale plus int8[32] and reject incompatible
  layouts rather than guessing.
- `flux of (float, 2)` has existing ARM64 NEON and `--no-simd` contracts.

## 5. Proposed Architecture

Add a registered `math.tensor_q8_0` module. `Q80TensorView` is a non-owning
descriptor over an external byte range. A caller-owned generation cell makes
mapping invalidation observable; every public kernel validates it before
dereferencing. The scalar path is the numerical oracle. The SIMD path uses two
f64 lanes per operation and GEMM batches GEMV without materializing weights.

## 6. Design Decisions

### Decision 1 — One explicit format

**Decision:** Q8_0 means a 40-byte block with f64 scale and int8[32].

**Rationale:** One exact byte contract prevents silent codec ambiguity.

**Alternatives considered:** automatic 34/40-byte detection and f16 scale.

**Trade-offs:** legacy 34-byte data requires a separately named converter.

### Decision 2 — Explicit lifetime token

**Decision:** Each view captures a caller-owned generation cell and value.

**Rationale:** Raw pointers neither own nor extend mmap lifetimes.

**Alternatives considered:** raw pointers, a global mapping table, or copies.

**Trade-offs:** loaders must retain the token and increment it before unmap.

### Decision 3 — Verified `flux` surface

**Decision:** Use two-lane f64 `flux` accumulation on NEON and scalar fallback.

**Rationale:** It is an active, tested compiler surface matching f64 activations.

**Alternatives considered:** consumer unrolling or an unimplemented native ABI.

**Trade-offs:** byte decode remains scalar; no int8-dot claim is made.

## 7. Implementation Plan

### Phase 1 — View contract and scalar oracle

- files/modules: `stdlib/vir/math/tensor_q8_0.vri`, `stdlib/stdlib.vri`, tests;
- changes: typed descriptor, generation/bounds/alignment checks, signed decode,
  scalar GEMV and batched GEMM;
- dependencies: active 40-byte packer and native byte/f64 loads;
- expected result: exact fixtures and malformed descriptors pass without
  unpacking the weight matrix.

### Phase 2 — SIMD dispatch and structural evidence

- files/modules: Q8 module, fixture, structural runner;
- changes: NEON-selected `flux` accumulation, scalar fallback, disassembly and
  mutation controls;
- dependencies: current target/SIMD lowering;
- expected result: scalar/SIMD parity and vector arithmetic in ARM64 code.

### Phase 3 — Portable feature-disabled dispatch

- files/modules: active AST-to-MIR call lowering and native target contracts;
- changes: redirect public Q8 SIMD entry points to the scalar oracle under
  `--no-simd`, and execute linux-x86_64 Q8 contracts at O0–O3;
- dependencies: target feature state and the verified scalar kernel;
- expected result: numerical parity without vector opcodes when SIMD is
  disabled.

## 8. Compatibility

- no parser, language-spec, or dense `Tensor` ABI change;
- additive public module `math.tensor_q8_0`;
- accepts only the 40-byte format and rejects ambiguous descriptors;
- borrowed, read-only storage remains owned by the caller;
- scalar fallback is the portability contract.

## 9. Migration

Applications may adopt the additive module independently. A mapping owner must
retain one generation cell per mapping and increment it before unmapping. The
API never guesses between incompatible packed layouts.

## 10. Validation Plan

- exact signed-codec, scalar GEMV, SIMD parity, and batched GEMM fixtures;
- null, shape, short range, overflow, stride, alignment, writable, wrong-kind,
  and dead-generation negatives;
- ARM64 disassembly plus `--no-simd` output/structure comparison;
- linux-x86_64 O0–O3 runtime and explicit `--no-simd` fallback;
- dense tensor, stdlib registry, modular/bundle sync, fixed point, version
  policy, and paper validation.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| 34/40-byte ambiguity | High | High | One exact format and negative fixture |
| mapping dies before view | Medium | High | Required generation token checked at entry |
| SIMD present but unused | Medium | High | Dispatch, parity, disassembly and mutation checks |
| scalar decode limits speedup | High | Medium | Report precisely; reserve `sdot` for follow-up |

## 12. Rollback Strategy

Remove the additive module, registry entry, and fixtures. Dense tensors,
serialized files, and language behavior remain unchanged.

## 13. Exit Criteria

- [x] Phase 1 positive and negative contracts pass;
- [x] Phase 2 local parity and structural gates pass;
- [x] dense tensor, bundle, version, and fixed-point regressions pass;
- [x] Phase 3 linux-x86_64 and `--no-simd` fallback gates pass;
- [x] REPORT maps every ISSUE criterion;
- [x] ISSUE closed only after all compiler/stdlib lifecycle gates passed.

## 14. Related Papers

- VIRC-ISS-0003

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-02 | Activated from audited Vir and Gemma-Vir sources |
| 2026-10-02 | Linked VIRC-RPT-0001 |
| 2026-10-12 | Corrected scope: external Gemma-Vir application evidence is not a compiler closure gate |
| 2026-10-12 | Completed after ARM64/x86-64 SIMD, `--no-simd` scalar fallback, O0–O3 contracts, version policy, and fixed point passed |
