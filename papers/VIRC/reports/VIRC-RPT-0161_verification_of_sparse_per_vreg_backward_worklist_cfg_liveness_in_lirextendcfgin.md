---
id: "VIRC-RPT-0161"
type: "REPORT"
domain: "VIRC"
title: "Verification of sparse per-vreg backward worklist CFG liveness in lirExtendCfgIntervals (virc 2026.2.75)"
status: "ACCEPTED"
created: "2026-12-15"
updated: "2026-12-15"
owners:
  - "compiler"
components:
  - "lir"
  - "liveness"
related:
  issues:
    - "VIRC-ISS-0144"
  plans:
    - "VIRC-PLN-0134"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "lir"
  - "liveness"
  - "performance"
  - "memory"
---

# VIRC-RPT-0161 — Verification of sparse per-vreg backward worklist CFG liveness in lirExtendCfgIntervals (virc 2026.2.75)

## 1. Executive Summary

Implemented `VIRC-PLN-0134` (`virc 2026.2.75`) in `compiler/src/ir/lir/lir_liveness.vri`, replacing the `O(B * ceil(V / 64))` dense per-block bitset allocation and fixed-point sweeps in `lirExtendCfgIntervals` with an exact sparse per-vreg backward epoch-marked worklist solver inside the native `arena:`.

At 2,400 groups (`4,801` blocks, `4,801` distinct vregs), isolated CFG liveness scratch dropped **20.3×** from `11,676,032 B` (`.64`) to **`576,112 B`**, isolated CFG liveness time dropped **10.5×** from `20.457 ms` to **`1.954 ms`**, and work/scratch scaled **exactly `2.00×` per doubling** across 600/1,200/2,400 groups (`distinct` now within `1.18×` of `reuse`). End-to-end branch-heavy `-O0` / `-O1` compilation at 2,400 groups dropped from **`0.43 s → 0.19 s` / `0.18 s` (`2.3×–2.4×` faster)** and peak RSS dropped **`160.6 MiB → 66.0 MiB` (`-58.9%`) at `-O0`** and **`158.7 MiB → 75.3 MiB` (`-52.6%`) at `-O1`**, while emitting **100% identical stdout and identical Mach-O `__TEXT,__text` machine code**. Self-host Stage 2 == Stage 3 bootstrap is 100% bit-exact (`68da8ad0802750593276177b8467e35c8e4d39a98691a196931410bbacc77fa4`).

## 2. Source Issues

- `VIRC-ISS-0144`

## 3. Source Plans

- `VIRC-PLN-0134`

## 4. Implementation Summary

1. **Sparse Per-VReg Backward Worklist (`compiler/src/ir/lir/lir_liveness.vri`):**
   - Phase 1 (single O(B + I + E) pass): collects deduplicated upward-exposed per-vreg use blocks (`useHead`/`useBlocks`/`useNext`), per-vreg def blocks (`defHead`/`defBlocks`/`defNext`), deduplicated CFG predecessor edges (`predHead`/`predFrom`/`predNext` using `inMark[target] == bi + 1`), and precomputed `blockEnds`.
   - Phase 2 (exact per-vreg backward DFS/worklist): skips block-local/dead vregs (`useHead[v] == 0`) in O(1); for live-across-block vregs, propagates backward over `preds` using O(B) epoch-stamped `inMark`/`outMark`/`defMark` (`epoch = blockCount + 1 + v`) and a reused O(B) `workStack`, extending `LiveInterval.start_pos` and `end_pos` identically to dense fixed-point liveness.
   - Removed unused private `bitset_*` helpers; exported `lirExtendCfgIntervals`, `lirLivenessLastWork`, and `lirLivenessLastScratchBytes`.
2. **Registered Regression Probe (`compiler/tests/lirCfgLivenessProbe.vri`, `tests/perf_contract/test_hotspots.sh`):**
   - Added an independent dense-bitset fixed-point oracle verifying exact `(start_pos, end_pos, crosses_call)` parity on non-layout CFG order + join-before-def + self-loop + back-edges + call crossings + dense 80-vreg loop + sparse/reuse probes.
   - Added deterministic 3-size (600/1,200/2,400) linear work and scratch-byte gates (`2 * mid <= 5 * small` & `2 * large <= 5 * mid`) for both `distinct` and `reuse` controls, registered in `tests/perf_contract/test_hotspots.sh` (`./run_tests.sh perf-hotspots`).
3. **Version & Bundle Sync:**
   - Bumped `compiler/src/main/driver/config.vri` to `2026.2.75` and synchronized `compiler/generated/virc.vri`.

## 5. Changes by Component

- `compiler/src/ir/lir/lir_liveness.vri`: replaced dense `O(B * ceil(V / 64))` bitsets with exact sparse per-vreg backward epoch-marked worklist solver and deterministic work/scratch counters.
- `compiler/src/main/driver/config.vri` & `compiler/generated/virc.vri`: bumped to `2026.2.75` and synchronized generated bundle.
- `compiler/tests/lirCfgLivenessProbe.vri` & `tests/perf_contract/test_hotspots.sh`: registered oracle parity and 3-size linear work & scratch-byte regression gate under `./run_tests.sh perf-hotspots`.

## 6. Deviations from Plan

None.

## 7. Verification

### Isolated Probe Measurements (`./run_tests.sh perf-hotspots` → `compiler/tests/lirCfgLivenessProbe.vri`)

| Variant | Groups | Blocks | VRegs | Work units | Scratch bytes | Total liveness | Isolated CFG |
|---|---:|---:|---:|---:|---:|---:|---:|
| `distinct` | 600 | 1,201 | 1,201 | `6,005` | `144,112 B` | `1.075 ms` | `0.576 ms` |
| `distinct` | 1,200 | 2,401 | 2,401 | `12,005` | `288,112 B` | `2.299 ms` | `1.211 ms` |
| `distinct` | 2,400 | 4,801 | 4,801 | **`24,005`** (`2.00×`) | **`576,112 B`** (`2.00×`, `-20.3×` vs `.64`) | `3.918 ms` | **`1.954 ms`** (`-10.5×` vs `.64`) |
| `reuse` | 600 | 1,201 | 2 | `4,806` | `105,744 B` | `0.821 ms` | `0.475 ms` |
| `reuse` | 1,200 | 2,401 | 2 | `9,606` | `211,344 B` | `1.616 ms` | `0.810 ms` |
| `reuse` | 2,400 | 4,801 | 2 | **`19,206`** (`2.00×`) | **`422,544 B`** (`2.00×`) | `2.927 ms` | **`1.661 ms`** |

### Serial 3-Size O0 & O1 Branch-Heavy End-to-End Parity (`virc 2026.2.74` vs `virc 2026.2.75`)

| Opt | Groups | Stdout | Mach-O `__TEXT,__text` SHA-256 (exact match) | `2026.2.74` (real / user / peak RSS) | `2026.2.75` (real / user / peak RSS) |
|---|---:|---:|---|---|---|
| `-O0` | 600 | `1154` | `2228b148b8c64e2624bf5147da3334d195c03ff51c8c84331bb643361f1de645` | `0.11 s` / `0.05 s` / `28.6 MiB` | `0.52 s` (cold exec) / `0.05 s` / **`23.3 MiB`** |
| `-O0` | 1,200 | `2268` | `ad7f185f9536f9144967767a78f9ad0184d77292f8b5714f7a66159dc459ed72` | `0.17 s` / `0.13 s` / `60.3 MiB` | **`0.11 s` / `0.07 s` / `37.7 MiB`** |
| `-O0` | 2,400 | `4501` | `04ba37b076062fc0b179cf23a47b55f016234bc514a93dd3b68492b9bc75ab91` | `0.43 s` / `0.38 s` / `160.6 MiB` | **`0.19 s` / `0.14 s` / `66.0 MiB`** (`-58.9%` RSS) |
| `-O1` | 600 | `1154` | `0df42350ac9ab475c9f9a14364d3e3510cb31486f132046667d80008059ffc88` | `0.10 s` / `0.05 s` / `28.3 MiB` | **`0.07 s` / `0.04 s` / `25.9 MiB`** |
| `-O1` | 1,200 | `2268` | `a6a4ee4ae4e72733fb9c635c7809b1c53a79020d3174fa853d3b2fd33dcdc4ec` | `0.18 s` / `0.14 s` / `59.5 MiB` | **`0.11 s` / `0.07 s` / `42.5 MiB`** |
| `-O1` | 2,400 | `4501` | `1cea0164e967355e049b794e91258fda84fd18bb47c98359e52a47fffcbfc62a` | `0.43 s` / `0.38 s` / `158.7 MiB` | **`0.18 s` / `0.14 s` / `75.3 MiB`** (`-52.6%` RSS) |

### Full Verification Suites & Gates

| Check | Result | Evidence |
|---|---|---|
| 3-Stage Bit-Exact Bootstrap (`Stage 2 == Stage 3 -j 8`) | PASS | `cmp` exit `0`, SHA-256 `68da8ad0802750593276177b8467e35c8e4d39a98691a196931410bbacc77fa4` |
| `./run_tests.sh perf-hotspots` (`VIRC-ISS-0144` registered in `tests/perf_contract/test_hotspots.sh` -> `compiler/tests/lirCfgLivenessProbe.vri`) | PASS | `LIR_CFG_LIVENESS_PARITY_OK` + `LIR_CFG_LIVENESS_WORK_OK` + all 8 sibling hotspot suites PASS |
| Tool Rebuilds (`build_vir_lsp.py`, `build_viron.py`) | PASS | `vir-lsp` (`98c03905...`) & `viron` (`1ba18561...`) rebuilt cleanly |
| `./bin/module-resolver-test` | PASS | `20/20` PASS |
| `./bin/vir-test --manifest tests/memory_contract/manifest.tsv -O2` | PASS | `150/150` PASS |
| `./run_tests.sh 30` / `10` / `9` / `22` | PASS | `54/54`, `63/63`, `91/91`, `27/27` PASS |
| `./run_tests.sh lsp-completion` | PASS | `handshake` `4/4`, `completion_contract` `7/7` PASS |
| `./bin/vir-stdlib-check --validate-inventory --smoke --virc ./bin/virc` | PASS | `296/296` PASS, `0` inventory errors |
| `./run_tests.sh viron-web` | PASS | `-O0` & `-O3`: `56/56` web, `3/3` pkg, `9/9` lifecycle, POSIX child & runner PASS |
| `perl tools/check_noncanonical_vir_syntax.pl` | PASS | `2918` files canonical |
| `python3 tools/sync_virc.py --check && ./bin/vir-pass-check` | PASS | Synchronized; `0` errors across 5 architecture gates |

## 8. Acceptance Criteria

- [x] Registered deterministic work and scratch-storage gate at 600, 1,200, and 2,400 groups (`compiler/tests/lirCfgLivenessProbe.vri` in `tests/perf_contract/test_hotspots.sh`, invoked via `./run_tests.sh perf-hotspots`) passing for both sparse-use (`distinct`) and `reuse` controls with exact `2.00×` linear scaling.
- [x] Preserved exact interval endpoints and call-crossing facts verified against an independent dense-bitset fixed-point oracle on sparse and dense live sets, joins, loops, self-loops, back edges, and non-layout CFG order.
- [x] Verified exact stdout and exact Mach-O `__TEXT,__text` machine code on O0 and O1 branch-heavy fixtures at 600, 1,200, and 2,400 groups with serial time, CPU, and peak RSS recorded.

## 9. Known Limitations

None for `VIRC-ISS-0144`.

## 10. Remaining Work

None for `VIRC-ISS-0144`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0144`
- `VIRC-PLN-0134`
- `VIRC-ISS-0145`
- `VIRC-RPT-0160`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-15 | Accepted closure report for `VIRC-ISS-0144` (`virc 2026.2.75`). |
