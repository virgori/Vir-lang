# VIRC-ISS-0111 runner repair — 2026-11-19

Historical 2026.2.35 verification-tool snapshot, before the subsequent language
repairs for VIRC-ISS-0112/0113. Their 2026.2.37 evidence and the separate Wasm
follow-up are recorded in `../boundary-0112-0113-fix/README.md`; original
results and issue-state context below are preserved.

This directory records the repaired verification tools on the current dirty
working tree. `identity.txt` identifies compiler/runner executables and scoped
sources; the compiler remains 2026.2.35. Verification-only changes do not
require a compiler bump. The pre-fix audit and logs in
`../boundary-suite-audit/` remain historical evidence.

## Repair

- Explicit `stdout=` enforces empty output, including rejecting whitespace.
  An absent stdout oracle remains an intentional smoke check.
- Zero selected cases exit 2. Compile-fail tests require diagnostic exit 1,
  never a signal/crash/exec error or timeout. Both shell rejection helpers use
  a watchdog and the same status requirement.
- Matching a FAIL or BLOCKED baseline cannot return suite success.
- Manifest rows and baseline records use input-sized allocation. Fixture
  expectations and serialized baselines use content-sized allocation rather
  than fixed 4096/65536-byte buffers.
- The shell manifest adapter also rejects a zero-test summary.

## Registered reproduction

From the repository root:

```sh
bash run_tests.sh 31
bash tests/boundary_contract/test_runner_integrity.sh
```

`run_group_31` first runs a real positive manifest control through the owner
adapter, rebuilding stale `bin/vir-test` from canonical source. It then invokes
the integrity script and incorporates its result. Registration covers min,
full and individual modes; the executed closure gate is individual group 31.

`group31.log`: exit 0, 16/16 PASS. `integrity-final.log`: exit 0, all 20
controls PASS. The controls include positive empty and absent oracles,
unexpected/whitespace output rejection, zero selection, normal rejection,
compiler exit 139, a real terminating signal, a timeout with a matching
diagnostic, matching FAIL and passing baselines, both real shell rejection
helpers, 5000-byte EXPECT_START output, exact row-513 execution, and a
4101-record baseline roundtrip exceeding 64 KiB. The large baseline really
matches and has 4101 BLOCKED, 0 FAIL, TOTAL 4101, with process exit 1.

`candidate-build.log` and `candidate-integrity.log` record the successful
temporary build and initial candidate run:

```sh
./bin/virc tools/vir-test/src/main.vri -o /private/tmp/vir-test-0111
VIR_TEST=/private/tmp/vir-test-0111 bash tests/boundary_contract/test_runner_integrity.sh
```

The final test additionally requires evidence that the failing baseline
actually matches and that the growth baseline contains BLOCKED outcomes. Its
timeout compiler would normally return diagnostic exit 1 after sleeping, so
the watchdog must distinguish it from a timely normal rejection.

The original growth probe used an unescaped hyphen in a VPS filter. The final
test uses canonical `| GROWTH $- 513 |` and requires PASS=1 and TOTAL=1.
The old probe alone therefore did not isolate truncation from zero selection;
the pre-fix source's fixed 512-row ceiling was independently confirmed.

## Revalidation commands and results

```sh
for group in 5 6 7 12 15 16 29; do
    bash run_tests.sh "$group"
done
for level in 0 1 2 3; do
    ./bin/vir-test --manifest tests/boundary_contract/manifest.tsv \
        --fixtures tests/boundary_contract --virc ./bin/virc \
        --target macos-arm64 --opt-level "-O$level" --machine
    ./bin/vir-test --manifest tests/spec_gap_contract/manifest.tsv \
        --fixtures tests/spec_gap_contract --virc ./bin/virc \
        --target macos-arm64 --opt-level "-O$level" \
        --filter '| AI $- :( 004 | 005 | 038 | 039 | 040 :) |' \
        --require-metadata --machine
done
bash tests/test_vir_test_machine_outcomes.sh
bash tests/test_vir_test_filter_regression.sh
```

- Groups 5/6/15/16/29: exit 0, 58/58, 42/42, 35/35, 35/35, 9/9 PASS.
- Groups 7/12: exit 1, 62/64 and 60/61 PASS. The independent known
  PACKEDGE-003/004 and INTERPEDGE-004 failures remain active.
- `boundary-O0.log` through `boundary-O3.log`: each exit 1, 34 PASS,
  3 FAIL, 0 BLOCKED, TOTAL 37. Those same three cases fail at every tier.
- `empty-stdout-AI-O0.log` through `empty-stdout-AI-O3.log`: each exit 0,
  5 PASS, 0 FAIL/BLOCKED. No AI expectation was weakened.
- `machine-outcomes.log`: exit 0; six negative mutations and the metadata
  guard produce the required controlled outcomes.
- `filter-regressions.log`: exit 0; counts 28/3/43/8/43 and invalid/missing
  patterns are rejected as required.

`static-checks.log` records shell parsing, canonical syntax for seven scoped
Vir files, and whitespace checks. `paper-validation.log` records registry
parity and complete VPS validation.

## Scope and lifecycle

VIRC-PLN-0095 and VIRC-RPT-0114 document the implementation and acceptance
mapping. VIRC-ISS-0112/0113 remain OPEN and explain every retained boundary
failure. No remaining acceptance work belongs to VIRC-ISS-0111.

Host runtime: macOS ARM64. Group 31 also includes its existing Wasm executions
and cross-target assembly checks; these do not establish Windows/Linux/RVV
native runtime verification. Full min/full suite sweeps, all historical
releases, and baseline scaling performance were not re-certified here.
