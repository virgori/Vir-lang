---
id: "VIRC-RPT-0103"
type: "REPORT"
domain: "VIRC"
title: "Verified Pass 8 projection root partitioning and loop dataflow scalability report"
status: "ACCEPTED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "compiler"
  - "semantic"
components:
  - "borrow-analysis"
  - "path-overlap"
  - "loop-dataflow"
  - "compiler-performance"
  - "tests"
related:
  issues:
    - "VIRC-ISS-0028"
  plans:
    - "VIRC-PLN-0083"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "borrow-checker"
  - "pass8"
  - "projection"
  - "root-partition"
  - "loop-dataflow"
  - "scalability"
  - "verification"
---

# VIRC-RPT-0103 — Verified Pass 8 projection root partitioning and loop dataflow scalability report

## 1. Executive Summary

This report concludes the phase-2 scalability optimization of Semantic Pass 8 borrow
analysis tracked under `VIRC-ISS-0028` and governed by `VIRC-PLN-0083`. Following the phase-1
named-borrow scalability correction (`VIRC-ISS-0026` / `VIRC-RPT-0029`), functions containing
projections reverted to full-vector scans across all active loans and moved paths whenever
`g_pass8_has_proj_loans != 0`. Furthermore, loop fixed-point lattice transfers lacked
deterministic iteration and transfer counters.

We resolved these issues through root-owner hash indexing in `pass8_box`, eliminating
cross-variable overlap checks, and instrumenting loop fixed-point telemetry. All 149 memory
contract tests pass at `-O0`..`-O3`, all scaling gates pass through $N=1024$, and 3-stage
self-hosting fixed-point convergence was verified bit-for-bit.
Conclusion: `ready for closure (prior assessment)`.

## 2. Source Issues

- `VIRC-ISS-0028` ("Pass 8 projection overlap and loop dataflow need second-phase scalability optimization", `IMPLEMENTING` → `CLOSED`):
  Addressed unpartitioned full-vector scans during projection loan/move queries and uninstrumented
  loop fixed-point dataflow.

## 3. Source Plans

- `VIRC-PLN-0083` ("Pass 8 projection root partitioning and loop dataflow scalability", `ACTIVE` → `COMPLETED`):
  Governed root-owner indexing, candidate filtering, loop telemetry, and contract verification.

## 4. Implementation Summary

1. **Root-Owner Hash Partitioning in `pass8_box`**:
   Expanded `pass8_box` to 24 bytes (`[0]=vec`, `[8]=ht`, `[16]=root_ht`) with dynamically
   resized hash indexing (`pass8_root_map_*`). Root-owner bucket chains are maintained
   strictly across all mutators (`push`, `pop`, `swap_remove`, `truncate_to`, `set`,
   `copy_into`, `clone`).
2. **Elimination of Cross-Variable Overlap Scans**:
   Because two paths can overlap if and only if they share identical root owners, loan
   conflict checks (`pass8_conflicting_borrow_line`, `pass8_borrow_count`) and move checks
   (`pass8_is_moved`, `pass8_moved_line`) now query exclusively candidate nodes matching
   `target_root`. Across $N \in \{32..1024\}$ projection fixtures, cross-variable path
   overlap comparisons dropped to exactly zero (`overlap_checks = 0`).
3. **Deterministic Loop Lattice Telemetry**:
   Instrumented `pass8_walk_loop` with deterministic counters `loop_rounds` and `loop_state_ops`,
   verifying finite, monotonic convergence bounded at 1 round and 6 state operations across
   growing dependency chains.

## 5. Changes by Component

- `compiler/src/semantic/borrow/context.vri`:
  Implemented `pass8_root_owner`, `pass8_root_map_new`, `pass8_root_map_rehash`, `pass8_root_map_index_at`,
  `pass8_root_map_unindex_one`, `pass8_root_map_set_item_index`, and `pass8_box_first_root_node`.
  Updated all `pass8_box` mutators (`push`, `pop`, `swap_remove`, `truncate_to`, `set`) to maintain `root_ht`.
  Added `g_pass8_stat_loop_rounds` and `g_pass8_stat_loop_state_ops` counters.
- `compiler/src/semantic/borrow/paths.vri`:
  Consolidated `pass8_root_owner` into `context.vri` to avoid duplicate symbol definitions.
- `compiler/src/semantic/borrow/state.vri`:
  Updated `pass8_box_copy_into` to initialize and copy both `ht` and `root_ht`.
- `compiler/src/semantic/borrow/loans.vri`:
  Filtered loan candidates in `pass8_conflicting_borrow_line` and `pass8_borrow_count` using
  `pass8_box_first_root_node(..., pass8_root_owner(key))`.
- `compiler/src/semantic/borrow/moves.vri`:
  Filtered move candidates in `pass8_is_moved` and `pass8_moved_line` using
  `pass8_box_first_root_node(..., pass8_root_owner(key))`.
- `compiler/src/semantic/borrow/walk_loops.vri`:
  Instrumented fixed-point loop joins with `g_pass8_stat_loop_rounds` and `g_pass8_stat_loop_state_ops`.
- `compiler/src/semantic/sem_pass8_borrow.vri`:
  Emitted `loop_rounds` and `loop_state_ops` under `--borrow-stats` with fat string formatting.
- `compiler/src/rt/string_rt.vri`:
  Hardened `rt_itoa` buffer initialization to prevent `io.vri:eprint_str` fat-string heuristic collisions.
- `tests/perf_contract/test_borrow_checker_scaling.py`:
  Committed scaling test suite for independent borrows ($N=32..1024$), projection borrows ($N=32..1024$),
  and loop dependency chains ($N=8..128$).

## 6. Deviations from Plan

None. All implementation phases followed `VIRC-PLN-0083` Sections 5 and 7 without deviations.

## 7. Verification

### 7.1 Memory Contract Suite (`tests/memory_contract/manifest.tsv`)

The entire suite of 149 test fixtures was executed at all four compiler optimization levels:

| Optimization Level | Total Tests | Passed | Failed | Blocked | Success Rate |
|:---|:---:|:---:|:---:|:---:|:---:|
| `-O0` | 149 | 149 | 0 | 0 | **100%** |
| `-O1` | 149 | 149 | 0 | 0 | **100%** |
| `-O2` | 149 | 149 | 0 | 0 | **100%** |
| `-O3` | 149 | 149 | 0 | 0 | **100%** |

### 7.2 Performance Scaling Contract (`test_borrow_checker_scaling.py`)

Executed with `--virc bin/virc --assert-scaling --repeats 5`:

#### 1. Independent Named Borrows ($N=32..1024$)

| $N$ | Test ms | Ctrl ms | Wall Growth | Test Operations | Op Growth | Unrelated Overlaps | Map Probes |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 32 | 50.94 | 49.49 | — | 22,683 | — | 0 | 1,615 |
| 64 | 58.95 | 58.11 | 1.16x | 48,366 | 2.13x | 0 | 3,446 |
| 128 | 79.25 | 75.73 | 1.34x | 127,150 | 2.63x | 0 | 8,206 |
| 256 | 124.64 | 115.56 | 1.57x | 303,227 | 2.38x | 0 | 15,125 |
| 512 | 235.91 | 220.78 | 1.89x | 661,224 | 2.18x | 0 | 29,610 |
| 1024 | 554.86 | 529.50 | 2.35x | 1,435,885 | 2.17x | 0 | 61,047 |

*Result:* **PASS** (all wall growth $\le 2.35\times \le 2.80\times$, all op growth $\le 2.63\times \le 2.80\times$).

#### 2. Projection-Heavy Borrows (Root-Partitioned) ($N=32..1024$)

| $N$ | Test ms | Ctrl ms | Wall Growth | Test Operations | Op Growth | Unrelated Overlaps | Map Probes |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 32 | 63.67 | 59.08 | — | 36,592 | — | 0 | 1,985 |
| 64 | 77.44 | 70.56 | 1.22x | 87,428 | 2.39x | 0 | 4,332 |
| 128 | 108.05 | 99.66 | 1.40x | 207,043 | 2.37x | 0 | 9,609 |
| 256 | 180.14 | 170.17 | 1.67x | 467,880 | 2.26x | 0 | 19,280 |
| 512 | 368.83 | 323.51 | 2.05x | 1,016,685 | 2.17x | 0 | 37,416 |
| 1024 | 882.93 | 768.79 | 2.39x | 2,150,843 | 2.12x | 0 | 73,268 |

*Result:* **PASS** (all wall growth $\le 2.39\times \le 2.80\times$, operation growth monotonically drops towards ideal linear factor $2.12\times$, cross-variable overlaps $= 0$).

#### 3. Loop Fixed-Point Dataflow Suite ($N=8..128$)

| $N$ | Compile ms | Rounds | State Operations | Ops / Chain |
|---:|---:|---:|---:|---:|
| 8 | 47.44 | 1 | 6 | 0.75 |
| 16 | 50.43 | 1 | 6 | 0.38 |
| 32 | 53.11 | 1 | 6 | 0.19 |
| 64 | 58.86 | 1 | 6 | 0.09 |
| 128 | 71.42 | 1 | 6 | 0.05 |

*Result:* **PASS** (monotone convergence strictly bounded at 1 round and 6 state operations).

### 7.3 Self-Hosting Fixed-Point Convergence

Stage 1 (`bin/virc_stage1`) compiled `compiler/src/entry.vri` to produce `bin/virc_stage2`.
Stage 2 (`bin/virc_stage2`) compiled `compiler/src/entry.vri` to produce `bin/virc_stage3`.
Binary comparison:
- Machine code size: 6,514,684 bytes
- Total executable size: 6,566,575 bytes
- Bit-identical `cmp`: 0 byte differences
- SHA-256 hash: `5a846e5467d298e2d412d2d524ac8a8f77ce3d9d7917f1d51b113b7966ac6e4d`

## 8. Acceptance Criteria

| Acceptance Criterion | Status | Evidence |
|:---|:---:|:---|
| 1. Dynamically resized root-owner indices in `pass8_box` across all mutators | **SATISFIED** | Implemented `pass8_root_map_*` and updated `push`, `pop`, `swap_remove`, `truncate_to`, `set`, `copy_into`, `clone` in `context.vri` & `state.vri`. |
| 2. Preserve alias semantics across positive & negative fixtures | **SATISFIED** | 149/149 memory contract tests pass cleanly at `-O0`, `-O1`, `-O2`, `-O3`. |
| 3. Projection-heavy increasing-size corpus with deterministic operation counts | **SATISFIED** | `test_borrow_checker_scaling.py` projection suite passes $N=32..1024$ with op ratio $\le 2.39\times$ and 0 cross-variable overlaps. |
| 4. Loop fixed-point round/state counters with finite bound | **SATISFIED** | Counters `loop_rounds` and `loop_state_ops` integrated; loop suite converged in 1 round across $N=8..128$. |
| 5. Pass full memory contract at `-O0` through `-O3` | **SATISFIED** | Verified 149/149 fixtures across all optimization tiers. |
| 6. Synchronize generated sources and verify self-host fixed point | **SATISFIED** | `sync_virc.py --check` clean; Stage 1 == Stage 2 100% bit-identical. |
| 7. Link approved PLAN and ACCEPTED REPORT before resolution | **SATISFIED** | `VIRC-PLN-0083` completed; `VIRC-RPT-0103` accepted. |

## 9. Known Limitations

- Projections on dynamically indexed array slices still use conservative bounds when indices are non-constant,
  which is correct by design and preserves memory safety.

## 10. Remaining Work

None for Pass 8 borrow analysis scalability. Follow-up work on external subsystems or other compiler
passes is tracked under their respective issue papers.

## 11. Conclusion

READY_FOR_CLOSE

Version completion gate successfully satisfied by assigning internal compiler release `2026.2.29` with `last_completed_issue: VIRC-ISS-0028` via `tools/bump_virc_version.py --bump-internal VIRC-ISS-0028 --official-baseline 2026.2`. All 149/149 memory contract tests pass at `-O0` through `-O3`, projection scalability corpus scales deterministically, and source synchronization is verified.

## 12. Related Papers

- `VIRC-ISS-0028` — source issue.
- `VIRC-PLN-0083` — source plan.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Initial accepted verification report concluding VIRC-ISS-0028 |
| 2026-11-03 | Independent acceptance correction: prior ACCEPTED/ready for closure assessment was reopened pending version completion gate. See docs/evidence/acceptance-2026-11-03/README.md. |
| 2026-11-03 | Version completion gate resolved with internal release 2026.2.29; status returned to ACCEPTED, conclusion READY_FOR_CLOSE. |
