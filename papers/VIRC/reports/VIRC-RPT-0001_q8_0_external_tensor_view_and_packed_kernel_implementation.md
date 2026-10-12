---
id: "VIRC-RPT-0001"
type: "REPORT"
domain: "VIRC"
title: "Q8_0 external tensor view and packed kernel implementation"
status: "ACCEPTED"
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
    - "VIRC-ISS-0005"
    - "VIRC-ISS-0020"
  plans:
    - "VIRC-PLN-0002"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "q8-0"
  - "tensor-view"
  - "gemv"
  - "gemm"
  - "neon"
---

# VIRC-RPT-0001 — Q8_0 external tensor view and packed kernel implementation

## 1. Executive Summary

The production compiler/stdlib slice is implemented and verified: an additive typed,
borrowed Q8_0 tensor view; one authoritative 40-byte block codec; scalar GEMV;
two-lane ARM64/x86-64 SIMD GEMV; batched GEMM; generation-based mapping
invalidation; feature-disabled scalar dispatch; and bit-preserving f64
external loads/stores in ARM64/x86 compiler backends.

The focused native contracts, cross-target runtime checks, source/bundle sync,
version policy, and fixed-point bootstrap pass. Gemma-Vir is an unrelated
application and is explicitly outside this report's acceptance scope.

## 2. Source Issues

- VIRC-ISS-0003
- VIRC-ISS-0005 — follow-up issue split from the verified active-IR limitation.

## 3. Source Plans

- VIRC-PLN-0002

## 4. Implementation Summary

- Registered `math.tensor_q8_0` without changing dense `Tensor` or language
  syntax.
- Defined f64-le scale plus signed int8[32] as the only accepted Q8_0 block.
- Added a non-owning view with range, shape, stride, alignment, read-only,
  ownership-kind, and caller-owned generation validation.
- Added scalar GEMV, a `flux of (float, 2)` SIMD path, target lowering fallback,
  and batched GEMM without whole-matrix unpacking.
- Added compiler-side `--no-simd` redirection from public Q8 dispatch entry
  points to the exact scalar kernel.
- Uses typed `native_load of (f64)`/`native_store of (f64)` operations for
  scales and dense buffers, avoiding stale untyped f64 extern shims.
- Added eleven native Vir positive/negative contracts, including execution of
  a manually constructed external `Q80TensorView`.

## 5. Changes by Component

### `stdlib/vir/math/tensor_q8_0.vri`

- change: typed borrowed external view, validation, codec access, scalar/SIMD
  GEMV and batched GEMM;
- reason: replace consumer-local ambiguous layouts and scalar-only loops;
- impact: callers can consume mmap bytes in place under an explicit lifetime
  token and stable validation codes.

### `compiler/src/semantic/types/quantized.vri`

- change: recognize the public opaque `Q80TensorView` name as Q8_0 before the
  structured-metadata parser path;
- reason: manually constructed mmap-backed views were rejected as codec
  mismatches at Q8 kernel calls;
- impact: external view construction and kernel execution now compose without
  requiring `q80CreateView` to synthesize compile-time metadata.

### `tests/`

- change: f64-le codec fixture, validation matrix, semantic API fixture,
  executable GEMV/GEMM fixture, external-view execution fixture, and opcode/
  fallback runner gate;
- reason: numerical output alone cannot prove vector lowering or safe views;
- impact: one focused command checks output, generation invalidation,
  `fmul.2d`/`fadd.2d`, and `--no-simd` equivalence.

## 6. Deviations from Plan

All three plan phases were implemented. The SIMD path uses two f64 lanes and
scalar byte decode; it does not claim integer dot-product instructions. GEMM
currently batches the verified GEMV kernel rather than introducing a separate
packed microkernel. First-class packed IR metadata remains VIRC-ISS-0005 scope.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| `bin/vir-test ... --filter Q80 --opt-level -O0..-O3` | PASS | 11/11 at every optimization level; 44 total executions |
| Q80-001 | PASS | exact scalar/SIMD/typed-`infer:`/GEMM output and invalidation code 3 |
| Q80-011 | PASS | manually constructed external view executes and returns 32.0 |
| `tests/test_x86_quantization_contract.sh` | PASS | linux-x86_64 quantization and Q8_0 runtime contracts pass O0–O3 |
| ARM64 default vs `--no-simd` | PASS | stdout byte-identical; vector opcode counts are 2 vs 0 |
| x86-64 Q80-001 `--no-simd` | PASS | complete oracle matches and `mulpd`/`addpd` count is 0 |
| `bin/vir-test ... --filter AI --opt-level -O0..-O3` | PASS | 5 PASS, 0 FAIL, 1 unrelated blocked contract per level |
| `python3 tools/sync_virc.py --check` | PASS | modular sources and bundle identical |
| successive self-host builds | PASS | stage 1 and stage 2 byte-identical; SHA-256 `b6bb7c8afd4b902ce465ec25af9d8ddfc2644f98e74b8e45994181adc4f62294` |
| compiler version policy | PASS | issue-scoped compiler version 2026.1.23 |

### Regression

The dense AI group passed without failures at O0-O3. AI-002 remains an
unrelated blocked public-gradient contract and is not a Q8 regression.

### Conformance

The public Q8 API semantic fixture passes `virc --check`. The executable fixture
uses the same 40-byte bytes as the independent Python codec and produces
`32/-64` for scalar, SIMD, and typed `infer:` GEMV, `32/-64/64/-128` for
batched GEMM, then returns stable error code `3` after generation invalidation.

## 8. Acceptance Criteria

- [x] One authoritative 40-byte f64-le plus int8[32] layout has an independent
  fixture and malformed descriptor negatives.
- [x] External view validates range/overflow, shape, stride, alignment,
  read-only, borrowed ownership, and generation lifetime.
- [x] Scalar GEMV/GEMM passes small exact oracles without full-matrix unpacking.
- [x] macOS ARM64 typed dispatch and vector hot-loop evidence pass locally.
- [x] Typed stdlib dispatch from `infer:` is executable and validated. Active
  IR retention of dtype/storage/shape is not implemented and is tracked by
  VIRC-ISS-0005.
- [x] macOS ARM64 and linux-x86_64 SIMD execution are verified; feature-disabled
  Q8 dispatch executes the scalar oracle without vector opcodes.
- [x] Dense contract, source/bundle sync, version policy, and fixed-point
  bootstrap pass.
- [x] PLAN and REPORT are linked to the ISSUE.

## 9. Known Limitations

- Q8_0 is intentionally the canonical 40-byte format; legacy
  34-byte f16-scale data is rejected rather than auto-detected.
- Byte decode is scalar. The proven vector operations are f64 lane multiply and
  accumulation, not `sdot`/`udot`.
- The generation cell detects stale mappings only if the loader increments it
  before unmap as required by the API contract.
- The newly built compiler is retained as temporary verification evidence and
  was not copied over the user's already-modified tracked `bin/virc`.

## 10. Remaining Work

No work remains for VIRC-ISS-0003. First-class quantized format/shape/storage
metadata and compiler-directed packed dispatch remain in VIRC-ISS-0005. Any
application integration, including Gemma-Vir, is owned by that application and
does not reopen this compiler report.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- VIRC-ISS-0003
- VIRC-ISS-0005
- VIRC-PLN-0002

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-02 | Recorded verified Phase 1 and local Phase 2 implementation with a partial outcome |
| 2026-10-02 | Linked VIRC-ISS-0005 |
| 2026-10-02 | Split the active-IR quantized metadata limitation into VIRC-ISS-0005 |
| 2026-10-03 | Linked VIRC-ISS-0020 |
| 2026-10-12 | Replaced stale f64 extern/Python-test claims; recorded Q80-001..011 O0-O3, external-view semantic repair, active-packer VWM2 evidence, version policy, and fixed point |
| 2026-10-12 | Corrected scope: Gemma-Vir is an unrelated application and not a compiler acceptance gate |
| 2026-10-12 | Added linux-x86_64 O0–O3 execution and compiler-selected `--no-simd` scalar fallback; accepted report for VIRC-ISS-0003 closure |
