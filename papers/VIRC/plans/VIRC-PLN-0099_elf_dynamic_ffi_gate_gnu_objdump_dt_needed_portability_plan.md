---
id: "VIRC-PLN-0099"
type: "PLAN"
domain: "VIRC"
title: "ELF dynamic FFI gate GNU objdump DT_NEEDED portability plan"
status: "COMPLETED"
created: "2026-11-28"
updated: "2026-11-28"
owners:
  - "compiler"
components:
  - "backend-verification"
related:
  issues:
    - "VIRC-ISS-0120"
  plans: []
  reports:
    - "VIRC-RPT-0119"
supersedes: null
superseded_by: null
tags:
  - "linux-arm64"
  - "ffi"
  - "test-oracle"
---

# VIRC-PLN-0099 — ELF dynamic FFI gate GNU objdump DT_NEEDED portability plan

## 1. Objective

Make `tests/backend_convergence/test_elf_dynamic_ffi.sh` match exact `DT_NEEDED` library entries across GNU and LLVM `objdump` whitespace padding while rejecting missing or non-exact library names, and register an automated regression oracle in `./run_tests.sh 3`.

## 2. Source Issues

- `VIRC-ISS-0120` — ELF dynamic FFI gate rejects GNU objdump DT_NEEDED padding.

## 3. Scope

### In Scope
- Replace fixed `grep -Fq "NEEDED  $library"` in `tests/backend_convergence/test_elf_dynamic_ffi.sh` with exact `awk` field matching (`$1 == "NEEDED" && $2 == expected && NF == 2`) and `--check-needed-file`.
- Add `tests/backend_convergence/test_elf_dynamic_ffi_needed_oracle.sh` and register it in `tests/backend_convergence/test_backend_convergence_gates.sh` (`./run_tests.sh 3`).

### Out of Scope
- Compiler codegen, ELF writer, and compiler version bump (test-only fix per `compiler/VERSIONING.md`).

## 4. Current Architecture

`tests/backend_convergence/test_elf_dynamic_ffi.sh` used `grep -Fq "NEEDED  $library"` (hardcoded two spaces), which matched LLVM `objdump` output but failed on GNU `binutils` `objdump -p` output (many spaces between `NEEDED` and `libc.so.6`) and allowed suffix lookalikes such as `libc.so.6.evil`.

## 5. Proposed Architecture

Use `awk -v expected="$library" '$1 == "NEEDED" && $2 == expected && NF == 2 {found=1} END {exit !found}' "$headers"` inside `check_needed_library()`, expose `--check-needed-file <headers> <library>` before scratch allocation, and cover both GNU/LLVM formats and negative lookalikes via `test_elf_dynamic_ffi_needed_oracle.sh`.

## 6. Design Decisions

### Decision 1 — Exact two-column `awk` field matching

**Decision:** Match `$1 == "NEEDED" && $2 == expected && NF == 2`.

**Rationale:** Accepts arbitrary POSIX whitespace padding (GNU spaces, LLVM two spaces, tabs) while rejecting prefix/suffix lookalikes and extra tokens.

**Alternatives considered:** Regular expression `grep -E` (less strict on trailing tokens and quoting).

**Trade-offs:** POSIX-portable with zero new tool dependencies.

## 7. Implementation Plan

### Phase 1 — Update gate & register oracle
- files/modules: `tests/backend_convergence/test_elf_dynamic_ffi.sh`, `tests/backend_convergence/test_elf_dynamic_ffi_needed_oracle.sh`, `tests/backend_convergence/test_backend_convergence_gates.sh`.
- changes: Added `check_needed_library`, `--check-needed-file`, and positive/negative oracle script wired into Group 3 backend convergence gates.
- dependencies: None.
- expected result: `test_backend_convergence_gates.sh` passes (`62/62` + DT_NEEDED oracle).

## 8. Compatibility

Test-only change; zero compiler, ABI, parser, or stdlib compatibility impact.

## 9. Migration

No migration required.

## 10. Validation Plan

- Run `bash tests/backend_convergence/test_elf_dynamic_ffi_needed_oracle.sh` against real GNU `objdump` evidence (`docs/evidence/acceptance-2026-11-26/linux-arm64-runtime/bin/ffi-bind_c-O0.elf.headers`), LLVM fixtures, and negative controls.
- Run `bash tests/backend_convergence/test_backend_convergence_gates.sh` and `./run_tests.sh 3`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Accepting partial/lookalike library names | Low | Medium | Enforce `NF == 2 && $2 == expected` and assert rejections in oracle test |

## 12. Rollback Strategy

Revert the three scripts under `tests/backend_convergence/`.

## 13. Exit Criteria

- Positive GNU/LLVM/tab `DT_NEEDED` matching and negative lookalike rejection verified in `test_backend_convergence_gates.sh` (`./run_tests.sh 3`) and recorded in accepted `VIRC-RPT-0119`.

## 14. Related Papers

- `VIRC-ISS-0120`
- `VIRC-RPT-0119`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-28 | Created, implemented, and completed plan for `VIRC-ISS-0120`. |
