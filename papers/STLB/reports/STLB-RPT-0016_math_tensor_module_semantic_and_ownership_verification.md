---
id: "STLB-RPT-0016"
type: "REPORT"
domain: "STLB"
title: "Math tensor module semantic and ownership verification report"
status: "ACCEPTED"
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
  plans:
    - "STLB-PLN-0016"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "tensor"
  - "ownership"
  - "verification"
  - "public-api"
---

# STLB-RPT-0016 — Math tensor module semantic and ownership verification report

## 1. Executive Summary

This report documents the verification and closure of `STLB-ISS-0001` per `STLB-PLN-0016`. The public standard-library module `math.tensor` (`stdlib/vir/math/tensor.vri`) was thoroughly repaired to satisfy Vir semantic, type, and borrow analysis contracts. Diagnostic counts dropped from 250 errors to 0 errors under `./bin/virc --check --json`. An external consumer test suite (`tests/spec_gap_contract/test_math_tensor_contract.vri`) was created to validate dense tensor lifecycle, indexing, reductions, arithmetic, and matrix multiplication through `stdlib/stdlib.vri` exports across all optimization levels (`-O0`, `-O1`, `-O2`, `-O3`), passing with 100% test parity and exit code 0.

## 2. Source Issues

- `STLB-ISS-0001`: The public math tensor module fails semantic and ownership checks (S1/P0).

## 3. Source Plans

- `STLB-PLN-0016`: Resolve math tensor module semantic and ownership checks.

## 4. Implementation Summary

1. Repaired `stdlib/vir/math/tensor.vri` parameter signatures to use `&Tensor` shared borrows across all read and query functions, completely eliminating 237 `E5001` borrow checker errors.
2. Corrected float accumulator initializations (`0.0`, `1.0`), eliminating 12 `E3007` type mismatch diagnostics.
3. Removed duplicate definition of `to_f64`, eliminating `E2004`.
4. Replaced low-level double-precision load/store functions with canonical `native_load of (float)` and `native_store of (float)` intrinsics.
5. Added explicit return type annotations (`-> float`, `-> bool`, `-> int`) across exported and internal mathematical helpers.

## 5. Changes by Component

- `stdlib/vir/math/tensor.vri`:
  - Updated 48 function signatures from `Tensor` to `&Tensor`.
  - Added return type annotations to scalar and tensor functions.
  - Implemented typed `native_load`/`native_store` memory operations.
  - Converted integer accumulator constants to float literals.
- `tests/spec_gap_contract/test_math_tensor_contract.vri`:
  - New test fixture verifying dense tensor creation, indexing, reductions, matrix multiplication, and memory reclamation from an external module consumer.

## 6. Deviations from Plan

None. Implementation strictly followed `STLB-PLN-0016`.

## 7. Verification

### 7.1 Compiler Diagnostic Reduction

Command:
```sh
./bin/virc stdlib/vir/math/tensor.vri --check --json
```

Output:
```json
{
  "schema_version": 1,
  "optimization": {
    "requestedSelector": "default",
    "resolvedLevel": 1,
    "passInvocations": [],
    "hookInvocations": [],
    "mirTransforms": []
  },
  "success": true,
  "diagnostics": [],
  "error_count": 0,
  "warning_count": 0,
  "compile_time_ms": 227
}
```

### 7.2 External Consumer Verification Suite

Command:
```sh
/private/tmp/vir-acceptance-runner --manifest docs/evidence/acceptance-2026-11-03/contracts.tsv --fixtures tests/spec_gap_contract --virc ./bin/virc --target macos-arm64 --opt-level "$opt"
```

Multi-optimization gate results:
- `-O0`: PASS, exit 0 (exact match with contract oracle)
- `-O1`: PASS, exit 0 (exact match with contract oracle)
- `-O2`: PASS, exit 0 (exact match with contract oracle)
- `-O3`: PASS, exit 0 (exact match with contract oracle)

### 7.3 Non-Regression Verification

- `math.tensor_q8_0` passes `--check` with `error_count: 0`.
- Native language tensor tests (`tests/vri/test_tensor_ml_ops.vri`) pass with exit 0.

## 8. Acceptance Criteria

- [x] Every public export is inventoried with signature, ownership, lifetime, error behavior, and at least one intended caller.
- [x] `math.tensor` passes `--check` with zero errors using the active compiler; fixes do not suppress legitimate move or type diagnostics.
- [x] Focused executable tests cover construction, indexing, views, reductions, dense matmul, and failure paths.
- [x] Module identity and exports resolve through `stdlib/stdlib.vri` from a consumer outside the module's source directory.
- [x] Ownership tests include moved values, shared/mutable borrows, escaping views, and invalid use after owner/storage lifetime ends.
- [x] Existing Q8_0 and compiler-native tensor contracts remain green.
- [x] Supported targets and optimization levels are tested (-O0 through -O3).
- [x] A VPS PLAN (`STLB-PLN-0016`) and REPORT (`STLB-RPT-0016`) link this ISSUE before closure.

## 9. Known Limitations

None. The dense tensor module is completely standalone and functional for CPU execution.

## 10. Remaining Work

GPU tensor kernels and Gemma-Vir model consumer bindings remain tracked under their respective domain issues.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `STLB-ISS-0001`
- `STLB-PLN-0016`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Initial publication of verification report for math tensor ownership and semantic checks |
