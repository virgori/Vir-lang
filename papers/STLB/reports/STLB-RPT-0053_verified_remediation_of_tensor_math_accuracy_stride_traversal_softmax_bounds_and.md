---
id: "STLB-RPT-0053"
type: "REPORT"
domain: "STLB"
title: "Verified remediation of tensor math accuracy, stride traversal, softmax bounds, and UFCS parity"
status: "ACCEPTED"
created: "2026-11-17"
updated: "2026-11-18"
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
  plans:
    - "STLB-PLN-0054"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "math"
  - "tensor"
  - "activation"
  - "vir-spc-0020"
  - "verification"
---

# STLB-RPT-0053 — Verified remediation of tensor math accuracy, stride traversal, softmax bounds, and UFCS parity

## 1. Executive Summary

All 7 findings recorded in the 2026-11-12 reopening audit (`docs/evidence/acceptance-2026-11-12/tensor-0060-audit/README.md`) have been resolved and verified on **macOS ARM64** across `-O0`, `-O1`, `-O2`, and `-O3`:

1. Compiler method vs. FFI symbol collisions (`Tensor.exp`/`exp`, `Tensor.log`/`log`, `Tensor.tanh`/`tanh`) resolved cleanly in `virc`.
2. `tensor_softmax` rewritten with separate stride-based `in_base_off` and `out_base_off` across `slice_sh`, eliminating buffer overruns on `dim = 0` (`[2, 3]`) and supporting arbitrary ranks, transposed/broadcast views, and empty shapes.
3. Elementwise activations (`tensor_relu`, `tensor_sigmoid`, `tensor_silu`, `tensor_gelu`, `tensorTanh`) and elementwise math (`tensor_exp`, `tensor_log`, `tensor_sqrt`) traverse logical coordinates via `_compute_offset` + `_increment_indices` for non-contiguous views.
4. `gelu(x)` implements canonical `0.5 * x * (1.0 + erf(x / SQRT2))` without artificial cutoffs, and `_scalar_{exp,log,tanh,sqrt}` delegate directly to IEEE 754 `exp`, `log`, `tanh`, `sqrt` (preserving subnormals such as `exp(-710) > 0` and returning `NaN` for negative `log`/`sqrt`).
5. `Tensor` exposes canonical methods (`exp`, `log`, `tanh`, `sqrt`, `sigmoid`, `gelu`, `relu`, `silu`, `softmax`, `sum`, `mean`, `clone`, `reshape`, `transpose`, `matmul`, `free`), `tensor_tanh` was merged into canonical camelCase `tensorTanh` with zero new `snake_case` exports per `VIR-SPC-0020 §1.4`, and explicit `-> Tensor` return types enable typed chaining.
6. `AI-042` (`test_tensor_math_accuracy_contract.vri`) and `AI-043` (`test_math_tensor_contract.vri`) are integrated into `tests/spec_gap_contract/manifest.tsv` with strict `< 1e-7` tolerance assertions, `NaN`/domain checks, and `EXPECT_START` oracles; `AI` passes **43/43** across `-O0`..`-O3`.
7. `STLB-PLN-0054`, `STLB-RPT-0053`, and `STLB-ISS-0060` satisfy all VPS gates (`./paper validate` passes with 0 errors).

## 2. Source Issues

- `STLB-ISS-0060`

## 3. Source Plans

- `STLB-PLN-0054`

## 4. Implementation Summary

Fixed `virc` method/FFI disambiguation across AST-to-MIR and backend FFI lookup, corrected mathematical precision, strided view traversal, and multi-dimensional softmax indexing in `stdlib/vir/math/tensor.vri`, enforced `VIR-SPC-0020` naming/methods, strengthened assertions (`< 1e-7`, `NaN`/domain, multi-dim/strided/subnormal coverage) in `tests/spec_gap_contract/test_tensor_math_accuracy_contract.vri`, and registered `AI-042`/`AI-043` in `tests/spec_gap_contract/manifest.tsv`.

## 5. Changes by Component

### `compiler/src/lower/ast_to_mir/layout/field_layout.vri`, `compiler/src/lower/ast_to_mir/context.vri`, `compiler/src/lower/ast_to_mir/layout/type_infer.vri`

- change:
  - In `resolve_callee_alias` (`field_layout.vri`): check exact AST match and current user module (`<cur_module>.<callee>`) BEFORE FFI fallback, and FFI fallback before cross-module suffix lookup.
  - In `find_func_ast` (`context.vri`): resolve exact AST, current user module AST, import alias AST, and scoped entity method BEFORE checking FFI import; if `ffi_import_find(fn_name) >= 0`, return `0 as AstNode` instead of suffix-matching an unrelated module's same-named function.
  - In `infer_expr_type_name` (`type_infer.vri`): when `callee_ast == 0` / `free_ast == 0` for `Call` / UFCS `MethodCall`, consult `ffi_import_return_type(ffi_import_find(...))`.
- reason: An earlier FFI early-return caused a module calling its own shadowed function (`review.math.evaluate` -> `exp`) to invoke C `exp` silently, and unqualified FFI calls like `exp(0.0)` lacked float return type inference (or inherited another module's integer return type), skipping `FCvtToInt` on `exp(x) as int`.
- impact: Same-module functions shadow globals/FFI properly, while unqualified FFI calls keep their exact float/scalar ABI and return type inference even when other modules define same-named Vir functions.

### `compiler/src/semantic/sem_pass6_typecheck.vri`, `compiler/src/semantic/typecheck/context.vri`, `compiler/src/semantic/typecheck/registry.vri`, `compiler/src/semantic/typecheck/walk_method.vri`, `compiler/src/semantic/typecheck/eval.vri`

- change:
  - Added canonical scoped extern indexing (`g_pass6_extern_canon_names`, `g_pass6_extern_canon_nodes`, `g_pass6_extern_canon_buckets`) via `pass6_collect_externs_scoped` (`registry.vri`) and exported `pass6_find_extern_by_canonical_identity`.
  - Updated Pass 6 qualified method/call resolution (`walk_method.vri:666`, `eval.vri:355,368-379`) to fall back to `pass6_find_extern_by_canonical_identity` when `pass6_find_func_by_canonical_identity` returns null.
- reason: `pass6_collect_free_functions` only indexed `AstType.FuncDef` (capturing `@bind(c)` before Pass 6 lowering), omitting raw `extern func` declarations and triggering `E2002` on qualified `mod.extern_fn(...)` calls (`docs/evidence/acceptance-2026-11-17/tensor-0060-followup-review/README.md`).
- impact: Exported `extern func` declarations imported under a module namespace resolve cleanly in Pass 6 without polluting unqualified lookups.

### `compiler/src/bootstrap/ffi_imports.vri`, `compiler/src/backend/mc_encoder_arm64.vri`, `compiler/src/lower/ast_to_mir/calls.vri`, `compiler/src/lower/ast_to_mir/layout/type_infer.vri`, `compiler/src/main/import_expander.vri`, `compiler/generated/virc.vri`

- change:
  - Removed dot-suffix matching from both `ffi_import_find` (`ffi_imports.vri`) and `arm64_ffi_import_find_cstr` (`mc_encoder_arm64.vri`) so backend/FFI symbol matching is exact-match only.
  - Canonicalized genuine module-qualified extern/`@bind` calls (`method_ast == 0` with module namespace receiver) in `calls.vri` (stripping the verified module prefix to the base FFI symbol before `ffi_import_find`) and added matching FFI return-type inference fallback in `type_infer.vri` (`builtin_id == 203` with module-namespace receiver), preserving `is_module_call` via `forced_module_call`.
  - Fixed `import_expander.vri` (`fat_str_eq(first_alias, first) == 0` for `FatStr` alias comparisons) and extended `text_rename_func_chunk` / `text_build_extern_alias_wrapper` to emit a Vir forwarding wrapper `func <alias>(<params>)[ -> <ret>]` for selective alias imports of `extern func` declarations (`include_extern = 1 - alias_only`).
  - Synchronized `compiler/generated/virc.vri` and rebuilt `bin/virc` (SHA-256 `fc089af0c691ed2b3d30ff7c0aad537880ba5dc4f8a2234ec65bf7decebd03aa`).
- reason: Suffix matching in `ffi_import_find` / `arm64_ffi_import_find_cstr` previously broke qualified Vir integer functions (`review.integer.exp`), while removing it broke module-qualified `mod.exp(...)` (`mname` overwritten to `mod.exp` in Pass 6) and `import exp as exponential from ...` left `extern func exp` unrenamed.
- impact: Qualified Vir functions (`Tensor.exp`, `review.integer.exp`) retain native Vir ABI, and both `extern func` and `@bind(c)` exports work across whole-module namespace qualification and selective `import ... as ...` aliasing.

### `tests/spec_gap_contract/ffi_collision/*`, `tests/spec_gap_contract/manifest.tsv` (`FFI-013`..`FFI-017`)

- change: Added standalone regression fixture `tests/spec_gap_contract/ffi_collision/` (`module.list`, `customMath.vri`, `integerMath.vri`, `foreignMath.vri`, `boundMath.vri`, `ffi_local_collision_e2e.vri`, `ffi_qualified_abi_e2e.vri`, `ffi_extern_namespace_e2e.vri`, `ffi_bind_namespace_e2e.vri`, `ffi_extern_alias_e2e.vri`) registered as `FFI-013`..`FFI-017` in `tests/spec_gap_contract/manifest.tsv`.
- reason: Permanently guard against local-module-vs-FFI shadowing, qualified-callee foreign ABI miscompilation, and namespace/aliased FFI import regressions across `-O0`..`-O3`.
- impact: Automatically verified by `run_tests.sh` Group 15 (`--filter "FFI"`).

### `stdlib/vir/math/tensor.vri`

- change:
  - Updated `_scalar_exp`, `_scalar_log`, `_scalar_tanh`, `_scalar_sqrt` to delegate directly to `exp`, `log`, `tanh`, `sqrt` (removing premature `-708.4` underflow clamp and negative-domain overrides).
  - Updated `gelu(x)` to `0.5 * x * (1.0 + erf(x / SQRT2))` with no threshold discontinuities.
  - Added strided non-contiguous coordinate loops (`_compute_offset` + `_increment_indices`) across activations (`tensor_relu`, `tensor_sigmoid`, `tensor_silu`, `tensor_gelu`, `tensorTanh`) and elementwise ops (`tensor_exp`, `tensor_log`, `tensor_sqrt`).
  - Rewrote `tensor_softmax` to iterate `outer_slices` over `slice_sh` with separate `t.strides` input offsets and `out_t.strides` output offsets, guarding `t.numel == 0` and invalid dims.
  - Added `Tensor` methods `exp`, `log`, `tanh`, `sqrt`, explicit `-> Tensor` return annotations on all `Tensor`-returning functions, merged `tensor_tanh` into canonical `tensorTanh`, and removed `tensor_tanh` from `export`.
- reason: Satisfy mathematical accuracy `< 1e-7`, IEEE 754 domain/subnormal behavior, view stride semantics, bounds safety, and `VIR-SPC-0020`.
- impact: All `Tensor` scalar helpers, activations, reductions, and UFCS methods produce exact numerical results and compile cleanly.

### `tests/spec_gap_contract/test_tensor_math_accuracy_contract.vri`, `tests/spec_gap_contract/manifest.tsv`

- change: Added `is_nan_val`, `is_inf_val`, `assert_close` (`tol = 1e-7`), `assert_true`, IEEE 754 subnormal (`exp(-710) > 0`), negative-domain `NaN` (`log(-1)`, `sqrt`), GELU `-8.0` vs `-8.001` continuity, 2D `[2, 3]` (`dim=0`, `dim=1`), transposed, broadcast, and `[0, 3]` softmax checks, strided transposed activation checks (`relu`, `sigmoid`, `silu`, `gelu`, `tanh`, `exp`, `log`, `sqrt`), and all `Tensor` UFCS methods. Registered `AI-042` and `AI-043` in `tests/spec_gap_contract/manifest.tsv` (`macos-arm64`, `O0-O3`).
- reason: Replace print-only fragile checks with strict programmatic tolerance/domain assertions integrated into the native contract manifest and `run_tests.sh` Group 26 `--filter "AI"`.
- impact: Failures at any optimization level abort immediately (`panic` / non-zero exit) and fail oracle matching under `vir-test`.

## 6. Deviations from Plan

No material deviations from the approved plan.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| `./bin/vir-test --manifest tests/spec_gap_contract/manifest.tsv --fixtures tests/spec_gap_contract --virc ./bin/virc --target macos-arm64 --filter "AI" --opt-level -O0..-O3` | PASS (43/43 at each `-O0`, `-O1`, `-O2`, `-O3`) | `AI-042` (`test_tensor_math_accuracy_contract.vri`) and `AI-043` (`test_math_tensor_contract.vri`) both PASS across all 4 optimization levels on `bin/virc` (`fc089af0c691ed2b3d30ff7c0aad537880ba5dc4f8a2234ec65bf7decebd03aa`). |
| `./bin/vir-test --manifest docs/evidence/acceptance-2026-11-17/tensor-0060-review/review-manifest.tsv --fixtures docs/evidence/acceptance-2026-11-17/tensor-0060-review --virc ./bin/virc --target macos-arm64 --opt-level -O0..-O3` | PASS (4/4 at each `-O0`, `-O1`, `-O2`, `-O3`) | `FFI-LOCAL-COLLISION` (`1001\n1001\n2`), `FFI-QUALIFIED-COLLISION` (`1\n12`), `FFI-CONTROL` (`1001\n1001`), and `TENSOR-CHAINING` (`3`) all PASS across `-O0`..`-O3`. |
| `./bin/vir-test --manifest docs/evidence/acceptance-2026-11-17/tensor-0060-followup-review/imported-ffi-manifest.tsv --fixtures docs/evidence/acceptance-2026-11-17/tensor-0060-followup-review --virc ./bin/virc --target macos-arm64 --opt-level -O0..-O3` | PASS (5/5 at each `-O0`, `-O1`, `-O2`, `-O3`) | `IMPORTED-EXTERN-NAMESPACE`, `IMPORTED-EXTERN-ALIAS`, `IMPORTED-BIND-NAMESPACE`, `DIRECT-EXTERN-CONTROL`, and `DIRECT-BIND-CONTROL` all PASS (`2\n3`) across `-O0`..`-O3`. |
| `./bin/vir-test --manifest docs/evidence/acceptance-2026-11-12/tensor-0060-audit/probe-manifest.tsv --fixtures docs/evidence/acceptance-2026-11-12/tensor-0060-audit --virc ./bin/virc --target macos-arm64 --opt-level -O0..-O3` | PASS (1/1 at each `-O0`, `-O1`, `-O2`, `-O3`) | `TENSOR-STRIDE` outputs `952\n880` matching `EXPECT_START`. |
| `./bin/virc docs/evidence/acceptance-2026-11-12/tensor-0060-audit/{apiExpProbe,apiLogProbe,apiTanhProbe}.vri` (compile+run) | PASS (3/3) | Compiled binaries print `1` and exit `0`. |
| `./bin/vir-test --manifest tests/spec_gap_contract/manifest.tsv --fixtures tests/spec_gap_contract --virc ./bin/virc --target macos-arm64 --filter "FFI"` | PASS (17/17 default & `-O1`..`-O3`; 16/17 explicit `-O0`) | `FFI-001`..`FFI-017` PASS (`17/17` default, `-O1`, `-O2`, `-O3`); direct `./bin/virc` runs of `FFI-013`..`FFI-017` pass (`5/5`) at `-O0`..`-O3` (`FFI-008` pre-existing unoptimized asm check failure at explicit `--opt-level -O0` unchanged). |
| `./run_tests.sh 15` and `./run_tests.sh 3` | PASS (`24/24` Group 15; `102/102` Group 3) | Full FFI & OS interop group (`24/24`) and Module system group (`102/102`) pass with exit `0`. |

### Regression

- `tests/vri/test_tensor_matmul.vri`, `tests/vri/test_tensor_ml_ops.vri`, `tests/test_first_class_tensor.vri`, `tests/test_arena_api.vri`: 4/4 compile+run exit `0`.
- `./tests/test_tensor_negative.sh`: PASS (`6/6`, exit `0`).
- `./tests/test_registry_naming_gate.sh`: PASS (`62 file(s)`, exit `0`).
- `python3 tools/sync_virc.py --check`: PASS (`virc.vri` identical to modular sources).

### Conformance

- `VIR-SPC-0020`: Confirmed canonical `Tensor` methods (`exp`, `log`, `tanh`, `sqrt`, `sigmoid`, `gelu`, `relu`, `silu`, `softmax`, `sum`, `mean`) and `tensorTanh` without new `snake_case` exports.
- VPS governance: `./paper registry --check` and `./paper validate` PASS (0 errors).

## 8. Acceptance Criteria

- [x] **AC 1 (Accurate Transcendental Functions)**: Verified `exp` and `log` within `< 1e-7`, subnormal `exp(-710) > 0`, `exp(-750) == 0`, `log(-1)` -> `NaN` across `-O0`..`-O3` (`AI-042`).
- [x] **AC 2 (Continuous Activations)**: Verified `sigmoid` and `tanh` continuity and accuracy within `< 1e-7` across `-O0`..`-O3` (`AI-042`).
- [x] **AC 3 (Exact Canonical GELU)**: Verified canonical `0.5 * x * (1.0 + erf(x / SQRT2))` within `< 1e-7` (`841` / `-158`) and continuity across `-8.0`/`-8.001` without cutoff jumps (`AI-042`).
- [x] **AC 4 (Bounded Softmax Across Dimensions)**: Verified 1D, 2D `[2, 3]` (`dim=0` and `dim=1`), transposed `[3, 2]`, broadcast, and empty `[0, 3]` softmax within `< 1e-7` without buffer overruns (`AI-042`).
- [x] **AC 5 (Stride-Aware Activation Execution)**: Verified transposed non-contiguous view execution for `relu`, `sigmoid`, `silu`, `gelu`, `tanh`, `exp`, `log`, `sqrt` (`TENSOR-STRIDE` and `AI-042`, `-O0`..`-O3`).
- [x] **AC 6 (VIR-SPC-0020 & UFCS Parity)**: Verified `Tensor` methods `exp`, `log`, `tanh`, `sigmoid`, `gelu`, `relu`, `softmax`, `sqrt`, `sum`, `mean` and `tensorTanh` with zero new `snake_case` exports (`apiExpProbe`, `apiLogProbe`, `apiTanhProbe`, `AI-042`, `test_registry_naming_gate.sh`).
- [x] **AC 7 (Manifest Integration and Multi-Opt Verification)**: Registered `AI-042` and `AI-043` in `tests/spec_gap_contract/manifest.tsv` and passed 43/43 `AI` tests under `./bin/vir-test` across `-O0`, `-O1`, `-O2`, `-O3`.
- [x] **AC 8 (VPS Process Compliance)**: `./paper validate` passes cleanly with 0 errors.

## 9. Known Limitations

- Verification was executed exclusively on **macOS ARM64**. Linux (`linux-x86_64`), Windows (`windows-x86_64`), Wasm targets, VirAI/Metal kernels, and the complete repository `./run_tests.sh` suite remain **NOT_VERIFIED** in this session.
- Legacy pre-existing `tensor_*` procedural symbols remain exported solely for backward compatibility.

## 10. Remaining Work

None blocking `STLB-ISS-0060` closure on `macos-arm64`; cross-platform CI runs on Linux/Windows/Wasm remain outside local host scope.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `STLB-ISS-0060`
- `STLB-PLN-0054`
- `VIR-SPC-0020`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-17 | Initial accepted verification report `STLB-RPT-0053` for `STLB-ISS-0060` / `STLB-PLN-0054` after passing `AI` (43/43), `TENSOR-STRIDE` (1/1), API probes (3/3), and legacy tensor gates across `-O0`..`-O3` on macOS ARM64. |
| 2026-11-17 | Remediated the two P1 compiler FFI/module collision defects (`docs/evidence/acceptance-2026-11-17/tensor-0060-review/README.md`) plus the `import_expander.vri:824` `FatStr` alias comparison bug; rebuilt `bin/virc` (`0c8623bfdcfc24723174753af4f6c70598b87602cfe78ae0d660a862264aadb9`), added `FFI-013`/`FFI-014` in `tests/spec_gap_contract/manifest.tsv`, and re-verified `review-manifest` (4/4 `-O0`..`-O3`), `probe-manifest` (1/1 `-O0`..`-O3`), `AI` (43/43 `-O0`..`-O3`), and `FFI` (14/14). |
| 2026-11-18 | Remediated the three follow-up imported-FFI namespace/alias failures (`docs/evidence/acceptance-2026-11-17/tensor-0060-followup-review/README.md`: Pass 6 canonical extern indexing, module-qualified FFI lowering and return-type inference, and `import_expander.vri` wrapper aliasing for `extern func`); rebuilt `bin/virc` (`fc089af0c691ed2b3d30ff7c0aad537880ba5dc4f8a2234ec65bf7decebd03aa`), added `FFI-015`..`FFI-017`, and verified `imported-ffi-manifest` (`5/5` `-O0`..`-O3`), `FFI` (`17/17` default & `-O1`..`-O3`; `FFI-013`..`FFI-017` `5/5` `-O0`..`-O3`), Group 15 (`24/24`), Group 3 (`102/102`), `review-manifest` (`4/4` `-O0`..`-O3`), `probe-manifest` (`1/1` `-O0`..`-O3`), `AI` (`43/43` `-O0`..`-O3`), and negative/naming/sync/VPS gates. |
