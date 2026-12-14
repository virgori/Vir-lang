---
id: "VIRC-RPT-0160"
type: "REPORT"
domain: "VIRC"
title: "Verification of arena-scoped O(1) block-ID index map in MIR LICM and IVSR (virc 2026.2.74)"
status: "ACCEPTED"
created: "2026-12-15"
updated: "2026-12-15"
owners:
  - "compiler"
components:
  - "mir"
  - "loop-optimization"
related:
  issues:
    - "VIRC-ISS-0145"
  plans:
    - "VIRC-PLN-0133"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "mir"
  - "performance"
  - "loop-optimization"
---

# VIRC-RPT-0160 — Verification of arena-scoped O(1) block-ID index map in MIR LICM and IVSR (virc 2026.2.74)

## 1. Executive Summary

Implemented `VIRC-PLN-0133` (`virc 2026.2.74`) in `compiler/src/ir/mir/opt/loops.vri` by replacing repeated `mir_find_block_index` successor scans in `mir_opt_licm` and `mir_opt_ivsr` with a per-pass bump-arena O(1) block-ID index map (`mirLoopBuildBlockMap` / `mirLoopLookupBlockIndex`, supporting both dense arrays and sparse/unsorted open-addressing hash tables) plus an early O(1) back-edge predecessor filter and lazy `def_counts` construction in `mir_opt_licm`.

At 2,400 groups (4,801 blocks), isolated LICM time dropped from `41.327 ms` (`.64`) to **`0.141 ms` (`293×` faster)** and IVSR dropped from `61.653 ms` (`.64`) to **`0.583 ms` (`106×` faster)** on diamonds, **`0.413 ms` (`99×` faster vs `41.092 ms`)** on chains, and stayed strictly linear (`O(B + E)`) even on descending non-dense unsorted block IDs (`0.230 ms` LICM / `0.744 ms` IVSR). Self-host Stage 2 == Stage 3 bootstrap is 100% bit-exact (`4ad4b0781a45f122d474c8feb0c2407081e66be067e12adf88dd5a76e5a68144`), and O1 branch-heavy fixtures at 600/1,200/2,400 groups emit identical stdout and identical Mach-O `__TEXT,__text` machine code.

## 2. Source Issues

- `VIRC-ISS-0145`

## 3. Source Plans

- `VIRC-PLN-0133`

## 4. Implementation Summary

1. **Bump-Arena O(1) Block-ID Map (`compiler/src/ir/mir/opt/loops.vri`):**
   - Added `mirLoopBuildBlockMap(blocks)` and `mirLoopLookupBlockIndex(blockMap, blockId)`: uses a dense `avec` direct-index array when `min_id >= 0 & max_id < 4 * B + 64`, and an open-addressing power-of-two `avec` hash table otherwise (arbitrary negative, sparse, or unsorted block IDs with zero hard-coded ID limits).
   - Added `mirLoopLastLookupWork()` deterministic build + lookup probe counter.
2. **`mir_opt_licm` & `mir_opt_ivsr` Integration (`compiler/src/ir/mir/opt/loops.vri`):**
   - `mir_opt_licm` filters back-edge candidates via `hdr_preds[0] == body_id || hdr_preds[1] == body_id` before lookup, resolves `body_idx` and `pre_idx` via `mirLoopLookupBlockIndex`, and builds `def_counts` lazily only when a natural loop body is found.
   - `mir_opt_ivsr` resolves every successor `body_idx` via `mirLoopLookupBlockIndex`.
3. **Registered Regression Probe & v3.11.0 Probe Hygiene:**
   - Added `compiler/tests/mirLoopLookupProbe.vri` and registered it in `tests/perf_contract/test_hotspots.sh` (`./run_tests.sh perf-hotspots`).
   - Migrated pre-v3.11.0 boolean `and`/`or` expressions in the 5 existing `compiler/tests/*.vri` hotspot probes (`borrowScopeIdentityProbe.vri`, `mirDominatorProbe.vri`, `ircSpillQueueProbe.vri`, `performancePassProbe.vri`, `arm64ScalarStrength.vri`) to canonical `&`/`||` so `./run_tests.sh perf-hotspots` passes end-to-end.
4. **Version & Bundle Sync:**
   - Bumped `compiler/src/main/driver/config.vri` to `2026.2.74` and synchronized `compiler/generated/virc.vri`.

## 5. Changes by Component

- `compiler/src/ir/mir/opt/loops.vri`: added `mirLoopBuildBlockMap`, `mirLoopLookupBlockIndex`, `mirLoopFindPreheader`, `mirLoopLastLookupWork`, and wired them into `mir_opt_licm` and `mir_opt_ivsr`.
- `compiler/src/main/driver/config.vri` & `compiler/generated/virc.vri`: bumped to `2026.2.74` and synced generated bundle.
- `compiler/tests/mirLoopLookupProbe.vri` & `tests/perf_contract/test_hotspots.sh`: registered deterministic 3-size work + loop/no-loop parity regression gate under `./run_tests.sh perf-hotspots`.
- `compiler/tests/{borrowScopeIdentityProbe,mirDominatorProbe,ircSpillQueueProbe,performancePassProbe,arm64ScalarStrength}.vri`: updated legacy boolean `and`/`or` comparisons to canonical v3.11.0 `&`/`||`.

## 6. Deviations from Plan

- Existing `compiler/tests/*.vri` hotspot probes written before the v3.11.0 operator-precedence update still used `and`/`or` between comparisons; updated those 5 probes to canonical `&`/`||` so the owning runner `./run_tests.sh perf-hotspots` passes cleanly in full.

## 7. Verification

### Isolated Probe Measurements (`./run_tests.sh perf-hotspots` → `compiler/tests/mirLoopLookupProbe.vri`)

| Graph | Groups | Blocks | LICM work | IVSR work | LICM time | IVSR time |
|---|---:|---:|---:|---:|---:|---:|
| `diamonds-dense` | 600 | 1,201 | `1,201` | `3,001` | `0.048 ms` | `0.206 ms` |
| `diamonds-dense` | 1,200 | 2,401 | `2,401` | `6,001` | `0.074 ms` | `0.321 ms` |
| `diamonds-dense` | 2,400 | 4,801 | `4,801` | `12,001` | **`0.141 ms`** | **`0.583 ms`** |
| `chain-dense` | 600 | 1,201 | `1,201` | `2,401` | `0.025 ms` | `0.097 ms` |
| `chain-dense` | 1,200 | 2,401 | `2,401` | `4,801` | `0.052 ms` | `0.195 ms` |
| `chain-dense` | 2,400 | 4,801 | `4,801` | `9,601` | **`0.106 ms`** | **`0.413 ms`** |
| `diamonds-sparse` (descending non-dense IDs) | 600 | 1,201 | `1,422` | `3,569` | `0.051 ms` | `0.183 ms` |
| `diamonds-sparse` (descending non-dense IDs) | 1,200 | 2,401 | `2,893` | `7,252` | `0.109 ms` | `0.364 ms` |
| `diamonds-sparse` (descending non-dense IDs) | 2,400 | 4,801 | `5,789` | `14,474` | **`0.230 ms`** | **`0.744 ms`** |

### Serial 3-Size O1 Branch-Heavy End-to-End Parity (`virc 2026.2.73` vs `virc 2026.2.74`)

| Groups | Stdout | Mach-O `__TEXT,__text` SHA-256 (exact match) | `2026.2.73` (real / user / peak RSS) | `2026.2.74` (real / user / peak RSS) |
|---:|---:|---|---|---|
| 600 | `1154` | `0df42350ac9ab475c9f9a14364d3e3510cb31486f132046667d80008059ffc88` | `0.09 s` / `0.05 s` / `28.5 MiB` | `0.56 s` (cold exec) / `0.06 s` / `28.3 MiB` |
| 1,200 | `2268` | `a6a4ee4ae4e72733fb9c635c7809b1c53a79020d3174fa853d3b2fd33dcdc4ec` | `0.17 s` / `0.13 s` / `59.9 MiB` | `0.17 s` / `0.13 s` / `59.5 MiB` |
| 2,400 | `4501` | `1cea0164e967355e049b794e91258fda84fd18bb47c98359e52a47fffcbfc62a` | `0.43 s` / `0.39 s` / `159.5 MiB` | `0.43 s` / `0.38 s` / `158.7 MiB` |

### Regression Suites & Gates

| Check | Result | Evidence |
|---|---|---|
| 3-Stage Bit-Exact Bootstrap (`Stage 2 == Stage 3 -j 8`) | PASS | `cmp` exit `0`, SHA-256 `4ad4b0781a45f122d474c8feb0c2407081e66be067e12adf88dd5a76e5a68144` |
| `./run_tests.sh perf-hotspots` (`VIRC-ISS-0145` registered in `tests/perf_contract/test_hotspots.sh` -> `compiler/tests/mirLoopLookupProbe.vri`) | PASS | `MIR_LOOP_LOOKUP_PARITY_OK` + `MIR_LOOP_LOOKUP_WORK_OK` + all 7 sibling hotspot suites (`0143/0142/0141/0140/0139/0138/0041`) PASS |
| `./run_tests.sh 9` (Control Flow & Loop Contracts `-O0`/`-O3`) | PASS | `91/91` PASS |
| `perl tools/check_noncanonical_vir_syntax.pl` | PASS | `2918` files canonical |
| `python3 tools/sync_virc.py --check && ./bin/vir-pass-check` | PASS | Synchronized; `0` errors across 5 architecture gates |

## 8. Acceptance Criteria

- [x] Registered deterministic 3-size work gate (`compiler/tests/mirLoopLookupProbe.vri` in `tests/perf_contract/test_hotspots.sh`, invoked via `./run_tests.sh perf-hotspots`) passing on acyclic diamond, chain, and non-dense unsorted graphs with linear `O(B + E)` scaling.
- [x] Verified loop (LICM hoisting, IVSR strength reduction, SSA validity) and no-loop behavior with ordered successor handling and non-dense unsorted block IDs.
- [x] Recorded serial 3-size O1 branch-heavy compile time, CPU, peak RSS, exact stdout, and identical Mach-O `__TEXT,__text` hashes.

## 9. Known Limitations

- Remaining O1 branch-heavy peak RSS (`158.7 MiB` at 2,400 groups) is tracked independently by `VIRC-ISS-0144` (dense LIR CFG liveness bitsets).

## 10. Remaining Work

None for `VIRC-ISS-0145`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0145`
- `VIRC-PLN-0133`
- `VIRC-ISS-0144`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-15 | Accepted closure report for `VIRC-ISS-0145` (`virc 2026.2.74`). |
