# Boundary contract and test trust audit — 2026-11-19

Historical pre-fix snapshot: the results below describe the initial audit and
are preserved unchanged. Subsequent VIRC-ISS-0111 runner repair/revalidation is
recorded in `../runner-0111-fix/README.md` and VIRC-RPT-0114. That repair also
corrects the growth probe's filter to canonical VPS `| GROWTH $- 513 |`;
the original literal hyphen probe could select zero rows independently of
the confirmed 512-row parser ceiling. VIRC-ISS-0112/0113 remain separate.

Independent language boundary oracles live under `tests/boundary_contract/`.
This work does not change the language specification or repair the compiler.
Known failing expectations remain active, rather than being weakened or marked
PASS/XFAIL.

## Reproduction and registration

Run `./bin/vir-test --manifest tests/boundary_contract/manifest.tsv --fixtures
tests/boundary_contract --virc ./bin/virc --target macos-arm64 --opt-level -O0 -v`,
then repeat with `-O1`, `-O2`, `-O3`.
Run `bash tests/boundary_contract/test_runner_integrity.sh` for runner controls.

`run_tests.sh` owns registrations in groups 5 (declarations), 6 (parameter
modes), 7 (packed layout), 12 (interpolation), 15 (FFI), 16 (register/mold),
and 31 (runner integrity), in min, full, and individual-group modes.

## Evidence scope

The checked compiler is internal `2026.2.35`; `identity.txt` records its SHA-256.
Runtime verification is macOS ARM64. Cross-target structural diagnostics are
separate evidence. Linux/Windows/RVV runtime is not inferred from host results.
The logs alongside this file record actual outcomes, including failures.

## Executed results

- Boundary manifest: 37 cases at each of O0/O1/O2/O3; each tier is 34 PASS,
  3 FAIL, 0 BLOCKED (exit 1). PACKEDGE-003/004 and INTERPEDGE-004 fail.
- Runner integrity: its real positive control passes; all four seeded invalid
  conditions are incorrectly accepted by the runner, so the integrity gate
  returns 1. Failures are expected evidence of OPEN defects, not accepted
  product behavior.
- Owning groups: 5 is 58/58 (exit 0), 6 is 42/42 (exit 0), 7 is 62/64
  (exit 1), 12 is 60/61 (exit 1), 15 is 35/35 (exit 0), 16 is 35/35
  (exit 0), and 31 is 15/16 (exit 1). See group*.log.
- Cross-target compile-only probes for packedSigned64/interpQuoted reject on
  linux-x86_64, linux-riscv64, and wasm32 too. These are compile diagnostics,
  not target runtime tests; full min/full suites were not rerun.
- VPS registry and paper validation pass. No compiler version bump applies:
  this change adds tests, test accounting corrections, and OPEN issue records.

## Confirmed defects

- `VIRC-ISS-0111`: native runner false PASS for explicit empty stdout, empty
  selection, simulated compiler exit 139 with an expected diagnostic, and loss
  of a selected row after the 512-row manifest ceiling. Each probe has a
  passing positive control. The integrity script fails when broken conditions
  are accepted.
- `VIRC-ISS-0112`: signed i64 packed fields fail typed-memory validation with
  and without ref argument passing. Plain ref i64 and packed u64/ref u64
  controls distinguish this from general ref or unaligned access failure.
- `VIRC-ISS-0113`: escaped quotes inside `$(...)` are rejected by the lexer.
  Unescaped-inner-quote and nested-parenthesis/index controls are separate.
  The escaped form follows `VIR-SPC-0018` §12.6's `$(m[\"a\"])` example.

## Test suite trust findings

No claim of intentional deception is made. These are concrete validity or
accounting problems, independently of intent:

- `decl_group_structural_oracle_e2e.vri` defined its own
  `AstType.VarDeclGroup = 121` and printed it, calling that a structural compiler
  oracle. It proves only the local enum. That assertion was removed; real
  runtime order/scope/mutability checks remain.
- Group 1's min branch ran the same six IRC fixtures twice. The duplicate
  block was removed without dropping unique coverage.
- `oracle_check_stdout` treats empty expected output as no oracle. Existing
  rows AI-004/005/038/039/040 use `stdout=`. Internal nonzero-exit assertions
  still matter, but unexpected stdout is not checked.
- `run_test_in_group` accepts any nonzero compiler exit for a negative fixture
  when optional diagnostic checks pass. The native integrity probe proves the
  same crash-as-rejection weakness in `vir-test`.
- `inventory.txt` contains static review counts. Missing stdout expectations
  are review candidates, not automatically bogus tests: self-checking programs
  may enforce behavior through nonzero exit. BLOCKED, smoke, and structural
  tests are not classified as fraud merely because of narrower scope.

## Declaration and parameter implementation review

Inspected paths: `frontend/parser/stmt_decl.vri`,
`stmt_decl/assign_helpers.vri`, `stmt_decl/func_def.vri`, semantic name/type/
borrow checking, and `semantic/cfa/out_params.vri`.

Tests cover unindented/comment-separated groups; outer assignment preserving
let mode; terminal immutable/type errors; typed shadowing; statement/field
assignment terminating declaration mode; value-copy isolation; mixed parameter
groups; zero-trip out assignment; read-before-write; ref-to-let; empty groups.
Passing these cases does not certify all ownership or control-flow semantics.
