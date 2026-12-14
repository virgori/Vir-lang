---
id: "VIRC-PLN-0104"
type: "PLAN"
domain: "VIRC"
title: "Phased migration of compiler internals from untyped raw-offset native_read_i64/native_write_i64 accesses to typed entities and enforced boundary audit"
status: "COMPLETED"
created: "2026-11-28"
updated: "2026-11-29"
owners:
  - "compiler"
components:
  - "frontend"
  - "semantic"
  - "ir"
  - "lowering"
  - "backend"
  - "diagnostic"
  - "ide"
  - "driver"
related:
  issues:
    - "VIRC-ISS-0122"
  plans: []
  reports:
    - "VIRC-RPT-0124"
supersedes: null
superseded_by: null
tags:
  - "type-safety"
  - "compiler-internals"
  - "refactor"
  - "bootstrap-debt"
  - "maintainability"
---

# VIRC-PLN-0104 — Phased migration of compiler internals from untyped raw-offset native_read_i64/native_write_i64 accesses to typed entities and enforced boundary audit

## 1. Objective

Eliminate untyped hardcoded-offset `native_read_i64` / `native_write_i64` struct/container accesses across compiler-core subsystems (`compiler/src/` excluding `bootstrap/` and `rt/`), replacing them with canonical typed Vir `entity` definitions, typed field accesses, and typed accessors (`fat_str_data`/`fat_str_len`, `vec_*`, `Mir*`, `Lir*`, `MC*`, `AstNode`, semantic/borrow/diagnostic/IDE/driver entities), while preserving self-hosting `Stage-2 === Stage-3` bit-exact fixpoint and enforcing the low-level boundary via a native automated test gate registered in `./run_tests.sh`.

## 2. Source Issues

- `VIRC-ISS-0122`

## 3. Scope

### In Scope
- Migrate compiler-core internal data structures and callers across all 5 architectural waves (`ir/`, `target/`, `pipeline.vri`, `lower/`, `backend/`, `frontend/`, `semantic/`, `diagnostic/`, `ide/`, `cli/`, `tool/`, `main/`) off hardcoded raw-offset `native_read_i64` / `native_write_i64`.
- Fix missing entity fields (`MirFunc.string_buckets`, `MCModule.provider`, etc.) so entity layouts match allocated storage 1:1.
- Replace raw `FatStr` offset `0`/`8` reads with `fat_str_data` / `fat_str_len` and raw manual doubling arrays with `vec_*_rt`.
- Add and register native shell/awk audit gate `tests/test_no_raw_struct_offsets.sh` in `./run_tests.sh 3`.

### Out of Scope
- Removing low-level memory/allocator/syscall primitives in `compiler/src/bootstrap/` and `compiler/src/rt/` (explicitly allowlisted runtime boundary).
- Replacing genuine binary/object byte-stream I/O (`native_read_u8`/`native_write_u8`/`u32`/`f64` or explicit kernel/FFI ABI structs such as `timespec`/`stat`) where raw byte/word serialization is required by hardware or OS ABI.
- Changing Vir language syntax or public stdlib APIs (`VIRC-ISS-0121` typed-IR semantic redesign remains separate).

## 4. Current Architecture

Measured static baseline on `compiler/src/` (`virc 2026.2.41`):
- Total `native_read_i64` / `native_write_i64`: **4,137 calls** (`3,589` across **160** compiler-core files + `548` in `bootstrap/` and `rt/`).
- Compiler-core non-`i64` width calls: `1,552` `u8/i8` (primarily byte-level string/path/binary buffer I/O) + `15` `i32/u32/f64`.
- Verified compiler capability probe on `./bin/virc 2026.2.41`:
  - Scoped entity field resolution works with overlapping field names at distinct offsets across different entities.
  - 18-field `EntityLiteral` construction, `&Entity` field mutation (`obj.field = val`), and TLSF-backed typed pointer casts (`vir_alloc(N) as MyEntity` with typed field init/read/write) all compile and execute cleanly.
- Direct audit immediately confirmed latent field-drift bugs hidden by raw offsets:
  - `MirFunc` (`compiler/src/ir/mir/mir.vri:324-360`) omits its 10th field `string_buckets: i64` at offset `72`.
  - `MCModule` (`compiler/src/ir/mc/mc_module.vri:128-156`) omits its 12th field `provider: int` at offset `88`.

## 5. Proposed Architecture

Every compiler-core internal record uses canonical Vir `entity` definitions and typed field accesses/accessors (`Mir*`, `Lir*`, `MC*`, `AstNode`, semantic/borrow/diagnostic/IDE/driver entities, `fat_str_*`, `vec_*_rt`), confining all `native_read_i64` / `native_write_i64` calls strictly to `compiler/src/bootstrap/` and `compiler/src/rt/` and enforcing that boundary via `tests/test_no_raw_struct_offsets.sh`.

## 6. Design Decisions

### Decision 1 — Preserve Allocator Lifetime Discipline (`alloc` Bump Arena vs `vir_alloc` TLSF)
- **Decision:** Entities originally constructed via bump-arena `alloc(N)` (`MirOperand`, `MirQuantMeta`, `MirInstr`, `MirPhi`, `MirBlock`, `MirFunc`, `LirOperand`, `LirInstr`, `LirBlock`, `LirFunc`, `MCInst`, `MCOperand`, etc.) migrate directly to typed `Entity(...)` literals. Entities deliberately heap-allocated via TLSF `vir_alloc(N)` (`AstNode`, `LiveInterval`, `InterferenceGraph`, `RaArena`, `MCModule`, `MCFunction`, `MCSymbol`, `MCRelocation`, `MCDataFragment`, etc.) retain `vir_alloc(N) as Entity` allocation so `VIRC-ISS-0109` memory budgets and `vir_free` reclamation stay intact, while initializing, reading, and mutating every field via typed `obj.field` syntax (zero `native_read_i64`/`native_write_i64`).
- **Rationale:** Avoids silently moving TLSF-freed structures onto the non-freed outer bump arena while delivering 100% static type & field-offset safety.

### Decision 2 — Phased Wave Migration with Zero-Regression Locking
- **Decision:** Execute in 5 subsystem waves + 1 hardening/closure wave, verifying `tools/sync_virc.py --check`, `./bin/virc compiler/generated/virc.vri --check`, and self-host fixpoint + regression gates along the way.

### Decision 3 — Explicit Low-Level Boundary Allowlist
- Any genuinely low-level OS/ABI/binary-buffer site remaining outside `bootstrap/` and `rt/` must be explicitly allowlisted by file/symbol in `tests/test_no_raw_struct_offsets.sh` with a short justification comment; all unallowlisted `native_read_i64` / `native_write_i64` calls in compiler-core cause test failure.

## 7. Implementation Plan

- **Wave 1 (Core IR, AstNode/binding_identity, TargetSpec, Pipeline — ~750 calls):** `frontend/parser/ast.vri`, `semantic/binding_identity.vri`, `ir/mir/*`, `ir/lir/*`, `ir/mc/*`, `target/target_spec.vri`, `pipeline.vri`.
- **Wave 2 (LIR Lowering, Codegen, `lir_to_mc`, Backend — ~1,030 calls):** `lower/lir_lower.vri`, `lower/lir_to_mc/*`, `lower/lir_codegen*`, `lower/hir_to_mir.vri`, `backend/*`.
- **Wave 3 (AST-to-MIR Lowering & Frontend — ~480 calls):** `lower/ast_to_mir/*`, `frontend/parser/*`, `frontend/lexer/*`, `frontend/source_manager.vri`, `frontend/file.vri`.
- **Wave 4 (Semantic Analysis — ~740 calls):** `semantic/{borrow,names,symbols,typecheck,diagnostics,constfold,infer,types}/*`, `semantic/{scope_tree,symbol_table,sem_pass*}.vri`.
- **Wave 5 (Diagnostic, IDE, CLI, Tool, Driver & Module/Include/Import Expanders — ~590 calls):** `diagnostic/*`, `ide/*`, `cli/*`, `tool/*`, `main/*`, `main.vri`.
- **Wave 6 (Automated Policy Gate, Full Bootstrap Fixpoint, Promotion & Closure):** `tests/test_no_raw_struct_offsets.sh` registered in `./run_tests.sh 3`, version bump (`2026.2.42`), `Stage-2 === Stage-3` Mach-O `__TEXT` fixpoint, `-O0` & `-O1` self-build perf guard, full test suites, accepted `VIRC-RPT`, and closure.

## 8. Compatibility

- Preserves 100% of external CLI, ABI, IR, and codegen semantics.
- Every internal entity layout maintains exact field order and 8-byte alignment where external/runtime consumers expect it (including `vir-lsp` shared IDE/JSON/Diagnostic entities).
- No fixed-size capacity limits are introduced; growable `vec_rt` / dynamic buffers are preserved everywhere.

## 9. Migration

No user migration required; all changes are internal to `compiler/src/`.

## 10. Validation Plan

1. After each Wave:
   - `python3 tools/sync_virc.py && python3 tools/sync_virc.py --check`
   - `./bin/virc compiler/generated/virc.vri --check` (0 errors)
   - Static audit confirming 0 unallowlisted `native_read_i64` / `native_write_i64` in migrated directories.
2. Bootstrap & Runtime Verification:
   - Full `-O1` self-host Stage-1 → Stage-2 → Stage-3 verifying **bit-exact `Stage-2 === Stage-3` Mach-O `__TEXT` SHA-256**.
   - Full `-O0` & `-O1` self-build performance check ensuring no regression against `VIRC-PLN-0103` budgets (`-O0 <= 180 s`, footprint `<= 4.50 GiB`; `-O1 <= 240 s`, footprint `<= 4.50 GiB`).
   - Rebuild & sign `./bin/vir-lsp` and pass `./bin/vir-lsp-test` (`121/121 PASS`).
   - Run `./run_tests.sh 1`, `3` (including new `tests/test_no_raw_struct_offsets.sh`), `4`, `9`, `13`, `15`, and `27`.
   - Version completion gates: `tools/sync_virc.py --check`, `tools/bump_virc_version.py --check`, `tests/test_virc_version_policy.py`.
   - `./paper validate` exits `0`.

## 8. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Subtle field-offset mismatch when replacing `native_read_i64(p, OFF)` on a struct with an incomplete `entity` declaration | Medium | High | Audit every field index `0, 8, 16, ...` against its `entity` declaration before converting; add missing fields (`MirFunc.string_buckets`, `MCModule.provider`) first. |
| Callers passing raw `i64` handles or `0` null sentinels into typed entity parameters | Medium | Medium | Guard `if (p as i64) == 0` / preserve `as Entity` boundary casts at `vec_get_rt` sites; test with `--check` and full Stage-1/2/3 bootstrap. |
| Self-build memory regression if a TLSF-allocated entity is accidentally moved to bump-arena `EntityLiteral` | Low | High | Strictly keep `vir_alloc(N) as Entity` for every TLSF-allocated entity and verify `/usr/bin/time -l` peak footprint on `-O0` & `-O1`. |

## 9. Rollback Strategy

Revert modified files in `compiler/src/` via `git checkout`, resync `compiler/generated/virc.vri`, and retain `./bin/virc 2026.2.41`.

## 10. Exit Criteria

- All 5 compiler-core waves migrated with **0** unallowlisted `native_read_i64` / `native_write_i64` calls outside documented low-level boundaries.
- `tests/test_no_raw_struct_offsets.sh` registered in `./run_tests.sh 3` and passing.
- `Stage-2 === Stage-3` bit-exact Mach-O `__TEXT` fixpoint verified on promoted `./bin/virc 2026.2.42` with no functional or self-build budget regressions.
- Accepted `VIRC-RPT` published and `./paper validate` exits `0`.

## 11. Related Papers

- `VIRC-ISS-0122`
- `VIRC-ISS-0121`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-28 | Created and approved 6-wave migration plan for `VIRC-ISS-0122` after auditing all 3,589 compiler-core `native_read_i64`/`native_write_i64` call sites and proving typed entity/mutation/TLSF patterns on `./bin/virc 2026.2.41`. |
| 2026-11-29 | Completed all 6 waves (`3,589 -> 0` compiler-core `i64` raw-offset calls), registered `tests/test_no_raw_struct_offsets.sh`, verified `Stage-2 === Stage-3` fixpoint on `./bin/virc 2026.2.42`, published accepted `VIRC-RPT-0124`, and moved plan to `COMPLETED`. |
| 2026-11-29 | Linked VIRC-RPT-0124 |
