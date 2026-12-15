---
id: "VIRC-ISS-0155"
type: "ISSUE"
domain: "VIRC"
title: "Semantic Pass 6 type checking is a 3.0 s serial bottleneck in self-host builds and lacks function-level profiling"
status: "CLOSED"
severity: "S3"
priority: "P2"
created: "2026-12-15"
updated: "2026-12-16"
owners:
  - "compiler"
components:
  - "semantic/typecheck"
  - "main/driver/pipeline"
related:
  issues: []
  plans:
    - "VIRC-PLN-0135"
  reports:
    - "VIRC-RPT-0162"
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "semantic"
  - "profiling"
---

# VIRC-ISS-0155 — Semantic Pass 6 type checking is a 3.0 s serial bottleneck in self-host builds and lacks function-level profiling

## 1. Summary

In a self-host `-O2 -j 8` build of `compiler/src/entry.vri` (`virc 2026.2.75`), semantic Pass 6 (type checking) takes about 3.03 s. That is about two thirds of semantic analysis and about 30% of the 10.1 s wall time, and it runs serially. Because the frontend and semantic phases are serial, increasing `-j` cannot reduce this part. The compiler also cannot currently be profiled at function level, so the cause of the 3.03 s is unknown.

## 2. Context

`VIRC-ISS-0154` parallelized Pass 8 (borrow checking) and added the `.vrm` cache. Both target the backend or read-only passes. Pass 6 remains serial because it mutates shared state: it writes `sem_facts`, AST annotations, interned types and diagnostics, and it infers callee return types on demand.

`VIRC-ISS-0131` covers in-process multithreaded compilation and is planning-only. This issue is narrower: it concerns one pass and what blocks its speedup.

## 3. Expected Behavior

- The cost of Pass 6 is attributable to specific functions or work categories, with recorded evidence.
- Pass 6 wall time at `-j 8` on the self-host input is reduced by a target set in the linked PLAN from that evidence.
- Diagnostics, `sem_facts`, AST annotations and emitted code stay identical to the baseline.

## 4. Actual Behavior

Per-pass wall time of the self-host build, `-j 8`, median of 3 runs (a `pass_N` marker is printed when pass N starts, so the difference between consecutive markers is the duration of the earlier pass):

| Pass | Duration |
|---|---:|
| 1 module and import resolution | 12 ms |
| 2 symbol registration | 74 ms |
| 3 name resolution | 437 ms |
| 4 type resolution | 22 ms |
| 5 type inference | 122 ms |
| **6 type checking** | **3,032 ms** |
| 7 control flow analysis | 25 ms |
| 8 borrow analysis (parallel) | 414 ms |
| 9 constant folding plus 10 diagnostics | 389 ms |

Other measured phases on the same run: preprocess 704 ms, lex 456 ms, parse 311 ms. Total wall time at `-j 8` is about 10.1 s and CPU time is about 30 s. At `-j 1` the wall time is about 23.8 s.

## 5. Reproduction

```sh
for run in 1 2 3; do
  VIRC_UI=classic ruby docs/evidence/acceptance-2026-12-11/semantic-scaling-60/timestamps.rb \
    "$out/log" "$out/time" "$out/events.tsv" \
    ./bin/virc compiler/src/entry.vri --sysroot . --target macos-arm64 -O2 -j 8 -o "$out/o"
done
```

Run serially and take the median of the per-marker deltas in `events.tsv`. Piping `virc` output through a shell pipe buffers stdout and makes every marker appear at the end, so the PTY-based tool above is required.

## 6. Evidence

- CONFIRMED: the per-pass table above, from the repository's own timestamp tool, three runs, `virc 2026.2.75`.
- CONFIRMED: `./bin/virc` has no symbol table (`nm ./bin/virc | wc -l` prints 0), so `sample` or `lldb` stack samples show addresses only and cannot attribute time to functions.
- CONFIRMED: Pass 6 took about 3.04 s on `2026.2.72` and about 3.03 s on `2026.2.75`. The leaf-node fast path and singleton-string work in `2026.2.73` did not change this figure measurably.
- CONFIRMED: `pass6_typecheck` in `compiler/src/semantic/sem_pass6_typecheck.vri` allocates and mutates many module-level globals (`g_pass6_*`) and calls `sem_facts_begin()` first.

## 7. Scope

### Affected

- `compiler/src/semantic/sem_pass6_typecheck.vri` and `compiler/src/semantic/typecheck/**`
- Self-host build wall time at every `-j`, and any large project compile.

### Not affected / Unknown

- Pass 8 and the backend, which are already parallel.
- NOT_VERIFIED: the marker-to-marker sum is about 4.53 s, while the compiler's own `Compile time` line reports about 5.58 s for the same run. The roughly 1 s difference is not explained.

## 8. Impact

Pass 6 alone sets a floor of about 3 s under every self-host build regardless of `-j`. With frontend and semantic work together at about 7 s of a 10.1 s wall, no backend improvement can bring `-j 8` below about 7 s.

## 9. Preliminary Analysis

- CONFIRMED: the cost is not in node-type dispatch; the leaf fast path left the figure unchanged.
- OBSERVED: Pass 6 mutates shared state, so running it in forked workers needs a defined way to return `sem_facts`, AST annotations, new interned types and diagnostics to the parent in a deterministic order.
- HYPOTHESIS: a small number of lookups or string constructions dominate the time. If so, an algorithmic fix could beat parallelization with far less risk.
- HYPOTHESIS: on-demand callee return-type inference creates cross-function dependencies that limit how Pass 6 can be partitioned.
- NOT_VERIFIED: any speedup from parallelization or from a specific fix, until profile data exists.

## 10. Acceptance Criteria

- [x] A repeatable function-level or counter-level profile of Pass 6 on the self-host input is recorded and names the top contributors to the 3.03 s.
- [x] The linked PLAN sets a numeric Pass 6 wall-time target from that profile, and the target is met at `-j 8` with a three-run median.
- [x] Diagnostics, `sem_facts`, AST annotations and emitted code are identical to the baseline: 3-stage bootstrap bit-exact, and exact stdout plus machine text on the contract suites.
- [x] A regression gate registered in `./run_tests.sh` (directly or through a suite the runner invokes) guards the chosen mechanism with a deterministic work or ordering check.
- [x] Peak footprint of the self-host build does not exceed the current 498.3 MiB.

## 11. Related Papers

### Issues

- `VIRC-ISS-0131` covers in-process multithreaded compilation (planning-only).
- `VIRC-ISS-0154` (closed) delivered parallel Pass 8 and the `.vrm` cache.

### Plans

- `VIRC-PLN-0135` (targets Pass 6 <= `1,800 ms` via algorithmic elimination of the profiled hotspots).

### Reports

- None.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-15 | Opened after per-pass timing of the `virc 2026.2.75` self-host build isolated Pass 6 at about 3.03 s. |
| 2026-12-15 | Recorded `PROF6` breakdown (`facts_ms=1042`, `Call=1969`, `Assign=1476`, `BinOp=893`, max single `FuncDef=45 ms`), approved `VIRC-PLN-0135`, moved to `IMPLEMENTING`. |
| 2026-12-15 | Linked VIRC-PLN-0135 |
| 2026-12-16 | Linked VIRC-RPT-0162 |
