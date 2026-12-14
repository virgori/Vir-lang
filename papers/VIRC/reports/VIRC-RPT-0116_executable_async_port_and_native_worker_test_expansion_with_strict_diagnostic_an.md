---
id: "VIRC-RPT-0116"
type: "REPORT"
domain: "VIRC"
title: "Executable async port and native worker test expansion with strict diagnostic and blocked accounting oracles"
status: "ACCEPTED"
created: "2026-11-19"
updated: "2026-11-19"
owners:
  - "compiler"
  - "runtime"
components:
  - "async-tests"
  - "port-tests"
  - "native-workers"
  - "test-oracles"
related:
  issues:
    - "VIRC-ISS-0105"
  plans:
    - "VIRC-PLN-0092"
  reports: []
supersedes: null
superseded_by: null
tags: []
---

# VIRC-RPT-0116 — Executable async port and native worker test expansion with strict diagnostic and blocked accounting oracles

## 1. Executive Summary

Added 34 Vir fixtures and registered real async/port/worker contracts in groups
22/23. Replaced synchronous/pass-through and import-only group registrations.
On host virc 2026.2.37, all five native worker tests pass at O0–O3. The full
28-row native manifest reports 14 PASS / 13 FAIL / 1 BLOCKED at every tier;
seven additional strict semantic rejection tests all FAIL. The suite now exposes
the known implementation gaps instead of presenting stub behavior as concurrency
conformance. VIRC-ISS-0105 remains OPEN; no compiler implementation is completed.

## 2. Source Issues

- VIRC-ISS-0105

## 3. Source Plans

- VIRC-PLN-0092

## 4. Implementation Summary

Created a source-adjacent test project and manifests, added strict diagnostic
inspection and independent oracle controls, registered the existing executor/
quiet BLOCKED rows, and corrected all-BLOCKED shell accounting. Compiler and
stdlib implementation are unchanged, so no compiler-version increment applies.
Evidence: `docs/evidence/acceptance-2026-11-19/async-contract-expansion/`.

## 5. Changes by Component

### `tests/async_contract/`

- Seven ASYNCCHECK cases cover declarations, nested await/yield, local liveness,
  borrow ending before suspension, cleanup syntax, task/wait, select and timeout.
  They are semantic/check-only cases, not coroutine execution certificates.
- ASYNCNEG checks cover await/await-pass context, E5011 live-borrow barriers,
  missing executor for task/quiet and invalid scalar wait/cancel operands.
- PORTCHECK/PORTNEG cover typed declarations, entity payload, recv/timeout,
  wrong payload type, suspension context/borrow barrier and strict legacy UFCS
  member/arity/type errors. PORTCOMPAT has executable FIFO/zero/negative/i64,
  capacity-one, wraparound and independent integer-queue expectations.
- Five WORKER cases invoke the verified existing thread.pool API. Callbacks
  check non-caller thread identity and exact per-job hit counts under a mutex.
  A condition-variable gate forces 2049 outstanding jobs beyond the initial
  1024 queue capacity. Other cases verify drain without wait_all, repeated
  create/join/free, zero-request normalization and repeated empty waits.
  Contexts outlive joined workers; callbacks allocate nothing and use no sleeps.
- A dedicated project module.list maps all 34 sources. No executor API/provider
  name, ABI, scheduler, public stdlib API or language specification is invented.
- The semantic-rejection harness requires exit 1, no artifact, structured error
  diagnostics with a nonempty non-Lexer/Parser phase, and feature terms in the
  diagnostic.message itself. Paths/source excerpts cannot satisfy the oracle.
- Six controlled compiler simulations validate that oracle: genuine classified
  diagnostics pass; filename-only match, parser error, missing phase, unexpected
  artifact and crash 139 fail. These qualify the harness, not the compiler.

### `run_tests.sh`, blocked metadata and integrity coverage

- Groups 22/23 invoke the new suites in min/full/individual modes. The old
  synchronous fixtures and import placeholder remain on disk as historical
  material, but no longer certify concurrency in those groups.
- The two existing ASYNC-003/009 BLOCKED rows now have owner/target/optimization
  metadata and are actually registered in group 22. PORTGAP-001 records the
  unqualified typed-MPSC/executor lifecycle contract explicitly in group 23.
- Fixed the summary adapter so nonzero exit explained solely by BLOCKED rows
  does not invent one extra failed test. Its crash/unexplained-exit and empty-run
  safeguards remain. Group 31's integrity script exercises the real adapter
  against the two real ASYNC BLOCKED rows and requires exactly two failures in
  the shell's failed/blocked counter. The regression passes.

## 6. Deviations from Plan

This is a user-authorized test expansion, not execution of the full implementation
plan. VIRC-PLN-0092 remains REVIEW and its phase-0 ABI/policy activation gates are
not bypassed. Undecided coroutine/executor lifecycle contracts remain BLOCKED.
Worker pool tests qualify an existing provider and do not make it a compiler
default or generic language-task executor. No normative spec was changed.

Early keyword-only negative oracles matched fixture filenames when unrelated
parser failures occurred. They were replaced by message-only structured
inspection and paired oracle controls. Development worker fixtures initially
redeclared already-imported extern helpers; that fixture error was corrected by
importing the verified rt.string_rt exports. Early probe logs are labelled
nonqualifying in the evidence README and are not compiler-defect evidence.

## 7. Verification

### Tests

Host runtime: macOS ARM64; compiler 2026.2.37. `identity.txt` records dirty-tree
source/executable hashes and HEAD. Commands are reproduced in the evidence README.

- Native manifest at O0/O1/O2/O3 with --machine --require-metadata -v: each
  exit 1, 14 PASS, 13 FAIL, 1 BLOCKED, TOTAL 28 (`native-O*.log`). All five
  WORKER cases execute and pass at every level. Four positive static controls,
  two E5011 rejection controls and three legacy UFCS rejection controls pass.
- Strict semantic rejection harness at every level: exit 1, PASS=0 FAIL=7
  (`semantic-O*.log`, stable JSON in `semantic-diagnostics-O*/`). Invalid
  await/yield/cancel/quiet forms are accepted or failure reasons do not establish
  the requested semantic/executor rejection. Parser and undefined-port failures
  do not qualify as successful context/ownership checks.
- `bash run_tests.sh 22`: exit 1, 12 PASS, 9 actual FAIL, 2 BLOCKED, TOTAL 23
  (`group22.log`). The shell table folds BLOCKED into its FAIL column (11).
- `bash run_tests.sh 23`: exit 1, 3 PASS, 11 actual FAIL, 1 BLOCKED, TOTAL 15
  (`group23.log`; table FAIL column 12).
- Oracle controls: exit 0, six successful controls (`oracle-controls.log`).
- `bash run_tests.sh 31`: exit 0, 16/16 PASS (`group31.log`). Its underlying
  integrity controls increase from 20 to 21 with exact BLOCKED accounting.
- Shell syntax, canonical syntax of all 34 new Vir fixtures and whitespace
  checks pass (`static-checks.log`). Actual workerQueueGrowth --check --json
  from /private/tmp using absolute entry/compiler paths succeeds
  (`alternate-cwd-check.json`), independently exercising nearest-registry use.
- Paper registry/schema/link validation passes (`paper-validation.log`).

### Regression

ISSUE 0105 → tests/async_contract native and semantic manifests → run_group_22
and run_group_23. These actual owner runs expose the missing behavior and return
nonzero. Failed positive fixtures retain their original expected acceptance or
stdout; they are not converted into expected compile failures.

Verification accounting → tests/boundary_contract/test_runner_integrity.sh →
run_group_31. Exact BLOCKED accounting executes and passes through the real
shell adapter, without replacing bin/vir-test with a fake executable.

### Conformance

ACTIVE VIR-SPC-0018 §§22–23 and VIR-SPC-0007 govern the suite; memory/borrow
expectations follow VIR-SPC-0005 and existing E5011 contracts. REVIEW
VIR-SPC-0028 does not become an activated ABI through this report. No coroutine
suspension/resume, MPSC, multi-executor or quiet-lifecycle conformance is claimed.

## 8. Acceptance Criteria

The source issue's full implementation acceptance criteria remain unresolved:

1. Prior recorded user policy decisions remain recorded; this report changes none.
2. ABI/lifecycle review and SPEC activation: NOT_COMPLETED; plan remains REVIEW.
3. Frame/poll/wake/completion/drop protocol: NOT_IMPLEMENTED by this work.
4. True task interleaving and live locals across suspension: NOT_QUALIFIED;
   nested-await check-only acceptance is not dynamic suspension evidence.
5. wait/await/cancel/select/timeout/quiet lifecycle: static and negative cases
   added, gaps exposed; dynamic lifecycle and exactly-once cleanup NOT_QUALIFIED.
6. Typed MPSC Copy/Move/full/close/timeout/cancel: source-form probes added;
   PORTGAP remains BLOCKED, runtime correctness NOT_QUALIFIED.
7. Borrow barriers: await/await-pass E5011 controls pass; recv case remains FAIL
   on unrelated undefined-port rejection. All-suspension coverage is incomplete.
8. Serial reference and multiple compatible executors: NOT_QUALIFIED; no provider
   ABI was fabricated to make a test green.
9. Native worker provider: five actual pool tests pass; coroutine exclusive poll,
   lost-wakeup freedom, migration and partial startup are NOT_QUALIFIED.
10. Capacity growth: native pool growth beyond 1024 is qualified; generic task
    registry growth and other default capacities remain NOT_QUALIFIED.
11. Absence/default/conflicting executor contracts: missing-executor negative
    probes added but FAIL; zero-overhead and conflicting-provider cases remain.
12. Legacy group registrations replaced and invalid-context tests now strict;
    two old BLOCKED policy rows are registered with metadata, but are still
    BLOCKED rather than passing executable coroutine contracts.
13. Target qualification: host native-worker behavior only; foreign execution
    and explicit unsupported-backend guarantees remain NOT_VERIFIED.
14. This accepted report and clean VPS checks record partial test progress;
    no compiler change/version increment or ISSUE closure is claimed.

## 9. Known Limitations

Check-only PASS does not prove async runtime. Native pool callbacks are not
coroutines and the existing integer-port compatibility surface is not typed
MPSC. The four compatibility-port runtime tests fail compilation at unresolved
send lowering, so their FIFO/wraparound behavior has not reached execution.
No sleep/timing-race oracle, cross-target runtime, allocator sharing proof,
concurrency stress certification or full min/full repository sweep is claimed.

## 10. Remaining Work

Implementation and policy/ABI work remain under already-open VIRC-ISS-0105 and
REVIEW VIRC-PLN-0092. The newly exposed failures match that existing scope; no
duplicate ISSUE is allocated and no acceptance criterion is falsely closed.

## 11. Conclusion

REQUIRES_FOLLOWUP

## 12. Related Papers

- VIRC-ISS-0105 and VIRC-PLN-0092 — source issue/plan.
- VIR-SPC-0018 §§22–23, VIR-SPC-0005/0007 — active contracts.
- VIR-SPC-0028 — REVIEW policy contract, not an activated executor ABI.
- VIRC-ISS-0093 — historical native worker-provider implementation evidence.
- VIRC-RPT-0114 — historical runner-integrity snapshot, extended here with
  BLOCKED-counter regression without reopening its false-PASS fixes.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-19 | DRAFT → REVIEW → ACCEPTED for the user-requested test expansion. Final tier and owner-group results, strict oracle controls and BLOCKED accounting are recorded. Conclusion REQUIRES_FOLLOWUP; VIRC-ISS-0105 remains OPEN and VIRC-PLN-0092 remains REVIEW. |
