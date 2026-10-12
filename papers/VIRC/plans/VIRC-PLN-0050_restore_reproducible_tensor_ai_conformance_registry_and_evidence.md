---
id: "VIRC-PLN-0050"
type: "PLAN"
domain: "VIRC"
title: "Restore reproducible tensor AI conformance registry and evidence"
status: "COMPLETED"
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
  plans: []
  reports:
    - "VIRC-RPT-0067"
supersedes: null
superseded_by: null
tags:
  - "tensor"
  - "test-debt"
  - "conformance"
  - "reproducibility"
---

# VIRC-PLN-0050 — Restore reproducible tensor AI conformance registry and evidence

## 1. Objective

Restore VIRC-ISS-0020 as a reproducible, self-hosted tensor/AI conformance gate:
each active requirement has an owned manifest row, a canonical fixture, a
deterministic oracle, an explicit target/optimization scope, and retained
machine-readable evidence. Enable the stale AI-002 row against the approved
public `.grad` contract and preserve the already-restored Q8_0 coverage.

## 2. Source Issues

- VIRC-ISS-0020

## 3. Scope

### In Scope

- tensor dtype, syntax, indexing, shape, alignment, `**`, `><`, `infer`,
  `train`, `.backward()`, `.grad`, and generic `quantize` registry coverage;
- current Q8_0 codec, malformed-view, ownership/lifetime, scalar/SIMD,
  GEMV/GEMM, `--no-simd`, and scoped opcode gates;
- stable diagnostic-code and structured location/member/receiver oracles;
- native `vir-test` machine output that separates compile, runtime, stdout,
  diagnostic, timeout, unsupported-target, and blocked-contract outcomes;
- mutation controls for numeric, diagnostic, artifact, and structural oracles;
- Group 26 registration, supported ARM64/Linux-x86_64 O0–O3 execution, and
  checked-in evidence referenced by the completion REPORT.

### Out of Scope

- changing VIR language specifications or widening compiler capabilities;
- repairing compiler semantics exposed by a new conformance row; such defects
  require separate ISSUEs and remain visible as failing evidence;
- Gemma application behavior or any application-specific model integration;
- unsupported-target implementation beyond deterministic fail-closed results.

## 4. Current Architecture

Group 26 mixes direct `run_test_in_group` calls with filtered rows from the
four-column `tests/spec_gap_contract/manifest.tsv`. Direct negative fixtures
often carry no stable diagnostic oracle, while the manifest has no owner,
target, or optimization columns. `vir-test` distinguishes failure causes in
human-readable text, but its saved baseline retains only ID, kind, and status.

The dense tensor, SIMD, autodiff, generic quantization, and Q8_0 compiler work
has advanced since the 2026-10-03 audit. In particular, VIR-SPC-0017/0018
v3.2.0 and VIRC-RPT-0050 define and implement public `value.grad`, while AI-002
is still recorded as blocked. Q80-001–011 and their fixed fixtures are present
and run O0–O3; Linux x86-64 is gated by a native host or a pre-existing Docker
image. Canonical tensor-index negatives are also present but use prose-heavy
oracles.

## 5. Proposed Architecture

1. Extend the native manifest model with optional owner, target-scope, and
   optimization-scope fields while retaining compatibility with existing
   four-column manifests.
2. Add stable diagnostic predicates and structured machine-result output to
   `vir-test`; retain one result record per selected row with an explicit
   outcome category.
3. Register the active tensor/AI contract in one canonical manifest surface,
   reusing existing fixtures where valid and adding only missing focused
   fixtures.
4. Replace AI-002's obsolete blocked entry with a `.grad` runtime contract and
   explicit pre-backward negative diagnostic coverage.
5. Add deterministic mutation/self-tests that prove stdout, exit, diagnostic,
   no-artifact, and scoped structural gates fail when their observed result is
   altered.
6. Make Group 26 run the manifest matrix and write versioned TSV/JSON evidence
   containing command, compiler version/revision, target, optimization, result,
   and artifact/structural observations.

## 6. Design Decisions

### Decision 1 — One registered source of truth

**Decision:** Make manifest rows authoritative for tensor/AI contract identity
and metadata. Direct Group 26 smoke tests may remain, but closure claims must
point to registered rows.

**Rationale:** The issue is about reproducibility and traceability; shell call
presence alone cannot express ownership or execution scope.

**Alternatives considered:** infer metadata from filenames or shell position.

**Trade-offs:** Some fixtures are exercised twice until direct smoke coverage
can be simplified in a later cleanup.

### Decision 2 — Stable machine outcome categories

**Decision:** Machine output records a stable category independent of localized
human prose. Diagnostic checks prefer error code and structured fields.

**Rationale:** Reports and CI need to distinguish a compiler rejection from an
oracle mismatch or unsupported target without scraping colored text.

**Alternatives considered:** Preserve human output only, or make prose strings
the machine API.

**Trade-offs:** The runner and its regression fixtures gain a small schema that
must remain backward compatible.

### Decision 3 — Evidence without network assumptions

**Decision:** Native macOS ARM64 evidence is mandatory on the current host;
Linux x86-64 runs natively or through an already available container and is
reported as unsupported/skipped with a machine reason when unavailable.

**Rationale:** A closure gate must be deterministic in restricted/offline
environments and must not silently treat unavailable infrastructure as PASS.

**Alternatives considered:** Pull a container image during the test run.

**Trade-offs:** Full cross-target evidence may require a CI host with the image
pre-provisioned.

## 7. Implementation Plan

### Phase 1 — Registry and runner contract

- files/modules: `tools/vir-test/src/{manifest,oracle,reporter,main}/**`, runner
  fixtures, and documentation;
- changes: parse optional metadata, emit stable machine result categories, and
  add stable diagnostic-code/field predicates;
- dependencies: the existing self-hosted `vir-test` module registry and current
  compiler diagnostic JSON/text contract;
- expected result: old four-column manifests continue to run; the tensor/AI
  manifest exposes reproducible scoped metadata and machine output.

### Phase 2 — Canonical tensor/AI matrix

- files/modules: `tests/spec_gap_contract/manifest.tsv`, tensor/AI fixtures,
  `tests/test_tensor_negative.sh`, Q8_0/x86 structural scripts;
- changes: enable AI-002, register missing dense/autodiff/quantize/alignment
  rows, replace prose-only negatives with stable codes/fields, and retain Q8_0
  coverage including `--no-simd` and scoped opcode checks;
- dependencies: VIR-SPC-0017/0018 §26 and accepted VIRC-RPT-0001/0050/0066;
- expected result: every active requirement maps to a deterministic row.

### Phase 3 — Mutation and CI evidence

- files/modules: Group 26 in `run_tests.sh`, runner regression scripts, evidence
  directory, and REPORT;
- changes: execute O0–O3 supported-target scopes, run mutation controls, retain
  command/compiler/artifact/result metadata, and document unavailable targets;
- dependencies: phases 1–2 green on the current compiler;
- expected result: a reproducible closure gate and accepted evidence report.

## 8. Compatibility

- No source-language, parser, ABI, LSP, or stdlib behavior change is intended.
- Existing four-column manifests remain valid.
- New manifest columns and machine-result fields are append-only.
- Previously unregistered failing compiler behavior remains visible and is not
  normalized by weakening expected results.

## 9. Migration

Existing manifest rows need no migration. Tensor/AI rows receive explicit
metadata; consumers that read only the first four TSV columns remain valid.

## 10. Validation Plan

- compile `tools/vir-test/src/main.vri` through its nearest `module.list`;
- native runner regression tests for each outcome category and compatibility;
- focused tensor/AI manifest run on macOS ARM64 at O0–O3;
- Q8_0 `--no-simd`, malformed-view/lifetime, GEMV/GEMM, and scoped opcode gates;
- Linux x86-64 O0–O3 when the supported execution environment is available;
- mutation tests that deliberately falsify expected stdout, exit, diagnostic,
  artifact, and opcode observations;
- `./run_tests.sh 26`, `./paper validate`, `./paper registry --check`, and
  task-scoped `git diff --check`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Dirty worktree causes unrelated edits to be overwritten | Medium | High | Restrict patches to issue-owned rows/files and inspect task-scoped diffs before every phase. |
| Existing compiler defect is exposed by registration | Medium | Medium | Keep the row failing, open/link a separate implementation ISSUE, and do not weaken the oracle. |
| Machine schema breaks existing scripts | Low | Medium | Make output opt-in and preserve existing human summary/default CLI. |
| Structural opcode search matches unrelated code | Medium | High | Scope inspection to named kernel/function bodies and prove it with a negative mutation/control. |
| x86 execution infrastructure is unavailable locally | Medium | Medium | Emit explicit unsupported-target evidence and require CI/native-host evidence before closure. |

## 12. Rollback Strategy

Revert the manifest metadata and runner extensions together, then restore the
previous Group 26 invocation. Fixed canonical fixtures and historical evidence
remain safe to keep. Never roll back to a blocked AI-002 claim once the active
SPEC and accepted implementation report remain in force.

## 13. Exit Criteria

- [x] every active tensor/AI requirement has an owned and scoped registered row;
- [x] diagnostic negatives use stable codes and structured fields;
- [x] AI-002 is executable against public `.grad` semantics;
- [x] Q8_0 and dense tensor structural/runtime matrices pass at supported scopes;
- [x] machine output and mutation controls prove distinct failure categories;
- [x] Group 26, paper validation, registry check, and task diff checks pass;
- [x] an ACCEPTED REPORT concludes `READY_FOR_CLOSE`;
- [x] VIRC-ISS-0020 reaches CLOSED only after accepted verification evidence.

## 14. Related Papers

- VIRC-ISS-0020
- VIR-SPC-0017
- VIR-SPC-0018
- VIRC-RPT-0001
- VIRC-RPT-0050
- VIRC-RPT-0066

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-12 | Created, reviewed, approved, and activated after current runner, manifest, specification, and accepted tensor implementation audit |
| 2026-10-12 | Completed after VIRC-RPT-0067 accepted the registered O0–O3 matrix and mutation evidence |
| 2026-10-12 | Linked VIRC-RPT-0067 |
