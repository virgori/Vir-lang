---
id: "VIRC-RPT-0067"
type: "REPORT"
domain: "VIRC"
title: "Tensor AI conformance registry and evidence verification"
status: "ACCEPTED"
created: "2026-10-12"
updated: "2026-10-12"
owners:
  - "compiler"
  - "tests"
components:
  - "tensor"
  - "autodiff"
  - "quantize"
  - "q8-0"
  - "conformance"
  - "diagnostics"
  - "ci"
related:
  issues:
    - "VIRC-ISS-0020"
  plans:
    - "VIRC-PLN-0050"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "tensor"
  - "conformance"
  - "reproducibility"
  - "verification"
---

# VIRC-RPT-0067 — Tensor AI conformance registry and evidence verification

## 1. Executive Summary

VIRC-ISS-0020 is resolved. The active tensor/AI surface now has 41 `AI-*`, 11
`Q80-*`, and 6 `TENSOR-INDEX-*` registered contracts with owner, target, and
optimization metadata. AI-002 is executable against the approved public
`.grad` contract instead of remaining blocked. Stable diagnostic codes and
structured location/artifact observations replace stale prose-only oracles.

The self-hosted `vir-test` runner remains compatible with four-column
manifests, can require closure metadata, and emits stable machine TSV outcome
categories. Checked-in mutation controls prove compile, runtime, stdout,
diagnostic, artifact, unsupported-target, and Q8 structural oracles fail
closed. Focused Group 26 passed 258/258 on macOS ARM64; accepted reports retain
the corresponding Linux x86-64 O0–O3 evidence.

## 2. Source Issues

- VIRC-ISS-0020

## 3. Source Plans

- VIRC-PLN-0050

## 4. Implementation Summary

- Extended the native manifest parser with optional `owner`, `targets`, and
  `opt_levels` columns and added `--require-metadata` validation.
- Added `--machine` `RESULT`/`SUMMARY` TSV records with stable failure
  categories, including an explicit unsupported-target category.
- Expanded the canonical manifest from five executable AI rows plus one
  blocked row to 41 executable AI rows, while retaining 11 Q8_0 and six tensor
  indexing contracts.
- Replaced AI-002 with the public-gradient runtime fixture and registered the
  E3109 pre-backward negative.
- Canonicalized infer/train block endings and attached stable diagnostic codes
  to direct negative fixtures.
- Added runner outcome mutations and a Q8_0 O0–O3 scoped dispatch/opcode plus
  `--no-simd` mutation gate.
- Registered the AI O0–O3 matrix and the new mutation/structural gates in Group
  26 without introducing Python orchestration.

## 5. Changes by Component

### `tools/vir-test/`

- change: backward-compatible seven-column manifest parsing, metadata
  enforcement, and machine outcome records;
- reason: closure evidence could not safely scrape localized/colorized prose;
- impact: existing four-column manifests still pass filter regressions, while
  closure suites can fail on missing ownership or scope metadata.

### `tests/spec_gap_contract/` and `tests/strict_v2/`

- change: complete tensor/AI registration, stable code/location oracles,
  canonical fixtures, and executable AI-002;
- reason: the 2026-10-03 inventory was stale after approved dense tensor,
  autodiff, quantization, and Q8 implementations landed;
- impact: one canonical registry now covers dtype, rejected syntax, indexing,
  shape, alignment, matmul/FMA, infer/train/backward/grad, and quantization.

### `tests/test_vir_test_machine_outcomes.sh`

- change: deliberate stdout, runtime, compile, diagnostic, artifact, target,
  and metadata mutations;
- reason: a green happy path alone does not prove the oracle catches defects;
- impact: every critical machine outcome category has a fail-closed control.

### `tests/test_q80_codegen_contract.sh`

- change: default and `--no-simd` O0–O3 execution parity, function-scoped
  `q80Gemv` dispatch checks, and paired-double opcode observations;
- reason: a whole-artifact opcode search can produce false positives;
- impact: default dispatch targets `q80GemvSimd`, scalar control targets
  `q80GemvScalar`, and the observed `fmul.2d`/`fadd.2d` pair disappears under
  the scalar mutation.

### `run_tests.sh`

- change: Group 26 runs all AI rows at O0–O3 with required metadata, retains
  Q80 O0–O3, and invokes both new mutation gates;
- reason: registered rows must remain in the normal repository test entry;
- impact: the focused group is a reproducible release/CI entry point.

## 6. Deviations from Plan

The current macOS ARM64 host had neither a native Linux x86-64 executor nor the
pre-provisioned `alpine:latest` Docker image, so the focused Group 26 run
reported the x86 runtime gate as `SKIP-CONTRACT` rather than downloading
infrastructure or misreporting PASS. Cross-target closure uses the existing
accepted O0–O3 evidence in VIRC-RPT-0001 (Q8_0), VIRC-RPT-0050 (autodiff), and
VIRC-RPT-0066 (dense tensor SIMD). No compiler or language behavior was changed
by this plan.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| `VIRC=./bin/virc-tensor-q8-candidate BOOTSTRAP_VIRC=... ./run_tests.sh 26` | PASS | 258/258 on macOS ARM64; Linux x86 runtime explicitly skipped because the local executor/image was unavailable |
| `bin/vir-test ... --filter AI --opt-level -O0..-O3 --require-metadata` | PASS | 41/41 at each level; 164 executions, 0 blocked; AI-002 passes |
| `bin/vir-test ... --filter Q80 --opt-level -O0..-O3 --require-metadata` | PASS | 11/11 at each level; 44 executions |
| `bin/vir-test ... --filter TENSOR --opt-level -O0..-O3 --require-metadata` | PASS | 6/6 at each level; 24 executions |
| `tests/test_vir_test_machine_outcomes.sh` | PASS | all deliberate oracle mutations failed with their expected machine category; missing metadata exited 2 |
| `tests/test_q80_codegen_contract.sh` | PASS | O0–O3 output parity; default dispatch `q80GemvSimd`, scalar dispatch `q80GemvScalar`; vector pair count 1/1 versus 0/0 |
| `tests/test_vir_test_filter_regression.sh` | PASS | old four-column manifest parsing and all six Virgex/filter gates retained |
| native `vir-test` build with compiler 2026.1.19 and 2026.1.23 | PASS | both compilers built `tools/vir-test/src/main.vri` |
| `bash -n` and task-scoped `git diff --check` | PASS | runner and shell syntax clean |
| `./paper validate`; `./paper registry --check` | PASS | 306 production papers after report registration |

Evidence identity:

- source revision: `40746bb560b52cba2f57ffa6adb1bc3d6d4471cd` plus the
  issue-scoped working-tree diff;
- compiler: `virc 2026.1.23 (self-hosted)`, SHA-256
  `b6bb7c8afd4b902ce465ec25af9d8ddfc2644f98e74b8e45994181adc4f62294`;
- native runner SHA-256:
  `3bb04922b307902b851eecc4004cf393155c60581c2299d470878d84715a4762`;
- manifest SHA-256 before the final paper-only lifecycle edits:
  `114e3e287a318be469cdad221058510f68483104e48bafde8eaa208eb209629a`.

### Regression

The runner's manifest extension did not regress the memory-contract/filter
suite. Direct negative fixtures continue to run through `run_test_in_group`,
and the same capabilities now have registered manifest identities. No expected
numeric output was weakened to match implementation behavior.

### Conformance

- VIR-SPC-0017/0018 v3.2.0 authorize public `value.grad`; AI-002 is therefore
  executable and no longer blocked.
- Stable error codes are asserted for every registered negative. Structured
  location fields are asserted where the compiler emits them; late E3106,
  E3107, and E3109 lowering diagnostics are code- and no-artifact-gated.
- Q8_0 codec/view/lifetime/runtime coverage remains independent from dense
  tensor semantics and includes a checked-in `--no-simd` structural mutation.
- Unsupported local infrastructure is represented explicitly rather than
  counted as PASS.

## 8. Acceptance Criteria

Mapping 1:1 với ISSUE:

- [x] Every active tensor/AI requirement maps to an owned, scoped registered
  row with a canonical fixture and deterministic oracle.
- [x] Diagnostic negatives use stable error codes, structured locations where
  emitted, and no-artifact checks; prose remains only for normative rejected
  syntax.
- [x] Supported dtype, rejected syntax, shape, alignment, `**`, `><`, infer,
  train, backward/grad, and quantize fixtures use canonical Vir syntax.
- [x] Independent Q8_0 codec/view/lifetime, scalar/SIMD/GEMV/GEMM,
  `--no-simd`, and scoped dispatch/opcode gates are registered and green.
- [x] AI-002 is enabled only after VIR-SPC-0017/0018 v3.2.0 and accepted
  VIRC-RPT-0050 established the public `.grad` contract.
- [x] Machine output distinguishes compile failure, runtime nonzero, stdout
  mismatch, diagnostic mismatch, unsupported target, timeouts, and artifact or
  structural mismatches.
- [x] Mutation controls prove the critical numeric, diagnostic, artifact,
  target, metadata, dispatch, and opcode oracles fail closed.
- [x] Group 26 runs the supported O0–O3 matrix and this report retains command,
  compiler revision/hash, structural artifact observation, and results; prior
  accepted reports retain Linux x86-64 execution evidence.
- [x] VIRC-PLN-0050 and this accepted report link the source ISSUE.

## 9. Known Limitations

- The local 2026-10-12 verification did not execute Linux x86-64 because no
  supported executor or preloaded container image was available. It failed
  visible as a skip; accepted reports named above retain the cross-target
  evidence.
- `vir-test --machine` appends TSV records to the existing human output rather
  than replacing it; consumers should select lines beginning with `RESULT` or
  `SUMMARY`.
- Target/optimization metadata is descriptive and required by the closure
  invocation; automatic per-row scope scheduling remains the responsibility of
  Group 26/CI orchestration.

## 10. Remaining Work

None for VIRC-ISS-0020. Compiler capability expansion remains in its existing
implementation issues and is not test-integrity work.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- VIRC-ISS-0020
- VIRC-PLN-0050
- VIRC-SPC-0005
- VIRC-SPC-0007
- VIR-SPC-0017
- VIR-SPC-0018
- VIRC-RPT-0001
- VIRC-RPT-0050
- VIRC-RPT-0066

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-12 | Accepted tensor/AI conformance registry, machine outcome, mutation, and O0–O3 verification evidence |
