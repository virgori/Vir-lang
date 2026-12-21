---
id: "VIRC-RPT-0193"
type: "REPORT"
domain: "VIRC"
title: "Verify x86-64 rt_promote_graph sub-arena active_mark scoping, 12 PE atomic stubs, target.vri Cmp metadata, and non-macOS FFI oracle in virc 2026.2.106"
status: "ACCEPTED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler-team"
components:
  - "compiler/src/backend/pe"
  - "compiler/src/lower/lir_codegen_x86"
  - "compiler/src/ir/mir/opt"
  - "tests"
related:
  issues:
    - "VIRC-ISS-0184"
  plans:
    - "VIRC-PLN-0163"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "verification"
  - "x86-64"
  - "pe"
  - "arena"
  - "atomics"
---

# VIRC-RPT-0193 — Verify x86-64 rt_promote_graph sub-arena active_mark scoping, 12 PE atomic stubs, target.vri Cmp metadata, and non-macOS FFI oracle in virc 2026.2.106

## 1. Executive Summary

All fixes in `VIRC-ISS-0184` / `VIRC-PLN-0163` are verified in `virc 2026.2.106` (3-stage bit-exact self-host bootstrap: `8,914,063` bytes identical). Preserving `r15` and enforcing `ABI_ACTIVE_MARK_OFFSET` (`[r15 + 32744]`) in x86-64 PE and ELF `rt_promote_graph` resolved silent `-O2`/`-O3` operand corruption inside `virc.exe` (`AI-002/004/010/011/039/040` 12/12 PASS), `LIFETIME-SCALAR-001` (`-O0/-O2` PASS), and `GENERIC-INTERNAL-001` (PASS). All 12 PE x86-64 `rt_atomic_*` stubs link with `0` unresolved warnings, and macOS ARM64 Group 3 passed `120/120`.

## 2. Source Issues

- `VIRC-ISS-0184`

## 3. Source Plans

- `VIRC-PLN-0163`

## 4. Implementation Summary

1. Updated `pe_append_stub_promote_graph_x86` (`compiler/src/backend/pe/stubs_x86_64/sys_misc.vri`) and `emit_lir_rt_promote_stub_x86` (`compiler/src/lower/lir_codegen_x86/rt_stubs_base.vri`) to preserve `r15`, use `rbp` for `is_string_offset`, tighten `arena_base` to `[r15 + 32744]` when in `(arena_base, arena_top]`, validate `payload_size <= 1 GiB`, and allocate from `[r15 + 32752]`.
2. Added all 12 PE x86-64 `rt_atomic_*` runtime stubs in `pe/layout.vri`, `pe/stubs_x86_math.vri`, and `pe/stubs_x86_64/runtime.vri`.
3. Called `mir_copy_instr_metadata` on rewritten `Cmp*` instructions in `compiler/src/ir/mir/opt/target.vri`.
4. Added `EXPECT_NON_MACOS` handling in `run_tests.sh` and annotated `ffi_wrong_target_branch_repro.vri` and `ffi_wrong_target_local_or_e2e.vri`.
5. Bumped `virc` to `2026.2.106` and synchronized `compiler/generated/virc.vri`.

## 5. Changes by Component

### `compiler/src/backend/pe/` & `compiler/src/lower/lir_codegen_x86/`
- change: Fixed `rt_promote_graph` register preservation and `ABI_ACTIVE_MARK_OFFSET` scoping; emitted 12 PE atomic stubs.
- reason: Clobbering `r15` and skipping `active_mark` corrupted outer-arena objects/scalars during sub-arena promotion on x86-64, and missing PE atomic stubs caused unresolved linker warnings.
- impact: Eliminates `-O2`/`-O3` self-host miscompilation in `virc.exe` and fixes `LIFETIME-SCALAR-001`, `GENERIC-INTERNAL-001`, and `AI-002..040`.

### `compiler/src/ir/mir/opt/target.vri` & `run_tests.sh`
- change: Preserved `MirInstr` metadata on rewritten `Cmp*`; added `EXPECT_NON_MACOS` oracle support.
- reason: Rewritten comparisons must retain `MirType.F64`, and cross-target FFI tests intentionally print `LINUX_OK` outside macOS.
- impact: Preserves float compare types and fixes `ffi_wrong_target_*` across Linux ARM64, Linux x86_64, and Windows x86_64.

## 6. Deviations from Plan

No material deviations from `VIRC-PLN-0163`.

## 7. Verification

| Test | Result | Evidence |
|---|---|---|
| `python3 tools/sync_virc.py --check` | PASS | `virc.vri is already identical to source modules.` |
| macOS ARM64 3-stage bit-exact bootstrap (`virc 2026.2.106`) | PASS | `STAGE2_STAGE3_BIT_EXACT=PASS` (`8,914,063` bytes identical) |
| macOS ARM64 `benchmarks/suite/vm/vm.vri` (`-O0..-O3`) | PASS | `1679159690` across all 4 opt levels |
| Cross-compile `windows-x86_64` `virc.exe` | PASS | `0` unresolved PE warnings (`11,885,204` bytes code) |
| macOS ARM64 `./run_tests.sh 3` | PASS | `120/120 PASS` (`0` unallowlisted raw offsets across 414 files) |
| Windows x86_64 `AI-002/004/010/011/039/040` (`-O2`, `-O3`) | PASS | `12/12 PASS` (`rc=0`) |
| Windows x86_64 `LIFETIME-SCALAR-001` (`-O0`, `-O2`) & `GENERIC-INTERNAL-001` | PASS | `true\n7\n8` and `1` (`rc=0`) |
| Windows x86_64 & WSL2 Linux x86_64 `ffi_wrong_target_*` + `promotionScalarIdentity` | PASS | `LINUX_OK` and `true\n7\n8` |

## 8. Acceptance Criteria

- [x] PE and ELF x86-64 `rt_promote_graph` preserve `r15` and enforce `ABI_ACTIVE_MARK_OFFSET`.
- [x] All 12 `rt_atomic_*` PE x86-64 stubs emitted with `0` unresolved warnings.
- [x] `target.vri` preserves `MirInstr` metadata on `Cmp*` rewrites.
- [x] `run_tests.sh` supports `EXPECT_NON_MACOS` for `ffi_wrong_target_*`.
- [x] 3-stage bit-exact self-host bootstrap and cross-target verifications pass.

## 9. Known Limitations

- Remaining x86-64 issues (`AI-050` `pending_stack_args` after `MIR_INTR_BACKWARD`, streaming arena dangling `cname_str` in `mc_verify`, and length-prefixed x86-64 `rt_str_*` stubs) are tracked in Wave 2 (`VIRC-ISS-0185`).

## 10. Remaining Work

Implement Wave 2 (`VIRC-ISS-0185`) and continue driving all 4 native targets to 100% pass rate.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0184`
- `VIRC-PLN-0163`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Accepted verification report for `VIRC-ISS-0184` (`virc 2026.2.106`). |
