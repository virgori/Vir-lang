# Packed signed i64 and interpolation literal repair — 2026-11-19

Source issues: VIRC-ISS-0112 and VIRC-ISS-0113. Plan: VIRC-PLN-0096.
Verification report: VIRC-RPT-0115. The original audit and 0111 runner repair
logs remain in their separate sibling directories; their pre-fix claims are
historical snapshots.

## Baseline and version lineage

The starting compiler is 2026.2.35, SHA-256
`edbcdbded43d6e78247f260c77742a743aa5f5f7d4efcd99999d30c4fc38616a`.
Both original fixtures exit 1 (`packed-before.log`, `interpolation-before.log`).

The authoritative configured remote is
`https://github.com/virgori/Vir-lang.git`. A live
`git ls-remote --tags github 'v20*'` check returned newest official tag
`v2026.2.0`, annotated tag object `14e7f9ee16f9db9dd03066c198196188b591e137`,
peeled commit `5d26482681f774ed21022db1b8cd2c9297bdb1d2`.
The matching local tag's `compiler/version.json` is official 2026.2, patch 0.
The remote had no newer official release tag. The working 2026.2.35 ledger
already ends at VIRC-ISS-0110; verification-only VIRC-ISS-0111 consumes no patch.
The preceding accepted checkpoint is VIRC-RPT-0113's 2026.2.35 rebuild and
VIRC-ISS-0110 closure; no official-baseline reconciliation/replay was needed.
Exactly one subsequent increment was applied for each compiler-changing issue:

- VIRC-ISS-0112 → 2026.2.36 (`version-0112.json`).
- VIRC-ISS-0113 → 2026.2.37 (`version-0113.json`).

The final compiler integrates both fixes and reports 2026.2.37; no intermediate
2026.2.36 executable release is claimed. The bump tool and generated-source
synchronizer are the repository's version/build workflows, with no verified
native replacement. The required version-policy regression remains Python.

## Canonical implementation

`emit_load_typed` keeps signed 8-byte loads at canonical aux 8. Narrow signed
loads still use -1/-2/-4; the LIR validator and every backend guard are unchanged.
`lexEscapedInterpolationString` recognizes escaped inner delimiters in $(...),
decodes both literal escape layers and advances the original cursor. Literal
parentheses never change expression depth. Token spans still cover the original
physical bytes. Raw inner literals and outer dollar interpolation remain intact.

New owner-registered cases are PACKEDGE-006 (signed extrema, offsets 3/7,
ref mutation, byte checks and adjacent guards), INTERPEDGE-009 (quotes,
parentheses, backslashes, dollars, empty strings and UTF-8) and INTERPEDGE-010
(unterminated escaped literal must reject with E0001 and no artifact).
Original PACKEDGE-003/004 and INTERPEDGE-004 expectations are unchanged.

## Build and execution

The first isolated packed fix was built with the existing compiler:

```sh
python3 tools/sync_virc.py compiler/src/lower/ast_to_mir/builder.vri
./bin/virc compiler/src/entry.vri -O1 -o /private/tmp/virc-0112
VIR_SYSROOT="$PWD" ./bin/vir-test \
    --manifest tests/boundary_contract/manifest.tsv \
    --fixtures tests/boundary_contract --virc /private/tmp/virc-0112 \
    --target macos-arm64 --filter PACKEDGE --opt-level -O0 -v
```

`build-0112-candidate.log` records the build; `packed-candidate.log` is 6/6
PASS, exit 0. A temporary executable outside the installed tree requires the
explicit `VIR_SYSROOT`; no resolver fallback was changed to accommodate it.

After implementing both fixes, synchronizing and applying the two version
increments:

```sh
VIR_SYSROOT="$PWD" /private/tmp/virc-0112 compiler/src/entry.vri --check
VIR_SYSROOT="$PWD" /private/tmp/virc-0112 compiler/src/entry.vri \
    -O1 -o /private/tmp/virc-0112-0113
```

The canonical-entry check is exit 0 with zero errors and six existing
unreachable-code warnings (`compiler-source-check.log`). `build-final.log`
records the final self-host build. Final test outcomes are recorded below
separately; compilation alone is not a closure claim.

## Boundary and target results

The installed integrated compiler reports 2026.2.37 and passes the version
policy regression (`version-policy.log`). `identity.txt` records executable,
canonical/generated source, registry and fixture hashes on the dirty tree.
The final compiler also accepts the generated bundle with `--check --json`:
exit 0, zero errors and six existing warnings (`generated-source-check.json`).

- `interpolation-candidate.log`: 10/10 PASS, exit 0 on the integrated candidate.
- `boundary-O0.log` through `boundary-O3.log`: each 40 PASS, 0 FAIL/BLOCKED,
  exit 0. Original failing expectations remain unchanged.
- Owner group 7: 65/65 PASS; owner group 12: 63/63 PASS; group 31: 16/16
  PASS, including all runner-integrity controls. These are executed registered
  gates, not an inference from a direct manifest run.
- Integration groups 3/4/14/15/16: exit 0, respectively 102/102, 146/146,
  46/46, 35/35 and 35/35 PASS. Group 3 includes successful native compiler
  project ingestion and its backend/module gates. A one-second CPU sample
  during the long ingestion is retained as `ingestion-profile.txt`; the test
  subsequently finished successfully.
- `cross-target.log`: 80/80 nonempty assembly artifacts, exit 0, across
  linux-arm64/linux-x86_64/linux-riscv64/windows-x86_64, O0–O3 and the five
  fixtures packedSigned64/packedRef/packedSignedExtrema/interpQuoted/interpEscapes.
  The log joins the two observed tool-output chunks; `cross-target-tail.log`
  retains the second chunk separately. Successful assembly is not foreign
  native execution.

Host reproduction:

```sh
for level in 0 1 2 3; do
    ./bin/vir-test --manifest tests/boundary_contract/manifest.tsv \
        --fixtures tests/boundary_contract --virc ./bin/virc \
        --target macos-arm64 --opt-level "-O$level" --machine --require-metadata
done
bash run_tests.sh 7
bash run_tests.sh 12
bash run_tests.sh 31
```

Assembly reproduction: for each listed target, level and fixture, invoke
`./bin/virc tests/boundary_contract/<fixture>.vri --target <target> -O<level>
-S -q -o <temporary-output.s>` and require exit 0 plus a nonempty artifact.

## Wasm findings and probe configuration

The production manifest deliberately advertises macOS host runtime coverage.
The initial `wasm-O*.log` probes therefore BLOCK all 16 selected cases. The
subsequent `wasm-probe-O*.log` / `wasm-canonical-O*.log` exploration changes
the target metadata but still uses native `run` kind; its exit-127 attempts
are a probe configuration error, not WASI runtime evidence. Those logs are
preserved but do not qualify as successful execution or compiler regressions.

The corrected `wasm-execution.tsv` preserves the exact fixtures and oracles,
sets the canonical wasm32-wasi-p1 target, and selects the actual `wasm_run`
kind for positive cases. Reproduce with:

```sh
for level in 0 1 2 3; do
    ./bin/vir-test \
        --manifest docs/evidence/acceptance-2026-11-19/boundary-0112-0113-fix/wasm-execution.tsv \
        --fixtures tests/boundary_contract --virc ./bin/virc \
        --target wasm32-wasi-p1 --opt-level "-O$level" --machine
done
```

Each tier is 8 PASS, 8 FAIL, 0 BLOCKED, exit 1 (`wasm-execution-O*.log`).
Five positive cases execute through WASI/Node and three negative cases reject
as required. The eight failures are explicit Wasm compile rejections for
general Jmp/JmpCond control flow, not invalid typed-memory aux or lexer errors.
`wasm-helper-before.log` and `wasm-helper-after.log` prove raw-inner-quote
identity fails with the same E-WASM-UNSUPPORTED op 10 on 2026.2.35 and .37.
This independent existing limitation is OPEN VIRC-ISS-0114; it is not marked
PASS/XFAIL, and no oracle was weakened to conceal it.

## Verification scope

Host runtime verification is macOS ARM64. Foreign assembly/compilation checks
must be reported separately from runtime executions. Do not infer native
Windows/Linux/RVV execution from host results.
The full repository min/full sweeps were not executed, and a shipped Windows
compiler executable was not rebuilt. `static-checks.log`, `version-policy.log`
and `paper-validation.log` record the final source, version and governance
checks. VIRC-RPT-0115 is ACCEPTED with READY_FOR_CLOSE for 0112/0113;
VIRC-ISS-0114 remains OPEN with strict Wasm failure evidence.
