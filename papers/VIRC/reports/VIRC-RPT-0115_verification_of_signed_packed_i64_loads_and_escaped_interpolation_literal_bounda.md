---
id: "VIRC-RPT-0115"
type: "REPORT"
domain: "VIRC"
title: "Verification of signed packed i64 loads and escaped interpolation literal boundaries"
status: "ACCEPTED"
created: "2026-11-19"
updated: "2026-11-19"
owners:
  - "compiler"
components:
  - "packed-entity"
  - "typed-memory"
  - "lexer"
  - "string-interpolation"
related:
  issues:
    - "VIRC-ISS-0112"
    - "VIRC-ISS-0113"
  plans:
    - "VIRC-PLN-0096"
  reports: []
supersedes: null
superseded_by: null
tags: []
---

# VIRC-RPT-0115 — Verification of signed packed i64 loads and escaped interpolation literal boundaries

## 1. Executive Summary

Both original failures were reproduced on virc 2026.2.35. The canonical fixes
normalize full-width signed load metadata before LIR and add escaped inner
literal scanning that preserves physical source positions. New regression
cases cover signed extrema, unaligned guards/ref writes and interpolation
escape boundaries. CONFIRMED: all 40 host boundary cases pass at O0–O3,
owner groups 7/12 are 65/65 and 63/63 PASS, and group 31 remains 16/16 PASS.
An independent pre-existing Wasm control-flow limitation is tracked as OPEN
VIRC-ISS-0114; it is not hidden by the successful host results.

## 2. Source Issues

- VIRC-ISS-0112
- VIRC-ISS-0113

## 3. Source Plans

- VIRC-PLN-0096

## 4. Implementation Summary

Changed canonical compiler modules and synchronized the generated bundle using
the repository tool. Existing failing source expectations remain unchanged.
Added three boundary cases and their nearest project-registry mappings. Both
issues use existing owner-group prefix registrations. Evidence lives at
`docs/evidence/acceptance-2026-11-19/boundary-0112-0113-fix/`.

## 5. Changes by Component

### `compiler/src/lower/ast_to_mir/builder.vri`

`emit_load_typed` emits positive width 8 for a signed full-width load because
there is no extension above 64 bits. Narrow signed loads still use -1/-2/-4.
The LIR whitelist and all backend validity guards are unchanged. This fixes
the producer/consumer disagreement without admitting invalid metadata.

### `compiler/src/frontend/lexer/strings.vri`

Added a focused escaped-delimiter scanner only for $(...) expression context.
It decodes the outer escape layer and the inner literal layer, including
quote/backslash/dollar handling, without copying over or rewriting source
bytes. Parentheses within the literal do not change expression depth. The
original cursor supplies source start/length and error offsets. Unterminated
escaped literals publish the lexer error before the aggregate early return.
Existing raw quoted literals continue through their existing scanner.

### `tests/boundary_contract/` and compiler metadata

- PACKEDGE-006 tests min/max i64, -1, unaligned offsets 3/7, exact low/high
  bytes, ref mutation and prefix/tag/tail guards. Original PACKEDGE-003/004
  retain their exact stdout expectations.
- INTERPEDGE-009 tests an embedded quote, backslash, parentheses, $$ and
  escaped dollar, empty string, UTF-8 and a following arithmetic expression.
  INTERPEDGE-010 rejects an unterminated escaped literal with E0001/no artifact.
  Original INTERPEDGE-004 and all raw/field/index/order negatives remain active.
- Existing group-7 PACKEDGE and group-12 INTERPEDGE prefix calls include the
  new cases in min/full/individual modes without duplicate fixture calls.
- Canonical compiler version advanced once for each issue: 0112 → 2026.2.36,
  0113 → 2026.2.37. Saved intermediate metadata proves the sequence; the final
  integrated executable, rather than a separate .36 release, is verified.

## 6. Deviations from Plan

No source-specification changes or relaxed oracles. Temporary executables
outside the installed toolchain require the documented explicit VIR_SYSROOT;
the initial missing-sysroot invocation was corrected by configuration, with no
resolver code change. The early version-policy run preceded binary replacement
and correctly rejected stale bin/virc; only the final synchronized run qualifies
for closure.

## 7. Verification

### Tests

Commands run from repository root with final installed `bin/virc 2026.2.37`.
`identity.txt` records HEAD plus dirty-tree source and executable hashes.

- Pre-fix original fixtures both exit 1 (`packed-before.log`,
  `interpolation-before.log`). Isolated packed candidate: 6/6 PASS, exit 0 at
  O0 (`packed-candidate.log`). Integrated interpolation candidate: 10/10 PASS,
  exit 0 (`interpolation-candidate.log`). Build logs are retained separately.
- Integrated canonical-entry semantic check: exit 0, zero errors and six
  existing unreachable-code warnings (`compiler-source-check.log`).
- Final `./bin/virc compiler/generated/virc.vri --check --json`: exit 0,
  zero errors and the same six existing warnings (`generated-source-check.json`).
- `./bin/vir-test --manifest tests/boundary_contract/manifest.tsv --fixtures
  tests/boundary_contract --virc ./bin/virc --target macos-arm64 --opt-level
  -O<n> --machine --require-metadata`, n=0/1/2/3: each exit 0, 40 PASS,
  0 FAIL/BLOCKED (`boundary-O*.log`). All prior exact stdout and diagnostic
  expectations remain unchanged.
- `bash run_tests.sh 7`: exit 0, 65/65 PASS (`group7.log`).
- `bash run_tests.sh 12`: exit 0, 63/63 PASS (`group12.log`).
- `bash run_tests.sh 31`: exit 0, 16/16 PASS (`group31.log`), including the
  entire runner integrity regression repaired under VIRC-ISS-0111.
- Neighboring integration groups all exit 0: group 3 102/102, group 4 146/146,
  group 14 46/46, group 15 35/35 and group 16 35/35 (`group*.log`). Group 3
  includes native compiler project ingestion, module/dependency checks and
  backend convergence gates. The long-running ingestion completed successfully;
  a diagnostic one-second CPU sample is retained in `ingestion-profile.txt`.
- Cross-target `-S` compilation for five fixtures (packedSigned64, packedRef,
  packedSignedExtrema, interpQuoted, interpEscapes), four levels and four
  targets (linux-arm64/linux-x86_64/linux-riscv64/windows-x86_64): 80/80
  nonempty assembly outputs, exit 0 (`cross-target.log`). This is compilation
  evidence, not foreign native execution.
- Actual WASI/Node probe using `wasm-execution.tsv`, canonical target
  wasm32-wasi-p1 and `wasm_run` positive kind: each tier exit 1, 8 PASS,
  8 FAIL, 0 BLOCKED (`wasm-execution-O*.log`). Five positive programs execute
  and pass; three negative programs reject correctly. Eight programs fail
  compilation on general Jmp/JmpCond handling, now tracked by VIRC-ISS-0114.
- Raw-inner-quote helper control fails with the same E-WASM-UNSUPPORTED op 10
  on both .35 and .37 (`wasm-helper-before.log`, `wasm-helper-after.log`),
  proving the Wasm limitation is independent of these two fixes.
- `python3 tests/test_virc_version_policy.py`: exit 0 on final .37 binary
  (`version-policy.log`). Canonical metadata and generated sync pass.
- JSON malformed escaped-literal probe: exit 1, E0001 at original source
  line 6 (`escaped-error-span.json`); no precise-column guarantee is inferred.

### Regression

VIRC-ISS-0112 → PACKEDGE-003/004/006 in
`tests/boundary_contract/manifest.tsv` → `run_tests.sh:run_group_7`.

VIRC-ISS-0113 → INTERPEDGE-004/009/010 in the same manifest →
`run_tests.sh:run_group_12`.

Each owner invokes `run_contract_suite_in_group` outside its min/full branch.
Both final owner-group executions actually run the corresponding prefixes and
pass. Their 65/65 and 63/63 totals include the registered new regressions.

### Conformance

Governing contracts: VIR-SPC-0018 §§7.3, 12.3, 12.6; VIR-SPC-0022.
Canonical syntax checking passes for the two modified compiler modules and
three new fixtures (5 files). Generated source matches canonical modules;
version metadata and whitespace checks pass (`static-checks.log`). No public
stdlib API or normative specification changed.
Full paper registry/schema/link validation passes, with 620 production papers
and 3 examples; final lifecycle validation is retained in `paper-validation.log`.

## 8. Acceptance Criteria

VIRC-ISS-0112:

- [x] PACKEDGE-003/004 exact stdout passes at O0–O3 (host boundary logs).
- [x] Unsigned/ref/narrow signed controls remain green in all host tiers.
- [x] Signed extrema and unaligned offsets: PACKEDGE-006 host execution,
  80-case foreign compilation matrix, direct signed-wide WASI execution;
  explicit general Wasm control-flow limitations are isolated in VIRC-ISS-0114.
- [x] Owner group 7 executes the registered regressions, 65/65 PASS.
- [x] LIR validation and original source expectations are unchanged.

VIRC-ISS-0113:

- [x] INTERPEDGE-004 exact stdout passes at O0–O3 on the host.
- [x] Quote, parenthesis and escaped-backslash coverage passes (INTERPEDGE-009).
- [x] Raw-inner-quote/dollar/field/index/evaluation-order controls pass.
- [x] Unterminated and unknown-field negatives remain strict, including the new
  escaped-literal E0001/no-artifact case.
- [x] Owner group 12 executes the registered regressions, 63/63 PASS, without
  fixture/spec weakening.

## 9. Known Limitations

Host runtime is macOS ARM64. Foreign target compilation/assembly and Wasm
execution, where run, are distinct from Windows/Linux/RVV native runtime.
No foreign native runtime guarantee is inferred from a successful host test.
The eight Wasm compile failures remain strict failed positives under OPEN
VIRC-ISS-0114. Original host-only target metadata is unchanged. Early Wasm
probe logs that used host-only metadata or native run kind are configuration
exploration and do not qualify as runtime evidence; the README distinguishes
them from the corrected wasm-execution manifest and results.
The full repository min/full sweeps were not run; the executed integration
groups are listed explicitly. The host `bin/virc` was rebuilt; a shipped
Windows compiler executable was not rebuilt here. Group 3's local gate result
does not independently certify foreign native runtimes.

## 10. Remaining Work

No remaining work within VIRC-ISS-0112/0113's acceptance criteria. Registered
owner gates and all launched integration groups pass. General Wasm structured
control-flow lowering remains separate OPEN VIRC-ISS-0114, with all eight
strict failed positive cases and the old/new compiler comparison preserved.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- VIRC-ISS-0112, VIRC-ISS-0113, VIRC-PLN-0096.
- VIRC-RPT-0114 — previous verification-tool repair and pre-language-fix snapshot.
- VIRC-ISS-0114 — independent pre-existing Wasm structured-control limitation.
- `compiler/VERSIONING.md` — two issue-specific compiler patch increments.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-19 | Drafted verified implementation, new regression registration and preliminary packed/semantic evidence; final integration checks pending. |
| 2026-11-19 | DRAFT → REVIEW → ACCEPTED after 40/40 boundary cases at O0–O3, registered owner groups 7/12, groups 3/4/14/15/16/31, 80 cross-target assembly checks and synchronized .37 version/generated/binary gates. READY_FOR_CLOSE for VIRC-ISS-0112/0113; independent Wasm limitation remains OPEN as VIRC-ISS-0114. |
| 2026-11-19 | Linked VIRC-ISS-0113 |
