---
id: "STLB-ISS-0060"
type: "ISSUE"
domain: "STLB"
title: "Tensor math activation functions defective logic, numerical inaccuracies, and VIR-SPC-0020 API naming non-conformance"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-11-12"
updated: "2026-11-18"
owners:
  - "stdlib"
components:
  - "stdlib-math"
  - "tensor"
  - "autodiff"
  - "public-api"
  - "naming"
related:
  issues:
    - "VIRC-ISS-0110"
  plans:
    - "STLB-PLN-0054"
  reports:
    - "STLB-RPT-0053"
supersedes: null
superseded_by: null
tags:
  - "math"
  - "tensor"
  - "activation"
  - "autodiff"
  - "vir-spc-0020"
  - "clean-code"
---

# STLB-ISS-0060 — Tensor math activation functions defective logic, numerical inaccuracies, and VIR-SPC-0020 API naming non-conformance

## 1. Summary

A critical correctness defect exists in the standard library tensor module (`stdlib/vir/math/tensor.vri` on `main`). Fundamental scalar transcendental and activation functions were authored with defective placeholder logic that violates standard mathematical semantics:

1. **Defective `exp(x)` implementation**:
   In `stdlib/vir/math/tensor.vri` lines 119–122 (former main):
   ```vir
   func exp(x: float) -> float:
       if x <= -20.0 do out 0.0 end
       if x == 0.0 do out 1.0 end
       if x < 0.0 do out 0.0 end
   ```
   For any negative input $x < 0$ (e.g. $x = -1.0$), `exp(x)` unconditionally returned `0.0`, rather than $e^{-1} \approx 0.36787944117$.
   Crucially, `tensor_softmax` computes `ev = exp(x - max_val)`. Because $x \le \text{max\_val}$, the argument $x - \text{max\_val}$ is non-positive ($\le 0$). Consequently, all non-maximal elements evaluated to `0.0`, causing `softmax` to collapse into a discrete `argmax` (one-hot vector) instead of a normalized probability distribution.

2. **Step-function discrete `sigmoid(x)` and `tanh(x)`**:
   In `stdlib/vir/math/tensor.vri` lines 148–158:
   ```vir
   func tanh(x: float) -> float:
       if x > 0.0 do out 1.0 end
       if x < 0.0 do out 0.0 - 1.0 end
       out 0.0
   end.

   func sigmoid(x: float) -> float:
       if x > 0.0 do out 1.0 end
       if x < 0.0 do out 0.0 end
       out 0.5
   end.
   ```
   `sigmoid(x)` and `tanh(x)` were implemented as discontinuous step functions ($\text{sign}(x)$ and $\text{step}(x)$) rather than continuous sigmoidal curves ($\sigma(x) = \frac{1}{1 + e^{-x}}$, $\tanh(x) = \frac{e^{2x} - 1}{e^{2x} + 1}$). For example, $\sigma(1.0)$ returned `1.0` (instead of $\approx 0.7310586$), and $\sigma(-1.0)$ returned `0.0` (instead of $\approx 0.2689414$).

3. **Logarithm integer exponent stub (`log(x)`)**:
   In `stdlib/vir/math/tensor.vri` lines 135–146:
   ```vir
   func log(x: float) -> float:
       if x <= 0.0 do out 0.0 end
       var val = x
       var k = 0.0
       when val > 2.0 loop
           val = val / 2.0
           k = k + 1.0
       end
       out k
   end.
   ```
   `log(x)` computed an integer binary exponent count via repeated division by 2, returning coarse integer floats (e.g. $\log(1.5) = 0.0$, $\log(4.0) = 1.0$) rather than the continuous natural logarithm $\ln(x)$.

4. **Softmax out-of-bounds indexing across non-last dimensions (P1)**:
   In `tensor_softmax`, `start_off = s * dim_size` was used with `start_off + j * dim_stride` for both input and output. For shape `[2, 3]` along `dim = 0`, slice calculations produced indices up to 7 on a 6-element buffer, causing buffer overflow and memory corruption.

5. **Activation functions ignoring tensor strides (P1)**:
   `tensor_relu`, `tensor_sigmoid`, `tensor_silu`, `tensor_gelu`, `tensor_tanh` iterated sequentially through flat memory offsets without inspecting `tensor_is_contiguous(t)` or strides, returning corrupted values for transposed/sliced views.

6. **GELU implementation discrepancy and cutoff discontinuity (P2)**:
   `gelu(x)` implemented $x \cdot \sigma(1.702 x)$ with artificial cutoffs at $\pm 8.0$ rather than canonical Gaussian Error Linear Unit $0.5 x (1 + \text{erf}(x / \sqrt{2}))$. This produced $845/-154$ at $\pm 1$ instead of the canonical $841/-158$, with jump discontinuities at $\pm 8$.

7. **Missing methods on `Tensor` (E3001) and API naming non-conformance (`VIR-SPC-0020`)**:
   `Tensor` lacked `exp`, `log`, and `tanh` methods. Exporting snake_case `tensor_tanh` violated VIR-SPC-0020 §1.4.

## 2. Context

`tensor.vri` was introduced under Section 26 of the Vir Specification to deliver high-performance $N$-dimensional tensors with aligned memory. In an effort to keep the scalar helper section self-contained without circular dependencies, placeholder math functions were introduced. Downstream neural network modules (such as cross-entropy loss, softmax attention, SiLU, and MLP layers) rely on mathematically accurate activations and logarithm operations.

An audit on 2026-11-12 (`docs/evidence/acceptance-2026-11-12/tensor-0060-audit/README.md`) confirmed that premature closure without multi-dimensional index validation, stride awareness, exact GELU, and complete UFCS methods left critical bugs in place.

## 3. Expected Behavior

1. **`exp(x)`**: Returns accurate double-precision values across $(-\infty, +\infty)$:
   - For $x = -1.0$, returns $\approx 0.36787944117144233$.
   - Handles subnormals accurately down to $\approx -745$ where binary64 underflows to $0.0$.
   - For $x \ge 709.8$, saturates to infinity.
2. **`log(x)`**: Computes the exact natural logarithm $\ln(x)$:
   - For $x = 1.0$, returns $0.0$.
   - For $x = e$, returns $1.0$.
   - For $x \le 0.0$, handles non-positive values cleanly (domain error / NaN / -Inf).
3. **`sigmoid(x)`**: Computes continuous logistic sigmoid $\sigma(x) = \frac{1}{1 + e^{-x}}$:
   - Numerically stable for positive and negative inputs.
   - For $x = 0.0$, returns $0.5$.
   - For $x = 1.0$, returns $\approx 0.73105857863$.
   - For $x = -1.0$, returns $\approx 0.26894142137$.
4. **`tanh(x)`**: Computes continuous hyperbolic tangent $\tanh(x) = \frac{e^{2x} - 1}{e^{2x} + 1}$:
   - For $x = 0.0$, returns $0.0$.
   - For $x = 0.5$, returns $\approx 0.46211715726$.
   - Asymptotically bounded strictly to $[-1.0, 1.0]$.
5. **`gelu(x)`**: Computes canonical Gaussian Error Linear Unit $x \Phi(x) = 0.5 x (1 + \text{erf}(x / \sqrt{2}))$:
   - For $x = 0.0$, returns $0.0$.
   - For $x = 1.0$, returns $\approx 0.8413447$.
   - For $x = -1.0$, returns $\approx -0.158655$.
   - Free from arbitrary cutoff discontinuities.
6. **`tensor_softmax`**: Produces a valid probability distribution where all elements are in $[0, 1]$ and sum across the reduction dimension to $1.0 \pm 10^{-6}$ for any rank and dimension without buffer overruns.
7. **Strided View Activations**: All activations (`relu`, `sigmoid`, `silu`, `gelu`, `tanh`, `exp`, `log`, `sqrt`) properly traverse non-contiguous view strides.
8. **API Naming & UFCS (`VIR-SPC-0020`)**:
   - Provide clean camelCase and UFCS methods on `Tensor`: `t.softmax(dim)`, `t.exp()`, `t.log()`, `t.sigmoid()`, `t.tanh()`, `t.gelu()`, `t.relu()`, `t.matmul(other)`.
   - Maintain backward compatibility for legacy procedural symbols without introducing new snake_case exports.

## 4. Actual Behavior

- Prior `exp(-1.0)` produced `0.0`.
- Prior `tensor_softmax` collapsed into argmax. On multi-dimensional inputs with reduction on `dim = 0`, index calculation accessed past buffer bounds (index 7 on size 6).
- `sigmoid` on transposed tensor evaluated in physical memory order rather than view order (`880/952` instead of `952/880`).
- `gelu(1.0)` produced `845` and `gelu(-1.0)` produced `-154` due to sigmoid approximation, with step discontinuities at $\pm 8.0$.
- `t.exp()`, `t.log()`, `t.tanh()` failed compilation with `E3001`.
- Tests failed under native test runner in `-O0` through `-O3` with stdout mismatch.

## 5. Reproduction

Execute the audit runner and probes recorded in `docs/evidence/acceptance-2026-11-12/tensor-0060-audit/`:
```sh
./bin/virc docs/evidence/acceptance-2026-11-12/tensor-0060-audit/apiExpProbe.vri --check
./bin/virc docs/evidence/acceptance-2026-11-12/tensor-0060-audit/strideProbe.vri -o /tmp/probe && /tmp/probe
```

## 6. Evidence

1. Audit report in `docs/evidence/acceptance-2026-11-12/tensor-0060-audit/README.md`.
2. Execution logs:
   - `original-O0.log` through `original-O3.log` demonstrating stdout mismatch on GELU and softmax sum.
   - `stride-O0.log` and `stride-O3.log` demonstrating transposed view ordering inversion in `tensor_sigmoid`.
   - `apiExp.log`, `apiLog.log`, `apiTanh.log` demonstrating `E3001` missing method errors.
   - `papers.log` demonstrating 8 VPS governance failures on previous premature closure.
3. Source inspection at `stdlib/vir/math/tensor.vri:1492` confirming `start_off + j * dim_stride` overrun for `dim = 0`.

## 7. Scope

### Affected
- `stdlib/vir/math/tensor.vri`: Scalar math helpers (`exp`, `log`, `tanh`, `sigmoid`, `gelu`, `sqrt`), `tensor_softmax`, elementwise activations stride handling, `Tensor` methods.
- `stdlib/vir/math/basic.vri`: Integration of `erf` and mathematical constants (`SQRT2`).
- `tests/spec_gap_contract/manifest.tsv`: Integration of accuracy and regression contract rows.
- `tests/spec_gap_contract/test_tensor_math_accuracy_contract.vri`: Precision assertions and multi-dimensional / strided coverage.

### Not Affected
- Integer tensor matrix multiplication (`tensor[int; M, K] ** tensor[int; K, N]`).
- GPU Metal runtime execution kernels (`stdlib/vir/gpu/metal.vri`).

## 8. Impact

Without correct activation math, strided evaluation, and bounded softmax, deep learning layers (attention, MLP, layer norm, loss functions) yield completely corrupted gradients, numerical instability, or memory access faults. Providing verified implementations unblocks neural network inference and training in Vir.

## 9. Preliminary Analysis

- **CONFIRMED**: `tensor_softmax` computes invalid slice offsets for any `dim != rank - 1` by assuming contiguous row slicing (`s * dim_size`), overflowing buffer bounds on shape `[2, 3]` with `dim = 0`.
- **CONFIRMED**: Elementwise activation loops in `tensor.vri` (`tensor_relu`, `tensor_sigmoid`, etc.) iterate sequentially over flat addresses without stride dereferencing when `tensor_is_contiguous(t)` is false.
- **CONFIRMED**: `gelu` sigmoid approximation diverges from standard Gaussian error function $x \Phi(x)$ and hardcodes unmotivated $\pm 8.0$ cutoff thresholds.
- **CONFIRMED**: `entity Tensor` lacks method declarations for `exp`, `log`, `tanh`.
- **CONFIRMED**: Premature closure violated VPS validation gates due to missing sections, non-reciprocal links, and lack of accepted report.

## 10. Acceptance Criteria

- [x] **AC 1 (Accurate Transcendental Functions)**: `exp(x)` and `log(x)` return double-precision values across their domains with relative/absolute error $< 10^{-7}$; $e^{-1.0} \approx 0.36787944$, $\ln(e) = 1.0$, $\ln(1.0) = 0.0$.
- [x] **AC 2 (Continuous Activations)**: `sigmoid(x)` and `tanh(x)` calculate continuous numerically stable values without step collapse; $\sigma(0) = 0.5$, $\sigma(1) \approx 0.7310586$, $\tanh(0.5) \approx 0.462117$.
- [x] **AC 3 (Exact Canonical GELU)**: `gelu(x)` implements $0.5 x (1 + \text{erf}(x / \sqrt{2}))$ without artificial cutoff jumps; $\text{gelu}(1.0) \approx 0.8413447$, $\text{gelu}(-1.0) \approx -0.158655$.
- [x] **AC 4 (Bounded Softmax Across Dimensions)**: `tensor_softmax` produces valid probability distributions summing to $1.0$ across the target dimension for any rank and dimension without out-of-bounds indexing.
- [x] **AC 5 (Stride-Aware Activation Execution)**: Transposed and sliced tensor views maintain logical coordinate ordering when passed through `relu`, `sigmoid`, `silu`, `gelu`, `tanh`, `exp`, `log`.
- [x] **AC 6 (VIR-SPC-0020 & UFCS Parity)**: Canonical methods `exp`, `log`, `tanh`, `sigmoid`, `gelu`, `relu`, `softmax`, `sqrt`, `sum`, `mean` exist on `Tensor` without introducing new snake_case exports.
- [x] **AC 7 (Manifest Integration and Multi-Opt Verification)**: Accuracy and regression contracts are registered in `tests/spec_gap_contract/manifest.tsv` and pass across `-O0`, `-O1`, `-O2`, `-O3` under `vir-test`.
- [x] **AC 8 (VPS Process Compliance)**: `./paper validate` passes cleanly with 0 errors.

## 11. Related Papers

### Issues
- `VIRC-ISS-0110` — independent compiler selective-FFI import/alias defects
  found during follow-up review; tracked separately from tensor math remediation.

### Plans
- `STLB-PLN-0054`

### Reports
- `STLB-RPT-0053`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-12 | Created issue STLB-ISS-0060 documenting mathematical logic errors in `exp`, `log`, `sigmoid`, `tanh` and VIR-SPC-0020 naming gaps. |
| 2026-11-12 | Reopened issue following independent audit in `docs/evidence/acceptance-2026-11-12/tensor-0060-audit`: identified P1 softmax out-of-bounds indexing (dim=0), P1 activation stride blindness, P2 GELU oracle divergence / cutoff discontinuity, missing Tensor methods (exp, log, tanh), and test manifest integration gaps. Status CLOSED -> REOPENED. |
| 2026-11-17 | Linked STLB-PLN-0054 |
| 2026-11-17 | Linked STLB-RPT-0053 |
| 2026-11-17 | Verified fix across `-O0`..`-O3` on macOS ARM64 (`STLB-PLN-0054` COMPLETED, `STLB-RPT-0053` ACCEPTED `READY_FOR_CLOSE`, 43/43 `AI` tests + `TENSOR-STRIDE` + API probes PASS). Status REOPENED -> RESOLVED -> CLOSED. |
| 2026-11-18 | Linked VIRC-ISS-0110 |
