---
id: "STLB-RPT-0054"
type: "REPORT"
domain: "STLB"
title: "Verification of AI stdlib module conformance VIR-SPC-0020 APIs and end-to-end training workflow"
status: "ACCEPTED"
created: "2026-11-20"
updated: "2026-11-20"
owners:
  - "stdlib"
components:
  - "ai.train"
  - "ai.infer"
  - "ai.quantize"
  - "math.grad"
  - "math.optim"
  - "math.tensor"
  - "tests"
related:
  issues:
    - "STLB-ISS-0064"
    - "STLB-ISS-0065"
    - "VIRC-ISS-0117"
  plans:
    - "STLB-PLN-0055"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "ai"
  - "stdlib"
  - "module-conformance"
  - "api-naming"
  - "training"
  - "autodiff"
---

# STLB-RPT-0054 — Verification of AI stdlib module conformance VIR-SPC-0020 APIs and end-to-end training workflow

## 1. Executive Summary

Both `STLB-ISS-0064` (S1/P1) and `STLB-ISS-0065` (S2/P2) have been resolved under `STLB-PLN-0055` and verified on `bin/virc 2026.2.38` (`SHA-256: cae529776d041a6ee2d4bc4950f25ae9033b8a2e00631509859ae65661141a35`, unchanged — zero compiler edits required for stdlib fixes):

- All five affected stdlib modules (`stdlib/vir/ai/infer.vri`, `stdlib/vir/ai/quantize.vri`, `stdlib/vir/ai/train.vri`, `stdlib/vir/math/grad.vri`, `stdlib/vir/math/optim.vri`) plus `stdlib/vir/math/tensor.vri` pass direct `./bin/virc <file> --check -q` with `0 errors, 0 warnings` and zero `E2115` redundant dependencies.
- All 71 exported symbols, public functions, constants, entity fields, and parameters across `ai.infer` (9), `ai.quantize` (10), `ai.train` (24), and `math.grad` (28) strictly conform to `VIR-SPC-0020` (`0` `snake_case` or `UPPER_SNAKE_CASE` public identifiers; zero invented compatibility aliases).
- `ai.train` now implements and documents a real, deterministic end-to-end training workflow (`forward -> MSE loss -> explicit math.grad.Tape backward -> gradient accumulation/reset -> clip -> LR schedule -> math.optim.Adam update`) with explicit phase ownership, `f64` layout/ownership contracts, analytic single-step gradient & Adam parameter oracle verification (`L=73.0`, `dL/dw=-38.0`, `dL/db=-16.0`, step-1 `w=0.1, b=0.1`), 400-step deterministic convergence (`loss = 73.0 -> 0.000103`, `w = 2.9905`, `b = 2.0221` for `y = 3x + 2`), and fail-closed invalid-input traps.
- Six permanent regressions (`AI-044`..`AI-049`) are registered in `tests/spec_gap_contract/manifest.tsv` and run automatically under `./run_tests.sh 26`:
  - `macos-arm64`: `./run_tests.sh 26` **292/292 PASS** (including `AI-001`..`AI-049` **49/49 PASS** at `-O0`, `-O1`, `-O2`, `-O3`, retaining all 43 native AI fixtures and all 11 Q8_0 fixtures).
  - `macos-arm64-libsystem`: `AI-044`..`AI-049` **12/12 PASS** (`-O0`, `-O3`).
  - `linux-arm64` (Debian 13 aarch64, no `LD_PRELOAD`): `AI-044`..`AI-049` **12/12 PASS** (`-O0`, `-O3`).
  - `linux-x86_64` (WSL2, no `LD_PRELOAD`): `AI-044`, `AI-048`, `AI-049` **6/6 PASS** (`-O0`, `-O3`); `AI-045`..`AI-047` surfaced a pre-existing x86_64 compiler bug in `LIR_RT_FREE` (clobbering `RDI = p - 16` before tail-jumping to `vir_free`), now filed separately as `VIRC-ISS-0117` (`VIRC-PLN-0098`) with honest target metadata in `manifest.tsv`.
  - `windows-x86_64`: `AI-044`..`AI-047` fail closed with `[E3104]` (`@bind(c) is unsupported for the selected Windows ABI`, inherited from `math`/`math.tensor` libm FFI).

## 2. Source Issues

- `STLB-ISS-0064`
- `STLB-ISS-0065`

## 3. Source Plans

- `STLB-PLN-0055`

## 4. Implementation Summary

1. **Repaired transitive dependency closure (`math.grad`, `math.optim`) and unmasked stdlib numerical bugs (`math.tensor`):**
   - `stdlib/vir/math/grad.vri`: Replaced duplicate `include`/`import` on `alloc` and unregistered `basic` with single-form registered imports (`alloc`, `math`); replaced truncated `zero_grads` and broken `*t`/entity-buffer code with growable Structure-of-Arrays `f64`/`i64` `Tape` buffers (`ops`, `values`, `leftParents`, `rightParents`, `gradients`, `length`, `capacity`), borrowed `&Scalar` fan-out support, numerically stable `scalarTanh`/`scalarSigmoid`, typed `_gradLoadFloat`/`_gradAbsFloat` helpers, and 28 `VIR-SPC-0020` exports.
   - `stdlib/vir/math/optim.vri`: Removed duplicate `alloc` `include`/`import`, unused unregistered `vector`, and unregistered `basic`; fixed missing entity field commas, forbidden curly-brace entity literals (`SGD { ... }`, `Adam { ... }`), missing `:` on 3 signatures, nonexistent `native_cos`, parameter `exp` shadowing `extern func exp`, typed `_optimLoadFloat` loads, `ref` optimizer mutation, and fail-closed null/count checks while preserving existing exported symbol names.
   - `stdlib/vir/math/tensor.vri`: Fixed unmasked `float / int` division bugs in `tensor_layer_norm` (`lines 1826, 1835`) and `tensor_rms_norm` (`line 1869`) by casting `dim_size` to `(dim_size as float)` (preventing quiet `NaN` outputs when calling `layerNorm`).
2. **Remediated `ai.infer`, `ai.quantize`, `ai.train`, and `ai.init`:**
   - `stdlib/vir/ai/infer.vri`: Replaced duplicate `alloc` include/import and unregistered `basic`/`tensor` with registered `math.tensor`; replaced obsolete parser-future-work header with accurate native `infer:` vs library `ai.infer` boundaries; exported `beginInference`, `endInference`, `isInferenceMode`, `applyRelu`, `applyGelu`, `applySigmoid`, `applySoftmax`, `linear`, `layerNorm` delegating to verified stride-safe `math.tensor` kernels with non-contiguous `layerNorm` packing and fail-closed validation.
   - `stdlib/vir/ai/quantize.vri`: Replaced duplicate `alloc` include/import and unregistered `tensor` with registered `alloc` and `math.tensor`; renamed `QuantizedTensor` -> `QuantizedBuffer` to eliminate built-in `TypeKind.QuantizedTensor` collision; documented all three Vir quantization surfaces (`QuantizedTensor`, `Q80TensorView`, `QuantizedBuffer`); exported `QuantizedBuffer`, `int8Bits`, `int4Bits`, `int8MaxLevel`, `int4MaxLevel`, `quantizeTensor`, `quantizePerChannel`, `dequantizeTensor`, `quantizedMatmul`, `freeQuantized`; fixed sign-extended `native_read_u8`/`native_write_u8` storage, non-contiguous inputs, typed `_quantLoadFloat`/`_quantAbsFloat`, empty-tensor safety, and bit-width/shape validation.
   - `stdlib/vir/ai/train.vri`: Replaced duplicate `alloc` include/import and unregistered `basic`/`grad`/`optim` with registered `alloc`, `math`, `math.grad`, `math.optim`; removed misleading `train_step` (unused `Tape`, unimplemented forward/loss/backward) and unimplemented checkpoint/distributed/auto-trace claims; implemented canonical `VIR-SPC-0020` training primitives (`TrainConfig`, `TrainState`, `scheduleConstant`..`scheduleWarmup`, `createTrainConfig`, `createTrainState`, `scheduledLearningRate`, `zeroGradientBuffer`, `clipGradientNorm`, `clipGradientValue`, `meanSquaredErrorLoss`, `crossEntropyLoss`, `applyOptimizerStep`) plus concrete explicit-phase linear training workflow (`LinearModel`, `LinearTrainer`, `createLinearModel`, `freeLinearModel`, `createLinearTrainer`, `freeLinearTrainer`, `accumulateLinearMseBatch`, `stepLinearOptimizer`, `trainLinearMseStep`) with typed `_trainLoadFloat`, explicit `f64` layout/ownership contracts, and fail-closed guards.
   - `stdlib/vir/ai/init.vri`: Updated `ai.train` re-exports to canonical `VIR-SPC-0020` names.
3. **Registered permanent regressions (`AI-044`..`AI-049`) in `tests/spec_gap_contract/manifest.tsv`:**
   - `AI-044` (`test_ai_infer_contract.vri`): `ai.infer` state, ReLU/GELU (large-input stability), stride-safe transposed Sigmoid & LayerNorm, Softmax, Linear, coexistence with native `infer:`.
   - `AI-045` (`test_ai_quantize_contract.vri`): `ai.quantize` constants, INT8/INT4 round-trip with negative sign-extension, all-zero tensor, per-channel INT8 + `quantizedMatmul`, stride-safe transposed quantization, coexistence with compiler built-in `quantize(...)` (`QuantizedTensor`), and `freeQuantized`.
   - `AI-046` (`test_ai_train_workflow_contract.vri`): `math.grad` Tape AD analytic oracle + dynamic capacity growth past 64, all 4 LR schedules, `clipGradientNorm`/`clipGradientValue`, MSE & Cross-Entropy losses, analytic single-step gradient (`L=73.0`, `dL/dw=-38.0`, `dL/db=-16.0`), micro-batch gradient accumulation & reset, analytic step-1 Adam parameter update (`w=0.1, b=0.1`), and 400-step deterministic convergence (`loss < 0.001`, `w in (2.95, 3.05)`, `b in (1.95, 2.05)`).
   - `AI-047` (`test_ai_module_namespace_contract.vri`): Whole-module namespace consumer importing `ai.infer as inferLib`, `ai.quantize as quantizeLib`, `ai.train as trainLib` simultaneously.
   - `AI-048` (`test_ai_train_invalid_input_negative.vri`, `run_fail`, `exit 1`): Fail-closed rejection of invalid `sampleCount = 0` in `accumulateLinearMseBatch`.
   - `AI-049` (`test_ai_quantize_invalid_bits_negative.vri`, `run_fail`, `exit 1`): Fail-closed rejection of unsupported bit width `3` in `quantizeTensor`.

## 5. Changes by Component

### `stdlib/vir/math/grad.vri`
- change: Fixed dependency closure, replaced truncated/broken code with growable SoA `Tape` reverse-mode AD, added typed `_gradLoadFloat`/`_gradAbsFloat`, and exported 28 `VIR-SPC-0020` symbols.
- reason: Transitive dependency of `ai.train`; previously failed `E2115` and was truncated at line 404 with zero exports.
- impact: Provides exact, growable, leak-free scalar reverse-mode AD for `ai.train` and direct consumers.

### `stdlib/vir/math/optim.vri`
- change: Fixed dependency closure, entity syntax, `native_cos` -> `cos`, `exp` param shadowing, typed `_optimLoadFloat` loads, `ref` mutation, and fail-closed guards; retained existing exports.
- reason: Transitive dependency of `ai.train`; previously failed `E2115`, parse errors, and `E3004`.
- impact: Enables deterministic `Adam` updates in `ai.train` and repairs `SGD`/`VirAdam`/`LARS` float loads.

### `stdlib/vir/math/tensor.vri`
- change: Cast `dim_size` to `(dim_size as float)` in `tensor_layer_norm` (`lines 1826, 1835`) and `tensor_rms_norm` (`line 1869`).
- reason: Unmasked during `AI-044` execution; dividing `float` by `int` produced quiet `NaN` (`0x7FF8000000000000`).
- impact: Restores mathematically accurate LayerNorm and RMSNorm outputs across contiguous and transposed inputs.

### `stdlib/vir/ai/infer.vri`
- change: Single-form `math.tensor` import, canonical `VIR-SPC-0020` exports (`applyRelu`, `applyGelu`, `applySigmoid`, `applySoftmax`, `linear`, `layerNorm`, `beginInference`, `endInference`, `isInferenceMode`), non-contiguous `layerNorm` packing, and accurate native-vs-library documentation.
- reason: `STLB-ISS-0064` (`E2115`, obsolete parser doc, legacy `snake_case`, GELU overflow, non-contiguous safety).
- impact: Consumers can import and execute forward inference helpers cleanly alongside native `infer:` blocks.

### `stdlib/vir/ai/quantize.vri`
- change: Single-form `alloc`/`math.tensor` imports, `QuantizedBuffer` entity (avoiding built-in `QuantizedTensor` collision), `VIR-SPC-0020` APIs, accurate 3-surface quantization docs, signed byte storage, typed float helpers, and strict validation.
- reason: `STLB-ISS-0064` (`E2115`, built-in `QuantizedTensor` hijack, broken byte reads, legacy `snake_case`).
- impact: Symmetric INT8/INT4 per-tensor, per-channel, and `quantizedMatmul` workflows work alongside native `quantize(...)`.

### `stdlib/vir/ai/train.vri` & `stdlib/vir/ai/init.vri`
- change: Single-form registered imports, `VIR-SPC-0020` primitives, explicit-phase `LinearModel`/`LinearTrainer` end-to-end training API (`accumulateLinearMseBatch`, `stepLinearOptimizer`, `trainLinearMseStep`), typed `_trainLoadFloat`, fail-closed validation, accurate scope/deferred-feature docs, and updated `ai.init` re-exports.
- reason: `STLB-ISS-0064` and `STLB-ISS-0065`.
- impact: Delivers a verified, reproducible public forward/loss/backward/optimizer training workflow with zero hidden tracing.

### `tests/spec_gap_contract/test_ai_*` & `tests/spec_gap_contract/manifest.tsv`
- change: Added `AI-044`..`AI-049` (4 positive + 2 `run_fail` fixtures) registered under the `AI` manifest prefix executed by `./run_tests.sh 26`.
- reason: Permanent regression enforcement across `-O0`..`-O3`.
- impact: Guarantees ongoing conformance of `ai.infer`, `ai.quantize`, `ai.train`, `math.grad`, and `math.optim` alongside native `AI-001`..`AI-043`.

## 6. Deviations from Plan

1. **`ai.infer` activation names (`applyRelu`, `applyGelu`, `applySigmoid`, `applySoftmax`):** `STLB-PLN-0055` initially listed `relu`/`gelu`/`sigmoid`/`softmax`. Because `math.tensor` already defines top-level scalar `gelu(x: float)` and `sigmoid(x: float)`, exporting bare `gelu`/`sigmoid` from `ai.infer` produced `[E2004]` duplicate symbol errors when importing `math.tensor`. Renaming all four tensor activations uniformly to `applyRelu`, `applyGelu`, `applySigmoid`, `applySoftmax` avoids `E2004`, clarifies tensor-vs-scalar semantics, and remains strictly `VIR-SPC-0020` compliant.
2. **Unmasked `math.tensor` `layer_norm`/`rms_norm` bug:** `AI-044` exposed missing `(dim_size as float)` casts in `stdlib/vir/math/tensor.vri:1826,1835,1869`. Fixed directly in `math.tensor`.
3. **Expanded regression set (`AI-044`..`AI-049`):** Added two native `run_fail` fixtures (`AI-048`, `AI-049`) on top of `AI-044`..`AI-047` so fail-closed invalid-input guards execute permanently at `-O0`..`-O3` inside `./run_tests.sh 26`.
4. **`linux-x86_64` compiler bug isolated to `VIRC-ISS-0117`:** Cross-target testing on WSL2 `linux-x86_64` passed `AI-044`, `AI-048`, `AI-049` (6/6) and all numerical output of `AI-045`..`AI-047`, but hit exit `134` at `free(alloc_zeroed/realloc)` due to x86_64 `LIR_RT_FREE` clobbering `RDI = p - 16` before tail-jumping to `vir_free` (`compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri:364`). Filed as `VIRC-ISS-0117` (`VIRC-PLN-0098`) and reflected honestly in `manifest.tsv` (`macos-arm64,linux-arm64` for `AI-045`..`AI-047`) instead of masking the compiler bug in stdlib or modifying `bin/virc` mid-flight alongside concurrent compiler work.

## 7. Verification

### Direct Module & Gate Checks (`bin/virc 2026.2.38`)

| Check | Result | Evidence |
|---|---|---|
| `./bin/virc stdlib/vir/math/tensor.vri --check -q` | PASS | `success: true`, `error_count: 0`, `warning_count: 0` |
| `./bin/virc stdlib/vir/math/grad.vri --check -q` | PASS | `success: true`, `error_count: 0`, `warning_count: 0` |
| `./bin/virc stdlib/vir/math/optim.vri --check -q` | PASS | `success: true`, `error_count: 0`, `warning_count: 0` |
| `./bin/virc stdlib/vir/ai/infer.vri --check -q` | PASS | `success: true`, `error_count: 0`, `warning_count: 0` |
| `./bin/virc stdlib/vir/ai/quantize.vri --check -q` | PASS | `success: true`, `error_count: 0`, `warning_count: 0` |
| `./bin/virc stdlib/vir/ai/train.vri --check -q` | PASS | `success: true`, `error_count: 0`, `warning_count: 0` |
| `perl tools/check_noncanonical_vir_syntax.pl` (12 touched/new `.vri` files) | PASS | `PASS: maintained Vir sources use canonical VIRC-ISS-0048 spellings (12 files)` |
| `bash tests/test_registry_naming_gate.sh` | PASS | `Registry naming check passed for 62 file(s).` |
| `VIRC=./bin/virc tests/test_stdlib_modules.sh` | PASS | `26 passed, 0 failed` (now includes `math/tensor.vri`, `math/grad.vri`, `math/optim.vri`, `ai/infer.vri`, `ai/quantize.vri`, `ai/train.vri`) + executable `Result` consumer PASS |
| `VIR-SPC-0020` public export/param/const/field audit (`ai.infer`, `ai.quantize`, `ai.train`, `math.grad`) | PASS | `71` exports audited, `0` `snake_case` / `UPPER_SNAKE_CASE` identifiers |

### Runtime & Cross-Target Matrix

| Target / Suite | Opt Levels | Result | Observed Evidence |
|---|---|---|---|
| `macos-arm64`: `./run_tests.sh 26` | `-O0`, `-O1`, `-O2`, `-O3` | **PASS** | **292/292 PASS** (`AI-001`..`AI-049`: **49/49 PASS** at every opt level; `Q80-001`..`Q80-011`: **11/11 PASS** at every opt level; negative & codegen gates PASS) |
| `macos-arm64`: additional invalid-input trap probes (`createTrainConfig(0,...)`, `createLinearModel(0,1)`, `crossEntropyLoss` invalid class `5`, `layerNorm` epsilon `-1.0`) | `-O0` | **PASS** | **4/4 PASS** (all exited `1` with exact `ai.train:` / `ai.infer:` diagnostics) |
| `macos-arm64-libsystem`: `AI-044`..`AI-049` | `-O0`, `-O3` | **PASS** | **12/12 PASS** (exact stdout match + `exit=1` on `AI-048`, `AI-049`) |
| `linux-arm64` (`quizzman`, Debian 13 `6.12.90+deb13.1-arm64`, no `LD_PRELOAD`): `AI-044`..`AI-049` | `-O0`, `-O3` | **PASS** | **12/12 PASS** (exact stdout match + `exit=1` on `AI-048`, `AI-049`) |
| `linux-x86_64` (WSL2 `6.18.58.1-microsoft-standard-WSL2`, no `LD_PRELOAD`): `AI-044`, `AI-048`, `AI-049` | `-O0`, `-O3` | **PASS** | **6/6 PASS** (`AI-044` stdout exact; `AI-048`/`AI-049` `exit=1`) |
| `linux-x86_64` (WSL2): `AI-045`, `AI-046`, `AI-047` | `-O0`, `-O3` | **BLOCKED BY `VIRC-ISS-0117`** | Numerical outputs match before `free(alloc_zeroed/realloc)`, then abort `exit=134` inside `LIR_RT_FREE` -> `vir_free(p - 16)` |
| `windows-x86_64`: `AI-044`..`AI-047` | `-O0` | **FAIL-CLOSED (`E3104`)** | All 4 rejected at compile time with `[E3104]: @bind(c) is unsupported for the selected Windows ABI` |

### Numerical Training Convergence Evidence (`AI-046`, `y = 3x + 2` on `{(1, 5), (3, 11)}`, Adam `lr = 0.1`)

- Analytic oracle at `(w = 0, b = 0)`: `L = 73.0`, `dL/dw = -38.0`, `dL/db = -16.0` (exact match).
- Micro-batch accumulation (`2x` identical batch without reset): `grad_w = -76.0`, `grad_b = -32.0`, `accumulatedSamples = 4`; after `zeroGradientBuffer`: `grad_w = 0.0`.
- Step 1 analytic Adam update: `w = 0.100`, `b = 0.100`, `state.step = 1`, `state.samplesSeen = 2`, post-step `grad_w = 0.0`.
- Multi-step deterministic trajectory:
  - Step `120`: `loss = 0.039915`, `w = 2.818311`, `b = 2.443025`
  - Step `200`: `loss = 0.011142`, `w = 2.900592`, `b = 2.231371`
  - Step `300`: `loss = 0.001389`, `w = 2.965027`, `b = 2.081504`
  - Step `400`: `loss = 0.000103`, `w = 2.990506`, `b = 2.022126` (`lastLoss < 0.001`, `w in (2.95, 3.05)`, `b in (1.95, 2.05)`, `bestLoss <= lastLoss + 1e-9`).

### `VIR-SPC-0020` Migration Table (Breaking Migration, Zero Invented Aliases)

| Module | Legacy Uncompilable Spelling | Canonical `VIR-SPC-0020` API |
|---|---|---|
| `ai.infer` | `infer_begin`, `infer_end`, `is_infer_mode` | `beginInference`, `endInference`, `isInferenceMode` |
| `ai.infer` | `relu`, `gelu`, `sigmoid`, `softmax`, `layer_norm`, `linear(w, b, x)` | `applyRelu`, `applyGelu`, `applySigmoid`, `applySoftmax`, `layerNorm`, `linear(input, weights, bias)` |
| `ai.quantize` | `QuantizedTensor`, `QBITS_INT8`, `QBITS_INT4`, `QMAX_INT8`, `QMAX_INT4` | `QuantizedBuffer`, `int8Bits`, `int4Bits`, `int8MaxLevel`, `int4MaxLevel` |
| `ai.quantize` | `quantize_tensor`, `quantize_tensor_perchannel`, `dequantize_tensor`, `quantized_matmul`, `qtensor_free` | `quantizeTensor`, `quantizePerChannel`, `dequantizeTensor`, `quantizedMatmul`, `freeQuantized` |
| `ai.train` | `SCHED_CONSTANT`, `SCHED_STEP`, `SCHED_COSINE`, `SCHED_WARMUP` | `scheduleConstant`, `scheduleStep`, `scheduleCosine`, `scheduleWarmup` |
| `ai.train` | `train_config`, `train_state_new`, `lr_schedule`, `clip_grad_norm`, `clip_grad_value`, `mse_loss`, `cross_entropy_loss` | `createTrainConfig`, `createTrainState`, `scheduledLearningRate`, `clipGradientNorm`, `clipGradientValue`, `meanSquaredErrorLoss`, `crossEntropyLoss` |
| `ai.train` | `train_step` (optimizer-only) | `applyOptimizerStep` (optimizer-only) + `LinearModel`, `LinearTrainer`, `createLinearModel`, `freeLinearModel`, `createLinearTrainer`, `freeLinearTrainer`, `zeroGradientBuffer`, `accumulateLinearMseBatch`, `stepLinearOptimizer`, `trainLinearMseStep` |

### Regression Mapping

- `STLB-ISS-0064` -> `AI-044`, `AI-045`, `AI-046`, `AI-047`, `AI-049` in `tests/spec_gap_contract/manifest.tsv` (executed across `-O0`..`-O3` by `./run_tests.sh 26`).
- `STLB-ISS-0065` -> `AI-046`, `AI-048` in `tests/spec_gap_contract/manifest.tsv` (executed across `-O0`..`-O3` by `./run_tests.sh 26`).

## 8. Acceptance Criteria

### `STLB-ISS-0064`
- [x] Each registered module (`ai.infer`, `ai.quantize`, `ai.train`) and real public-import consumer compiles and passes semantic/ownership checks without redundant include/import pairs.
- [x] Transitive imports (`math.grad`, `math.optim`, `math.tensor`) and every intended export audited and fixed (`0` errors, `0` warnings).
- [x] Public API names, parameters, constants, and examples follow `VIR-SPC-0020`, with documented breaking migration and zero invented `snake_case` aliases.
- [x] Stale parser/runtime-mode claims replaced with verified native-vs-library boundaries, including quantization codec/storage distinctions (`QuantizedTensor` vs `Q80TensorView` vs `QuantizedBuffer`).
- [x] Compile and runtime consumer regressions (`AI-044`..`AI-049`) registered in `tests/spec_gap_contract/manifest.tsv` and passing O0–O3 in `./run_tests.sh 26`.
- [x] Supported target coverage and limitations recorded in this accepted REPORT; native AI baseline (`AI-001`..`AI-043`, `Q80-001`..`Q80-011`) preserved 100%.

### `STLB-ISS-0065`
- [x] Public phase ownership documented and implemented for forward, loss, backward, and optimizer update; misleading `train_step` promise replaced.
- [x] Parameter/gradient `f64` dtype, layout, ownership, and lifetime contracts defined; native AOT `train:` AD distinguished from explicit `math.grad.Tape` AD without hidden tracing.
- [x] Deterministic learning fixture (`AI-046`) verifies analytic gradient + single-step Adam update oracle and multi-step loss decrease (`73.0 -> 0.000103`).
- [x] Gradient reset/accumulation policy, step/LR state, and fail-closed invalid-input behavior verified (`AI-046`, `AI-048`, plus 4 trap probes).
- [x] Learning regression registered through `./run_tests.sh 26` and executed O0–O3 on verified targets (`macos-arm64`, `macos-arm64-libsystem`, `linux-arm64`), preserving native AI regressions.
- [x] Accepted REPORT linked with exact commands and numerical evidence; unimplemented features explicitly deferred.

## 9. Known Limitations

- **`linux-x86_64` `free(alloc_zeroed/realloc)` blocker (`VIRC-ISS-0117`):** `AI-045`..`AI-047` hit exit `134` during cleanup on `linux-x86_64` due to a pre-existing x86_64 compiler bug in `LIR_RT_FREE` (`stub_emit.vri:364`). Tracked independently under `VIRC-ISS-0117` (`VIRC-PLN-0098`).
- **`windows-x86_64`:** Fails closed with `[E3104]` because `math`/`math.tensor` rely on `extern func` libm FFI (unsupported on Windows PE target).
- **Other `ai.*` submodules (`NOT_VERIFIED`):** `ai.data`, `ai.model`, `ai.transform`, `ai.metrics`, `ai.tokenizer`, `ai.onnx`, `ai.pipeline`, `ai.vision` were out of scope and not audited here.
- **Deferred training features (explicitly out of scope for `STLB-ISS-0065`):** distributed training, mixed precision, higher-order gradients, arbitrary computational-graph serialization/checkpointing, GPU/RISC-V/Wasm library execution, and compiler AOT autodiff expansion (`VIRC-ISS-0108`).

## 10. Remaining Work

- `VIRC-ISS-0117` (`OPEN`, S1/P1; `VIRC-PLN-0098` `APPROVED`): Fix x86_64 `LIR_RT_FREE` register clobber (`X86_RCX` for `hdr = RDI - 16`) and restore `linux-x86_64` target metadata on `AI-045`..`AI-047` once concurrent compiler semantic work stabilizes for a clean compiler rebuild.
- `VIRC-ISS-0108` (`OPEN`): Broader compiler AOT tensor autodiff capability.

## 11. Conclusion

READY_FOR_CLOSE (for `STLB-ISS-0064` and `STLB-ISS-0065`).

## 12. Related Papers

- `STLB-ISS-0064`
- `STLB-ISS-0065`
- `STLB-PLN-0055`
- `VIR-SPC-0020`
- `VIRC-ISS-0108`
- `VIRC-ISS-0117`
- `VIRC-PLN-0098`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-20 | Initial accepted verification report closing `STLB-ISS-0064` and `STLB-ISS-0065`, linking `VIRC-ISS-0117` for the x86_64 `LIR_RT_FREE` compiler bug. |
