# O0 allocation issue intake — 2026-11-17

Issue: VIRC-ISS-0109. Evidence capture and static source inspection only.

## User report

`user-report.png` is the unchanged screenshot attached in this chat. It reports
an O0 self-build stuck near 2950/3293, PID 46168, about 98.9% CPU and 9.3 GB RAM,
with sampling attributed to Chaitin-Briggs allocation and large functions near
2950–2975 (`lir_func_to_mc_arm64` at 2966). It also reports cancellation and a
restart at default optimization, with an earlier default build of 3292 functions
finishing in about 8.6 minutes.

These statements are evidence of the supplied report. No original raw sample,
timing/RSS log, exact incident command or incident artifact hash is available.
Function totals differ, so a controlled O0/O1 ratio cannot be calculated.
The pictured cancellation/restart is historical context, not an instruction
to cancel or restart any current process.

## Intake snapshot

- HEAD: `1e3ffa9253050f5cee993573e78e7bd774c392d2`, pre-existing local changes.
- Current `./bin/virc --version`: `2026.2.33 (self-hosted)`.
- Current `bin/virc` SHA-256:
  `10f1a1a9c77100acceb77a20644a80a1d0b6bd1adeb7e3d7d4c0db6313f203b3`.
- Current `compiler/generated/virc.vri` SHA-256:
  `81b4dcb2afe705f46eb31208a1e26db4166bbd8766a1175a859b183ad4f28a55`.
- These identify the intake checkout, not necessarily the pictured build.

## Static checks

- `compiler/module.list` registers pipeline, liveness, interference and
  graph-coloring source modules; active canonical paths were inspected.
- `pipeline.vri:406-409` gates optional MIR optimization at level >=1.
- `pipeline.vri:552-569` runs native liveness and graph-color allocation.
- `backend/opt_backend.vri:478-480,508-510` bypasses optional LIR hooks at O0.
- `ir/lir/lir_interference.vri:153-233` enumerates overlapping live intervals.
- `ir/lir/lir_regalloc_color.vri` contains IRC and spill-rewrite reruns.
- `run_tests.sh` Group 1 invokes `tests/test_irc_contract.sh` and registers
  IRC structural fixtures; this intake did not execute the suite.

The source supports investigating optimizer/graph-size interactions. It does
not prove the pictured run was nonterminating or establish its dominant cost.
No O0/O1 self-build was launched and no current build process was altered.

## Candidate reproduction

```sh
./bin/virc compiler/generated/virc.vri -O0 -o /tmp/virc-o0-regalloc-repro
./bin/virc compiler/generated/virc.vri -O1 -o /tmp/virc-o1-regalloc-control
```

Future reproduction must retain exact input/binary hashes, target, elapsed
time, peak RSS, full logs and a fresh profile for the actual running PID.
