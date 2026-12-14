---
id: "VIRC-ISS-0108"
type: "ISSUE"
domain: "VIRC"
title: "Native AOT autodiff capability is limited to static dense f32 matmul graphs"
status: "CLOSED"
severity: "S4"
priority: "P2"
created: "2026-11-17"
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
    - "STLB-ISS-0065"
    - "VIRC-ISS-0018"
  plans:
    - "VIRC-PLN-0117"
  reports:
    - "VIRC-RPT-0136"
supersedes: null
superseded_by: null
tags:
  - "ai"
  - "training"
  - "aot"
  - "capability-expansion"
---

# VIRC-ISS-0108 — Native AOT autodiff capability is limited to static dense f32 matmul graphs

## 1. Summary

Native reverse-mode autodiff currently covers static straight-line dense f32
matmul graphs. Broader operators, differentiable function calls, additional
dtypes and reverse control flow have no verified capability in this intake.
Track a bounded expansion needed by practical training workloads.

## 2. Context

VIR-SPC-0018 §26.4 requires AOT derivative generation and permits targets to
reject unsupported capabilities. VIRC-ISS-0018 and VIRC-RPT-0050 closed the
declared static f32 matmul capability. This follow-up does not reopen that
accepted work or classify deliberate capability diagnostics as miscompilation.
Higher-order derivatives, custom gradients and implicit runtime tracing remain
outside the active contract.

## 3. Expected Behavior

An approved follow-up plan defines a finite operator/dtype/target matrix needed
by a reproducible training example, implements its typed reverse rules and
publishes supported and rejected cases. Any unsupported path must remain
fail-closed; no implicit runtime graph fallback is allowed.

## 4. Actual Behavior

`emit_aot_backward` in `compiler/src/lower/ast_to_mir/calls.vri` restricts
backend architectures to ARM64 and x86-64, rejects marked dynamic control flow
with E3107 and requires dense f32 matmul metadata with E3106. It emits direct
matmul derivative calls and separate SSA gradient values. Chain, fan-out and
repeated-backward fixtures pass. No general neural-network differentiability
claim follows from these results.

## 5. Reproduction

Run the registered AI contracts on the local host:

```sh
/tmp/vir-ai-status-runner --manifest tests/spec_gap_contract/manifest.tsv \
  --fixtures tests/spec_gap_contract --virc ./bin/virc --target macos-arm64 \
  --filter AI --opt-level -O0 --require-metadata --verbose
```

Repeat with `-O3`. Rebuild the temporary native runner using the command in
the evidence README when it is absent. AI-011 checks rectangular chains,
fan-out and repeated backward; AI-012 and AI-014 check the rejected dynamic
control-flow and f64 capabilities.

## 6. Evidence

- `docs/evidence/acceptance-2026-11-17/ai-ml-issue-intake/README.md` records
  revision, compiler identity, commands and limitations.
- Stored `vir-ai-status-O0.log` and `vir-ai-status-O3.log`: each exit 0,
  43 PASS, 0 FAIL, 0 BLOCKED on macOS ARM64, compiler 2026.2.33.
- `compiler/src/lower/ast_to_mir/calls.vri`, `emit_aot_backward`:
  architecture, dtype, graph and direct reverse emission gates.
- `tests/strict_v2/test_autodiff_aot_graph.vri` and the associated negative
  fixtures in `tests/spec_gap_contract/manifest.tsv`.

## 7. Scope

### Affected

- Native first-order AOT differentiation capabilities needed for training.
- Typed operator/dtype coverage, reverse control flow and target verification.

### Not affected / Unknown

- Existing static f32 matmul correctness is passing in the local intake.
- STLB training orchestration is separately owned by STLB-ISS-0065.
- Quantize allocation hardening remains VIRC-ISS-0107; INT4 acceleration is
  an optional performance optimization, not established as a defect here.
- Runtime results on Linux, Windows, GPU, RISC-V and Wasm were not rerun.

## 8. Impact

Training programs requiring operators beyond matmul cannot rely on the native
AD capability as a general training engine. Severity S4 records an enhancement
and capability investigation; P2 requests planned follow-up without alleging
a regression in the previously accepted subset.

## 9. Preliminary Analysis

- CONFIRMED: active backward lowering and registered fixtures expose the
  static f32 matmul subset and explicit unsupported-capability checks.
- OBSERVED: all 43 AI contracts pass at O0 and O3 on the local host.
- HYPOTHESIS: a bounded set of loss, reduction and activation derivative rules
  will enable a useful end-to-end training example; the plan must select and
  justify that set rather than assume universal differentiability.
- NOT_VERIFIED: derivative correctness for additional operators/dtypes or
  dynamic reverse CFGs, and cross-target execution beyond the local host.

## 10. Acceptance Criteria

- [x] Approve and document a bounded operator/dtype/target capability matrix
  under the existing AOT contract, including explicit unsupported cases.
- [x] Demonstrate a training dependency graph beyond pure matmul with native
  first-order gradients checked against analytic or finite-difference oracles.
- [x] Verify shape, alias/mutation, gradient observation, fan-out and repeated
  backward semantics for each newly supported operation.
- [x] Implement or explicitly defer reverse control flow and extra dtypes in
  the capability matrix; retain stable diagnostics for unsupported cases.
- [x] Register positive and negative regressions in `./run_tests.sh` via the
  owning suite, execute O0–O3 for claimed targets and label blocked targets.
- [x] Link an accepted verification REPORT before closure; any compiler
  implementation must satisfy the repository versioning completion gate.

## 11. Related Papers

### Issues

- VIRC-ISS-0018 — accepted static dense f32 matmul AD baseline.
- STLB-ISS-0065 — end-to-end library training integration.

### Plans

- VIRC-PLN-0117 — bounded native AOT autodiff expansion plan (`ACTIVE`).

### Reports

- VIRC-RPT-0136 — accepted verification report (`virc 2026.2.52`, 54/54 AI contracts O0–O3 PASS, bit-exact fixed-point bootstrap).
- VIRC-RPT-0050 is historical baseline evidence.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-17 | Opened a capability-expansion follow-up with source evidence and passing O0/O3 baseline; preserved the accepted scope of VIRC-ISS-0018 |
| 2026-11-17 | Linked VIRC-ISS-0018 |
| 2026-11-17 | Linked STLB-ISS-0065 |
| 2026-12-08 | Linked VIRC-PLN-0117 and moved to IMPLEMENTING |
| 2026-12-08 | Verified bounded AOT autodiff expansion (`VIRC-RPT-0136`, `virc 2026.2.52`) and closed issue |
| 2026-12-08 | Linked VIRC-PLN-0117 |
| 2026-12-08 | Linked VIRC-RPT-0136 |
