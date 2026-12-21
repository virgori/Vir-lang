---
id: "VIRC-PLN-0163"
type: "PLAN"
domain: "VIRC"
title: "Tighten PE and ELF x86-64 rt_promote_graph to ABI_ACTIVE_MARK_OFFSET while preserving r15, emit 12 PE atomic stubs, preserve target.vri Cmp metadata, and support non-macOS FFI oracle"
status: "COMPLETED"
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
  plans: []
  reports:
    - "VIRC-RPT-0193"
supersedes: null
superseded_by: null
tags:
  - "x86-64"
  - "pe"
  - "arena"
  - "atomics"
---

# VIRC-PLN-0163 — Tighten PE and ELF x86-64 rt_promote_graph to ABI_ACTIVE_MARK_OFFSET while preserving r15, emit 12 PE atomic stubs, preserve target.vri Cmp metadata, and support non-macOS FFI oracle

## 1. Objective

Close `VIRC-ISS-0184` by fixing x86-64 sub-arena promotion scoping and `r15` preservation on both PE and ELF, emitting all 12 PE x86-64 atomic runtime stubs, preserving `MirInstr` metadata during `target.vri` `Cmp*` rewriting, and adding target-aware `EXPECT_NON_MACOS` support in `run_tests.sh`.

## 2. Source Issues

- VIRC-ISS-0184

## 3. Scope

### In Scope

- `compiler/src/backend/pe/stubs_x86_64/sys_misc.vri`: `pe_append_stub_promote_graph_x86`
- `compiler/src/lower/lir_codegen_x86/rt_stubs_base.vri`: `emit_lir_rt_promote_stub_x86`
- `compiler/src/backend/pe/layout.vri`, `stubs_x86_math.vri`, `stubs_x86_64/runtime.vri`: 12 PE x86-64 `rt_atomic_*` stubs
- `compiler/src/ir/mir/opt/target.vri`: `mir_copy_instr_metadata` on rewritten `Cmp*`
- `run_tests.sh`, `tests/strict_v2/ffi_wrong_target_branch_repro.vri`, `tests/strict_v2/ffi_wrong_target_local_or_e2e.vri`
- `compiler/src/main/driver/config.vri` (`2026.2.106`) and `compiler/generated/virc.vri`

### Out of Scope

- x86-64 streaming arena lifetime for MC symbol strings and length-prefixed `rt_str_len`/`rt_str_eq` (deferred to Wave 2 / `VIRC-ISS-0185`).

## 4. Current Architecture

- ARM64 `emit_lir_rt_promote_stub` already tightens `arena_base` using `[x28 + ABI_ACTIVE_MARK_OFFSET]` (`32744`) and keeps `x28` intact so `[x28 + 32752]` always addresses the global runtime header's permanent heap cursor.
- Both x86-64 implementations previously clobbered `r15` to hold `is_string_offset` and read `[r12 + 32752]`, which broke whenever `arena_base` (`r12`) was tightened to `active_mark`.

## 5. Proposed Architecture

- Keep `r15` untouched throughout `rt_promote_graph` on x86-64 (save/use `rbp` for `is_string_offset`), tighten `arena_base` (`rdx`/`rsi`) to `[r15 + 32744]` when in `(arena_base, arena_top]`, validate `payload_size <= 1 GiB`, and allocate promoted blocks from `[r15 + 32752]` with `[r15 + 24]` fallback.
- Place 12 32-byte-aligned PE x86-64 atomic stubs at offsets `21504..21888` inside the existing `PE_STUB_END = 24576` stub table.

## 6. Design Decisions

### Decision 1

**Decision:** Use `rbp` (saved/restored) for `is_string_offset` instead of `r15`, and address `[r15 + 32744]` / `[r15 + 32752]` directly.

**Rationale:** `r15` is the dedicated x86-64 runtime header register matching ARM64 `x28`; preserving it guarantees recursive promotion calls also see the true `ABI_ACTIVE_MARK_OFFSET` and `ABI_PERM_HEAP_OFFSET`.

**Alternatives considered:** Passing `runtime_header` as a 4th argument. Rejected because callers across LIR/MC already pass the canonical 3-arg `(p, arena_base, arena_top)` ABI.

**Trade-offs:** None; fits cleanly inside existing `PE_STUB_PROMOTE_GRAPH` (640-byte) slot.

## 7. Implementation Plan

### Phase 1 — x86-64 `rt_promote_graph` & `target.vri` metadata

- files/modules: `sys_misc.vri`, `rt_stubs_base.vri`, `target.vri`
- changes: Preserve `r15`, add `ABI_ACTIVE_MARK_OFFSET` tightening + 1 GiB upper bound, call `mir_copy_instr_metadata` on rewritten `Cmp*`.
- expected result: `AI-002/004/010/011/039/040` `-O2/-O3`, `LIFETIME-SCALAR-001`, and `GENERIC-INTERNAL-001` pass on Windows x86_64 and Linux x86_64.

### Phase 2 — PE x86-64 Atomic Stubs & Non-macOS FFI Oracle

- files/modules: `pe/layout.vri`, `pe/stubs_x86_math.vri`, `pe/stubs_x86_64/runtime.vri`, `run_tests.sh`, `tests/strict_v2/ffi_wrong_target_*.vri`
- changes: Emit 12 `rt_atomic_*` Win64 stubs and add `EXPECT_NON_MACOS` support.
- expected result: 0 PE unresolved warnings when building `virc.exe`; both FFI tests pass on macOS, Linux, and Windows.

## 8. Compatibility

- Preserves existing 3-argument `rt_promote_graph` ABI and all existing PE stub slot offsets (`PE_STUB_END = 24576` unchanged).

## 9. Migration

No migration required.

## 10. Validation Plan

- Sync `compiler/generated/virc.vri` (`python3 tools/sync_virc.py --check`).
- 3-stage bit-exact self-host bootstrap (`virc 2026.2.106`) + `vm.vri` `-O0..-O3`.
- Cross-compile `windows-x86_64` and `linux-x86_64` `virc` binaries with 0 unresolved PE warnings.
- Verify on Windows x86_64, Linux x86_64 WSL2, and macOS ARM64 Group 3.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| PE stub slot overflow in `PE_STUB_PROMOTE_GRAPH` | Low | High | Verified by `pe_verify_and_pad_slot` during `virc.exe` cross-compile. |

## 12. Rollback Strategy

Revert the single `VIRC-ISS-0184` commit and re-run `python3 tools/sync_virc.py` and 3-stage self-host bootstrap.

## 13. Exit Criteria

- 3-stage bit-exact self-host bootstrap passes (`virc 2026.2.106`).
- Zero unresolved PE warnings on `virc.exe`.
- `AI-002/004/010/011/039/040` (`-O2/-O3`), `LIFETIME-SCALAR-001`, `GENERIC-INTERNAL-001`, and `ffi_wrong_target_*` pass on Windows x86_64 and Linux x86_64; macOS Group 3 passes `120/120`.

## 14. Related Papers

- `VIRC-ISS-0184`
- `VIRC-RPT-0193`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Plan completed and verified in `VIRC-RPT-0193`. |
