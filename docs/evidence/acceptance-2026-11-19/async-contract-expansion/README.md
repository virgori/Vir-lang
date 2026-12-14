# Async/port/worker test expansion — 2026-11-19

VIRC-RPT-0116 reports test expansion under OPEN VIRC-ISS-0105 and REVIEW
VIRC-PLN-0092. Compiler and stdlib implementation are unchanged; compiler stays
2026.2.37. `identity.txt` records HEAD, dirty-tree source hashes and executable
identities. No new compiler version is consumed by verification-only work.

## Final executed checks

From repository root:

```sh
for level in 0 1 2 3; do
    ./bin/vir-test --manifest tests/async_contract/manifest.tsv \
        --fixtures tests/async_contract --virc ./bin/virc \
        --target macos-arm64 --opt-level "-O$level" --machine --require-metadata -v
    bash tests/async_contract/testSemanticRejections.sh ALL "-O$level"
done
bash tests/async_contract/testOracleControls.sh
bash run_tests.sh 22
bash run_tests.sh 23
bash run_tests.sh 31
```

- `native-O*.log`: each exit 1; 14 PASS, 13 FAIL, 1 BLOCKED, TOTAL 28.
  ASYNCCHECK-004/006/007, PORTCHECK-001/002/003/004, PORTNEG-002/003 and
  PORTCOMPAT-001/002/003/004 fail at every tier. All five WORKER cases pass.
- `semantic-O*.log`: each exit 1, PASS=0 FAIL=7. The paired diagnostic JSON
  files are copied to `semantic-diagnostics-O*/` for stable triage. These are
  failures of the compiler contract, not successful expected-rejection tests.
- `oracle-controls.log`: exit 0; six controls pass. Correct semantic diagnostic
  acceptance is paired with rejection of filename-only matches, parser errors,
  an absent phase, unexpected artifact and simulated crash exit 139.
- `group22.log`: exit 1, 12 PASS, 11 failed/blocked, TOTAL 23. This is 9 actual
  FAIL and 2 BLOCKED plus the successful tests and one oracle-control suite.
- `group23.log`: exit 1, 3 PASS, 12 failed/blocked, TOTAL 15; 11 actual FAIL
  and 1 BLOCKED. The former import-only placeholder no longer masks this gap.
- `group31.log`: exit 0, 16/16 PASS. Its integrity test now also proves that
  two BLOCKED rows are counted twice, never as three failures. Underlying runner
  integrity controls grow from 20 to 21; product fixture counts are unchanged.
- `static-checks.log`: shell parsing, canonical syntax for 34 Vir fixtures and
  scoped whitespace checks pass. `alternate-cwd-check.json`: compiling the real
  workerQueueGrowth entry from /private/tmp with absolute compiler/source paths
  succeeds, validating the new source-adjacent project registry in actual use.
- `paper-validation.log`: registry parity, schemas and bidirectional paper
  relationships pass. No issue is closed by this test-only report.

Total owner-group accounting is 38 checks: 28 native rows, seven strict semantic
checks, two existing BLOCKED contracts, and one six-control oracle suite. This
is 15 PASS, 20 FAIL, 3 BLOCKED. A check-only pass never counts as runtime proof.

## Findings and limits

The current compiler still accepts await/await-pass outside async and scalar
cancel, and accepts quiet without an executor. Valid task/wait, select/timeout
and typed-port source forms fail parsing or name resolution. Typed-port negatives
cannot pass just because the port name is undefined. Existing integer-port send
UFCS fails lowering, so its FIFO/wraparound oracles have not reached execution.
These all extend the already-open VIRC-ISS-0105; no duplicate issue is opened.

Worker tests instead qualify existing thread.pool behavior. They verify real
non-caller thread IDs, every job's exact hit count under a mutex, deterministic
queue growth with a condition-variable gate, drain, repeated lifetime and waits.
They do not establish coroutine polling exclusivity, lost-wakeup freedom,
task migration, partial startup failure, cancellation, quiet shutdown or MPSC.
Those executor/ownership contracts remain unqualified under ISSUE 0105.

No policy was selected from the REVIEW VIR-SPC-0028 and no runtime/provider ABI
was invented. The ACTIVE spec's bounded-send wording conflicts are not resolved
by these tests. No default scheduler, wall-clock timing race or sleep-based
interleaving oracle is used.

The shell summary adapter previously added a synthetic failed test to an
all-BLOCKED suite with exit 1. Its condition now inserts that synthetic failure
only when neither FAIL nor BLOCKED explains the nonzero exit. Group 31 executes
the real adapter against the two real ASYNC policy rows as regression evidence.

## Exploratory records

`initial-O0.log` used early broad diagnostic keywords; those oracles were
replaced after they matched filenames rather than diagnostic reasons. It is
not a qualifying final result. `worker-initial-O0.log` and
`worker-aliased-O0.log` include duplicate-extern fixture mistakes; correcting
fixtures to import the already-exported raw-memory helpers produced
`worker-verified-O0.log`. Those early failures are not compiler-worker defects.
Final fixture identities and results are the native/semantic tier logs above.

Verification is host macOS ARM64 only. Full min/full repository sweeps, foreign
target runtimes and full coroutine/provider conformance were not certified.
