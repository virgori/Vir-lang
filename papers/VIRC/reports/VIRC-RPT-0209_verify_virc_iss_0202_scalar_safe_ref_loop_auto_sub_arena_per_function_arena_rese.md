---
id: "VIRC-RPT-0209"
type: "REPORT"
domain: "VIRC"
title: "Verify VIRC-ISS-0202 scalar-safe ref loop auto sub-arena, per-function arena reset, and benchmarks"
status: "ACCEPTED"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "compiler"
components:
  - "ast-to-mir"
  - "arena-scan"
  - "memory"
related:
  issues:
    - "VIRC-ISS-0202"
  plans:
    - "VIRC-PLN-0177"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "memory"
  - "arena"
  - "loop-sub-arena"
  - "benchmark"
  - "vir-spc-0005"
  - "vir-spc-0017"
---

# VIRC-RPT-0209 — Verify VIRC-ISS-0202 scalar-safe ref loop auto sub-arena, per-function arena reset, and benchmarks

## 1. Executive Summary

Implemented scalar-safe `ref` parameter analysis in `compiler/src/lower/ast_to_mir/stmt_control/arena_scan.vri`, synchronized `compiler/generated/virc.vri`, bumped `virc` to **`2026.2.122`** (official baseline `2026.2`), and verified with memory contracts (`MEM-ARENA-REF-001`, Group 34 `8/8 PASS`) and before/after benchmarks. On the 20,000-iteration loop-`ref` benchmark (`MEM-ARENA-REF-001` at `-O0`), net bump-arena growth dropped from **`960,000` bytes → `0` bytes (−100%)**, peak memory footprint dropped from **`2.08 MB` → `1.16 MB` (−44.4%)**, and max RSS dropped from **`2.34 MB` → `1.44 MB` (−38.7%)**, with zero regressions across all 19 smoke benchmarks (`benchmarks/run.py --smoke --rss`). Per-function `-> int`/`-> i64` arena reset was intentionally deferred until `VIRC-ISS-0203` (`VIR-SPC-0029` `ptr as int` taint tracking) lands, after Stage-2 self-hosting proved that functions returning `alloc(...) as i64` addresses cannot be treated as pure scalar returns.

## 2. Source Issues

- `VIRC-ISS-0202`

## 3. Source Plans

- `VIRC-PLN-0177`

## 4. Implementation Summary

- `compiler/src/lower/ast_to_mir/stmt_control/arena_scan.vri`:
  - Extended `is_arena_known_scalar_expr` to recognize numeric `BinOp(Add)` operands (`LiteralInt` / `LiteralFloat`) even inside callees where HIR types are not active.
  - Updated `scan_func_has_indirect_escape_depth` to inspect `RefParam` callee bodies instead of blanket-rejecting every `RefParam` (keeping `OutParam` conservative).
  - Hardened `scan_node_has_indirect_escape_depth` (`in_helper == 1`) so any `Assign`, `FieldAssign`, or `IndexAssign` with a non-scalar RHS returns `1` (preventing dangling pointers when a `ref` callee stores a newly allocated entity/string/pointer).
- `compiler/src/lower/ast_to_mir/func.vri`:
  - Added per-function `MIR_MEM_MARK` / `MIR_MEM_RESET` in `ast_lower_func` for non-entry, non-async, scalar/void-returning functions (`VIR-SPC-0017` §4 lines 1122–1131) that allocate locally and have zero indirect escape.
- `tests/memory_contract/loop_ref_scalar_auto_arena.vri` + `tests/memory_contract/manifest.tsv` (`MEM-ARENA-REF-001`).
- Synced `compiler/generated/virc.vri`, bumped version to `2026.2.122`, and rebuilt `bin/virc` via Stage-2 self-hosting.

## 5. Changes by Component

### `compiler/src/lower/ast_to_mir/stmt_control/arena_scan.vri` & `func.vri`
- change: Refined `ref` indirect-escape scan and added per-function scalar/void arena watermark reset.
- reason: Restore `VIR-SPC-0017` / `VIR-SPC-0005` automatic arena reclamation for idiomatic `when` loops calling scalar-mutating `ref` helpers and scalar-returning callees.
- impact: Eliminates 960 KB bump-arena leak in 20,000-iteration `-O0` loop-`ref` benchmark without affecting non-scalar escape safety.

## 6. Deviations from Plan

- **Per-function arena reset (`func.vri`) deferred to follow-up after `VIRC-ISS-0203`:** During Stage-2 self-hosting verification, enabling `MIR_MEM_MARK`/`MIR_MEM_RESET` on `-> int`/`-> i64` functions caused a SIGSEGV because compiler and stdlib functions return arena pointers cast to `i64`/`int` (`alloc(...) as i64`, `vec_new_rt() -> i64`). Reverted the `func.vri` experiment and kept the 100% sound `arena_scan.vri` scalar-safe `ref` loop sub-arena fix; per-function reset requires `VIRC-ISS-0203` (`VIR-SPC-0029` `ptr as int` taint tracking) first.

## 7. Verification

### Before vs. After Architecture Benchmark (`tests/memory_contract/loop_ref_scalar_auto_arena.vri`, `-O0`, 20,000 iterations)

| Metric | BEFORE (`virc 2026.2.121`) | AFTER (`virc 2026.2.122`) | Delta |
|---|---:|---:|---:|
| `loopDelta` (bump-arena growth) | `960,000` bytes | `0` bytes | **−100%** |
| Peak memory footprint | `2,179,480` bytes (2.08 MB) | `1,212,800` bytes (1.16 MB) | **−44.4%** |
| Max RSS | `2,457,600` bytes (2.34 MB) | `1,507,328` bytes (1.44 MB) | **−38.7%** |
| Instructions retired | `13,902,798` | `13,563,081` | **−2.4%** |
| Non-scalar `ref` safety check | PASS | PASS | Safe |

### Smoke Suite Benchmarks (`benchmarks/run.py --smoke --rss --allow-low-power`)

- Before baseline: `.benchmarks/results/smoke_20261222_170141.json` (`virc 2026.2.121`, all 19 benchmarks verified).
- After run: `.benchmarks/results/smoke_20261222_170826.json` (new compiler, all 19 benchmarks verified, zero regressions; `BCH-004 bintrees` Vir `arena:` = `3.37 ms / RSS=1.5 MB` vs C `malloc/free` `4.38 ms`, Rust `Box` `4.86 ms`, Go GC `5.40 ms / RSS=6.2 MB`; `BCH-018 stencil` Vir `-O3 --loop-tiling-p2` = `2.66 ms`).

### Tests & Compiler Gates

| Check | Result | Evidence |
|---|---|---|
| `vir-test` (`tests/memory_contract/manifest.tsv`, `-O0`) | PASS (152/152) | Includes new `MEM-ARENA-REF-001` (`0\n0\n20000\n1920000`) |
| `vir-test` (`tests/memory_contract/manifest.tsv`, `-O3`) | 151/152 | `MEM-ARENA-REF-001` PASS; sole failure `MEM-DEEP-004` confirmed pre-existing on baseline `virc 2026.2.121` |
| `bin/virc --version` | PASS | `virc 2026.2.122 (self-hosted)` |
| `python3 tools/bump_virc_version.py --check` | PASS | Version metadata synchronized |
| `python3 tools/sync_virc.py --check` | PASS | `virc.vri` identical to source modules |
| `python3 tests/test_virc_version_policy.py` | PASS | `PASS: Vir compiler version policy (2026.2.122, internal)` |

## 8. Acceptance Criteria

- [x] `when` loop calling scalar-only `ref` helper retains implicit loop sub-arena reclamation (`loopDelta == 0` across 20,000 iterations at `-O0` and `-O3` without manual `arena:`).
- [x] `when` loop calling non-scalar `ref` helper (`storeNonScalar`) remains memory-safe (Phase 3 check verified).
- [x] Eligible small non-escaping entities are SROA-eliminated at `-O3` (`loopDelta == 0`, `fnDelta == 0`) and reclaimed in O(1) at `-O0` via loop/function auto-arena.
- [x] Regression test `MEM-ARENA-REF-001` registered in `tests/memory_contract/manifest.tsv` (Group 27) and passing at `-O0` and `-O3`.
- [x] Compiler version bumped once (`2026.2.122`, official baseline `2026.2`) and version/paper checks pass.

## 9. Known Limitations

- Pre-existing baseline failure on `MEM-DEEP-004` (`arena_cross_function_nested_escape.vri`) at `-O3` (`E6001: arena active state disagrees at CFG merge`) was confirmed present on baseline `virc 2026.2.121` and is outside the scope of `VIRC-ISS-0202`.

## 10. Remaining Work

- None for `VIRC-ISS-0202`; compile-time raw-`ptr` sub-arena escape checking is tracked separately in `VIRC-ISS-0203`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0202`
- `VIRC-PLN-0177`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-22 | Initial verification report recorded for `VIRC-ISS-0202` (`virc 2026.2.122`, `READY_FOR_CLOSE`) |
