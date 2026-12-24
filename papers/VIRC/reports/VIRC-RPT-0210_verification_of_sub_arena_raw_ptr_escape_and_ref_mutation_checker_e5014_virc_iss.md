---
id: "VIRC-RPT-0210"
type: "REPORT"
domain: "VIRC"
title: "Verification of sub-arena raw-ptr escape and ref-mutation checker E5014 (VIRC-ISS-0203)"
status: "ACCEPTED"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "compiler"
components:
  - "semantic-borrow"
  - "arena"
  - "lifetime"
  - "diagnostics"
related:
  issues:
    - "VIRC-ISS-0203"
  plans:
    - "VIRC-PLN-0178"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "memory-safety"
  - "borrow-checker"
  - "arena"
  - "e5014"
  - "vir-spc-0029"
---

# VIRC-RPT-0210 — Verification of sub-arena raw-ptr escape and ref-mutation checker E5014 (VIRC-ISS-0203)

## 1. Executive Summary

Implemented `VIR-SPC-0029` v1.1.0 compile-time sub-arena raw-pointer escape enforcement (`E5014`) in Pass 8, bumped `virc` to **`2026.2.123` (self-hosted)** via Stage-1 -> Stage-2 bootstrap, audited `examples/ui/vir_calculator.vri`, and verified 6 new regression contracts (`MEM-ARENA-ESC-001`..`006`) plus Group 27 (180/180 PASS) and Group 34 (8/8 PASS). Verdict: **READY_FOR_CLOSE**.

## 2. Source Issues

- `VIRC-ISS-0203`

## 3. Source Plans

- `VIRC-PLN-0178`

## 4. Implementation Summary

Enforced `VIR-SPC-0029` v1.1.0 inside Pass 8 (`sem_pass8_borrow.vri` and `compiler/src/semantic/borrow/`), introducing diagnostic `E5014`, integer `arena:` nesting depth, intra-procedural raw-`ptr` taint propagation (including casts and aggregates), and pre-parallel inter-procedural `ref`/`out` parameter raw-`ptr` arena-mutation summaries.

## 5. Changes by Component

- **Diagnostics (`compiler/src/diagnostic/error_codes.vri`, `compiler/src/semantic/diagnostics/{msg_semantic,actions,render}.vri`):** Added `E5014` (`"Sub-arena raw pointer escapes its enclosing arena scope"`) with secondary `"Inner arena: block started here"` provenance and remediation guidance.
- **Pass 8 Intra-Procedural Arena Depth & Taint (`compiler/src/semantic/borrow/{context,arena,walk_block,walk_func,walk_return}.vri`):** Upgraded `in_arena` to integer nesting depth `0..N`, added `g_pass8_arena_lines`, `g_pass8_var_arena_depth`, `g_pass8_var_ptr_taint`, taint propagation across casts (`ptr as int` / `int as ptr`), pointer arithmetic, and aggregates, FFI/external allocator exemption, and `E5014` checks on outer-owner stores and inner-arena `out` escapes.
- **Pass 8 Inter-Procedural `ref`/`out` Summary (`compiler/src/semantic/borrow/{arena,walk_call}.vri`, `compiler/src/semantic/sem_pass8_borrow.vri`):** Added pre-parallel read-only `g_pass8_ref_arena_mask_map` (transitive call depth <= 4) and call-site enforcement inside `arena:` blocks.
- **Compiler Generation & Versioning:** Synced `compiler/generated/virc.vri`, bumped version to `2026.2.123` (`--official-baseline 2026.2`), and built Stage-2 `bin/virc`.
- **Tests & Examples:** Added `MEM-ARENA-ESC-001`..`006` in `tests/memory_contract/` and updated `examples/ui/vir_calculator.vri` to keep outer-owner mutations outside inner `arena:` blocks.

## 6. Deviations from Plan

None. All 5 work packages in `VIRC-PLN-0178` were executed as planned.

## 7. Verification

- **Stage-1 -> Stage-2 self-build (`virc 2026.2.123`):** Stage-1 and Stage-2 both compiled with 0 errors and identical `7130628 bytes code`.
- **Version & sync policy checks:**
  - `python3 tools/bump_virc_version.py --check` — **PASS**
  - `python3 tools/sync_virc.py --check` — **PASS**
  - `python3 tests/test_virc_version_policy.py` — **PASS** (`2026.2.123, internal`)
- **Regression Contracts (`tests/memory_contract/manifest.tsv` at `-O0`):**
  - `MEM-ARENA-ESC-001` (direct `outer.data = alloc(128) as ptr`): `E5014` — **PASS**
  - `MEM-ARENA-ESC-002` (`ptr as int` cast-laundering): `E5014` — **PASS**
  - `MEM-ARENA-ESC-003` (tainted aggregate `Holder(data: alloc(128) as ptr)`): `E5014` — **PASS**
  - `MEM-ARENA-ESC-004` (direct `out` of inner-arena `alloc()`): `E5014` — **PASS**
  - `MEM-ARENA-ESC-005` (2-hop transitive `ref` call `growWrapper -> growLeaf`): `E5014` — **PASS**
  - `MEM-ARENA-ESC-006` (scalar `ref`, same-depth `grow`, typed array auto-promotion, `vir_alloc` exemption): `stdout=42\n99\n1` — **PASS**
  - Additional direct check: inner-`arena:` `&local` (`holder.data = (&x) as ptr`) emits `E5014` (with `Inner arena: block started here` secondary span) — **PASS**.
- **Test Suites:**
  - `./run_tests.sh 27`: **180/180 PASS**, specifically:
    - `tests/language_closure/memory.tsv` across `-O0`, `-O1`, `-O2`, `-O3`: 3/3 PASS per level (12/12).
    - `tests/memory_contract/manifest.tsv` at `-O0`: **158/158 PASS**. *(Note: `-O2`/`-O3` still has the pre-existing `MEM-DEEP-004` optimizer failure `E6001`, tracked separately in `VIRC-ISS-0204`.)*
    - Intrinsics, strict_v2, and perf scaling contracts: **PASS**.
  - `./run_tests.sh 34`: **8/8 PASS**.
  - `./bin/virc --check examples/ui/vir_calculator.vri`: **0 errors, 0 warnings**.
- **Runtime telemetry on `vir_calculator` render pipeline (200-frame headless stress test):**
  - `renderCpuWithFont` (inside `arena:`, ~2,400 `rasterizeGlyph` + `freeGlyphMask` calls): peak memory footprint `7,078,392 B` (~6.75 MB), max RSS `11,616,256 B` (~11.1 MB) — confirms `freeGlyphMask` does not leak linearly.
  - Because `buildCalcUi(tree, ...)` was moved outside inner `arena:` to satisfy `E5014` (while `UiTree`/`PaintList` still use bump-arena `alloc(newCap)`), transient `LayoutSpec`/`Style` structs in `buildCalcUi` grow `main()`'s bump arena by `4,144 B/redraw` (`+207,200 B` per 50 redraws). Moving `UiTree`/`PaintList` backing buffers to explicit persistent `vir_alloc` (per `VIR-SPC-0029` Rule 3 / `STLB-ISS-0080`) will allow wrapping `buildCalcUi` back inside `arena:` for `0 B/redraw` + `E5014` safety.

## 8. Acceptance Criteria

- [x] Direct inner-`arena:` raw `ptr` (`alloc()` and `&local`), `ptr as int` cast-laundered pointers, tainted aggregates, and inner-`arena:` `out` escapes rejected with `E5014`.
- [x] Inter-procedural `ref`-parameter raw-`ptr` arena stores (including transitive helpers up to 4 hops) rejected with `E5014`.
- [x] FFI/external `ptr`, pure typed auto-promoted values, scalar-only `ref` mutations, and same-depth `arena:` allocations pass with 0 false positives.
- [x] Regression tests registered in Group 27, compiler version bumped to `2026.2.123`, and VPS validation clean.

## 9. Known Limitations

- **Call-chain depth > 4 is currently fail-open:** `pass8_compute_fn_ref_arena_mask` returns `0` when `depth > 4`. Deep `ref` helper chains of 5+ hops are not rejected by `E5014` today; upgrading to a fixpoint/SCC summary or fail-closed fallback beyond the depth cap is tracked as follow-up hardening.
- **Recursion:** Direct/mutual recursive cycles use a `0` cycle-guard so direct `alloc()` stores inside the cycle are still detected, while transitive propagation across recursive back-edges is not iterated to a fixed point.
- **Function pointers / indirect calls are currently fail-open:** When `pass8_resolve_callee(node)` returns null (indirect call through a function variable/field), `E5014` is not emitted.
- **Implicit loop auto sub-arenas (`when`/`for`):** Pass 8 checks explicit `arena:` blocks; implicit loop auto sub-arenas are gated by `compiler/src/lower/ast_to_mir/stmt_control/arena_scan.vri`, which is strictly more conservative (allowing only strict pure-scalar `ref` writes via `is_arena_strict_pure_scalar_rhs`), so there is no soundness gap between Pass 8 and `arena_scan.vri`.
- **Opaque `i64`-returning helpers:** Return-value raw-`ptr` taint through opaque helper functions returning `i64` is intentionally not blanket-flagged to preserve self-hosting arena-swap patterns (`walk_func.vri`).

## 10. Remaining Work

- Dedicated closure commit transitioning `VIRC-ISS-0203` from `RESOLVED` to `CLOSED` once `papers/REGISTRY.yaml` is cleanly staged.
- Formal `VIR-SPC-0029` approval (`DRAFT` -> `ACTIVE`) and closure of `VIR-ISS-0029`.
- Follow-up hardening: fixed-point / fail-closed `ref`-summary for call depth > 4 and indirect calls; migrate `UiTree`/`PaintList` backing buffers to explicit persistent allocator (`STLB-ISS-0080`) for `0 B/redraw` in `vir_calculator`.

## 11. Conclusion

`VIRC-ISS-0203` is verified and **READY_FOR_CLOSE** on `virc 2026.2.123 (self-hosted)`.

## 12. Related Papers

### Issues

- `VIRC-ISS-0203`

### Plans

- `VIRC-PLN-0178`

### Reports

- None

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-22 | Initial verification report accepted for VIRC-ISS-0203 on virc 2026.2.123 |
| 2026-12-22 | Fixed section numbering (5..13), clarified -O0 158/158 vs MEM-DEEP-004 (-O2/-O3, VIRC-ISS-0204), documented fail-open depth>4 / recursion / function-pointer boundaries, and added 200-frame vir_calculator runtime telemetry |
