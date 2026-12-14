---
id: "VIRC-RPT-0152"
type: "REPORT"
domain: "VIRC"
title: "Verification of hash-indexed include and selective-import lookup in semantic analysis"
status: "ACCEPTED"
created: "2026-12-13"
updated: "2026-12-13"
owners:
  - "compiler"
components:
  - "semantic/names"
related:
  issues:
    - "VIRC-ISS-0147"
  plans:
    - "VIRC-PLN-0125"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "performance"
---

# VIRC-RPT-0152 — Verification of hash-indexed include and selective-import lookup in semantic analysis

## 1. Executive Summary

Hash indexes over the include-visibility and selective-import tables roughly halved the semantic phase of a compiler self-check (about 58 s to about 28.6 s) with identical diagnostics. Promoted `virc 2026.2.66` is a bit-exact 3-stage fixed point and all verification suites pass.

## 2. Source Issues

- `VIRC-ISS-0147`

## 3. Source Plans

- `VIRC-PLN-0125`

## 4. Implementation Summary

Added `names_idx_*` helpers and two 1024-slot bucket tables in `compiler/src/semantic/names/context.vri`, kept in sync by `include_module_link_direct` and `selective_import_register`. `selective_import_resolve` and `include_module_visible_in` use the index, and 15 consumer-scan loops across 5 files now iterate only the matching bucket. Compiler version bumped to `2026.2.66`.

## 5. Changes by Component

- `semantic/names/context.vri`: index, two new exported accessors (`include_module_consumer_bucket`, `include_module_bucket_count`).
- `semantic/names/lookup.vri`, `semantic/typecheck/lookup.vri`, `semantic/typecheck/registry.vri`, `lower/ast_to_mir/context.vri`, `lower/ast_to_mir/layout/field_layout.vri`: loops rewritten (mechanically, then diff-reviewed).

## 6. Deviations from Plan

None in design. An initial build failed with E2113 because the new functions were missing from the module's `export` list; fixed by exporting them.

## 7. Verification

| Check | Result |
|---|---|
| Self-check, old binary (`2026.2.65`) | 0 errors, 7 warnings, 58.0 s |
| Self-check, new binary | 0 errors, 7 warnings, 28.6 s |
| Raw Stage 2 == Stage 3 SHA-256 | `b97b75dad04111a5636d5109de10f71ab777bf2772daa99bb7e7091d857e81da` |
| `sync_virc.py --check`, `vir-pass-check` | PASS |
| `./run_tests.sh 30` / `10` / `9` | 54/54, 63/63, 91/91 PASS |
| `./bin/module-resolver-test` | 20/20 PASS |
| `./bin/vir-stdlib-check --validate-inventory --smoke` | 296/296 PASS |
| `./run_tests.sh lsp-completion`, `viron-web` | PASS |

The timing figures are single runs on one machine, not a repeated benchmark.

## 8. Acceptance Criteria

- [x] Both tables indexed and all scan loops migrated.
- [x] Semantic time reduced with identical diagnostics.
- [x] Bit-exact 3-stage bootstrap.
- [x] Targeted suites pass.

## 9. Known Limitations

- Self-compile still takes on the order of a minute and a half. The backend (about two thirds of the earlier total) was never profiled.
- `fat_str_eq` and `selective_import_resolve` remain visible in profiles; a re-profile after this change was not done.
- `include_module_link` transitive closure is still nested linear scans.
- Full-matrix suites (for example Group 3 ARM64 branch execution) were not run.

## 10. Remaining Work

Profile the backend and re-profile semantic analysis; address `include_module_link` if it shows up.

## 11. Conclusion

`READY_FOR_CLOSE`.

## 12. Related Papers

- `VIRC-ISS-0147`
- `VIRC-PLN-0125`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-13 | Initial report accepted. |
