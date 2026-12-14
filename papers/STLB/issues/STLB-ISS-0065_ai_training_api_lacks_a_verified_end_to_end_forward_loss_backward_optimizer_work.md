---
id: "STLB-ISS-0065"
type: "ISSUE"
domain: "STLB"
title: "AI training API lacks a verified end to end forward loss backward optimizer workflow"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-11-17"
updated: "2026-11-20"
owners:
  - "stdlib"
components:
  - "ai.train"
  - "math.grad"
  - "math.optim"
  - "training-integration"
  - "tests"
related:
  issues:
    - "STLB-ISS-0064"
    - "VIRC-ISS-0108"
    - "VIRC-ISS-0117"
  plans:
    - "STLB-PLN-0055"
  reports:
    - "STLB-RPT-0054"
supersedes: null
superseded_by: null
tags:
  - "ai"
  - "training"
  - "autodiff"
  - "optimizer"
  - "end-to-end"
---

# STLB-ISS-0065 — AI training API lacks a verified end to end forward loss backward optimizer workflow

## 1. Summary

The AI training module advertises end-to-end neural-network training, but its
exported `train_step` only clips supplied gradients, schedules learning rate,
updates Adam and increments state. The function does not run forward, loss or
backward. A verified public workflow connecting these phases is missing from
the inspected training module and registered AI contract suite.

## 2. Context

Native train-block AD is an AOT static dense f32 matmul capability. The separate
library `math.grad` uses an explicit scalar Tape, while `ai.train` depends on
Tape and the flat parameter/gradient interfaces in `math.optim`. These surfaces
must not be assumed interoperable without a declared representation and
ownership contract. Restoring compilation is separately STLB-ISS-0064.

## 3. Expected Behavior

A documented public composition performs forward evaluation, scalar loss,
gradient production and optimizer updates for a small deterministic training
example. Specify who owns each phase and whether it uses native AOT tensor AD
or explicit library AD. The user can reproduce learning through public APIs.

## 4. Actual Behavior

- `stdlib/vir/ai/train.vri:226-252` accepts an existing Tape, parameter buffer
  and gradient buffer; the Tape argument is unused in the step body.
- That body calls clipping, `lr_schedule` and `adam_step`, then increments
  `state.step`. It contains no forward, loss or backward call despite its
  single-step comment describing all three phases.
- The header advertises epochs, batches and checkpoints, but this module
  exports configuration/state helpers, the update step, scheduling, clipping
  and losses rather than the illustrated full training driver.
- Direct checking currently fails first with E2115, so runtime training
  integration cannot be certified from this module in its present state.

## 5. Reproduction

```sh
sed -n '1,35p' stdlib/vir/ai/train.vri
sed -n '215,257p' stdlib/vir/ai/train.vri
./bin/virc stdlib/vir/ai/train.vri --check -q
rg -n '^AI-' tests/spec_gap_contract/manifest.tsv
```

Compare the advertised phases with the complete step body and exports. The
semantic command exits 1 with E2115. The AI manifest checks native AD and tensor
behavior; no selected row demonstrates the public training module learning a
model through forward/loss/backward/optimizer composition.

## 6. Evidence

- `stdlib/vir/ai/train.vri`: module header, loss helpers, TrainState,
  `train_step` implementation and export declarations.
- `stdlib/vir/math/grad.vri`: explicit Tape/Scalar AD surface.
- `stdlib/vir/math/optim.vri`: flat parameter/gradient optimizer interfaces.
- `tests/spec_gap_contract/manifest.tsv`, AI-002 and AI-011: native matmul AD
  correctness does not demonstrate library optimizer integration.
- `docs/evidence/acceptance-2026-11-17/ai-ml-issue-intake/README.md` and
  `train-check.log`: current snapshot and directly reproduced compilation block.

## 7. Scope

### Affected

- A bounded public training workflow, differentiation boundary, optimizer
  integration, state and examples for a deterministic learning task.
- Aligning API/documentation promises with implemented phase ownership.

### Not affected / Unknown

- Compilation/dependency/naming remediation belongs to STLB-ISS-0064.
- Broader compiler AD capability belongs to VIRC-ISS-0108.
- Distributed training, mixed precision, higher-order gradients and full
  checkpoint/resume infrastructure are not implicit closure requirements.
- Other modules may provide partial helpers; repository-wide absence of all
  training code is not claimed, and no training convergence was executed here.

## 8. Impact

The current exported update step cannot by itself deliver the advertised
end-to-end training behavior. Users must design undocumented phase composition
and gradient/parameter interchange. S2/P2 tracks the scoped functional gap
separately from the immediate public-module compilation failure.

## 9. Preliminary Analysis

- CONFIRMED: the complete inspected step body only consumes supplied gradients
  and updates the optimizer; its Tape argument is unused.
- OBSERVED: the module fails resolution before a runtime learning example can
  be checked; the registered AI baseline passes without exercising this API.
- HYPOTHESIS: a small explicit public composition can satisfy the learning
  workflow without a monolithic framework; select its design in a PLAN.
- NOT_VERIFIED: optimizer correctness, tensor/Tape interoperability, numerical
  convergence and target parity for this training composition.

## 10. Acceptance Criteria

- [x] Document and implement public phase ownership for forward, loss,
  backward and optimizer update; remove or correct misleading step promises.
- [x] Define parameter/gradient dtype, shape, ownership and lifetime contracts;
  distinguish native AOT tensor AD from explicit Tape AD without hidden tracing.
- [x] Run a deterministic learning fixture using the public modules and actual
  computed gradients; check one update against an analytic oracle and verify
  loss decreases across multiple steps.
- [x] Verify gradient reset/accumulation policy, step/learning-rate state and
  invalid-input behavior for the selected workflow.
- [x] Register that learning regression through `./run_tests.sh` and execute
  O0–O3 for each claimed target, preserving existing native AI regressions.
- [x] Link an accepted REPORT with exact commands and numerical evidence;
  explicitly defer unimplemented features instead of presenting them as ready.

## 11. Related Papers

### Issues

- STLB-ISS-0064 — public AI module conformance prerequisite.
- VIRC-ISS-0108 — compiler differentiation capability expansion when needed.
- VIRC-ISS-0117 — x86_64 `LIR_RT_FREE` compiler bug discovered during `linux-x86_64` verification.

### Plans

- STLB-PLN-0055

### Reports

- STLB-RPT-0054

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-17 | Opened from source inspection separating optimizer-only step behavior, compilation prerequisite and missing verified learning workflow |
| 2026-11-17 | Linked VIRC-ISS-0108 |
| 2026-11-17 | Linked STLB-ISS-0064 |
| 2026-11-20 | Linked STLB-PLN-0055 |
| 2026-11-20 | Closed as verified under STLB-PLN-0055 and accepted report STLB-RPT-0054 (`AI-046` & `AI-048` passing O0–O3 in `./run_tests.sh 26`). |
| 2026-11-20 | Linked STLB-RPT-0054 |
| 2026-11-20 | Linked VIRC-ISS-0117 |
