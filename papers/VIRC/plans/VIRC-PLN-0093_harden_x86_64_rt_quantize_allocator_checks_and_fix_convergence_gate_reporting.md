---
id: "VIRC-PLN-0093"
type: "PLAN"
domain: "VIRC"
title: "Harden x86-64 rt_quantize allocator checks and fix convergence gate reporting"
status: "COMPLETED"
created: "2026-11-17"
updated: "2026-11-17"
owners:
  - "compiler"
components:
  - "x86-64-codegen"
  - "mc-printer"
  - "runtime-allocator"
  - "backend-verification"
related:
  issues:
    - "VIRC-ISS-0107"
  plans: []
  reports:
    - "VIRC-RPT-0112"
supersedes: null
superseded_by: null
tags:
  - "linux"
  - "x86-64"
  - "allocator"
  - "quantize"
  - "convergence"
---

# VIRC-PLN-0093 — Harden x86-64 rt_quantize allocator checks and fix convergence gate reporting

## 1. Objective

Resolve **VIRC-ISS-0107** by hardening `rt_quantize` allocation arithmetic and heap boundary validation on Linux x86-64 (both assembly printer and direct ELF emission), adding positive and trap regressions, fixing execution accounting in `test_x86_runtime_o0_o3.sh`, and separating `PASS` / `PARTIAL` / `BLOCKED` outcomes in `test_backend_convergence_gates.sh`.

## 2. Source Issues

- `VIRC-ISS-0107`

## 3. Scope

### In Scope

- `compiler/src/ir/mc/mc_printer/stubs_x86.vri` (`rt_quantize`)
- `compiler/src/lower/lir_codegen_x86/rt_stubs_math/backward_quantize.vri` (`emit_lir_rt_quantize_stub_x86`, keeping direct ELF and assembly convergent and staying within `PE_SLOT_SIZE_QUANTIZE = 3072`)
- Regression fixtures in `tests/strict_v2/`
- `tests/backend_convergence/test_x86_runtime_o0_o3.sh` dynamic execution counters and regression inclusion
- `tests/backend_convergence/test_backend_convergence_gates.sh` status distinction and `REQUIRE_ALL_RUNNERS=1` handling
- Compiler generated bundle sync, internal version bump, and `bin/virc` rebuild

### Out of Scope

- Language SPEC changes (`VIR-SPC-*`)
- Provisioning a Linux ARM64 runtime runner (remains truthfully `BLOCKED`)

## 4. Current Architecture

- `rt_arr_new` (`stubs_x86.vri:251-285`, `stub_emit.vri:24-72`) validates element count bounds, pointer wraparound (`cur > next`), and active heap limit (`[r15 + 32752]` if nonzero else `[r15 + 24]`) before updating `[r15]` or writing object headers, trapping with exit `133` on failure.
- `rt_quantize` in `stubs_x86.vri:606-634` and `backward_quantize.vri:1024-1064` performs unchecked shifts/additions (`shl` + `add 47`), unconditionally writes `[r15]` and `[rdi]`, and runs `.L_q_scale_loop` before checking `numel` bounds.
- `test_x86_runtime_o0_o3.sh:157` prints hard-coded `16/16 ... parity pairs ... (96 executions)` for a loop that executes 12 parity pairs × 6 runs + 4 Q80 direct-only cases × 3 runs = 84 executions.
- `test_backend_convergence_gates.sh:107-116` emits a single `PARTIAL / BLOCKED` line regardless of whether one runner passed or all runners were blocked, and fails to capture sub-gate exit code `77`.

## 5. Proposed Architecture

- Validate tensor pointer (`r12 != 0`), element count (`numel <= 0` returns `0`), maximum element bound (`numel <= 1152921504606846972`), byte-size alignment overflow (`add 47`), arena pointer validity (`r15 != 0`, `[r15] != 0`), address wraparound (`next < cur`), and heap ceiling (`next <= limit` where `limit = [r15 + 32752] != 0 ? [r15 + 32752] : [r15 + 24]`) BEFORE running the scale loop or mutating `[r15]`, and re-verify before committing `[r15]` and writing header/payload bytes. On failure, leave `[r15]` unchanged and trap with exit `133`.
- Count parity pairs, direct-only cases, and actual `run_elf` invocations in `test_x86_runtime_o0_o3.sh`.
- Capture sub-gate `77` exits in `test_backend_convergence_gates.sh` and print distinct `PASS`, `PARTIAL`, and `BLOCKED` banners while enforcing `exit 2` when `REQUIRE_ALL_RUNNERS=1` and any runner is blocked.

## 6. Design Decisions

### Decision 1 — Check both pre-scale-loop and pre-commit without touching `[r15]`

**Decision:** Run the overflow + heap-limit check via a non-mutating check before `.L_q_scale_loop` and verify/commit right before `mov [r15], rdx`.

**Rationale:** Prevents out-of-bounds reads in `.L_q_scale_loop` on forged large `numel` for `bits: 4/8` as well as preventing `[r15]` corruption and out-of-bounds writes on `bits: 4/8/16/32`.

**Alternatives considered:** Checking only after `.L_q_scale_loop`.

**Trade-offs:** Small constant overhead (~15 instructions) per `quantize` call, negligible compared to tensor quantization work.

### Decision 2 — Keep direct ELF and assembly stub behavior convergent

**Decision:** Apply the identical allocator check in both `stubs_x86.vri` and `backward_quantize.vri` (`emit_lir_rt_quantize_stub_x86`).

**Rationale:** `test_x86_runtime_o0_o3.sh` exercises both `-o` (`elf`) and `-S` (`asm.elf`) consumers; keeping them identical guarantees convergence and keeps PE trap patching (`pe_patch_quantize_traps_x86`) working within the 3072-byte `PE_SLOT_SIZE_QUANTIZE`.

**Alternatives considered:** Patching only `stubs_x86.vri`.

**Trade-offs:** Modifies both x86 quantize emitters instead of one.

## 7. Implementation Plan

### Phase 1 — Compiler x86-64 `rt_quantize` Allocator Hardening

- files/modules: `compiler/src/ir/mc/mc_printer/stubs_x86.vri`, `compiler/src/lower/lir_codegen_x86/rt_stubs_math/backward_quantize.vri`
- changes: Add non-null, `numel` bound, overflow, wraparound, and `[r15 + 32752]` / `[r15 + 24]` heap-limit checks before `[r15]` writes and before `.L_q_scale_loop`; trap with exit `133` leaving `[r15]` unchanged.
- dependencies: `compiler/generated/virc.vri` sync and `bin/virc` rebuild.
- expected result: Valid quantize passes; overflow / OOM traps exit `133` with valid heap preserved.

### Phase 2 — Regression Fixtures & Script Fixes

- files/modules: `tests/strict_v2/quantize_*.vri`, `tests/backend_convergence/test_x86_runtime_o0_o3.sh`, `tests/backend_convergence/test_backend_convergence_gates.sh`
- changes: Add valid heap continuity and overflow/OOM trap fixtures; replace hard-coded `96` and `16 parity pairs` in `test_x86_runtime_o0_o3.sh`; separate `PASS` / `PARTIAL` / `BLOCKED` and catch exit `77` in `test_backend_convergence_gates.sh`.
- dependencies: Phase 1.
- expected result: Accurate counts and clear gate statuses verified on `vir-windows`.

### Phase 3 — Versioning, Validation & Closure

- files/modules: `compiler/version.json`, `compiler/src/main/driver/config.vri`, `compiler/generated/virc.vri`, `VIRC-RPT-0094+`
- changes: Sync bundle, bump version for `VIRC-ISS-0107`, rebuild `bin/virc`, run all convergence & negative runner checks, and record REPORT.
- dependencies: Phases 1–2.
- expected result: Clean `--check`, policy test, `./paper validate`, and real runner logs.

## 8. Compatibility

- ABI/CLI/Source compatible for all valid programs; invalid overflowing or out-of-memory quantize calls now deterministically trap with exit `133` matching `rt_arr_new` / `rt_arr_push`.

## 9. Migration

No migration required.

## 10. Validation Plan

- Rebuild compiler via `tools/sync_virc.py` and `bin/virc` self-host compile.
- Run `tests/backend_convergence/test_x86_convergence_o0_o3.sh`.
- Run `tests/backend_convergence/test_x86_runtime_o0_o3.sh` on `vir-windows` via `tools/vir_linux_x86_runner.sh`.
- Run `tests/backend_convergence/test_elf_dynamic_ffi.sh` on `vir-windows`.
- Test `tests/backend_convergence/test_backend_convergence_gates.sh` under:
  1. No runners (`BLOCKED`), with and without `REQUIRE_ALL_RUNNERS=1` (exit 2 vs exit 0).
  2. `VIR_LINUX_X86_RUNNER` active, ARM64 missing (`PARTIAL`), with and without `REQUIRE_ALL_RUNNERS=1` (exit 2 vs exit 0).
- Run `tools/bump_virc_version.py --check`, `tools/sync_virc.py --check`, `tests/test_virc_version_policy.py`, and `./paper validate`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| PE quantize slot overflow (`PE_SLOT_SIZE_QUANTIZE = 3072`) | Low | Medium | Keep checks compact (~100 bytes) and verify Windows x86-64 target compilation |
| Subtle register clobber in `rt_quantize` helper | Low | High | Preserve `rbx, rbp, r8, r12, r13, r14, r15` cleanly; test O0–O3 |

## 12. Rollback Strategy

Revert the commits/changes to `stubs_x86.vri`, `backward_quantize.vri`, and the two convergence scripts and re-run `tools/sync_virc.py`.

## 13. Exit Criteria

- [x] implementation completed;
- [x] test suite passes on real Linux x86-64 runner;
- [x] acceptance criteria satisfied;
- [x] report generated;
- [x] linked issues moved to VERIFYING/RESOLVED/CLOSED.

## 14. Related Papers

- `VIRC-ISS-0107`
- `VIRC-ISS-0073`
- `VIRC-RPT-0112`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-17 | Initial approved plan for VIRC-ISS-0107 |
| 2026-11-17 | Completed and verified via VIRC-RPT-0112 |
| 2026-11-17 | Linked VIRC-RPT-0112 |
