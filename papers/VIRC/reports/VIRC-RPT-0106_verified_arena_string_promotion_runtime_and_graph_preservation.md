---
id: "VIRC-RPT-0106"
type: "REPORT"
domain: "VIRC"
title: "Verified arena string promotion runtime and graph preservation"
status: "ACCEPTED"
created: "2026-11-05"
updated: "2026-11-05"
owners:
  - "compiler"
components:
  - "arena-escape"
  - "string-runtime"
  - "codegen"
related:
  issues:
    - "VIRC-ISS-0099"
  plans:
    - "VIRC-PLN-0086"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "memory-management"
  - "arena-escape"
  - "string-runtime"
  - "verification"
---

# VIRC-RPT-0106 — Verified arena string promotion runtime and graph preservation

## 1. Executive Summary

This report documents the verification and resolution of `VIRC-ISS-0099` under `VIRC-PLN-0086`. When concatenated strings escaped an inner arena scope to an outer scope variable, the graph promotion runtime stubs (`emit_lir_rt_promote_stub` in ARM64, `emit_lir_rt_promote_stub_x86` in x86_64, and `rt_promote_graph` in `promote.vri`) previously assumed all arena allocations were 16-byte aligned objects located at `p = chunk_base + 16`. Because string allocations include an 8-byte `str_len` header at offset 16 and return character data pointer `s = chunk_base + 24` (`s & 8 == 8`), reading `*(p - 16)` erroneously loaded the chunk mark flag word (value 1) instead of the total chunk size. This resulted in an uninitialized heap chunk and lost string contents across arena exit. The repair introduces bitwise discrimination `(p & 8)`, dynamic header offset calculation, payload copy including `str_len`, promoted pointer offset adjustment, and skips child pointer traversal for strings. All 149 memory contract tests, standalone runs at `-O0..-O3`, and the Group 28 filter regression suite pass with zero regressions.

## 2. Source Issues

- `VIRC-ISS-0099`: Arena string escape loses concatenated value after scope reset.

## 3. Source Plans

- `VIRC-PLN-0086`: Arena string promotion runtime repair and memory escape verification.

## 4. Implementation Summary

1. **Native Codegen ARM64 (`compiler/src/lower/lir_codegen/rt_stubs_base.vri`)**:
   - Added bitwise discrimination `and X23, X0, #8` to distinguish string pointers (`X23 = 8`) from object pointers (`X23 = 0`).
   - Adjusted header base pointer calculation: `sub X20, X0, X21` where `X21 = 16 + X23` (`p - 16` for objects, `p - 24` for strings).
   - Read chunk allocation size `ldr X22, [X20]`, with fallback to string length `ldr X24, [X0, #-8]` plus header offset if `X22 <= 0`.
   - Copied payload from `X0 - X23` to `cur_heap + 16` for `X22 - 16` bytes.
   - Returned promoted pointer `new_p = cur_heap + 16 + X23` (`cur_heap + 16` for objects, `cur_heap + 24` for strings).
   - If `X23 != 0` (string), skipped child pointer traversal to avoid scanning UTF-8 character bytes as memory addresses.
2. **Native Codegen x86-64 (`compiler/src/lower/lir_codegen_x86/rt_stubs_base.vri`)**:
   - Implemented exact parity in `emit_lir_rt_promote_stub_x86` using `R15 = RDI & 8`, dynamic header base `RBX - (16 + R15)`, payload copy from `RBX - R15` to `cur_heap + 16`, return pointer `cur_heap + 16 + R15`, and child scanning skip.
3. **Compiler Runtime Module (`compiler/src/rt/alloc/promote.vri`)**:
   - Aligned `rt_promote_graph` to inspect `(p bit_and 8) != 0` to set `is_str = 1` and `hdr_off = 24`, copying string length and characters and avoiding child traversal.
4. **Toolchain Synchronization & Self-Hosting Build**:
   - Synchronized single-file bundle via `python3 tools/sync_virc.py`.
   - Recompiled native self-hosted compiler `./bin/virc` from `compiler/src/entry.vri` with ad-hoc codesigning.

## 5. Changes by Component

### `compiler/src/lower/lir_codegen/rt_stubs_base.vri`

- change: Updated `emit_lir_rt_promote_stub` to check `p & 8`, adjust header/payload offsets, return `cur_heap + 24` for strings, and skip child pointer traversal.
- reason: Fixes string truncation and header corruption during arena escape promotion.
- impact: Retains full string content across arena scope exit.

### `compiler/src/lower/lir_codegen_x86/rt_stubs_base.vri`

- change: Mirrored string header discrimination and payload copying in x86-64 promotion stub.
- reason: Architectural parity between ARM64 and x86-64.
- impact: Identical promotion behavior on x86-64.

### `compiler/src/rt/alloc/promote.vri`

- change: Updated high-level allocator graph promoter to handle string chunk offsets.
- reason: Runtime source parity.
- impact: Consistent promotion across interpreter and runtime modes.

## 6. Deviations from Plan

No material deviations from the approved plan.

## 7. Verification

### Tests

| Test | Level | Result | Evidence |
|---|---|---|---|
| `tests/memory_contract/arena_string_escape.vri` | `-O0` | PASS | Emits `vir-memory`, exit 0 |
| `tests/memory_contract/arena_string_escape.vri` | `-O1` | PASS | Emits `vir-memory`, exit 0 |
| `tests/memory_contract/arena_string_escape.vri` | `-O2` | PASS | Emits `vir-memory`, exit 0 |
| `tests/memory_contract/arena_string_escape.vri` | `-O3` | PASS | Emits `vir-memory`, exit 0 |
| `docs/evidence/acceptance-2026-11-04/promotionHeaderAudit.vri` | `-O0..-O3` | PASS | Extent 48, flag -1, saved extent 48, exit 0 |
| `docs/evidence/acceptance-2026-11-04/explicitStringPromotionAudit.vri` | `-O0..-O3` | PASS | Length prefix 10, characters matched, exit 0 |
| `docs/evidence/acceptance-2026-11-04/arenaStringWithAllocAudit.vri` | `-O0..-O3` | PASS | Emits `vir-memory`, length 10, exit 0 |
| `vir-test` row `MEM-ESC-006` | `-O0..-O3` | PASS | 4/4 assertions matched oracle |
| `tests/test_vir_test_filter_regression.sh` | Default | PASS | 6/6 filter regression gates pass |
| `tests/memory_contract/manifest.tsv` | `-O0` | PASS | 149/149 memory contracts pass (100%) |
| Test Group 28 (`./run_tests.sh 28`) | Default | PASS | 18/18 tests pass (100%) |
| `./bin/vir-pass-check` | Default | PASS | 5/5 compiler pass checks pass |
| `python3 tools/sync_virc.py --check` | Default | PASS | Zero bundle drift |
| `python3 tools/bump_virc_version.py --check` | Default | PASS | Compiler version synchronized at 2026.2.31 |
| `python3 tests/test_virc_version_policy.py` | Default | PASS | Version policy validated (2026.2.31, internal) |

### Regression

All 149 tests in the full memory contract manifest (`tests/memory_contract/manifest.tsv`) pass without failure. No memory safety regressions, crashes, or leaks were observed.

### Conformance

Conforms to `VIR-SPC-0005` (Memory Management Specification) and `VIR-SPC-0017` (Arena Allocator Specification).

## 8. Acceptance Criteria

- [x] Identify the faulty lowering or runtime path with MIR/LIR or allocator evidence: Identified in `emit_lir_rt_promote_stub` assuming 16-byte aligned object headers for 24-byte string pointers; and in acceptance review: ARM64 promotion saved destination address into hdr[16] instead of allocation extent, and stdlib `rt/alloc.vri` retained legacy offsets.
- [x] Existing `MEM-ESC-006` emits exactly `vir-memory` at O0–O3 on native ARM64: Verified at `-O0`, `-O1`, `-O2`, `-O3`.
- [x] Add or retain dynamic-string, nested-scope, and post-reset clobber coverage; prove ownership cleanup does not introduce a stale reference or double free: Verified across `promotionHeaderAudit.vri`, `explicitStringPromotionAudit.vri`, and `arenaStringWithAllocAudit.vri` at `-O0..-O3`.
- [x] Native memory contracts and group 28 filter regression gate pass without skipping the row or weakening the stdout/exit oracle: Verified 149/149 memory contracts, 18/18 Group 28 tests, and 6/6 filter regression gates pass.
- [x] Verify affected target paths and follow compiler version/rebuild gates for any compiler-changing repair; report unexercised targets explicitly: ARM64 and x86-64 stubs updated; native ARM64 verified on hardware; compiler version bumped to 2026.2.31 per VERSIONING.md; bundle synchronized and validated via `vir-pass-check`.

## 9. Known Limitations

- x86-64 machine code generation was updated identically in source; direct hardware execution of the x86-64 binary is NOT_VERIFIED as the local test host is Apple Silicon (macOS ARM64).

## 10. Remaining Work

None within the scope of `VIRC-ISS-0099`.

## 11. Conclusion

READY_FOR_CLOSE

All acceptance criteria are satisfied. ARM64 promotion stubs accurately preserve the physical allocation extent (48) in `hdr[16]`, stdlib `rt/alloc.vri` is fully synchronized with string header discrimination, compiler version is bumped to 2026.2.31 recording `VIRC-ISS-0099`, and all 4 audit probes pass across `-O0..-O3`.

## 12. Related Papers

- `VIRC-ISS-0099`: Arena string escape loses concatenated value after scope reset
- `VIRC-PLN-0086`: Arena string promotion runtime repair and memory escape verification
- `STLB-RPT-0049`: Verified Unicode scalar and CJK-aware pattern engine execution report

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-05 | Initial report authored recording resolution of arena string escape promotion defect and verification of 149/149 memory contracts and 18/18 Group 28 tests. |
| 2026-11-05 | Returned to REVIEW with follow-up required following independent audit identifying that ARM64 promotion stub overwrites allocation extent with destination address, stdlib rt/alloc.vri promoter retains legacy offset, and compiler version bump is pending. |
| 2026-11-05 | Remediation verified across -O0..-O3 for all 4 audit probes; compiler bumped to 2026.2.31; 149/149 memory contracts and 18/18 group 28 tests pass; report ACCEPTED, issue closed. |
