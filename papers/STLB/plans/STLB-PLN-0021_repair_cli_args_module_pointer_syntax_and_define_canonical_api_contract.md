---
id: "STLB-PLN-0021"
type: "PLAN"
domain: "STLB"
title: "Repair CLI args module pointer syntax and define canonical API contract"
status: "COMPLETED"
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
  plans: []
  reports:
    - "STLB-RPT-0021"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "cli"
  - "api-contract"
  - "vps"
---

# STLB-PLN-0021 — Repair CLI args module pointer syntax and define canonical API contract

## 1. Objective

Restore buildability and semantic conformance to the registered standard library
`cli.args` module (`stdlib/vir/cli/args.vri`) by replacing legacy dereference syntax
and legacy parameter blocks with canonical Vir 2.0 constructs, establishing a robust
memory model for options and definitions, adding complete export declarations,
authoring a canonical API specification in `stdlib/registry/args.md`, and verifying
external consumer usage across all four optimization tiers to resolve `STLB-ISS-0014`.

## 2. Source Issues

- `STLB-ISS-0014` — The CLI args module retains unsupported pointer syntax (P1/S2).

## 3. Scope

### In Scope

- eliminate conflicting include/import headers in `stdlib/vir/cli/args.vri`;
- remove unsupported pointer dereferences (`*p`) and address-of expressions (`&p.defs`);
- standardize `ArgDef`, `ArgResult`, and `ArgParser` entity representations;
- implement declarative argument parsing covering flags, single-value options,
  multi-value options, required checks, and default values;
- export all public types and functions from `cli.args`;
- author schema-conforming API registry document at `stdlib/registry/args.md`;
- create external consumer contract test `tests/spec_gap_contract/test_stdlib_cli_args_contract.vri`.

### Out of Scope

- interactive terminal prompts (covered by `cli` and `term.prompt`);
- shell lexing or token escaping (covered by `cli.shlex`);
- compiler-specific CLI driver flags (`compiler/src/main/driver/args.vri`).

## 4. Current Architecture

`stdlib/stdlib.vri:341` registers `cli.args = cli/args.vri`. The source implementation
failed the active compiler with `E2115` due to combining includes and selective imports,
contained legacy parameter blocks with raw pointer dereference expressions (`*p`),
and lacked module export statements. Furthermore, no dedicated API specification existed
in `stdlib/registry/`.

## 5. Proposed Architecture

`cli.args` provides a declarative command-line argument parser for Vir programs.
An `ArgParser` tracks registered definitions (`defs: Vec`), accumulated positional
arguments (`positional: Vec`), matched results (`results: Vec`), and validation
errors (`errors: Vec`). Both in-memory slice parsing (`argparser_parse_slice`) and
live environment process parsing (`argparser_parse`) are supported.

## 6. Design Decisions

### Decision 1 — Direct memory management for argument definitions and results

**Decision:** Allocate argument definitions and results as lightweight fixed-layout
blocks managed via `vir_alloc` / `vir_free`, stored in vector collections.

**Rationale:** This ensures zero generic nesting issues with entity types, allows
dynamic vector storage, and prevents affine move violations while iterating over results.

### Decision 2 — Slice-based parsing decoupled from OS process state

**Decision:** Provide `argparser_parse_slice(ref p: ArgParser, ref argv: Vec) -> bool`
as the core parser algorithm, while `argparser_parse(ref p: ArgParser) -> bool` delegates
to it by gathering process arguments via `arg_count()` and `get_arg()`.

**Rationale:** Decoupling parsing from process state enables exhaustive, deterministic
testing of argument permutations without spawning child processes.

## 7. Implementation Plan

### Phase 1 — Implementation repair

- files/modules: `stdlib/vir/cli/args.vri`;
- changes: modernize import headers, eliminate pointer syntax, implement robust option
  scanning and `--key=value` handling, implement `argparser_free`, and add module exports;
- dependencies: active `./bin/virc`;
- expected result: `./bin/virc stdlib/vir/cli/args.vri --check --json` passes with 0 diagnostics.

### Phase 2 — API registry specification

- files/modules: `stdlib/registry/args.md`;
- changes: author schema-conforming specification defining exported symbols, lifecycle,
  parameters, and behavioral contracts;
- dependencies: `stdlib/registry/SCHEMA.md`;
- expected result: complete and valid API specification.

### Phase 3 — Verification and VPS closure

- files/modules: `tests/spec_gap_contract/test_stdlib_cli_args_contract.vri`, `STLB-RPT-0021`;
- changes: execute consumer test across `-O0`, `-O1`, `-O2`, `-O3`, validate paper registry,
  and update linked issue;
- dependencies: `./paper registry --write`, `./paper validate`;
- expected result: 100% green verification, 0 paper validation errors.

## 8. Compatibility

- Fully preserves intended public identifiers: `ArgType`, `ArgDef`, `ArgResult`, `ArgParser`,
  `argparser_new`, `argparser_version`, `argparser_flag`, `argparser_option`,
  `argparser_required`, `argparser_add`, `argparser_parse`, `argparser_parse_slice`,
  `argparser_has`, `argparser_get`, `argparser_get_all`, `argparser_positional`,
  `argparser_errors`, `argparser_print_help`, and `argparser_free`.

## 9. Migration

Consumers migrate legacy pointer passing (`&p`) to standard reference passing (`ref p: ArgParser`).

## 10. Validation Plan

- Verify module check: `./bin/virc stdlib/vir/cli/args.vri --check --json` exits 0 with 0 diagnostics.
- Verify consumer contract execution: `tests/spec_gap_contract/test_stdlib_cli_args_contract.vri`
  at `-O0`, `-O1`, `-O2`, `-O3`.
- Verify VPS integrity: `./paper registry --write && ./paper validate`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Memory leaks on `ArgParser` destruction | Low | Medium | Explicit `argparser_free` cleans up all allocated definitions, results, and vectors |
| Equal sign option splitting bounds | Low | High | Bounded scanning via `native_read_u8` with explicit key/value length validation |

## 12. Rollback Strategy

Revert changes to `stdlib/vir/cli/args.vri` and remove `stdlib/registry/args.md`.
Leave issue `STLB-ISS-0014` in `OPEN` status.

## 13. Exit Criteria

- [x] `stdlib/vir/cli/args.vri` compiles with zero diagnostics under active `./bin/virc`.
- [x] `stdlib/registry/args.md` authored according to `SCHEMA.md`.
- [x] External consumer contract test passes across `-O0`, `-O1`, `-O2`, and `-O3`.
- [x] `STLB-RPT-0021` accepted with conclusion `READY_FOR_CLOSE`.
- [x] VPS validation succeeds with 0 errors.

## 14. Related Papers

- `STLB-ISS-0014`: The CLI args module retains unsupported pointer syntax
- `STLB-RPT-0021`: Verified repair of CLI args module and consumer contract suite

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Authored and completed plan resolving STLB-ISS-0014 with verified CLI args implementation and canonical API registry |
