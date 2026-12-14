---
id: "VIRC-PLN-0117"
type: "PLAN"
domain: "VIRC"
title: "Bounded Native AOT Autodiff Expansion for Dense f32 Tensor Ops"
status: "COMPLETED"
created: "2026-12-08"
updated: "2026-12-08"
owners:
  - "compiler"
components:
  - "autodiff"
  - "tensor"
  - "mir"
  - "runtime-kernels"
  - "tests"
related:
  issues:
    - "VIRC-ISS-0108"
  plans: []
  reports:
    - "VIRC-RPT-0136"
supersedes: null
superseded_by: null
tags:
  - "ai"
  - "training"
  - "aot"
  - "autodiff"
---

# VIRC-PLN-0117 — Bounded Native AOT Autodiff Expansion for Dense f32 Tensor Ops

## 1. Objective

Expand Vir's native first-order AOT reverse-mode autodiff (`VIR-SPC-0018 §26.4`) from
static dense `f32` matrix-multiplication-only graphs to a bounded, explicitly typed set of
dense `f32` tensor operators sufficient to express and train an end-to-end multi-layer
neural network (2-layer MLP with bias, ReLU activation, and squared-error loss) natively
with zero runtime computation tape or graph fallback.

## 2. Source Issues

- `VIRC-ISS-0108` — Native AOT autodiff capability is limited to static dense f32 matmul graphs.

## 3. Scope

### In Scope — Bounded Capability Matrix

| Category | Supported in `VIRC-PLN-0117` | Explicit Diagnostic / Deferral |
|---|---|---|
| **Element dtype** | Dense `tensor[f32; ...]` (`numel <= 65535`) | `f64`, `f16`, `i32`, `i8`, `u8`, `int`, quantized tensors in AD graphs fail closed with `E3106` |
| **Operators (Forward + AOT Reverse AD)** | 1. `a ** b` (`MatMul`, rank-2 `[M, K] ** [K, N]`)<br>2. `a + b` (elementwise `Add`, identical static shape)<br>3. `a - b` (elementwise `Sub`, identical static shape)<br>4. `a * b` (elementwise Hadamard `Mul`, identical static shape)<br>5. `x.relu()` (elementwise ReLU `max(x, 0)`, preserves shape)<br>6. `-x` (elementwise unary negation, preserves shape) | Shape mismatch (`E3014`), element type mismatch (`E3007`), unsupported op/root (`E3105`) |
| **Graph topology** | Straight-line static DAGs inside `train:` with chains, diamond fan-out, self-fan-out (`a * a`, `a + a`, `a - a`), aliasing (`var p = x`), variable rebinding inside `train:`, unreachable dead ops, and repeated `.backward()` calls | Dynamic control flow (`if`/`when`/`for`/`case`/`loop`) inside `train:` fails closed with `E3107` |
| **Gradient observation** | `v.grad` returns ordinary dense `tensor[f32; ...]` SSA value matching `v`'s shape; root `.grad` is all-ones tensor | Reading `.grad` before `.backward()`, outside `train:`, or on an unreachable value fails closed with `E3109` |
| **Targets** | `macos-arm64` (runtime verified `-O0`..`-O3`); `linux-x86_64` & `windows-x86_64` (codegen emitted, PE slot-bounds & disassembly verified; hardware runtime labeled `BLOCKED` on ARM64 host) | Non-ARM64/x86-64 targets (`riscv64`, `wasm32`) fail closed with `E3108` |

### Out of Scope (Explicitly Deferred)

- Extra AD dtypes (`f64`, `f16`, integer/quantized) — retained as fail-closed `E3106`.
- Reverse dynamic control flow (`if`/`when`/`for` inside `train:`) — retained as fail-closed `E3107`.
- Higher-order derivatives, custom gradients, broadcasting, dynamic shapes, differentiable user function calls, and implicit runtime graph tracing.

## 4. Current Architecture

- `compiler/src/semantic/typecheck/` supports `tensor[T; S...]` indexing and rank-2 `**`/`><` matmul (`typecheck_check_matmul_dimensions`, `pass6_infer_tensor_op_result_type`). Elementwise tensor `+`, `-`, `*`, `-x`, and `.relu()` are not yet wired in Pass 5/6 or `ast_to_mir`.
- `compiler/src/lower/ast_to_mir/context.vri` tracks straight-line `train:` ops in `g_ad_node_out`, `g_ad_node_left`, `g_ad_node_right`, `g_ad_node_aux`, alias chains (`g_ad_alias_from`/`to`), and SSA gradient bindings (`g_ad_grad_primal`/`value`).
- `compiler/src/lower/ast_to_mir/calls.vri` (`emit_aot_backward`) validates target (`E3108`), dynamic control (`E3107`), root presence (`E3105`), and root dense `f32` metadata (`E3106`), then walks nodes in reverse emitting `MIR_INTR_BACKWARD` (`rt_backward`) calls.
- ARM64 (`compiler/src/lower/lir_codegen/rt_stubs_math/quantize_backward.vri`) and x86-64 (`compiler/src/lower/lir_codegen_x86/rt_stubs_math/backward_quantize.vri`, shared by Windows PE via `PE_STUB_BACKWARD`, 4096-byte slot) implement only `MatMul` (`dA = G @ B^T`, `dB = A^T @ G`) and root seed materialization (bit 54).

## 5. Proposed Architecture

1. **Semantic Type Rules (Pass 5 & Pass 6):**
   - Extend `pass5_infer_expr`, `pass5_infer_call_return`, `typecheck_infer_binop`, `typecheck_check_binop_types`, `pass6_infer_call_return`, and `pass6_infer_type` (`UnaryMinus`) to support same-shape dense tensor `+`, `-`, `*`, unary `-x`, and float-tensor `.relu()`.
   - Add `typecheck_check_tensor_elemwise_dimensions` in `compiler/src/semantic/typecheck/tensor.vri` enforcing matching element type (`E3007`) and identical rank/dimensions (`E3014`).
   - Extend `pass6_tensor_type_name` and `pass6_infer_tensor_op_result_type` so nested expressions (`(x ** w1 + b1).relu() ** w2 + b2`) propagate exact static tensor descriptors (`tdesc`) and type strings into `VarDecl`, `ConstDecl`, and `Assign`.
   - Record `ConstDecl` (`let`) bindings inside `train:` in `g_pass6_train_values` alongside `VarDecl`.

2. **Forward Lowering & Static AD Graph Recording (`ast_to_mir`):**
   - Lower dense tensor `+`, `-`, `*`, `-x`, and `.relu()` via inline MIR element loops using the existing target-independent `alloc` (64-byte aligned, header `(numel, numel)`), `MIR_INTR_INDEX`, scalar `f64` arithmetic/comparison, and `MIR_INTR_INDEX_STORE`.
   - Inside `train:` (`g_lower_ai_mode == 2`), record each op in `g_ad_node_*` with op-kind packed into bits `55..58` of `g_ad_node_aux`:
     - `0 = MatMul`, `1 = Add`, `2 = Sub`, `3 = Mul`, `4 = ReLU` (unary), `5 = Neg` (unary).
     - For elementwise/unary ops (`op != 0`), pack `dim_m = 1`, `dim_k = 1`, `dim_n = numel` so bit-54 root seed materialization (`M * N`) works uniformly.
   - Rebinding a variable inside straight-line `train:` allocates a fresh SSA vreg and records an alias to the RHS so prior AD graph nodes preserve immutable operand snapshots.

3. **Reverse Emission (`emit_aot_backward`) & Runtime Derivative Kernels (ARM64 + x86-64):**
   - Skip unreachable nodes (`i != root_node and ad_grad_get(out_vreg) < 0`) so unreachable inputs never allocate null gradients and remain rejected by `E3109`.
   - Validate dense `f32` metadata (`E3106`) on every reachable node in the reverse walk, not only the root.
   - Skip right-operand derivative emission for unary ops (`op == 4` ReLU, `op == 5` Neg).
   - Extend `emit_lir_rt_backward_stub` (ARM64) and `emit_lir_rt_backward_stub_x86` (Linux ELF & Windows PE x86-64) with a compact elementwise/unary derivative loop dispatching on `op = (meta >> 55) & 0xF` and `side = (meta >> 53) & 1`:
     - `Add`: `dst[i] += g`
     - `Sub`: `dst[i] += (side == 0 ? g : -g)`
     - `Mul`: `dst[i] += g * (side == 0 ? B[i] : A[i])`
     - `ReLU`: `if A[i] > 0.0f { dst[i] += g }`
     - `Neg`: `dst[i] -= g`

## 6. Design Decisions

### Decision 1 — Encode op-kind in upper unused bits (`55..58`) of `meta_bits`

**Decision:** Keep the existing 5-argument `rt_backward(A, B, upstream, prior, meta)` ABI and encode `op_kind` in bits `55..58` of `meta`.

**Rationale:** Zero ABI/calling-convention changes, zero new runtime stub table entries, preserves `op_kind == 0` bit-for-bit compatibility for existing `MatMul`, and fits comfortably inside `PE_SLOT_SIZE_BACKWARD = 4096`.

**Alternatives considered:** Adding 5 separate runtime stubs (`rt_backward_add`, etc.) — rejected because it expands Mach-O/ELF/PE stub layouts and slot tables unnecessarily.

**Trade-offs:** Static element count is bounded to `<= 65535` per elementwise op (same 16-bit field width as existing matmul `M/K/N`).

### Decision 2 — Target-independent MIR inline loops for forward elementwise ops

**Decision:** Lower forward tensor `+`, `-`, `*`, `-x`, `.relu()` in `ast_to_mir` using existing `MIR_INTR_INDEX` / `MIR_INTR_INDEX_STORE`.

**Rationale:** Automatically works across ARM64, x86-64 ELF, Windows PE, RISC-V, and Wasm, both inside `train:` and outside `train:` / inside `infer:`, without duplicating forward kernels per backend.

## 7. Implementation Plan

### Phase 1 — Semantic Pass 5 & Pass 6 Tensor Rules
- Files: `compiler/src/semantic/infer/expr.vri`, `compiler/src/semantic/infer/calls.vri`, `compiler/src/semantic/typecheck/inference.vri`, `compiler/src/semantic/typecheck/operators.vri`, `compiler/src/semantic/typecheck/tensor.vri`, `compiler/src/semantic/typecheck/compat_state.vri`, `compiler/src/semantic/typecheck/eval.vri`, `compiler/src/semantic/typecheck/walk_expr.vri`, `compiler/src/semantic/typecheck/walk_method.vri`, `compiler/src/semantic/typecheck/walk_decl.vri`, `compiler/src/semantic/typecheck/walk_stmt.vri`.

### Phase 2 — AST-to-MIR Forward Lowering & AOT AD Recording / Emission
- Files: `compiler/src/lower/ast_to_mir/context.vri`, `compiler/src/lower/ast_to_mir/layout/type_infer.vri`, `compiler/src/lower/ast_to_mir/expr_ops.vri`, `compiler/src/lower/ast_to_mir/calls.vri`, `compiler/src/lower/ast_to_mir/stmt.vri`.

### Phase 3 — ARM64 & x86-64 Backward Derivative Kernels
- Files: `compiler/src/backend/codegen.vri` (single-precision `fadd`/`fsub`/`fmul`/`fcmp` helpers), `compiler/src/lower/lir_codegen/rt_stubs_math/quantize_backward.vri`, `compiler/src/lower/lir_codegen_x86/rt_stubs_math/backward_quantize.vri`.

### Phase 4 — Tests, Fixed-Point Bootstrap, Versioning & Verification
- Add positive MLP + finite-difference oracle + fan-out/alias/mutation/repeated-backward suite and negative `f64`/shape-mismatch/unreachable-grad/unsupported-target fixtures registered in `tests/spec_gap_contract/manifest.tsv`.
- Sync `compiler/generated/virc.vri`, bump internal compiler version (`2026.2.52`), verify bit-exact `RAW Stage-2 == Stage-3`, promote `./bin/virc`, rebuild `./bin/vir-lsp` & `./bin/viron`, run `-O0`..`-O3`, x86-64/PE/riscv64/wasm32 checks, and `closure-audit perf`.

## 8. Compatibility

- 100% backward compatible with all existing `AI-001`..`AI-043` contracts (`MatMul`, `Quantize`, `E3105`..`E3109`).
- Preserves `rt_backward` 5-argument ABI and PE stub layout offsets (`PE_STUB_BACKWARD = 16384`, `PE_SLOT_SIZE_BACKWARD = 4096`).

## 9. Migration

No migration required.

## 10. Validation Plan

- Existing AI suite (`AI-001`..`AI-043`) at `-O0`, `-O1`, `-O2`, `-O3` on `macos-arm64`.
- New registered positive fixtures (`tests/strict_v2/test_autodiff_aot_mlp.vri`):
  - 2-layer MLP (`pred = (x ** w1 + b1).relu() ** w2 + b2`, `diff = pred - target`, `loss = diff * diff`, `loss.backward()`): all 6 parameter/input gradients checked against BOTH closed-form analytic formulas AND central finite differences `(L(p+eps) - L(p-eps)) / (2*eps)`.
  - Self-fan-out (`a * a`, `a + a`, `a - a`), unary `-a`, alias (`var alias_a = a`), rebinding inside `train:`, unreachable dead node (`E3109` negative fixture), repeated backward isolation, and multi-step SGD loss decrease.
- New registered negative fixtures: `f64` elementwise in `train:` (`E3106`), tensor shape mismatch (`E3014`), unreachable value `.grad` (`E3109`), and non-ARM64/x86-64 target (`E3108` via `riscv64`/`wasm32`).
- Cross-target codegen verification for `linux-x86_64` and `windows-x86_64` (PE slot check + `objdump`).
- Full 3-stage fixed-point bootstrap (`RAW Stage-2 == Stage-3`) and `./run_tests.sh closure-audit perf` (`<= 360 MiB`).

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Register clobbering in ARM64/x86-64 `rt_backward` elementwise loop | Medium | High | Reuse preserved registers already saved by `emit_lir_rt_backward_stub*`; test across `-O0`..`-O3` with finite-difference oracles |
| PE stub overflow (`> 4096 B`) | Low | High | Keep elementwise loop unified and compact (~220 B x86); build a `windows-x86_64` PE binary to assert `pe_verify_and_pad_slot` |
| Pass 5/6 inference mismatch for nested tensor expressions | Medium | Medium | Propagate both `TypeKind.Tensor` and `tdesc`/type string across `BinOp`, `UnaryMinus`, `MethodCall(.relu())`, `VarDecl`, `ConstDecl`, `Assign` |

## 12. Rollback Strategy

Revert the compiler source edits and regenerate `compiler/generated/virc.vri` via `python3 tools/sync_virc.py`; restore prior promoted `./bin/virc` if needed.

## 13. Exit Criteria

- [x] Capability matrix documented and implemented across Pass 5/6, `ast_to_mir`, ARM64, and x86-64.
- [x] Positive 2-layer MLP + finite-difference + alias/fan-out/repeat/SGD test and negative fixtures pass at `-O0`..`-O3` on `macos-arm64`; `linux-x86_64`/`windows-x86_64` codegen verified (hardware runtime explicitly labeled `BLOCKED`); `riscv64`/`wasm32` fail closed with `E3108`.
- [x] Bit-exact `RAW Stage-2 == Stage-3` bootstrap, version bump (`2026.2.52`), `./bin/vir-lsp` & `./bin/viron` rebuilt, `closure-audit perf` within budget.
- [x] Accepted verification REPORT generated and linked; `VIRC-ISS-0108` closed.

## 14. Related Papers

- `VIRC-ISS-0108` — source issue.
- `VIRC-ISS-0018` / `VIRC-RPT-0050` — baseline static dense f32 matmul AD.
- `VIR-SPC-0018` §26.4 — native AOT autodiff specification.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-08 | Authored and activated bounded native AOT autodiff expansion plan for `VIRC-ISS-0108` |
| 2026-12-08 | Completed implementation and verification (`VIRC-RPT-0136`, `virc 2026.2.52`) |
| 2026-12-08 | Linked VIRC-RPT-0136 |
