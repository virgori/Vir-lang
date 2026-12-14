---
id: "VIRC-ISS-0109"
type: "ISSUE"
domain: "VIRC"
title: "O0 compiler self build reports register allocation stalls and excessive memory use"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-11-17"
updated: "2026-12-07"
owners:
  - "compiler"
components:
  - "optimization-levels"
  - "pipeline"
  - "liveness"
  - "interference-graph"
  - "register-allocation"
  - "self-host"
  - "performance"
related:
  issues:
    - "VIRC-ISS-0002"
    - "VIRC-ISS-0081"
    - "VIRC-ISS-0123"
  plans:
    - "VIRC-PLN-0103"
    - "VIRC-PLN-0115"
  reports:
    - "VIRC-RPT-0123"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "o0"
  - "compile-time"
  - "memory"
  - "regalloc"
  - "scalability"
---

# VIRC-ISS-0109 — O0 compiler self build reports register allocation stalls and excessive memory use

## 1. Summary

An attached user report describes a compiler self-build at `-O0` making no
visible progress near register allocation item 2950/3293 while using about
98.9% CPU and 9.3 GB RAM. A preceding default-level build reportedly completed
3292 functions in about 8.6 minutes. Capture the O0 allocation scalability
problem for measurement and remediation; an infinite loop and its root cause
are not independently established by this intake.

## 2. Context

`-O0` is a supported compiler mode, not an invalid invocation. A workaround
using default O1 does not satisfy O0 usability. The current pipeline bypasses
optional MIR optimization and pre/post-RA LIR optimization hooks at level 0,
but still runs liveness and native graph-coloring allocation.

VIRC-ISS-0002 owns the previously completed IRC implementation, while
VIRC-ISS-0081 owns a separate, previously closed O0 ARM64 branch-range defect.
Neither historical closure proves compile-time or memory scalability of this
newer workload; this issue concerns allocation resource use rather than missing
IRC or branch encoding.

## 3. Expected Behavior

Valid large sources, including the compiler, can finish compiling at O0 with
documented and measured resource behavior. Allocator time and memory must not
become impractical solely because optional optimization was disabled. Any fix
must preserve O0 selection and correctness, without silently upgrading to O1
or imposing arbitrary semantic limits on valid source size or graph size.

## 4. Actual Behavior

The supplied screenshot reports:

- Self-build output/process reference `bin/virc.review_fix`, progress
  `2950/3293`, and PID `46168`.
- `sample` reportedly located time in Chaitin-Briggs allocation around
  functions 2950–2975, including `lir_func_to_mc_arm64` at ordinal 2966.
- Approximately 98.9% CPU and 9.3 GB RAM while progress appeared stuck.
- The O0 attempt was cancelled and a default-level build was restarted.
- A prior default-level build reportedly completed 3292 functions in ~8.6 min.

These are reported observations retained from the screenshot, not fresh local
measurements. The different function totals mean the runs are not yet a
controlled same-input comparison. No raw sample trace, full O0 elapsed time,
peak-RSS log, exit status, or incident binary/source hash was supplied.

## 5. Reproduction

Use identical compiler and source snapshots for the two invocations below,
retaining compiler logs and external elapsed-time/peak-RSS measurements:

```sh
./bin/virc compiler/generated/virc.vri -O0 -o /tmp/virc-o0-regalloc-repro
./bin/virc compiler/generated/virc.vri -O1 -o /tmp/virc-o1-regalloc-control
```

These are reproduction candidates using verified CLI flags, not commands
executed during this intake. First record revision, local diff, compiler/source
hashes, target and host. While the O0 build appears slow, retain a process sample
and per-function allocation observations; distinguish ongoing expensive work
from a nonterminating worklist. Do not reuse the screenshot PID.

## 6. Evidence

- `docs/evidence/acceptance-2026-11-17/o0-regalloc-intake/user-report.png`:
  original user-supplied screenshot, copied unchanged.
- `docs/evidence/acceptance-2026-11-17/o0-regalloc-intake/README.md`:
  intake provenance, current hashes, inspected paths and verification limits.
- `compiler/src/pipeline.vri:406-409`: optional MIR pipeline requires level >=1.
- `compiler/src/pipeline.vri:552-569`: function progress, pre-RA hook, liveness
  and `lir_allocate_registers_color` remain in the native allocation loop.
- `compiler/src/backend/opt_backend.vri:478-480` and `:508-510`: pre/post-RA
  hooks return unchanged input for level <1.
- `compiler/src/ir/lir/lir_interference.vri:153-233`: interval graph builder
  enumerates overlaps and stores adjacency, with an optional bit matrix.
- `compiler/src/ir/lir/lir_regalloc_color.vri`: IRC worklists and allocation
  reruns after spill rewrite are relevant profiling candidates.

## 7. Scope

### Affected

- O0 compile-time and peak-memory scalability for large native functions.
- Liveness, interval overlap graph construction, IRC worklists, spill rewrite
  and optional-pass interactions, as supported by subsequent profiles.
- A deterministic large-function regression and same-input self-build control.

### Not affected / Unknown

- Infinite looping, actual edge counts and the dominant hot function are not
  independently verified; function ordinals may change with source versions.
- Other targets and optimization levels have not been benchmarked in this intake.
- This does not reopen the accepted correctness scope of IRC or branch relaxation.
- No compiler implementation or language SPEC change is part of issue capture.

## 8. Impact

O0 may become impractical for large compiler builds and other large-function
debugging workloads due to CPU and memory demand. S2 reflects the reported
scoped slowdown with an O1 workaround; P1 requests near-term investigation.
There is no independently established broad compiler hang or data-corruption
claim in this intake.

## 9. Preliminary Analysis

- CONFIRMED: source gates skip the named optional optimizer hooks at O0 while
  native liveness/register allocation still executes.
- CONFIRMED: the interval builder enumerates overlapping interval pairs;
  heavily overlapping live ranges can require quadratic edge storage/work.
- OBSERVED: the screenshot contains the reported progress, sample summary,
  CPU/RAM values and default-level workaround; raw measurement logs are absent.
- HYPOTHESIS: larger unoptimized live ranges or spill-rewrite growth increase
  interference density and IRC work. Allocation retention and worklist behavior
  are alternative causes requiring profiling, not facts established by the image.
- NOT_VERIFIED: a true infinite loop, time/RSS regression ratio, exact incident
  source/binary identity, or whether optional cleanup alone resolves the problem.

## 10. Acceptance Criteria

- [x] Reproduce or conclusively explain the report with pinned same-input
  compiler/source hashes, target, full O0/O1 logs, elapsed time and peak RSS.
  (Evidence in `docs/evidence/acceptance-2026-11-28/o0-regalloc-scalability/` and `VIRC-RPT-0123`.)
- [x] Identify the dominant phase using profiling and per-function instruction,
  vreg, graph-size and allocation-round measurements; distinguish slow progress
  from nontermination and retain raw evidence.
  (`sample` + `objdump -d` proved 99.9% CPU in `get_edge -> vec_contains_rt` above `8,000` vregs plus $O(P \cdot (N+P))$ LIR Phi coalescing.)
- [x] Make the reported full self-build and a deterministic large-function O0
  regression complete within an explicit benchmark time/memory budget approved
  in the PLAN; publish before/after and O1 control measurements.
  (`-O0` self-build: `110.82 s`, `3.98 GiB` footprint, `2.88 GiB` RSS; `-O1` control: `154.25 s`, `4.49 GiB` footprint; large-function regression: `1.27 s`, `111 MiB` RSS.)
- [x] Preserve O0 semantics and CLI selection; do not mask the failure by
  silently enabling O1 or rejecting valid programs at arbitrary size limits.
  (`-O0` uses $O(N \log N)$ linear scan + mandatory sweep-line `lir_verify_func` without enabling `-O1` optimizers or size ceilings.)
- [x] Register the scalability regression through `./run_tests.sh` and verify
  existing IRC/coalescing/spill/liveness correctness tests on affected targets,
  including O0–O3 behavioral parity for the focused fixtures.
  (`tests/perf_contract/test_o0_regalloc_scalability.sh` registered in `./run_tests.sh 1` (`63/63 PASS`), `tests/test_irc_contract.sh` `7/7`, `irc_*.vri` `24/24` `-O0..-O3` parity, Group 3 `117/117`, Group 15 `39/39`.)
- [x] Record unexercised targets explicitly and link an accepted REPORT with
  regression results before closure; follow compiler versioning completion gates
  for any implementation change.
  (`VIRC-RPT-0123` ACCEPTED, `./bin/virc 2026.2.41` promoted with bit-exact `Stage-2 === Stage-3` fixpoint and version policy PASS.)

## 11. Related Papers

### Issues

- VIRC-ISS-0002 — historical production IRC implementation and regression scope.
- VIRC-ISS-0081 — separate historical O0 large-build branch-range failure.

### Plans

- `VIRC-PLN-0103`

### Reports

- `VIRC-RPT-0123`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CLOSED at the recorded original regression scope/target; no whole-repository or unexecuted-target certification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (VIRC-ISS-0109). |
| 2026-11-17 | Opened from user screenshot; preserved reported resource/progress data, inspected O0 pipeline gates, and separated unverified allocator-growth hypotheses from confirmed source facts |
| 2026-11-17 | Linked VIRC-ISS-0002 |
| 2026-11-17 | Linked VIRC-ISS-0081 |
| 2026-11-28 | Profiled pinned `virc 2026.2.40` `-O0`/`-O1` baselines (`sample` + `objdump -d` proved 99.9% CPU in `get_edge -> vec_contains_rt` above `n_nodes > 8,000`, plus quadratic O0 IG + MIR/LIR/bump-arena leaks); created and approved `VIRC-PLN-0103` (`IMPLEMENTING`). |
| 2026-11-28 | Linked VIRC-PLN-0103 |
| 2026-11-28 | Resolved and closed via `./bin/virc 2026.2.41` (`Stage-2 === Stage-3` bit-exact fixpoint, `-O0` self-build `110.82 s` / `3.98 GiB` footprint / `2.88 GiB` RSS, `-O1` control `154.25 s` / `4.49 GiB` footprint), registered `tests/perf_contract/test_o0_regalloc_scalability.sh` in `./run_tests.sh 1`, and published accepted `VIRC-RPT-0123`. |
| 2026-11-28 | Linked VIRC-RPT-0123 |
| 2026-11-29 | Linked VIRC-ISS-0123 |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
