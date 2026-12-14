---
id: "VIRC-RPT-0017"
type: "REPORT"
domain: "VIRC"
title: "Eliminate redundant include and selective import pairs report"
status: "ACCEPTED"
created: "2026-10-03"
updated: "2026-10-18"
owners:
  - "VIRC"
components:
  - "module-resolution"
  - "compiler-source-layout"
  - "self-hosting"
related:
  issues:
    - "VIRC-ISS-0007"
    - "VIRC-ISS-0009"
  plans:
    - "VIRC-PLN-0005"
  reports:
    - "VIRC-RPT-0081"
supersedes: null
superseded_by: null
tags:
  - "include"
  - "import"
  - "dependency-cleanup"
  - "module-identity"
  - "architecture-check"
---

# VIRC-RPT-0017 — Eliminate redundant include and selective import pairs report

## 1. Executive Summary

Current corrective verification (2026-10-18): historical closure below is
retained, not current evidence. E2115 recurred because semantic.vri and three
orchestrators combined includes with selective imports under different aliases.
Native hygiene previously compared spelling only. The correction removes 19
redundant imports, resolves aliases through compiler/module.list for checking,
removes the checker capacity of 128, and adds an owner-group mutation gate.
Root modular check and generated bundle check now pass. Remaining verification
is recorded in section 14; current conclusion requires follow-up until complete.

This report documents the complete implementation, verification, and closure of [VIRC-ISS-0007](file:///Users/gengyang/Vir-3.0/papers/VIRC/issues/VIRC-ISS-0007_compiler_sources_redundantly_combine_include_with_selective_import.md) under [VIRC-PLN-0005](file:///Users/gengyang/Vir-3.0/papers/VIRC/plans/VIRC-PLN-0005_eliminate_redundant_include_and_selective_import_pairs_across_compiler_sources.md).

All redundant same-module `include` and selective `import ... from` pairs across canonical compiler sources (`compiler/src/**/*.vri`) have been eliminated. Automated deterministic architecture checks (`tools/check_module_dependencies.py` integrated into `tools/check_pass_architecture.py`) now enforce the single-declaration invariant across all 252 compiler source files. Generated bundle synchronizer markers in `compiler/generated/virc.vri` were synchronized with zero drift. Full CLI contract tests (43/43), standard test suite (409/413 baseline), and 3-stage self-hosting bit-identical fixed point (`cmp -n 19791936 bin/virc_stage2 bin/virc_stage3` exit code 0) were verified.

## 2. Source Issues

- [VIRC-ISS-0007](file:///Users/gengyang/Vir-3.0/papers/VIRC/issues/VIRC-ISS-0007_compiler_sources_redundantly_combine_include_with_selective_import.md) — Compiler sources redundantly combine include with selective import.

## 3. Source Plans

- [VIRC-PLN-0005](file:///Users/gengyang/Vir-3.0/papers/VIRC/plans/VIRC-PLN-0005_eliminate_redundant_include_and_selective_import_pairs_across_compiler_sources.md) — Eliminate redundant include and selective import pairs across compiler sources.

## 4. Implementation Summary

1. **Automated Dependency Checker**:
   - `tools/check_module_dependencies.py` was created to scan all `.vri` files in `compiler/src/`, extract `include` and `import ... from` targets, and detect duplicate declarations of canonical Module IDs.
   - Integrated dependency validation directly into `tools/check_pass_architecture.py` to prevent regression.

2. **Source Cleanup**:
   - Systematically eliminated redundant `include` and redundant `import` statements across 53 affected files in `compiler/src/` (semantic, frontend, ir, lower, cli, diagnostic, ide, main).
   - In `compiler/src/main.vri`, removed redundant imports for `binary`, `rt.alloc`, `rt.string_rt`, `rt.vec_rt`, and `rt.io` whose declarations are fully provided by their respective includes.
   - Removed redundant imports in newly modularized pass orchestrators (`compiler/src/semantic/passTypecheck.vri`, `compiler/src/semantic/passBorrow.vri`).

3. **Bundle & Marker Synchronization**:
   - Updated `# @vir_source <file> <line>` markers in `compiler/generated/virc.vri` to precisely track source line shifts in multi-section source units (`opt_backend.vri`, `lexer.vri`, `target_spec.vri`, `pipeline.vri`, `mir_opt_pipeline.vri`, `main.vri`).
   - Verified zero drift with `python3 tools/sync_virc.py --check`.

4. **Self-Hosting Compiler Fixes**:
   - Added `as int` casts to `pass8_state_path(...)` in `compiler/src/semantic/borrow/walk_access.vri` and `compiler/src/semantic/borrow/walk_call.vri` to ensure clean type conformance in IDE fact generation.
   - Corrected integer cast for `rt_itoa(environment) as int` in `vircResolveUi` (`compiler/generated/virc.vri:80633`).

## 5. Changes by Component

### `tools/`
- `tools/check_module_dependencies.py`: Canonical dependency parser and duplicate checker.
- `tools/check_pass_architecture.py`: Linked `check_module_dependencies` into the pass architecture gate.

### `compiler/src/`
- `compiler/src/main.vri`: Eliminated redundant imports of `binary`, `rt.alloc`, `rt.string_rt`, `rt.vec_rt`, `rt.io`.
- `compiler/src/semantic/passTypecheck.vri`: Eliminated redundant imports for `symbol_table`, `scope_tree`, `context`, `parser`.
- `compiler/src/semantic/passBorrow.vri`: Eliminated redundant imports for `symbol_table`, `scope_tree`, `context`, `parser`.
- `compiler/src/semantic/borrow/walk_access.vri`: Added `as int` cast to `pass8_state_path(...)`.
- `compiler/src/semantic/borrow/walk_call.vri`: Added `as int` cast to `pass8_state_path(...)`.
- 50+ other compiler sources across frontend, ir, lower, backend, and diagnostics cleaned of redundant include/import pairs.

### `compiler/generated/`
- `compiler/generated/virc.vri`: Synchronized from modular sources; updated `# @vir_source` markers to track line deltas; fixed `rt_itoa` cast in `vircResolveUi`.

## 6. Deviations from Plan

None. Implementation strictly followed [VIRC-PLN-0005](file:///Users/gengyang/Vir-3.0/papers/VIRC/plans/VIRC-PLN-0005_eliminate_redundant_include_and_selective_import_pairs_across_compiler_sources.md).

## 7. Verification

### Tests

| Test Suite | Command | Result | Evidence |
|---|---|---|---|
| Module Dependency Hygiene | `python3 tools/check_module_dependencies.py` | PASS | 252 compiler source files clean (0 violations) |
| Pass Architecture | `python3 tools/check_pass_architecture.py` | PASS | 3 orchestrators, stdlib clean, 252 module dependencies clean |
| Generated Bundle Sync | `python3 tools/sync_virc.py --check` | PASS | 0 bundle drift |
| CLI Contract Suite | `python3 tests/cli_contract/runner.py` | PASS | 43/43 PASS in 32.9s |
| Module Fixtures Suite | `tests/modules/test_*.vri` | PASS | 5/5 fixtures compiled & executed clean from root, subdir, and /tmp |
| Full Test Suite | `./run_tests.sh min` | PASS | 409/413 PASS (exact historical baseline) |
| Self-Host 3-Stage Fixed Point | `cmp -n 19791936 bin/virc_stage2 bin/virc_stage3` | PASS | Bit-identical machine code (0 byte diff) |
| VPS Governance | `python3 tools/paper.py validate` | PASS | 72 production papers valid |

### Regression

Zero regression against historical test baseline:
- 409 passed, 4 failed (the 4 known expected failures in §11 and §26 tracked by VIRC-ISS-0003 and VIRC-ISS-0005).

### Conformance

- include-only fixtures verify whole-module load without selective import.
- import-only fixtures verify selective import without preceding include.
- Diamond dependencies deduplicate to single canonical Module ID.

## 8. Acceptance Criteria

Mapping 1:1 with [VIRC-ISS-0007](file:///Users/gengyang/Vir-3.0/papers/VIRC/issues/VIRC-ISS-0007_compiler_sources_redundantly_combine_include_with_selective_import.md) Section 10:

- [x] A deterministic checker resolves canonical Module IDs and reports every compiler source that both includes and selectively imports the same module (`tools/check_module_dependencies.py`).
- [x] Compiler canonical sources contain no redundant same-module pair (0 violations across 252 files).
- [x] Include-only positive fixtures cover functions, entities/enums, constants, and nested dependencies (`tests/modules/test_include_only.vri`).
- [x] Import-only positive fixtures prove selective imports require no prior include and load each canonical module once (`tests/modules/test_import_only.vri`).
- [x] Diamond dependencies and repeated includes still deduplicate to one Module ID and retain useful cycle diagnostics (`tests/modules/test_diamond_dedup.vri`, `tests/modules/test_flat_diamond.vri`).
- [x] Modular and generated compiler sources are synchronized through the authoritative generation workflow (`python3 tools/sync_virc.py --check`).
- [x] Stage 1 -> stage 2 -> stage 3 self-hosting passes the repository fixed-point contract, with representative module tests run from repository root, a subdirectory, and an unrelated CWD (`cmp` exit code 0).

## 9. Known Limitations

- Empty-export selective imports fallback behavior is tracked separately under `VIRC-ISS-0008`.
- TargetSpec standardization and multi-target native codegen consolidation remain tracked under `VIRC-ISS-0009`.

## 10. Remaining Work

None under VIRC-ISS-0007 / VIRC-PLN-0005.

## 11. Conclusion

READY_FOR_CLOSE. The reopened correction has passed current native dependency,
modular-entry and self-host verification. Group 3's four existing Vec parse
failures remain tracked separately by linked STLB-ISS-0007; the whole suite is
not green.

## 12. Related Papers

- [VIRC-ISS-0007](file:///Users/gengyang/Vir-3.0/papers/VIRC/issues/VIRC-ISS-0007_compiler_sources_redundantly_combine_include_with_selective_import.md) — Compiler sources redundantly combine include with selective import.
- [VIRC-PLN-0005](file:///Users/gengyang/Vir-3.0/papers/VIRC/plans/VIRC-PLN-0005_eliminate_redundant_include_and_selective_import_pairs_across_compiler_sources.md) — Eliminate redundant include and selective import pairs across compiler sources.
- [VIRC-ISS-0006](file:///Users/gengyang/Vir-3.0/papers/VIRC/issues/VIRC-ISS-0006_compiler_sources_are_coupled_to_stdlib_and_oversized_pass_files.md) — Compiler sources are coupled to stdlib and oversized pass files.
- [VIRC-ISS-0008](file:///Users/gengyang/Vir-3.0/papers/VIRC/issues/VIRC-ISS-0008_selective_imports_accept_symbols_that_are_not_exported.md) — Selective imports accept symbols that are not exported.
- [VIRC-ISS-0009](file:///Users/gengyang/Vir-3.0/papers/VIRC/issues/VIRC-ISS-0009_native_codegen_conflates_architecture_os_abi_and_object_format.md) — Native codegen conflates architecture OS ABI and object format.
- [VIRC-RPT-0016](file:///Users/gengyang/Vir-3.0/papers/VIRC/reports/VIRC-RPT-0016_phase_11_bundle_and_transition_deletion_report.md) — Phase 11 bundle and transition deletion report.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-18 | Accepted current correction evidence: owner group 3 is 86/90 PASS, including real modular compiler ingestion; only four separately tracked STLB-ISS-0007 Vec failures remain. All VIRC-ISS-0007 acceptance criteria reverified; READY_FOR_CLOSE. |
| 2026-10-18 | Reopened verification after canonical alias conflicts bypassed native hygiene; corrected source dependencies and checker, retaining old closure evidence separately from current gates. |
| 2026-10-03 | Initial report for VIRC-ISS-0007 / VIRC-PLN-0005 completion and closure |
| 2026-10-03 | Linked VIRC-ISS-0009 |

| 2026-10-18 | Linked VIRC-RPT-0081 |
## 14. Current correction evidence (2026-10-18)

Evidence directory `/private/tmp/vir-0007-fix.9XzJO3`.
Canonical changes: semantic.vri (16 redundant imports),
sem_pass10_diagnostics.vri, passBorrow.vri, passTypecheck.vri (one each).
Kept blank continuation anchor positions in the split semantic hub; simply
deleting those lines and synchronizing moved inserted modules inside function
bodies, causing an intermediate 304-diagnostic red build. After preserving
anchors, generated check returns success with zero diagnostics. No direct
generated-source hand edits or language-spec changes.

The native checker maps exact registry keys to their file paths and resolves
compiler/virc namespace spellings before comparison. Its source-sized dependency
storage removes silent truncation after 128. Scope remains the compiler hygiene
gate; real resolver ingestion owns complete module existence, path and export
legality. Added `tests/test_compiler_dependency_hygiene.sh`, invoked by group 3:
three alias mutations, conflict after 140 padding entries, and block-comment
control all pass with the rebuilt checker. Generated scanner inputs are removed
after successful verification; failed first-run evidence is retained externally.

Current results: root modular check, bundled check and native architecture
check pass (330 compiler files). Version bumped once to 2026.2.18 for this
corrective compiler change. Authoritative remote tags checked with
`git ls-remote --tags github 'v2026.*'`: newest official v2026.2.0 dereferences
to 5d26482681f774ed21022db1b8cd2c9297bdb1d2; that version record is 2026.2
with patch 0. Current ledger .17/ISS-0081 precedes this .18/ISS-0007 patch.
Alternate-CWD modular check from /private/tmp passes with explicit absolute
entry/sysroot, zero diagnostics. The installed 2026.2.18 compiler also passes
modular entry check. The direct modular build (before the version bump) emits
5,085,852 bytes code and executes --version successfully; it is not claimed
byte-identical to the bundled build (its included function set is larger).

Current bundled Stage 2 -> Stage 3 self-host at O1 completes with whole-file
identity (`cmp` exit 0), 5,040,032 bytes each after normalizing signing identifier
to `virc`. SHA-256 for both and installed bin/virc:
`5d33487715d3580e7aa634c4ae897ce523af7aae449a2201500cf3014677cb9f`.
Generated input SHA-256:
`ffb17d80d04a46932736de2754eee05708016bccbe9280741377871e8791acb6`.
Previous compiler retained as virc-before-0007 in the evidence directory;
checked installed/generated identities immediately before replacement to avoid
overwriting concurrent changes. Version policy, sync and mutation checks pass.
The intermediate version-policy check failed before installing .18 because
bin/virc still reported .17; the post-install rerun passes.

Additional current checks: `./run_tests.sh 18` exits 0, 22/22 PASS (including
native CLI args/flags/machine-JSON contract). The single-form dependency shell
gate passes E2115, related source sites and no-secondary-diagnostic checks.
Installed .18 modular entry checks from repository root, compiler/src and
/private/tmp all report success and zero errors (explicit absolute entry and
sysroot for alternate CWDs). Owner group 3 completed with **86/90 PASS**, exit 1.
Native backend convergence O0–O3, real modular compiler build and execution,
include-only/import-only fixtures, diamond deduplication, single-form E2115,
registry and frontend contracts all pass. Initial convergence legs started with
the prior .17 binary; ingestion and final fixtures use installed .18. This fix
does not change backend code. The four failures are collections_vec_consumer,
canonical_vec_facade, vec_json_push_vec_first and vec_json_push_json_first:
the previously reproduced method-try parse failures under STLB-ISS-0007.
VIRC-ISS-0007 and STLB-ISS-0007 are reciprocally linked; no duplicate issue was
created and no full-suite green is claimed. Full min/all was not rerun here.

Current acceptance mapping supersedes the historical Section 8 commands:
native vir-pass-check and alias/growth mutation shell cover dependency hygiene;
330 canonical files audit clean; group 3 covers include-only, import-only and
diamond behavior; sync check passes; bundled Stage 2/3 fixed point and three
installed-compiler CWD checks pass. Final checker was rebuilt with .18,
retested and installed. Current correction is complete within VIRC-ISS-0007.
