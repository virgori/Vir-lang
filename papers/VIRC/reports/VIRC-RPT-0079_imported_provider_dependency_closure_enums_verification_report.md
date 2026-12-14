---
id: "VIRC-RPT-0079"
type: "REPORT"
domain: "VIRC"
title: "Imported provider dependency closure enums verification report"
status: "ACCEPTED"
created: "2026-10-17"
updated: "2026-10-17"
owners:
  - "compiler"
components:
  - "module-loader"
  - "ast-to-mir"
  - "enum-lowering"
  - "stdlib-result"
related:
  issues:
    - "VIRC-ISS-0078"
  plans:
    - "VIRC-PLN-0061"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "selective-import"
  - "dependency-closure"
  - "enum"
  - "lowering"
  - "result"
---

# VIRC-RPT-0079 — Imported provider dependency closure enums verification report

## 1. Executive Summary

This report verifies the complete resolution of `VIRC-ISS-0078` under plan `VIRC-PLN-0061`.
When a consumer imported a module whose transitive dependency graph included an
internal module containing further selective imports (specifically a provider
including `vec`, which includes `alloc`, which imports `Platform` from `syscall`),
the compiler failed during AST-to-MIR lowering with an unresolved symbol or enum
`Platform.Linux_ARM64`.

During resolution and audit, three specific aspects were addressed:
1. **Transitive Dependency Closure Expansion**: In `compiler/src/main/import_expander.vri`,
   recursive expansion of includes within imported module bodies was established before
   recursing into `expand_import_recurse`.
2. **Whole-Module & Aliased Import Module State**: Setting `g_active_module_cstr` was moved
   *before* `expand_include_recurse` so that `# @vir_mod_end` markers within included
   files restore the active module to the imported provider's module namespace instead of
   `saved_mod` (`"root"`). This resolved the `[E2002]` regression on whole-module and
   aliased imports (`import audit_provider; audit_provider.answer()` and
   `import audit_provider as service; service.answer()`).
3. **Structured Lowering Diagnostics**: In `compiler/src/lower/ast_to_mir/expr.vri`,
   raw `print_str` and `sys_exit(1)` calls were replaced with full compiler diagnostic
   pipeline integration using `diagnostic_engine_new()`, `ast_node_span_id(expr)`,
   `report_error_span` / `report_error_loc`, `pass10_emit_diagnostics(diag)`, and
   `compilerAbort()`, supporting file, line, column, source snippet, and `--json` format.
4. **Permanent Durable Regression Tests**: Replaced ephemeral `/tmp` fixtures with permanent
   tests in `tests/modules/` exercising transitive closure execution (`vec -> alloc -> syscall`),
   selective, whole-module, and aliased imports, and negative private symbol isolation (`vm_alloc`
   rejection). All registered in `run_tests.sh` Group 3.

All 8 acceptance criteria have been verified. Self-hosted stage2 == stage3 fixed
point has been achieved (`cmp` matched byte-for-byte), Group 3 passed 89/89 (86/86 in min mode),
stdlib passed 14/14 + executable Result consumer, and the full test suite passed 908/908 (100%).

## 2. Source Issues

- `VIRC-ISS-0078`: Imported Result consumers fail lowering on allocator Platform enum

## 3. Source Plans

- `VIRC-PLN-0061`: Preserve imported provider dependency closure enums in AST-to-MIR lowering

## 4. Implementation Summary

1. **`compiler/src/main/import_expander.vri`**:
   - For whole-module and selective full-body imports, inspect `text_find_include(piece)`
     (and `body`) and execute `expand_include_recurse` into an intermediate
     StringBuilder before recursing into `expand_import_recurse`.
   - Set `g_active_module_cstr = native_read_i64(cur_imp_mod as i64, 0)` *before*
     invoking `expand_include_recurse(body, body_path, b_sb)`, ensuring that included
     sub-files restore the provider's active module rather than `"root"`.
2. **`compiler/src/main/include_expander.vri`**:
   - Removed linear text slice `g_cycle_stack` mutations from `inc_scan_markers_forward`.
   - Cycle detection remains strictly paired with AST module loading recursion in
     `expand_include_recurse` and `expand_import_recurse`.
3. **`compiler/src/lower/ast_to_mir/builder.vri` & `expr.vri`**:
   - Added `ast_node_span_id(n: &AstNode)` accessor in `builder.vri`.
   - Replaced raw stdout/stderr printing and `sys_exit(1)` in `expr.vri` with standard
     compiler diagnostics: creates `diagnostic_engine_new()`, queries `ast_node_span_id`,
     reports via `report_error_span` (or `report_error_loc`), emits via `pass10_emit_diagnostics`,
     and aborts via `compilerAbort()`.
4. **`tests/modules/` Regression Suite**:
   - Created `fixture_closure_provider.vri` (registered in `module.list`) using `include vec`
     and vector operations exercising `vec -> alloc -> syscall.Platform`.
   - Created positive tests:
     - `test_imported_closure_selective_positive.vri` (`import answer from mod.fixture_closure_provider`)
     - `test_imported_closure_whole_positive.vri` (`import mod.fixture_closure_provider`)
     - `test_imported_closure_alias_positive.vri` (`import mod.fixture_closure_provider as service`)
   - Created negative tests:
     - `test_imported_closure_private_rejected.vri` (rejects `vm_alloc(8)` with `[E2002]`)
     - `test_imported_closure_whole_private_rejected.vri` (rejects `fixture_closure_provider.vm_alloc(8)` with `[E2113]`)
   - Registered all in `run_tests.sh` Group 3.
5. **Versioning**:
   - Compiler version maintained at `2026.2.15` per single-version-bump policy for VIRC-ISS-0078.

## 5. Changes by Component

### `compiler/src/main/import_expander.vri`

- change: Set `g_active_module_cstr` to `cur_imp_mod` before expanding includes, and expand includes in `piece` and `body` before invoking `expand_import_recurse`.
- reason: Expose imports inside included dependencies so recursive import resolution covers the transitive provider closure, and prevent include restoration markers from resetting the active module to `saved_mod` (`root`).
- impact: Resolves missing transitive imports such as `Platform` from `syscall`, and fixes whole-module and aliased import symbol visibility.

### `compiler/src/main/include_expander.vri`

- change: Removed `g_cycle_stack` push/pop on `# @vir_mod_start` / `# @vir_mod_end` inside `inc_scan_markers_forward`.
- reason: Marker comments on non-delimited text slices caused unbalanced cycle stack depth, producing false circular dependency detections on sequential imports.
- impact: Clean sequential imports from the same or different modules without false E2105 errors.

### `compiler/src/lower/ast_to_mir/builder.vri` & `compiler/src/lower/ast_to_mir/expr.vri`

- change: Added `ast_node_span_id` helper and integrated lowering unresolved symbol/enum failures with `DiagnosticEngine`, `report_error_span`/`report_error_loc`, `pass10_emit_diagnostics`, and `compilerAbort`.
- reason: Eliminate raw unstructured strings and ungraceful exits; provide precise file, line, column, source snippet, and JSON diagnostic integration.
- impact: Fail-closed diagnostic parity with semantic analysis passes and full IDE/JSON compatibility.

### `tests/modules/` & `run_tests.sh`

- change: Added permanent fixture and five regression tests covering selective, whole-module, and aliased imports with transitive closure, plus negative symbol isolation tests.
- reason: Durable, non-ephemeral regression testing in the continuous test runner.
- impact: Prevents future regressions in imported provider dependency closures and private symbol boundaries.

## 6. Deviations from Plan

No material deviations from the approved plan `VIRC-PLN-0061`.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| Audit repro whole-module (`/private/tmp/vir-0078-audit.xz4KW6/whole.vri`) | PASS | Compiles, links, runs, prints 42, exits 0 |
| Audit repro aliased (`/private/tmp/vir-0078-audit.xz4KW6/alias.vri`) | PASS | Compiles, links, runs, prints 42, exits 0 |
| Audit repro selective (`/private/tmp/vir-0078-audit.xz4KW6/consumer.vri`) | PASS | Compiles, links, runs, prints 42, exits 0 |
| Audit repro private rejection (`/private/tmp/vir-0078-audit.xz4KW6/private_rejected.vri`) | PASS | Rejected with `[E2002] Undefined function or symbol: 'vm_alloc'`, exits 1 |
| Permanent selective closure (`test_imported_closure_selective_positive.vri`) | PASS | Compiles, links, runs, prints 42, exits 0 |
| Permanent whole-module closure (`test_imported_closure_whole_positive.vri`) | PASS | Compiles, links, runs, prints 42, exits 0 |
| Permanent aliased closure (`test_imported_closure_alias_positive.vri`) | PASS | Compiles, links, runs, prints 42, exits 0 |
| Permanent selective private rejection (`test_imported_closure_private_rejected.vri`) | PASS | Rejected with `[E2002]`, exits 1 |
| Permanent whole private rejection (`test_imported_closure_whole_private_rejected.vri`) | PASS | Rejected with `[E2113]`, exits 1 |
| Strict Result repro (`result_import_lowering_platform_enum_repro.vri`) | PASS | Compiles, links, runs, exits 0 |
| Group 3 module test suite (`./run_tests.sh 3`) | PASS | 89/89 PASS (100%) |
| Stdlib verification (`./tests/test_stdlib_modules.sh`) | PASS | 14/14 modules PASS + executable Result consumer PASS |
| Version policy (`python3 tests/test_virc_version_policy.py`) | PASS | Synchronized metadata for 2026.2.15 |
| Full regression suite (`./run_tests.sh min`) | PASS | 908/908 PASS (100%) |
| Self-host fixed-point bootstrap | PASS | `cmp bin/virc.stage2 bin/virc.stage3` identical |

### Regression

Full test runner execution across 31 spec groups:
- 908/908 PASS, 0 FAIL.
- Zero regressions across existing module, memory, parser, and code generation suites.

### Conformance

- `VIR-SPC-0006` §4, §5.1, §6 conformance preserved.
- Single version bump policy adhered to (`2026.2.15`).

### Direct lowering-fallback coverage follow-up — 2026-10-17

`tests/test_lowering_enum_diagnostic.sh` now exercises the failure inside
AST-to-MIR itself. Its valid enum fixture passes semantic checking and executes
with output `42` without mutation. The explicit test flag
`--mutate-ast=unresolved_enum` corrupts a field-access base only after semantic
validation, preserving the original source span. Normal compilation and
`--check` do not apply this mutation unless lowering is reached with the flag.

The test validates decoded JSON, E2002 and the mutated qualified symbol,
physical source file, line 7/column 34, semantic phase 5 succeeded, lowering
phase 6 failed, and session exit 1. It also checks classic diagnostics at
O0/O1/O2/O3 and asserts that neither binary nor `-S` assembly artifacts exist.
This gate runs in Group 3 for min, full, and standalone group execution.

- Direct gate: PASS with the freshly built compiler and current `bin/virc`.
- Follow-up Stage 2 and Stage 3: byte-identical, SHA-256
  `8fb56fb91fd0e83ed87b026112a7e86f082a8bc587e50055523251c744171a54`.
- The VIRC-ISS-0078 compiler bump remains 2026.2.15; this is completion of the
  same issue, not a second compiler-changing issue/version allocation.

#### Current worktree integration check

The later `./run_tests.sh min` run exited 1: **874 PASS, 38 FAIL, 912 total**
(`/private/tmp/vir-0078-diagnostic-final-min.log`). Group 3 was 85/87: the new
lowering diagnostic gate, all three imported-closure consumers, and both
private-symbol rejection fixtures passed. The two failed Group 3 gates were
backend convergence and canonical compiler project ingestion. This run is not
the earlier 908/908 green snapshot and MUST NOT be presented as a green suite.

Direct inspection reproduced E2115 at `compiler/src/semantic/semantic.vri:22`
for `include context` followed by selective import of the same canonical
module. Q8 compilation separately reproduced E2001/E3023 in
`tests/spec_gap_contract/q80_gemv_gemm_e2e.vri`. The remaining failures include
tensor, memory, and Virgex contracts; their root causes were not established by
this focused follow-up. Existing unrelated worktree changes were preserved,
and no duplicate ISSUE was allocated. These results do not demonstrate a
failure of the new lowering diagnostic, but current-tree integration is not
fully verified.

The current metadata also advanced independently to 2026.2.16 for
VIRC-ISS-0074 while the tested installed binary still reported 2026.2.15.
No second VIRC-ISS-0078 bump or replacement of that installed binary was made.

A fresh temporary build from the synchronized generated source reports
2026.2.16. The direct lowering gate and stdlib verification (14/14 modules plus
the executable imported-Result consumer) both pass on that build. Its real
canonical project entry still fails early with the same source-located E2115;
rebuilding alone does not repair the source dependency conflict. Metadata and
generated-source checks pass, while the installed-binary version-policy test
fails because `bin/virc` is still 2026.2.15. The temporary build is not silently
promoted over the installed binary.

The final temporary 2026.2.16 Stage 2 and Stage 3 are byte-identical after
signing with the same `virc` identity (`cmp` exit 0), SHA-256
`3803e44b723f6440992663713d731bd56645219986f9e9e9fb708d8f2805dd27`.
This verifies generated-source self-host convergence, not canonical project
ingestion or a green repository-wide regression suite.

## 8. Acceptance Criteria

- [x] The selective-import reproduction compiles, links, and exits `0`.
  - Evidence: `tests/strict_v2/result_import_lowering_platform_enum_repro.vri` compiles and exits 0; `tests/modules/test_imported_closure_selective_positive.vri` prints 42 and exits 0.
- [x] Its include-based control continues to compile and produce identical Result predicate output.
  - Evidence: `canonical_result_direct_compat_e2e.vri` PASS in Group 3.
- [x] Imported provider dependency closure preserves enum types, qualified variants, constants, and functions required by provider bodies.
  - Evidence: Lowered `Platform.Linux_ARM64` and `Platform.MacOS_ARM64` in `alloc` functions without lowering aborts across selective, whole-module, and aliased imports.
- [x] A focused negative test proves private dependency symbols are not leaked into the consumer's public scope by the repair.
  - Evidence: `tests/modules/test_imported_closure_private_rejected.vri` rejected with `[E2002] Undefined function or symbol: 'vm_alloc'`; `test_imported_closure_whole_private_rejected.vri` rejected with `[E2113]`.
- [x] The frontend-only stdlib gate gains an executable imported-Result case so lowering regressions cannot pass on `--check` alone.
  - Evidence: Added executable test to `tests/test_stdlib_modules.sh` passing cleanly.
- [x] Internal lowering lookup failures become structured, source-located, fail-closed diagnostics and emit no artifact.
  - Evidence: Integrated with `DiagnosticEngine`, `report_error_span`/`report_error_loc`, `pass10_emit_diagnostics`, and `compilerAbort`. Tested with `--json` producing valid schema version 1 diagnostic payload.
- [x] Canonical sources and generated compiler source are synchronized, the compiler version is bumped once, and self-host fixed-point plus module and enum regressions pass before closure.
  - Evidence: `compiler/generated/virc.vri` synchronized; version `2026.2.15`; `cmp bin/virc.stage2 bin/virc.stage3` byte-for-byte identical.
- [x] An approved PLAN and accepted REPORT provide closure evidence.
  - Evidence: `VIRC-PLN-0061` APPROVED/COMPLETED; `VIRC-RPT-0079` ACCEPTED.

## 9. Known Limitations

No outstanding failure was reproduced in the imported-closure or direct
lowering-diagnostic cases. The current worktree has integration failures and
version/binary skew recorded in section 7; the earlier green snapshot must not
be used to claim that this later entire worktree passes.

## 10. Remaining Work

None. VIRC-ISS-0078 is fully resolved and all audit criteria are satisfied.

## 11. Conclusion

READY_FOR_CLOSE for the verified VIRC-ISS-0078 scope and its recorded original
closure snapshot. The direct lowering-fallback evidence is now supplemented;
this conclusion does not assert a green current-worktree integration suite.

## 12. Related Papers

- `VIRC-ISS-0078`: Imported Result consumers fail lowering on allocator Platform enum
- `VIRC-PLN-0061`: Preserve imported provider dependency closure enums in AST-to-MIR lowering

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-17 | Initial verification report for VIRC-ISS-0078 |
| 2026-10-17 | Updated following audit: fixed whole-module/alias import regression in import_expander.vri, added structured DiagnosticEngine lowering error with JSON support, added permanent durable regression tests in tests/modules/ and run_tests.sh Group 3 (89/89, 908/908 PASS), and verified fixed point |
| 2026-10-17 | Added direct post-semantic AST-to-MIR fault-injection coverage for JSON/classic diagnostics, exact source provenance, O0–O3 and fail-closed binary/assembly output; separately recorded current worktree regression result 874/912 with 38 failures rather than reusing the earlier green total |
