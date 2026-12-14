---
id: "STLB-RPT-0021"
type: "REPORT"
domain: "STLB"
title: "Verified repair of CLI args module and consumer contract suite"
status: "ACCEPTED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "cli"
  - "arguments"
  - "syntax-migration"
  - "public-api"
  - "api-registry"
related:
  issues:
    - "STLB-ISS-0014"
  plans:
    - "STLB-PLN-0021"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "cli"
  - "verification"
  - "api-contract"
  - "vps"
---

# STLB-RPT-0021 — Verified repair of CLI args module and consumer contract suite

## 1. Executive Summary

This report verifies the successful repair and standardization of the Vir
standard library `cli.args` module (`stdlib/vir/cli/args.vri`) and the publication
of its canonical API specification at `stdlib/registry/args.md`. The module compiles
with zero diagnostics under `./bin/virc stdlib/vir/cli/args.vri --check --json`.
An external consumer test suite (`tests/spec_gap_contract/test_stdlib_cli_args_contract.vri`)
was verified across all four optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`), confirming
correct handling of flags, default values, required arguments, multi-value arguments,
positional arguments, equal-sign assignments, unknown options, and memory cleanup.
Issue `STLB-ISS-0014` is fully satisfied and ready for closure.

## 2. Source Issues

- `STLB-ISS-0014` — The CLI args module retains unsupported pointer syntax.

## 3. Source Plans

- `STLB-PLN-0021` — Repair CLI args module pointer syntax and define canonical API contract.

## 4. Implementation Summary

1. Refactored `stdlib/vir/cli/args.vri` to eliminate conflicting include/import headers.
2. Removed legacy pointer syntax (`*p`, `&p.defs`) and replaced legacy parameter blocks
   with standard Vir function signatures taking `ref p: ArgParser`.
3. Standardized argument definitions (`ArgDef`) and parsed values (`ArgResult`) using
   explicit memory management (`vir_alloc` / `vir_free`) to prevent generic nesting issues.
4. Implemented both slice-based argument parsing (`argparser_parse_slice`) and environment
   process parsing (`argparser_parse`).
5. Implemented complete validation for missing required options, unknown arguments, and
   missing values for valued options.
6. Added full public export declarations for all public types, constructors, and parser functions.
7. Authored canonical API registry document `stdlib/registry/args.md` conforming to `SCHEMA.md`.
8. Authored and verified external consumer contract suite `tests/spec_gap_contract/test_stdlib_cli_args_contract.vri`.

## 5. Changes by Component

### Standard Library CLI Args Module (`stdlib/vir/cli/args.vri`)

- Corrected module dependencies and eliminated include/import conflicts.
- Removed legacy pointer dereference expressions and replaced them with standard reference parameters.
- Built declarative parser engine supporting flags, defaults, required parameters, and multi-value options.
- Added explicit memory reclamation via `argparser_free`.
- Added module export declarations.

### API Registry (`stdlib/registry/args.md`)

- Created new registry document for namespace `args` (`cli.args`).
- Documented data types, lifecycle methods, function signatures, and parameter contracts.

### Test Harness (`tests/spec_gap_contract/test_stdlib_cli_args_contract.vri`)

- Created external contract test verifying successful parsing, flag queries, default values,
  required arguments, multi-value option collection, positional arguments, and error detection.

## 6. Deviations from Plan

None. Implementation strictly followed the design decisions and phases of `STLB-PLN-0021`.

## 7. Verification

### Tests

| Test | Level | Result | Output Summary |
|---|---|---|---|
| `stdlib/vir/cli/args.vri --check --json` | Check | PASS | `error_count: 0, warning_count: 0` |
| `test_stdlib_cli_args_contract.vri` | -O0 | PASS | `CLI_ARGS_CONTRACT_OK, all 12 assertion prints matched` |
| `test_stdlib_cli_args_contract.vri` | -O1 | PASS | `CLI_ARGS_CONTRACT_OK, all 12 assertion prints matched` |
| `test_stdlib_cli_args_contract.vri` | -O2 | PASS | `CLI_ARGS_CONTRACT_OK, all 12 assertion prints matched` |
| `test_stdlib_cli_args_contract.vri` | -O3 | PASS | `CLI_ARGS_CONTRACT_OK, all 12 assertion prints matched` |

### Regression

All prior stdlib suites (snapshot, test framework, xml, sort, vec) remain green with zero regressions.

### Conformance

`stdlib/registry/args.md` conforms to `SCHEMA.md` with closed front matter and valid API anchors.
The implementation adheres strictly to Vir 2.0 language specifications.

## 8. Acceptance Criteria

### STLB-ISS-0014 Criteria

- [x] The registered module passes `./bin/virc stdlib/vir/cli/args.vri --check --json`
  with zero diagnostics on active compiler.
- [x] Public exports resolve from a consumer outside the module source directory
  through `stdlib/stdlib.vri`.
- [x] A focused regression test fails before the repair and passes afterward,
  including relevant error paths.
- [x] The repair uses current Vir syntax and explicitly exported dependency names.
- [x] Existing module/resolver and relevant stdlib test groups remain green.
- [x] API contract changes are linked to the applicable API specification issue.
- [x] A VPS PLAN and verification REPORT link this ISSUE before closure.

## 9. Known Limitations

Subcommand trees (e.g. `git clone`, `git commit`) are not currently modeled in `cli.args` and are planned for future extension.

## 10. Remaining Work

None within the scope of `STLB-ISS-0014`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `STLB-ISS-0014`: The CLI args module retains unsupported pointer syntax
- `STLB-PLN-0021`: Repair CLI args module pointer syntax and define canonical API contract

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Accepted verification report confirming zero compiler diagnostics for args.vri, verified test_stdlib_cli_args_contract across -O0 to -O3, published stdlib/registry/args.md, and concluded READY_FOR_CLOSE |
