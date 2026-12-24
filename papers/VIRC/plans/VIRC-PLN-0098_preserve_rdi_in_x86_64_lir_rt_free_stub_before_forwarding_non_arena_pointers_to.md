---
id: "VIRC-PLN-0098"
type: "PLAN"
domain: "VIRC"
title: "Preserve RDI in x86_64 LIR_RT_FREE stub before forwarding non-arena pointers to vir_free"
status: "APPROVED"
created: "2026-11-20"
updated: "2026-12-22"
owners:
  - "compiler"
components:
  - "backend"
  - "x86_64"
  - "allocator"
  - "runtime-stubs"
related:
  issues:
    - "VIRC-ISS-0117"
  plans: []
  reports:
    - "VIRC-RPT-0214"
supersedes: null
superseded_by: null
tags:
  - "x86_64"
  - "rt_free"
  - "allocator"
---

# VIRC-PLN-0098 — Preserve RDI in x86_64 LIR_RT_FREE stub before forwarding non-arena pointers to vir_free

## 1. Objective

Fix `VIRC-ISS-0117` so `LIR_RT_FREE` on x86_64 preserves the original argument pointer `RDI` when checking for a bump-arena header, allowing `free(p)` on TLSF heap allocations (`alloc_zeroed`, `realloc`, `vir_alloc`) to forward `p` cleanly to `vir_free` with full parity against ARM64.

## 2. Source Issues

- `VIRC-ISS-0117`

## 3. Scope

### In Scope
- `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri`: compute `hdr = RDI - 16` into `X86_RCX` instead of mutating `X86_RDI`.
- Bump compiler version once (`2026.2.38` -> `2026.2.39`) via `tools/bump_virc_version.py`, sync `compiler/generated/virc.vri` via `tools/sync_virc.py`, and rebuild `bin/virc` and `bin/virc.exe`.
- Add permanent regression fixture covering `free(alloc(...))`, `free(alloc_zeroed(...))`, and `free(realloc(...))` registered in `tests/spec_gap_contract/manifest.tsv` (and verified on `macos-arm64`, `linux-arm64`, and `linux-x86_64` at `-O0` and `-O3`).

### Out of Scope
- Changing arena header layout, TLSF allocator internals, or ARM64/PE stubs (already correct).

## 4. Current Architecture

In `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri:363-380`, `LIR_RT_FREE` performs `sub rdi, 16` in place before testing `*(hdr + 8) == 1`. When the flag does not equal `1`, the branch targets `heap_free_target` and executes `jmp vir_free` with `RDI = p - 16`, corrupting the pointer argument to `vir_free`.

## 5. Proposed Architecture

Copy `X86_RDI` into caller-saved scratch register `X86_RCX`, subtract `16` from `X86_RCX`, and perform all arena header loads/stores and bump-pointer rewind comparisons using `X86_RCX`. Leave `X86_RDI` completely unmodified so `jmp vir_free` receives the original user pointer `p`, while preserving the 5-byte `0xE9 <rel32>` tail-jump layout required by `mc_encoder_x86_64.vri:497-503`.

## 6. Design Decisions

### Decision 1 — Use `X86_RCX` for bump-arena header computation instead of restoring `RDI` in the `heap_free_target` branch

**Decision:** Compute `X86_RCX = X86_RDI - 16` and leave `X86_RDI` unmodified throughout `LIR_RT_FREE`.
**Rationale:** Matches ARM64 (`calls.vri:631`, `sub x1, x0, #16`), adds zero instructions after `heap_free_target`, and preserves `mc_encoder_x86_64.vri:497`'s assumption that the final 5 bytes of `LIR_RT_FREE` are `0xE9 <rel32>`.
**Alternatives considered:** Adding `add rdi, 16` at `heap_free_target`. Works, but still keeps `0xE9` at the end while adding an extra mutation on the hot non-arena path; keeping `RDI` immutable is cleaner and matches ARM64.
**Trade-offs:** Uses one extra caller-saved register (`X86_RCX`), which is volatile under SysV AMD64 ABI and otherwise unused in `LIR_RT_FREE`.

## 7. Implementation Plan

1. Edit `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri:362-382` to use `X86_RCX` for `hdr`.
2. Bump compiler version to `2026.2.39` (`python3 tools/bump_virc_version.py 2026.2.39`), sync `compiler/generated/virc.vri` (`python3 tools/sync_virc.py`), bootstrap `bin/virc` and `bin/virc.exe`, and verify self-hosting fixpoint + `tools/sync_virc.py --check`.
3. Add and register regression test `tests/spec_gap_contract/test_alloc_free_heap_forwarding_contract.vri` verifying `alloc` + `alloc_zeroed` + `realloc` + `free`.
4. Verify across `macos-arm64`, `macos-arm64-libsystem`, `linux-arm64`, and `linux-x86_64` at `-O0` and `-O3`, including `AI-044`..`AI-049` and `objdump -d` verification of `LIR_RT_FREE` on `linux-x86_64`.

## 8. Compatibility

Strictly backward-compatible bug fix; restores documented `free(...)` semantics on x86_64.

## 9. Migration

None required.

## 10. Validation Plan

- `python3 tools/sync_virc.py --check`
- Disassembly verification (`objdump -d`) confirming `LIR_RT_FREE` preserves `RDI` across `jne` to `jmp vir_free`.
- Runtime execution of the new `alloc_zeroed`/`realloc`/`free` regression and `AI-044`..`AI-049` on `macos-arm64`, `macos-arm64-libsystem`, `linux-arm64`, and `linux-x86_64` at `-O0` and `-O3`.
- `./run_tests.sh 26`, `./run_tests.sh 3`, and `./paper validate`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| `mc_encoder_x86_64.vri:497` rejects stub layout | Low | High | Tail of `LIR_RT_FREE` remains `0xE9 <rel32>`, verified by compiling & running on `linux-x86_64` |
| Bootstrap compiler regression | Low | High | Run 2-stage self-host build + `sync_virc.py --check` + `./run_tests.sh 26` & `3` |

## 12. Rollback Strategy

Revert `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri` and version bump via `git checkout`.

## 13. Exit Criteria

- [ ] `stub_emit.vri` updated to preserve `X86_RDI` in `LIR_RT_FREE`.
- [ ] `bin/virc 2026.2.39` and `bin/virc.exe` rebuilt and synced (`sync_virc.py --check` PASS).
- [ ] New regression and `AI-044`..`AI-049` pass on `macos-arm64`, `macos-arm64-libsystem`, `linux-arm64`, and `linux-x86_64` at `-O0` and `-O3`.
- [ ] Accepted `VIRC-RPT` written and linked; `VIRC-ISS-0117` closed and `VIRC-PLN-0098` completed.

## 14. Related Papers

- `VIRC-ISS-0117`
- `STLB-ISS-0064`
- `STLB-ISS-0065`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-20 | Initial approved plan for `VIRC-ISS-0117`. |
| 2026-12-22 | Linked VIRC-RPT-0214 |
