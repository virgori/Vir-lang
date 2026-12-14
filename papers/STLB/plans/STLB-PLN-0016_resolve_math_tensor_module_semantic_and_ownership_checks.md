---
id: "STLB-PLN-0016"
type: "PLAN"
domain: "STLB"
title: "Resolve math tensor module semantic and ownership checks"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "math-tensor"
  - "module-registry"
  - "typecheck"
  - "ownership"
  - "public-api"
  - "tests"
related:
  issues:
    - "STLB-ISS-0001"
  plans: []
  reports:
    - "STLB-RPT-0016"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "tensor"
  - "ownership"
  - "borrow"
  - "public-api"
---

# STLB-PLN-0016 — Resolve math tensor module semantic and ownership checks

## 1. Objective

Resolve `STLB-ISS-0001` by bringing `stdlib/vir/math/tensor.vri` (registered as `math.tensor = math/tensor.vri` in `stdlib/stdlib.vri:276`) into full compliance with the Vir 2.0 language specification, type system, ownership model, and borrow analysis:
1. Eliminate duplicate scalar symbol definitions (`to_f64`).
2. Fix floating-point accumulator and constant literal initializations that previously triggered `E3007` type mismatches.
3. Modernize entity parameter conventions across all tensor operations from pass-by-value move to pass-by-reference shared borrows (`&Tensor`), preserving explicit ownership consumption exclusively for `tensor_free(t: Tensor)`.
4. Fix low-level double-precision load/store primitives `_load_f64` and `_store_f64` to use Vir's canonical `native_load of (float)` and `native_store of (float)` instead of truncating bitcast roundtrips.
5. Provide explicit return type annotations (`-> float`, `-> bool`, `-> int`, `-> Tensor`) to ensure proper ARM64 floating-point register class lowering.
6. Verify end-to-end execution, indexing, reductions, and dense matrix multiplication from an external standard library consumer across `-O0`, `-O1`, `-O2`, and `-O3`.

## 2. Source Issues

- `STLB-ISS-0001`: The public math tensor module fails semantic and ownership checks (S1/P0).

## 3. Scope

- In-scope:
  - `stdlib/vir/math/tensor.vri` source code, ownership signatures, float literals, memory primitives, and function return annotations.
  - Test coverage in `tests/spec_gap_contract/test_math_tensor_contract.vri`.
  - Reciprocal VPS documentation in `STLB-ISS-0001`, `STLB-PLN-0016`, and `STLB-RPT-0016`.
- Out-of-scope:
  - `stdlib/vir/math/tensor_q8_0.vri` (already passing with 0 diagnostics).
  - Language grammar extensions or compiler internal modifications.

## 4. Current Architecture

`stdlib/vir/math/tensor.vri` defines an N-dimensional strided dense tensor structure (`entity Tensor`) with 64-byte aligned data buffers, zero-copy views (reshape, transpose, slice, squeeze, unsqueeze), auto-broadcasting elementwise operations, reductions, and neural network primitives. In earlier revisions, functions accepted `t: Tensor` by value. Under Vir's affine ownership rules (Pass 8 borrow checker), passing `t` to any helper transferred ownership, invalidating subsequent reads of `t.shape`, `t.data`, or `t.rank` and yielding 237 `E5001` errors.

## 5. Proposed Architecture

1. Parameter signatures for all non-consuming tensor operations accept shared borrows `t: &Tensor`. This allows multiple functions and expressions to read tensor metadata and memory without triggering affine moves.
2. Destructor `tensor_free(t: Tensor)` continues to accept `t` by value, ensuring that callers cannot access an invalidated tensor handle after destruction.
3. Memory load/store helpers utilize Vir's typed intrinsic forms `native_load of (float)(p, i)` and `native_store of (float)(p, i, val)`, correctly addressing 8-byte float element offsets.
4. Float-returning functions explicitly declare `-> float`, ensuring the backend generates floating-point register operations (`fadd`, `fsub`, `fmul`, `fdiv`) rather than integer ALU instructions.

## 6. Design Decisions

- Decision: Use `&Tensor` rather than `ref t: Tensor` for read-only query and arithmetic operations.
  - Rationale: `&Tensor` communicates immutable/shared borrowing and allows passing immutably bound tensors (`let` bindings) without requiring mutable variable declarations.
- Decision: Use native `(x as float)` casting rather than defining duplicate conversion helpers.
  - Rationale: `as float` is a canonical built-in language feature and avoids namespace pollution in stdlib modules.

## 7. Implementation Plan

1. **Symbol & Module Hygiene**:
   - Remove redundant `include alloc` conflicting with `import alloc, free from alloc`.
   - Remove redundant scalar definition `func to_f64(x: int)` from `tensor.vri`.
   - Replace invocations of `to_f64(...)` with Vir native cast expressions `(... as float)`.

2. **Type Corrections**:
   - Replace integer zero/one initializations in float accumulators with typed float literals (`0.0`, `1.0`) in `exp`, `sqrt`, `log`, `tanh`, `sigmoid`, `tensor_sum`, `tensor_gelu`, `tensor_softmax`, `tensor_layer_norm`, and `tensor_rms_norm`.

3. **Ownership & Parameter Signatures**:
   - Update signatures of tensor methods and helpers from `t: Tensor` to `t: &Tensor` (except `tensor_free`, which legitimately consumes ownership).

4. **Hardware Lowering & Float Precision**:
   - Update `_load_f64` and `_store_f64` to use `native_load of (float)(p, i)` and `native_store of (float)(p, i, val)`.
   - Add explicit return type annotations to all float-returning functions so caller scopes lower to floating-point operations.

5. **Verification**:
   - Verify zero errors under `./bin/virc stdlib/vir/math/tensor.vri --check --json`.
   - Create and verify `tests/spec_gap_contract/test_math_tensor_contract.vri`.

## 8. Compatibility

- Preserves the documented public API in `stdlib/vir/math/tensor.vri`.
- Compatible with all standard library consumers importing from `math.tensor`.
- Fully backwards compatible with existing compiler and runtime stages.

## 9. Migration

Callers that previously attempted to pass `Tensor` instances by value will naturally benefit from `&Tensor` shared borrow semantics, which accept both owned and borrowed arguments transparently.

## 10. Validation Plan

- `./bin/virc stdlib/vir/math/tensor.vri --check --json` must return `success: true, error_count: 0`.
- `tests/spec_gap_contract/test_math_tensor_contract.vri` must compile and execute successfully with exit code 0 under `-O0`, `-O1`, `-O2`, and `-O3`.
- `math.tensor_q8_0` and native compiler tensor tests must remain green.

## 11. Risks

- Risk: Regressions in downstream callers of `math.tensor`.
  - Mitigation: No production compiler or runtime modules depend on the previously uncompilable dense `math.tensor`. External consumer test validates full lifecycle.

## 12. Rollback Strategy

If regressions emerge, revert git changes to `stdlib/vir/math/tensor.vri` and `tests/spec_gap_contract/test_math_tensor_contract.vri`.

## 13. Exit Criteria

- Diagnostic count on `stdlib/vir/math/tensor.vri` is 0.
- External consumer test passes across `-O0` to `-O3`.
- `STLB-RPT-0016` is accepted with conclusion `READY_FOR_CLOSE`.

## 14. Related Papers

- `STLB-ISS-0001`
- `STLB-RPT-0016`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Initial publication and completion of math tensor ownership and semantic repair plan |
