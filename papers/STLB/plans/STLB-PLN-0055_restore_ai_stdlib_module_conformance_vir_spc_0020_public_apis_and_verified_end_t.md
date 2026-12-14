---
id: "STLB-PLN-0055"
type: "PLAN"
domain: "STLB"
title: "Restore AI stdlib module conformance, VIR-SPC-0020 public APIs, and verified end-to-end training workflow"
status: "COMPLETED"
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
  - "tests"
related:
  issues:
    - "STLB-ISS-0064"
    - "STLB-ISS-0065"
  plans: []
  reports:
    - "STLB-RPT-0054"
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

# STLB-PLN-0055 — Restore AI stdlib module conformance, VIR-SPC-0020 public APIs, and verified end-to-end training workflow

## 1. Objective

Remediate both `STLB-ISS-0064` (S1/P1) and `STLB-ISS-0065` (S2/P2) together so that:
1. The registered stdlib modules `ai.infer`, `ai.quantize`, and `ai.train` — together with `ai.train`'s transitive dependencies `math.grad` and `math.optim` — resolve, pass semantic/ownership checking, and execute cleanly through both direct `--check` and real public-import consumers.
2. Public APIs, constants, entity fields, parameters, documentation, and examples in `ai.infer`, `ai.quantize`, `ai.train`, and newly exported `math.grad` conform strictly to `VIR-SPC-0020` with an explicit breaking-migration decision and zero invented `snake_case` compatibility aliases.
3. Documentation accurately separates native compiler AI constructs (`infer:`, `train:`, `quantize(...) -> QuantizedTensor`), borrowed external block-quantized views (`math.tensor_q8_0.Q80TensorView`), and heap-owned library helpers (`ai.infer`, `ai.quantize.QuantizedBuffer`, `math.grad.Tape`, `ai.train`).
4. `ai.train` provides a concrete, verified, deterministic end-to-end training workflow (`forward` -> `loss` -> `backward` -> `optimizer` update) with explicit phase ownership, analytic single-step oracle verification, multi-step convergence, gradient reset/accumulation verification, and fail-closed invalid-input guards, registered in `tests/spec_gap_contract/manifest.tsv` (invoked by `./run_tests.sh 26` across `-O0`..`-O3`).

## 2. Source Issues

- `STLB-ISS-0064` — Registered AI train, infer, and quantize modules fail current module conformance.
- `STLB-ISS-0065` — AI training API lacks a verified end-to-end forward/loss/backward/optimizer workflow.

## 3. Scope

### In Scope

1. Repair transitive dependencies required by `ai.train`:
   - `stdlib/vir/math/grad.vri` (`math.grad`): remove `E2115` duplicate `include`/`import`, replace unregistered `basic` with registered `math`, fix truncated `zero_grads` and broken `*t`/`to_usize`/entity-buffer code via SoA `f64`/`i64` growable buffers, add canonical `VIR-SPC-0020` exports.
   - `stdlib/vir/math/optim.vri` (`math.optim`): remove `E2115` duplicate `include`/`import` and unused `vector` imports, replace unregistered `basic` with registered `math`, fix missing entity commas, curly-brace literals (`SGD { ... }`, `Adam { ... }`), missing `:` on signatures, `native_cos` -> `cos`, invalid-input guards, and `ref` mutation, while preserving its existing exported symbol names (no bulk unrelated rename).
2. Remediate `stdlib/vir/ai/infer.vri` (`ai.infer`):
   - Single-form registered dependency on `math.tensor` (eliminating `E2115` on `alloc` and unregistered `basic`/`tensor`).
   - Canonical `VIR-SPC-0020` public API (`beginInference`, `endInference`, `isInferenceMode`, `relu`, `gelu`, `sigmoid`, `softmax`, `linear`, `layerNorm`) without exporting raw mutable global `g_infer_mode`.
   - Delegate activations and `linear`/`layerNorm` to verified stride-safe, numerically stable `math.tensor` kernels (handling non-contiguous `layerNorm` inputs safely and fixing `gelu` `exp(2z)` overflow).
   - Replace obsolete parser/block documentation with accurate native `infer:` vs library `ai.infer` boundaries.
3. Remediate `stdlib/vir/ai/quantize.vri` (`ai.quantize`):
   - Single-form registered dependencies on `alloc` and `math.tensor`.
   - Rename entity `QuantizedTensor` -> `QuantizedBuffer` to eliminate collision with compiler built-in `TypeKind.QuantizedTensor`.
   - Canonical `VIR-SPC-0020` constants (`int8Bits`, `int4Bits`, `int8MaxLevel`, `int4MaxLevel`), fields (`data`, `scales`, `channelCount`, `elementCount`, `bits`, `channelSize`), and functions (`quantizeTensor`, `quantizePerChannel`, `dequantizeTensor`, `quantizedMatmul`, `freeQuantized`).
   - Fix byte storage/sign-extension via `native_write_u8`/`native_read_u8`, non-contiguous tensor inputs, empty-tensor guards, bit-width validation, and per-tensor/per-channel `quantizedMatmul` bounds validation.
   - Document distinctions among native `QuantizedTensor`, borrowed `math.tensor_q8_0.Q80TensorView`, and heap-owned `ai.quantize.QuantizedBuffer`.
4. Remediate `stdlib/vir/ai/train.vri` (`ai.train`) and update `stdlib/vir/ai/init.vri` re-exports of `ai.train`:
   - Single-form registered dependencies on `alloc`, `math`, `math.grad`, and `math.optim`.
   - Canonical `VIR-SPC-0020` API for configuration/state/scheduling/clipping/losses (`TrainConfig`, `TrainState`, `scheduleConstant`, `scheduleStep`, `scheduleCosine`, `scheduleWarmup`, `createTrainConfig`, `createTrainState`, `scheduledLearningRate`, `zeroGradientBuffer`, `clipGradientNorm`, `clipGradientValue`, `meanSquaredErrorLoss`, `crossEntropyLoss`, `applyOptimizerStep`).
   - Concrete, verified end-to-end linear training workflow (`LinearModel`, `LinearTrainer`, `createLinearModel`, `freeLinearModel`, `createLinearTrainer`, `freeLinearTrainer`, `accumulateLinearMseBatch`, `stepLinearOptimizer`, `trainLinearMseStep`) with explicit phase ownership across forward -> MSE loss -> `Tape` backward -> gradient accumulation/reset -> clip -> LR schedule -> `Adam` update, plus explicit dtype (`f64`), shape, ownership, and invalid-input fail-closed contracts.
   - Remove misleading unimplemented checkpoint/distributed/mixed-precision/auto-tracing promises; explicitly document deferred capabilities.
5. Register compile + runtime consumer regressions (`AI-044`..`AI-047`) in `tests/spec_gap_contract/manifest.tsv` (automatically executed by `./run_tests.sh 26` across `-O0`..`-O3`) and verify across `macos-arm64` (`-O0`..`-O3`), `macos-arm64-libsystem`, `linux-x86_64`, and `linux-arm64`.

### Out of Scope

- Unaudited sibling `ai.*` submodules (`ai.data`, `ai.model`, `ai.transform`, `ai.metrics`, `ai.tokenizer`, `ai.onnx`, `ai.pipeline`, `ai.vision`).
- Compiler AOT autodiff expansion beyond static dense `f32` matmul (`VIRC-ISS-0108`).
- Distributed training, mixed precision, higher-order gradients, arbitrary computational-graph serialization/checkpointing, and GPU kernel acceleration.
- Compiler changes (none required; existing `virc 2026.2.38` enforces the module contract correctly).

## 4. Current Architecture

- `stdlib/vir/ai/{train,infer,quantize}.vri`, `stdlib/vir/math/grad.vri`, and `stdlib/vir/math/optim.vri` all fail `--check` at Phase 2 (`E2115`: combining `include alloc` + `import ... from alloc`), and additionally reference unregistered module IDs (`basic`, `tensor`, `grad`, `optim`, `vector`).
- `stdlib/vir/math/grad.vri` is truncated at line 404 inside `zero_grads` with zero `export` declarations, uses non-canonical `*t` / entity `native_load`, and cannot compile.
- `stdlib/vir/math/optim.vri` uses forbidden curly-brace entity literals (`SGD { ... }`, `Adam { ... }`), missing `:` on three function signatures, missing entity field commas, and nonexistent `native_cos`.
- `stdlib/vir/ai/quantize.vri` defines `entity QuantizedTensor`, colliding with built-in compiler `TypeKind.QuantizedTensor` (`compiler/src/semantic/types/quantized.vri:19`).
- `stdlib/vir/ai/train.vri` exports `train_step` with an unused `Tape` parameter, semicolon call syntax, `>>` casts, nonexistent `native_cos`/`native_exp`/`native_log`, wrong `adam_step` arity (4 vs 3), and zero actual forward/loss/backward execution.
- Repo-wide grep confirms zero active callers in `tests/`, `examples/`, or `tools/` for `ai.infer`, `ai.quantize`, `ai.train`, or `math.grad`.

## 5. Proposed Architecture

1. **Dependency closure:** Every module uses `include types` (fragment prelude) plus selective `import ... from <registered-id>` (`alloc`, `math`, `math.tensor`, `math.grad`, `math.optim`), with exactly one dependency form per canonical Module ID.
2. **Inference (`ai.infer`):** Thin, stride-safe, numerically stable forward-only helpers delegating tensor math to `math.tensor`, plus explicit module-internal inference mode state (`beginInference`, `endInference`, `isInferenceMode`).
3. **Quantization (`ai.quantize`):** Heap-owned `QuantizedBuffer` (distinct from built-in `QuantizedTensor` and borrowed `Q80TensorView`) with checked bit widths (`int8Bits`, `int4Bits`), per-tensor and per-channel quantization, sign-extended dequantization, and validated `quantizedMatmul`.
4. **Explicit Tape AD (`math.grad`):** Structure-of-Arrays growable `Tape` (`ops`, `values`, `leftParents`, `rightParents`, `gradients`, `length`, `capacity`) using verified `native_read_i64`/`native_write_i64` and `native_load of (float)`/`native_store of (float)` with `ref tape: Tape` mutation, numerically stable `scalarTanh`/`scalarSigmoid`, and clean `VIR-SPC-0020` exports.
5. **End-to-End Training (`ai.train`):**
   - `LinearModel`: owns contiguous `f64` `parameters` (`[outputCount, inputCount]` row-major weights followed by `[outputCount]` biases) and matching `f64` `gradients` buffer.
   - `LinearTrainer`: owns `Tape` (`math.grad`), `Adam` (`math.optim`), `TrainConfig`, `TrainState`, `totalSteps`, and `accumulatedSamples`.
   - Explicit four-phase composition:
     - Phase 0: `zeroGradientBuffer(model.gradients, model.parameterCount)` (optional when accumulating micro-batches).
     - Phase 1–3: `accumulateLinearMseBatch(trainer, model, inputs, targets, sampleCount) -> float` builds the exact affine forward + scalar MSE loss graph on `trainer.tape`, runs `backward`, and accumulates gradients into `model.gradients`.
     - Phase 4: `stepLinearOptimizer(trainer, model, batchLoss)` runs `applyOptimizerStep` (clipping + LR schedule + `Adam` update + `state.step += 1`), updates loss/sample metrics, and resets `model.gradients`.
     - Combined helper: `trainLinearMseStep` executes Phases 0–4 deterministically.

## 6. Design Decisions

### Decision 1 — Clean breaking migration to `VIR-SPC-0020` without `snake_case` compatibility aliases

**Decision:** Standardize all public symbols, entity fields, constants, and parameters in `ai.infer`, `ai.quantize`, `ai.train`, and newly exported `math.grad` directly to `VIR-SPC-0020` (`camelCase`/`PascalCase`), adding zero legacy `snake_case` aliases. Keep existing `math.optim` exports intact while repairing its compilation/runtime defects.
**Rationale:** Repo-wide inspection confirms zero checked consumers existed because all three AI modules failed at `E2115` and `math.grad` had zero exports; `VIR-SPC-0020 §§1, 9–10` and `STLB-ISS-0064 AC3` forbid inventing compatibility aliases without an existing compatibility contract.
**Alternatives considered:** Adding dual `snake_case` + `camelCase` wrapper exports. Rejected as violating `VIR-SPC-0020 §9` and `STLB-ISS-0064 AC3`.
**Trade-offs:** Any external un-checked draft code referencing old broken names must migrate to the canonical `camelCase` names documented in the module headers and report.

### Decision 2 — Rename `ai.quantize` entity from `QuantizedTensor` to `QuantizedBuffer`

**Decision:** Export `QuantizedBuffer` instead of `QuantizedTensor` in `ai.quantize`.
**Rationale:** `QuantizedTensor` is a reserved compiler built-in type (`TypeKind.QuantizedTensor = 22`) for native `quantize(...)` expressions; declaring `entity QuantizedTensor` causes type-checker hijacking and conflates incompatible storage formats.
**Alternatives considered:** Keeping `QuantizedTensor` and expecting callers to namespace-qualify it. Rejected because compiler type resolution matches bare `"QuantizedTensor"` before entity lookup.
**Trade-offs:** Distinct, unambiguous names across all three quantization surfaces (`QuantizedTensor`, `Q80TensorView`, `QuantizedBuffer`).

### Decision 3 — Explicit `math.grad.Tape` AD for `ai.train` end-to-end learning workflow

**Decision:** Ground `ai.train`'s verified end-to-end training workflow in explicit `math.grad.Tape` reverse-mode AD over contiguous `f64` parameter/gradient buffers paired with `math.optim.Adam`, rather than pretending native AOT `train:` (`f32` static dense matmul only, `VIRC-ISS-0108`) is interchangeable with dynamic library buffers.
**Rationale:** Provides exact analytic gradients, supports arbitrary runtime model sizes and explicit gradient accumulation/reset without hidden global tracing, and satisfies `STLB-ISS-0065 AC1–AC4` cleanly with zero compiler modifications.
**Alternatives considered:** Hardcoding manual analytic backward formulas inside `ai.train` without `math.grad.Tape`. Rejected because `STLB-ISS-0065` specifically audits `ai.train` <-> `math.grad` <-> `math.optim` interoperability.
**Trade-offs:** Scalar tape nodes have higher per-element overhead than vectorized tensor kernels; large-scale tensor AD remains tracked in `VIRC-ISS-0108`.

## 7. Implementation Plan

### Phase 1 — Repair Transitive Dependencies (`math.grad`, `math.optim`)
- Files: `stdlib/vir/math/grad.vri`, `stdlib/vir/math/optim.vri`.
- Changes: Fix single-form registered dependencies, SoA `Tape` implementation with growable capacity and `VIR-SPC-0020` exports in `math.grad`, and syntax/entity/math/`ref`/bounds fixes in `math.optim`.
- Verification: Direct `--check` passes with 0 errors on both files.

### Phase 2 — Remediate `ai.infer`, `ai.quantize`, `ai.train`, and `ai.init` train re-exports
- Files: `stdlib/vir/ai/infer.vri`, `stdlib/vir/ai/quantize.vri`, `stdlib/vir/ai/train.vri`, `stdlib/vir/ai/init.vri`.
- Changes: Apply single-form registered imports, `VIR-SPC-0020` canonical APIs, accurate native vs library docs, stride-safe `ai.infer`, collision-free `QuantizedBuffer` in `ai.quantize`, and complete explicit-phase `LinearModel`/`LinearTrainer` training workflow in `ai.train`.
- Verification: Direct `--check` passes with 0 errors on all three AI modules, canonical syntax check passes, and naming audit finds zero `snake_case` public APIs in all three modules.

### Phase 3 — Permanent Regressions & Cross-Target Verification
- Files: `tests/spec_gap_contract/test_ai_infer_contract.vri` (`AI-044`), `tests/spec_gap_contract/test_ai_quantize_contract.vri` (`AI-045`), `tests/spec_gap_contract/test_ai_train_workflow_contract.vri` (`AI-046`), `tests/spec_gap_contract/test_ai_train_invalid_input_contract.vri` (`AI-047`), `tests/spec_gap_contract/manifest.tsv`.
- Verification:
  - Direct `--check` on `ai/train.vri`, `ai/infer.vri`, `ai/quantize.vri`, `math/grad.vri`, `math/optim.vri`.
  - Both selective `import ... from ai.*` and whole-module `import ai.* as ...` consumers tested!
  - `./run_tests.sh 26` (executes `AI-001`..`AI-047` across `-O0`..`-O3` on `macos-arm64`!).
  - Cross-target runtime execution of `AI-044..047` at `-O0` and `-O3` on `macos-arm64-libsystem`, `linux-x86_64` (WSL2), and `linux-arm64` (Debian aarch64), plus fail-closed check on `windows-x86_64`.

## 8. Compatibility

- Breaking change for previously uncompilable (`E2115`) legacy `snake_case` names in `ai.infer`, `ai.quantize`, `ai.train`, and unexported `math.grad`. Zero existing passing tests or callers in the repository are broken.
- `math.optim` preserves existing export spellings while repairing compilation/runtime defects.
- Native compiler AI constructs (`AI-001`..`AI-043`, `Q80-001`..`Q80-011`) remain 100% untouched and verified.

## 9. Migration

Migration table from old uncompilable spellings to canonical `VIR-SPC-0020` names:
- `ai.infer`: `infer_begin` -> `beginInference`, `infer_end` -> `endInference`, `is_infer_mode` -> `isInferenceMode`, `layer_norm` -> `layerNorm`, `linear(weights, bias, input)` -> `linear(input, weights, bias)` (`relu`, `gelu`, `sigmoid`, `softmax` retained).
- `ai.quantize`: `QuantizedTensor` -> `QuantizedBuffer`, `QBITS_INT8`/`QBITS_INT4`/`QMAX_INT8`/`QMAX_INT4` -> `int8Bits`/`int4Bits`/`int8MaxLevel`/`int4MaxLevel`, `quantize_tensor` -> `quantizeTensor`, `quantize_tensor_perchannel` -> `quantizePerChannel`, `dequantize_tensor` -> `dequantizeTensor`, `quantized_matmul` -> `quantizedMatmul`, `qtensor_free` -> `freeQuantized`.
- `ai.train`: `SCHED_*` -> `scheduleConstant`/`scheduleStep`/`scheduleCosine`/`scheduleWarmup`, `train_config` -> `createTrainConfig`, `train_state_new` -> `createTrainState`, `lr_schedule` -> `scheduledLearningRate`, `clip_grad_norm` -> `clipGradientNorm`, `clip_grad_value` -> `clipGradientValue`, `mse_loss` -> `meanSquaredErrorLoss`, `cross_entropy_loss` -> `crossEntropyLoss`, `train_step` -> `applyOptimizerStep` (optimizer-only) and `trainLinearMseStep` / `accumulateLinearMseBatch` / `stepLinearOptimizer` (full forward/loss/backward/optimizer workflow).

## 10. Validation Plan

- Direct semantic checks: `./bin/virc stdlib/vir/ai/{train,infer,quantize}.vri --check -q` and `./bin/virc stdlib/vir/math/{grad,optim}.vri --check -q`.
- Canonical syntax and registry gates: `perl tools/check_noncanonical_vir_syntax.pl` on all touched/new `.vri` files, `bash tests/test_registry_naming_gate.sh`, `./run_tests.sh 3`.
- Host AI contract & regression suite: `./run_tests.sh 26` (includes `AI-001`..`AI-047` across `-O0`..`-O3` on `macos-arm64`).
- Cross-target runtime execution (`-O0`, `-O3`): `macos-arm64-libsystem`, `linux-x86_64`, `linux-arm64`.
- VPS governance: `./paper registry --check && ./paper validate`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Transitive `include`/`import` conflict between `math.tensor` (`include basic`) and `ai.train`/`math.grad` (`import ... from math`) | Low | Medium | Pre-verified `math` + `math.tensor` closure (`error_count: 0`) and test combined consumer importing all three AI modules |
| `ref` entity mutation or `native_load of (float)` codegen quirk across `-O0`..`-O3` | Low | High | Verify `AI-044`..`AI-047` across `-O0`, `-O1`, `-O2`, `-O3` on `macos-arm64` and `-O0`/`-O3` on `linux-x86_64` and `linux-arm64` |
| Uncaught `panic` trap behavior in invalid-input test | Medium | Low | Verify fail-closed traps via explicit `AI-047` or shell/subprocess exit-code verification alongside valid boundary checks |

## 12. Rollback Strategy

Revert the touched files under `stdlib/vir/ai/`, `stdlib/vir/math/`, and `tests/spec_gap_contract/` via `git checkout`. No compiler binary or spec files are modified.

## 13. Exit Criteria

- [x] `math.grad`, `math.optim`, `ai.infer`, `ai.quantize`, and `ai.train` pass direct `--check` and consumer compile/run with zero errors;
- [x] All public APIs, constants, fields, parameters, docs, and examples in `ai.infer`, `ai.quantize`, `ai.train`, and `math.grad` comply with `VIR-SPC-0020`;
- [x] Deterministic end-to-end training workflow verifies analytic single-step gradient + Adam update oracle, multi-step loss decrease, gradient accumulation/reset, LR schedule state, and invalid-input guards;
- [x] Regressions `AI-044`..`AI-049` registered in `tests/spec_gap_contract/manifest.tsv` and pass `./run_tests.sh 26` across `-O0`..`-O3` (retaining `AI-001`..`AI-043` 100% PASS) plus cross-target verification (`macos-arm64-libsystem`, `linux-arm64`; `linux-x86_64` `LIR_RT_FREE` compiler bug tracked in `VIRC-ISS-0117`);
- [x] Accepted `STLB-RPT-0054` recorded, `STLB-PLN-0055` marked `COMPLETED`, and both `STLB-ISS-0064` and `STLB-ISS-0065` closed cleanly with passing `./paper validate`.

## 14. Related Papers

- `STLB-ISS-0064`
- `STLB-ISS-0065`
- `STLB-RPT-0054`
- `VIR-SPC-0020`
- `VIRC-ISS-0108`
- `VIRC-ISS-0117`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-20 | Initial approved plan covering `STLB-ISS-0064` and `STLB-ISS-0065`. |
| 2026-11-20 | Completed all phases under `STLB-RPT-0054`; recorded deviations (`applyRelu`/`applyGelu`/`applySigmoid`/`applySoftmax`, `math.tensor` `dim_size as float` fix, `AI-044`..`AI-049`, and `VIRC-ISS-0117` for `linux-x86_64` `LIR_RT_FREE`). |
| 2026-11-20 | Linked STLB-RPT-0054 |
