---
id: "VIRC-RPT-0124"
type: "REPORT"
domain: "VIRC"
title: "Elimination of untyped raw-offset native_read_i64 and native_write_i64 accesses in compiler internals"
status: "ACCEPTED"
created: "2026-11-29"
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
    - "VIRC-ISS-0123"
  plans:
    - "VIRC-PLN-0104"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "type-safety"
  - "compiler-internals"
  - "refactor"
  - "bootstrap-debt"
  - "maintainability"
---

# VIRC-RPT-0124 — Elimination of untyped raw-offset native_read_i64 and native_write_i64 accesses in compiler internals

## 1. Executive Summary

`VIRC-ISS-0122` is completely resolved and promoted to `./bin/virc 2026.2.42 (self-hosted)` with a **bit-exact `Stage-2 === Stage-3` full binary & Mach-O `__TEXT,__text` fixpoint** (`6,366,348` bytes code; raw SHA-256 `562fdf704ad6b1a4727ead4289a65f93c2a2f7f9cc8a78bfa749a8411cbbe25c`; `__TEXT` SHA-256 `816f564f86eb9679d96390870d3315712836a3cb21939830768e93637f6b2ac5`).

Across all 5 migration waves covering **234** modified files under `compiler/src/`:
- **Compiler-core `native_read_i64` / `native_write_i64` calls:** reduced from **3,589** calls across **160** files (`virc 2026.2.41` baseline; `3,569` across `159` files on `2026.2.38`) to **`0`** calls across all **332** compiler-core `.vri` files — requiring **zero** allowlist exceptions outside `compiler/src/bootstrap/` and `compiler/src/rt/` (`550` low-level runtime/allocator/syscall calls across `14` files).
- **Automated policy gate:** pure bash/awk `tests/test_no_raw_struct_offsets.sh` (zero Python per `vir-native-verification`) added and registered in `./run_tests.sh` Group 3, passing with `0 unallowlisted native_read_i64/native_write_i64 calls across 332 compiler source files`.
- **Full verification:** Group 1 (`63/63`), Group 3 (`test_no_raw_struct_offsets.sh` + `test_backend_convergence_gates.sh` `62/62` PASS), Group 4 (`244/244`), Group 9 (`91/91`), Group 13 (`58/58`), Group 15 (`39/39`, including `FFI-008`), Group 27 (`158/168`, identical to pre-existing baseline), and rebuilt `./bin/vir-lsp` (`121/121 PASS` in `./bin/vir-lsp-test`).

## 2. Source Issues

- `VIRC-ISS-0122`

## 3. Source Plans

- `VIRC-PLN-0104`

## 4. Implementation Summary

Executed all 6 waves of `VIRC-PLN-0104`:
1. **Wave 1 (Core IR, `AstNode`, `TargetSpec`, `pipeline.vri`):** Completed entity declarations (`MirFunc.string_buckets`, `MCModule.provider`, etc.) and migrated `frontend/parser/ast.vri`, `semantic/binding_identity.vri`, `ir/mir/*`, `ir/lir/*`, `ir/mc/*`, `target/target_spec.vri`, and `pipeline.vri` onto typed entity construction, typed field accesses, and typed accessors.
2. **Wave 2 (LIR Lowering, Codegen, `lir_to_mc`, Backend):** Migrated `lower/lir_lower.vri`, `lower/lir_to_mc/*` (introducing typed `McInstBuf`), `lower/lir_codegen*` (introducing typed `LirFixupBox`/`X86FixupBox`), `lower/hir_to_mir.vri`, and `backend/*` (Mach-O, ELF, PE, WASM, MC encoders).
3. **Wave 3 (AST-to-MIR Lowering & Frontend):** Migrated `lower/ast_to_mir/*`, `frontend/parser/*`, `frontend/lexer/*`, `frontend/source_manager.vri`, and `frontend/file.vri`.
4. **Wave 4 (Semantic Analysis):** Added `fat_str_raw_len`, `fat_str_is_valid_fat`, and `fat_str_is_header` in `compiler/src/rt/string_rt.vri`; migrated `semantic/{borrow,names,symbols,typecheck,diagnostics,constfold,infer,types}/*` and `semantic/{scope_tree,symbol_table,sem_pass*}.vri` onto typed `ScopeNode`, `SymbolNode`, `TypeTable`, `Diagnostic`, `SourceSpan`, `OsRusageTimePrefix`, `OsTimespec`, `Pass9ConstMapBox`, and `Pass10DiagGroup`.
5. **Wave 5 (Diagnostic, IDE, CLI, Tool, Driver & Module/Include/Import Expanders):** Migrated `diagnostic/*`, `ide/*`, `cli/*`, `tool/tool_json.vri`, `main/*`, and `main.vri` onto typed `StringInterner`, `DiagnosticEngine`, `DiagnosticShaState`, `DiagnosticStatPrefix`, `DiagnosticStoreSession`, `IdeAstNodeView`, `IdeFactEntry`, `IdeVirtualFileEntry`, `IdeImportOriginEntry`, `IdeResolvedModuleEntry`, `ToolJsonDoc`, `ToolJsonNode`, `CliUiClockBuffer`, `CliUiPhaseRecord`, `CliSysctlSizeBox`, `SysrootLenBox`, `SysrootSemver`, and `CompilerConfig` accessors, preserving exact ABI byte layouts shared with `tools/vir-lsp`.
6. **Wave 6 (Audit Gate, Bug Fixes Caught by Suites, Fixpoint & Promotion):** Added pure bash/awk `tests/test_no_raw_struct_offsets.sh` registered in `./run_tests.sh` Group 3; fixed two regressions surfaced by full suite verification (`mc_verify.vri` `fat_str_raw_len` for 16-byte synthetic fat strings > 4096 bytes, and replacing `(expr as Entity).field = val` with `let tmp = expr as Entity; tmp.field = val` across 5 setters); bumped compiler version to `2026.2.42`, verified `Stage-2 === Stage-3` bit-exact fixpoint, promoted and ad-hoc codesigned `./bin/virc` and `./bin/vir-lsp`.

## 5. Changes by Component

### `compiler/src/rt/string_rt.vri`
- change: Added and exported `fat_str_raw_len`, `fat_str_is_valid_fat`, and `fat_str_is_header`.
- reason: Provide typed runtime helpers so compiler-core modules never read raw `FatStr` header offsets directly.
- impact: Eliminated all raw `FatStr` offset reads across `mc_verify`, `semantic/diagnostics`, `diagnostic`, `ide`, and `main`.

### `compiler/src/{ir,target,lower,backend,frontend,semantic,diagnostic,ide,cli,tool,main}/**` & `compiler/src/{pipeline,main}.vri`
- change: Migrated all 3,589 compiler-core `native_read_i64` / `native_write_i64` call sites across 160 files (234 total touched files under `compiler/src/`) to typed `entity` definitions, typed field accesses, and `vec_*_rt`/`fat_str_*` accessors while preserving `alloc` vs. `vir_alloc` allocator lifetime discipline and `vir-lsp` shared ABI layouts.
- reason: Enforce static type and field-offset checking across compiler internals (`VIRC-ISS-0122`).
- impact: `0` unallowlisted `native_read_i64` / `native_write_i64` calls across all 332 compiler-core `.vri` files; zero field-drift or memory-lifetime regressions.

### `tests/test_no_raw_struct_offsets.sh` & `run_tests.sh`
- change: Created native bash/awk policy audit script enforcing zero unallowlisted `native_read_i64` / `native_write_i64` calls outside `compiler/src/bootstrap/` and `compiler/src/rt/`, and registered it in `./run_tests.sh` Group 3.
- reason: Permanently prevent reintroduction of untyped raw-offset struct accesses into compiler-core (`VIRC-ISS-0122 §10`).
- impact: Automated enforcement runs in every `./run_tests.sh 3` invocation.

### `compiler/version.json`, `compiler/src/main/driver/config.vri`, `compiler/generated/virc.vri`, `bin/virc`, `bin/vir-lsp`
- change: Bumped compiler version to `2026.2.42` (`--bump-internal VIRC-ISS-0122 --official-baseline 2026.2`), synchronized `compiler/generated/virc.vri`, promoted and ad-hoc codesigned `./bin/virc` and `./bin/vir-lsp`.

## 6. Deviations from Plan

1. **Empty allowlist outside `bootstrap/` and `rt/`:**
   - **Planned:** Allow explicit file-level allowlist entries in `tests/test_no_raw_struct_offsets.sh` for OS/ABI structs (`timespec`, `rusage`, `stat`, `sysctl`).
   - **Actual:** All OS/ABI scratch buffers (`OsRusageTimePrefix`, `OsTimespec`, `DiagnosticStatPrefix`, `CliUiClockBuffer`, `CliSysctlSizeBox`) were cleanly represented as typed entities, leaving an **empty allowlist** (`0` calls across all 332 compiler-core files).
2. **Follow-up performance & RAM optimization tracked under `VIRC-ISS-0123`:**
   - Self-build `-O1` peak memory footprint moved by `+6 MiB` (`+0.12%`, `4.502 GiB` -> `4.508 GiB`) on the larger `5.29 MB` generated source, while baseline self-build latency/memory (`120–126 s / 3.99 GiB` at `-O0`, `166–184 s / 4.508 GiB` at `-O1`) motivated opening high-priority follow-up issue `VIRC-ISS-0123` (`VIRC-PLN-0105`).

## 7. Verification

### Static Boundary Audit
- `grep -rnE 'native_(read|write)_i64\(' compiler/src/ | grep -vE '^compiler/src/(bootstrap|rt)/' | wc -l` -> **`0`** (332 compiler-core `.vri` files; down from `3,589` across `160` files on `2026.2.41`).
- `grep -rnE 'native_(read|write)_i64\(' compiler/src/bootstrap/ compiler/src/rt/ | wc -l` -> **`550`** (strictly inside `14` low-level runtime/bootstrap files).

### 3-Stage Self-Host Bootstrap & Bit-Exact Fixpoint (`macos-arm64`)
- **Stage-1 (`-O1`):** `167.73 s` real, `4,840,001,376 B` peak footprint, `6,366,348 B` code.
- **Stage-2 (`-O1`):** `169.51 s` real, `4,840,066,912 B` peak footprint, `6,366,348 B` code.
- **Stage-2 (`-O0`):** `126.60 s` real, `4,287,532,512 B` (`3.99 GiB`) peak footprint, `5,691,596 B` code.
- **Stage-3 (`-O1`):** `184.52 s` real, `4,839,968,608 B` peak footprint, `6,366,348 B` code.
- **Bit-exact fixpoint:**
  - `Stage-2 raw SHA-256 === Stage-3 raw SHA-256` = `562fdf704ad6b1a4727ead4289a65f93c2a2f7f9cc8a78bfa749a8411cbbe25c`
  - `Stage-2 __TEXT SHA-256 === Stage-3 __TEXT SHA-256` = `816f564f86eb9679d96390870d3315712836a3cb21939830768e93637f6b2ac5`

### Tests & Conformance Suites (Promoted `./bin/virc 2026.2.42`)

| Test / Gate | Result | Evidence |
|---|---|---|
| `bash tests/test_no_raw_struct_offsets.sh` (registered in `./run_tests.sh 3`) | PASS | `0 unallowlisted native_read_i64/native_write_i64 calls across 332 compiler source files` |
| `python3 tools/sync_virc.py --check` | PASS | `virc.vri is already identical to source modules` |
| `python3 tools/bump_virc_version.py --check` & `tests/test_virc_version_policy.py` | PASS | `PASS: Vir compiler version policy (2026.2.42, internal)` |
| `./run_tests.sh 1` | PASS | `63/63 PASS (100%)` |
| `bash tests/backend_convergence/test_backend_convergence_gates.sh` (Group 3) | PASS | `ALL 62 / 62 CHECKS PASSED` (host structural PASS; Linux runtime parity BLOCKED on macOS host as expected) |
| `./run_tests.sh 4` | PASS | `244/244 PASS (100%)` |
| `./run_tests.sh 9` | PASS | `91/91 PASS (100%)` |
| `./run_tests.sh 13` | PASS | `58/58 PASS (100%)` |
| `./run_tests.sh 15` | PASS | `39/39 PASS (100%)` (`FFI-008` PASS across ARM64 & x86-64) |
| `./bin/vir-lsp-test` (rebuilt `./bin/vir-lsp`, sha256 `0ba6b26cb68b17dbfb2733ad12107f7892b07c7003a3b1357838705ffdda8a16`) | PASS | `ALL LSP SUITES PASSED (121 checks)` |
| `./run_tests.sh 27` | PARTIAL (pre-existing) | `158/168 PASS` (identical 10 pre-existing unrelated failures as `VIRC-RPT-0123`) |

## 8. Acceptance Criteria

Mapping 1:1 with `VIRC-ISS-0122 §10`:

- [x] All compiler-core shared IR and frontend/semantic/diagnostic/IDE/driver structures migrated off raw-offset `native_read_i64` / `native_write_i64` (`3,589 -> 0` calls across 332 compiler-core files).
- [x] All remaining `native_read_i64` / `native_write_i64` calls (`550`) are strictly restricted to `compiler/src/bootstrap/` and `compiler/src/rt/` (empty core allowlist).
- [x] Native bash/awk audit gate `tests/test_no_raw_struct_offsets.sh` registered in `./run_tests.sh` Group 3 and passing.
- [x] Dynamic growable structures (`vec_*_rt`) preserved throughout with zero fixed-size capacity limits introduced.
- [x] Stage-2 === Stage-3 bit-exact full binary & Mach-O `__TEXT` fixpoint verified; all compiler, LSP (`121/121`), and contract regression suites pass.

## 9. Known Limitations

- Remote runtime execution on Linux/Windows hosts is unexercised on this `macos-arm64` host (Linux x86-64 & ARM64 ELF/ASM structural parity verified in `test_backend_convergence_gates.sh`).
- Group 27 retains the 10 pre-existing unrelated failures documented in `VIRC-RPT-0123`.
- Broader compiler self-build latency/memory optimization and `arena:` block engine optimization are tracked separately in `VIRC-ISS-0123` (`VIRC-PLN-0105`).

## 10. Remaining Work

None within `VIRC-ISS-0122` scope; follow-up performance & arena optimization is tracked in `VIRC-ISS-0123`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0122`
- `VIRC-PLN-0104`
- `VIRC-ISS-0121`
- `VIRC-ISS-0123`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-29 | Published accepted verification report for `VIRC-ISS-0122` / `VIRC-PLN-0104` on promoted `./bin/virc 2026.2.42 (self-hosted)` (`READY_FOR_CLOSE`). |
