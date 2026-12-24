---
id: "VIRC-RPT-0213"
type: "REPORT"
domain: "VIRC"
title: "Verification of MIR_INTR_THROW terminator preservation across MIR CFG passes (VIRC-ISS-0204)"
status: "ACCEPTED"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "compiler"
components:
  - "compiler/mir-opt"
  - "compiler/mir-cfg"
related:
  issues:
    - "VIRC-ISS-0204"
  plans:
    - "VIRC-PLN-0181"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "mir-opt"
  - "arena"
  - "cfg-merge"
  - "e6001"
  - "o2"
  - "o3"
---

# VIRC-RPT-0213 — Verification of MIR_INTR_THROW terminator preservation across MIR CFG passes (VIRC-ISS-0204)

## 1. Executive Summary

Isolated and fixed the `-O2`/`-O3` post-optimizer `E6001` (*arena active state disagrees at CFG merge*) failure on `MEM-DEEP-004` (`tests/memory_contract/arena_cross_function_nested_escape.vri`), bumped `virc` to **`2026.2.125` (self-hosted)** via 3-stage bit-exact bootstrap, and verified **162/162 PASS across all 4 optimization levels (`-O0`, `-O1`, `-O2`, `-O3` — 648/648 runs)** without weakening `compiler/src/ir/mir/opt/verifier.vri`. Verdict: **READY_FOR_CLOSE**.

## 2. Source Issues

- `VIRC-ISS-0204`

## 3. Source Plans

- `VIRC-PLN-0181`

## 4. Implementation Summary

Root cause: `mir_opt_merge_linear_blocks` in `compiler/src/ir/mir/opt/cfg.vri` checked `mir_terminates_control(b_op)` (which recognizes only `Jump`, `Return`, and `JumpTable`, omitting `MIR_INTR_THROW`), so absorbing an error-unwind block ending in `MIR_INTR_THROW` (`block 4 -> block 2`) erroneously appended a fallthrough `Jump -> block 3` after `MIR_INTR_THROW`. When `mir_refresh_cfg` rebuilt successors, that bogus edge merged the post-reset error path (`curr_st=0`) into the pre-reset normal path (`curr_st=1`) at `block 3`.

Unified terminator detection across `cfg.vri` and `inlining.vri` to use `mir_instr_is_tail_terminator(ins as i64)` (already defined in `mir.vri` to recognize `MIR_INTR_THROW`) and handled empty absorbed tail blocks cleanly in `mir_rebuild_successors` (`mir_cfg.vri`).

## 5. Changes by Component

- **`compiler/src/ir/mir/opt/cfg.vri`:** Updated `mir_opt_cfg_simplification`, `mir_opt_merge_linear_blocks` (`in_deg` and merge body), and `mir_opt_thread_short_circuit_branches` to use `mir_instr_is_tail_terminator(ins as i64)` and skip fallthrough counting on empty absorbed blocks.
- **`compiler/src/ir/mir/opt/inlining.vri`:** Updated `tail_has_term` and `c_has_term` to use `mir_instr_is_tail_terminator`.
- **`compiler/src/ir/mir/mir_cfg.vri`:** Updated `mir_rebuild_successors` so an empty absorbed dead tail block (`block_index + 1 >= n_blocks` and `vec_len_rt(instrs) == 0`) does not abort CFG refresh.
- **`compiler/src/ir/mir/opt/verifier.vri`:** Unchanged.

## 6. Deviations from Plan

None.

## 7. Verification

- **3-Stage Bit-Exact Self-Host Bootstrap (`virc 2026.2.125`):**
  - Stage-1 -> Stage-2 -> Stage-3 converged bit-exact (`7160748 bytes code`, `cmp` exit 0).
  - `python3 tools/bump_virc_version.py --check`, `python3 tools/sync_virc.py --check`, `python3 tests/test_virc_version_policy.py`: **PASS**.
- **Direct Reproducer (`MEM-DEEP-004` — `tests/memory_contract/arena_cross_function_nested_escape.vri`):**
  - `-O0`: `1597` — **PASS**
  - `-O1`: `1597` — **PASS**
  - `-O2`: `1597` — **PASS**
  - `-O3`: `1597` — **PASS**
- **Full Memory Contract Matrix (`tests/memory_contract/manifest.tsv`, 162 tests x 4 optimization levels = 648 runs):**
  - `-O0`: **162/162 PASS** (0 FAIL)
  - `-O1`: **162/162 PASS** (0 FAIL)
  - `-O2`: **162/162 PASS** (0 FAIL)
  - `-O3`: **162/162 PASS** (0 FAIL)

## 8. Acceptance Criteria

- [x] Isolated exact offending `-O2`+ MIR pass (`mir_opt_merge_linear_blocks` in `cfg.vri`) via `--dump-mir` and bisection.
- [x] Fixed `MIR_INTR_THROW` terminator preservation across `cfg.vri`, `inlining.vri`, and `mir_cfg.vri` without weakening `verifier.vri`.
- [x] `MEM-DEEP-004` compiles and prints `1597` at `-O0`, `-O1`, `-O2`, and `-O3`.
- [x] Full `tests/memory_contract/manifest.tsv` (162/162) passes 100% at `-O0`, `-O1`, `-O2`, and `-O3` on Stage-3 bit-exact `virc 2026.2.125`.

## 9. Known Limitations

None.

## 10. Remaining Work

- Dedicated closure commit transitioning `VIRC-ISS-0204` from `RESOLVED` to `CLOSED` once `papers/REGISTRY.yaml` is cleanly staged.

## 11. Conclusion

`VIRC-ISS-0204` is verified and **READY_FOR_CLOSE** on `virc 2026.2.125 (self-hosted)`.

## 12. Related Papers

### Issues

- `VIRC-ISS-0204`

### Plans

- `VIRC-PLN-0181`

### Reports

- None

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-22 | Verification report accepted for VIRC-ISS-0204 on virc 2026.2.125 (648/648 memory contract runs PASS) |
