---
id: "STLB-PLN-0054"
type: "PLAN"
domain: "STLB"
title: "Remediate tensor math precision, stride traversal, softmax indexing, and VIR-SPC-0020 naming parity"
status: "COMPLETED"
created: "2026-11-17"
updated: "2026-11-17"
owners:
  - "stdlib"
components:
  - "stdlib-math"
  - "tensor"
  - "compiler-lowering"
  - "public-api"
related:
  issues:
    - "STLB-ISS-0060"
  plans: []
  reports:
    - "STLB-RPT-0053"
supersedes: null
superseded_by: null
tags:
  - "math"
  - "tensor"
  - "activation"
  - "vir-spc-0020"
---

# STLB-PLN-0054 — Remediate tensor math precision, stride traversal, softmax indexing, and VIR-SPC-0020 naming parity

## 1. Objective

Resolve all confirmed mathematical, memory-safety, compiler lowering, API naming, regression-manifest, and VPS governance defects identified when `STLB-ISS-0060` was reopened by the 2026-11-12 audit (`docs/evidence/acceptance-2026-11-12/tensor-0060-audit/README.md`).

## 2. Source Issues

- `STLB-ISS-0060`

## 3. Scope

### In Scope

- Fix compiler symbol collision between entity methods (`Tensor.exp`, `Tensor.log`, `Tensor.tanh`, `Tensor.sqrt`) and C `libm` FFI symbols (`exp`, `log`, `tanh`, `sqrt`) in `virc` (`resolve_callee_alias`, `find_func_ast`, `ffi_import_find`, `calls.vri`), and synchronize `compiler/generated/virc.vri` + `bin/virc`.
- Fix `stdlib/vir/math/tensor.vri`:
  - IEEE 754 `exp`, `log`, `tanh`, `sqrt`, `sigmoid`, and canonical `gelu(x) = 0.5 * x * (1 + erf(x / SQRT2))` without artificial thresholds or discontinuities;
  - stride-aware traversal across non-contiguous views in activations and elementwise ops;
  - generalized bounds-safe `tensor_softmax` across arbitrary rank, dim, transpose, broadcast, and empty tensors;
  - `Tensor` methods (`exp`, `log`, `tanh`, `sqrt`, etc.), explicit `-> Tensor` return annotations, and removal of any new `snake_case` export (`tensor_tanh` replaced by canonical `tensorTanh`) per `VIR-SPC-0020`.
- Integrate `test_tensor_math_accuracy_contract.vri` (`AI-042`) and `test_math_tensor_contract.vri` (`AI-043`) into `tests/spec_gap_contract/manifest.tsv` with `< 1e-7` tolerance assertions, `NaN`/domain checks, subnormal preservation, multi-dim/strided coverage, and `-O0`..`-O3` execution under `vir-test`.

### Out of Scope

- Non-macOS-ARM64 targets (`linux-x86_64`, `windows-x86_64`, `wasm`), VirAI / Metal kernels, and full repository suite execution.

## 4. Current Architecture

Previously:
- `virc` suffix matching in `resolve_callee_alias` / `find_func_ast` hijacked unqualified `exp(x)` calls onto `Tensor.exp`, while `ffi_import_find` suffix matching misclassified `Tensor.exp` as FFI `double exp(double)`.
- `tensor_softmax` computed `start_off = s * dim_size`, overrunning buffer bounds on `dim = 0`.
- Activation functions read linear buffer memory ignoring tensor strides, `gelu` used sigmoid approximation with `±8` cutoffs, and `tensor.vri` lacked `exp`/`log`/`tanh` methods on `Tensor` while exporting `tensor_tanh`.

## 5. Proposed Architecture

1. Isolate free-function/FFI resolution from entity-method resolution in `virc`: never match entity methods for unqualified calls, and never match uppercase-qualified entity methods (`Tensor.*`) or functions with defined ASTs (`eff_fn_ast != 0`) as FFI imports.
2. Compute slice offsets independently via `t.strides` and `out_t.strides` in `tensor_softmax`, and traverse logical indices with `_compute_offset` + `_increment_indices` for non-contiguous activations.
3. Delegate scalar math to IEEE 754 `libm` primitives via `math.basic` and `erf(x / SQRT2)` for canonical GELU.
4. Provide camelCase/single-word `Tensor` methods and `tensorTanh` without introducing new `snake_case` exports.

## 6. Design Decisions

### Decision 1 — Compiler Entity-Method vs FFI Disambiguation

**Decision:** Disambiguate both directions in `virc`: reject scoped entity methods during unqualified suffix lookup (`field_layout.vri`, `context.vri`), skip `ffi_import_find` when `eff_fn_ast != 0` (`calls.vri`), and reject uppercase entity-qualified names in `ffi_import_find` (`ffi_imports.vri`).

**Rationale:** Allows natural overloaded naming (`Tensor.exp()` alongside `exp(x)`) without ABI register corruption (`fmov d0, x23`) or FFI call hijacking.

**Alternatives considered:** Renaming internal math functions permanently. Rejected because user code calling `exp(x)` and `t.exp()` in the same file would remain broken.

**Trade-offs:** Assumes entity type names start with uppercase `'A'..'Z'` (enforced by Vir naming standards) for backend symbol inspection when AST is unavailable.

### Decision 2 — Strict Canonical GELU and IEEE 754 Domain Semantics

**Decision:** Use `0.5 * x * (1.0 + erf(x / SQRT2))` for `gelu`, and direct `libm` `exp`/`log`/`tanh`/`sqrt` delegation for `_scalar_*` without manual underflow/domain cutoffs (`-708.4` / `<= 0`).

**Rationale:** Matches exact mathematical oracle (`0.841344746...` / `-0.158655253...`), preserves IEEE 754 binary64 subnormals (`exp(-710) > 0`), and returns `NaN` for negative `log`/`sqrt`.

**Alternatives considered:** Keeping `0.5 * x * (1 + tanh(...))` approximation or clamping underflow at `-708.4`. Rejected per audit Findings 3 and 7.

**Trade-offs:** Relies on platform `libm` (`libSystem.B.dylib` on macOS ARM64) for transcendental elementary accuracy.

## 7. Implementation Plan

### Phase 1 — Compiler Method/FFI Disambiguation

- files/modules: `compiler/src/lower/ast_to_mir/layout/field_layout.vri`, `compiler/src/lower/ast_to_mir/context.vri`, `compiler/src/lower/ast_to_mir/calls.vri`, `compiler/src/bootstrap/ffi_imports.vri`, `compiler/generated/virc.vri`
- changes: Prevent unqualified suffix matching onto entity methods and prevent entity-method matching onto FFI imports.
- dependencies: None.
- expected result: `t.exp()`, `t.log()`, `t.tanh()` and scalar `exp()`, `log()`, `tanh()` coexist in the same translation unit cleanly.

### Phase 2 — Math, Stride, Softmax, and API Parity

- files/modules: `stdlib/vir/math/tensor.vri`
- changes: Direct IEEE 754 delegation in `_scalar_*`, canonical `gelu`, strided activations, stride-separated `tensor_softmax`, `Tensor` methods, explicit `-> Tensor` return types, and removal of `tensor_tanh` export in favor of `tensorTanh`.
- dependencies: Phase 1 compiler fix.
- expected result: Exact precision `< 1e-7`, bounds safety on all dims/shapes/views, and `VIR-SPC-0020` compliance.

### Phase 3 — Manifest & Regression Contract Integration

- files/modules: `tests/spec_gap_contract/test_tensor_math_accuracy_contract.vri`, `tests/spec_gap_contract/manifest.tsv`
- changes: Add strict `< 1e-7` / `NaN` / non-finite / multi-dim / strided / UFCS assertions and register `AI-042` & `AI-043` in `manifest.tsv` for `-O0`..`-O3`.
- dependencies: Phases 1 and 2.
- expected result: All `AI` and audit probe tests pass `-O0`..`-O3` under `vir-test`.

## 8. Compatibility

- Preserves all pre-existing `tensor_*` C-style functions from HEAD for backward compatibility while offering canonical `Tensor` methods (`exp`, `log`, `tanh`, `sigmoid`, `gelu`, `relu`, `silu`, `sqrt`, `softmax`, `sum`, `mean`) and `tensorTanh`.
- Eliminates new `snake_case` export (`tensor_tanh`).

## 9. Migration

No migration required.

## 10. Validation Plan

- `vir-test --manifest tests/spec_gap_contract/manifest.tsv --fixtures tests/spec_gap_contract --virc ./bin/virc --target macos-arm64 --filter "AI" --opt-level -O0..-O3 --require-metadata`
- Audit `probe-manifest.tsv` (`TENSOR-STRIDE`) at `-O0`..`-O3`
- API probes `apiExpProbe.vri`, `apiLogProbe.vri`, `apiTanhProbe.vri` (`--check` and compile+run)
- Legacy tensor regression scripts (`test_tensor_negative.sh`, `test_registry_naming_gate.sh`, `tests/vri/test_tensor_*.vri`)
- `./paper registry --check` and `./paper validate`

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Non-macOS-ARM64 backends unchecked | Medium | Medium | Scope `AI-042`/`AI-043` manifest `targets` strictly to `macos-arm64` and record `NOT_VERIFIED` for other targets. |
| Self-hosted compiler ABI regression on FFI | Low | High | Verified `FFI` contract suite (`FFI-001`..`FFI-012`) alongside `AI` and `TENSOR-STRIDE`. |

## 12. Rollback Strategy

Revert changes in `stdlib/vir/math/tensor.vri`, `compiler/src/{bootstrap/ffi_imports.vri,lower/ast_to_mir/...}`, `compiler/generated/virc.vri`, and `tests/spec_gap_contract/{manifest.tsv,test_tensor_math_accuracy_contract.vri}`, rebuild `bin/virc`, and reopen `STLB-ISS-0060`.

## 13. Exit Criteria

- [x] implementation completed;
- [x] test suite passes (`macos-arm64`, `-O0`..`-O3`);
- [x] acceptance criteria satisfied (`AC 1`..`AC 8`);
- [x] report generated (`STLB-RPT-0053`);
- [x] linked issues moved to `CLOSED`.

## 14. Related Papers

- `STLB-ISS-0060`
- `STLB-RPT-0053`
- `VIR-SPC-0020`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-17 | Initial plan addressing all reopened findings of `STLB-ISS-0060`; moved through COMPLETED upon verified implementation and report `STLB-RPT-0053`. |
