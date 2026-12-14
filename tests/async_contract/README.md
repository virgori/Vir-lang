# Async, port and worker contracts

The suite follows ACTIVE VIR-SPC-0018 §§22–23 and the runtime-separation
contract VIR-SPC-0007. VIRC-ISS-0105 owns the existing implementation gaps;
VIRC-PLN-0092 remains REVIEW. VIR-SPC-0028 is also REVIEW, so these tests do
not invent an executor ABI, provider name, default scheduler or shutdown rule.

## What each family proves

- ASYNCCHECK-001/002/003/005: async declaration/result, nested await/yield,
  a borrow ending before suspension, and cleanup syntax. These use check-only
  compilation; a PASS is not evidence of suspension/resume or exactly-once cleanup.
- ASYNCCHECK-004/006/007: select arms, task/wait expressions and select timeout
  must be accepted according to the source specification.
- ASYNCNEG-003/004: E5011 rejection for live borrows across await and await pass.
- The remaining ASYNCNEG cases: await outside async, missing executor for
  task/quiet, and invalid scalar wait/cancel operands require genuine classified
  diagnostics. The separate semantic harness inspects diagnostic.message only,
  excludes Lexer/Parser failures and requires normal exit 1 with no artifact.
- PORTCHECK: module-owned typed ports, entity payload, recv expression and timeout
  source forms must compile. These do not establish MPSC runtime correctness.
- PORTNEG: wrong payload type, recv context/borrow barrier and strict legacy
  Port UFCS member/arity/type errors. An undefined-port error cannot substitute
  for the required E3001 or E5011.
- PORTCOMPAT: executable FIFO, zero/negative/full-width values, capacity-one,
  wraparound and queue independence for the existing integer-port surface.
  These are compatibility controls, not the specified typed MPSC abstraction.
- WORKER: actual thread.pool callbacks on non-caller threads; per-job hit counts
  exactly one under a mutex; 2049 gated jobs forcing growth above 1024; drain on
  shutdown; repeated create/join/free; zero-request normalization, empty and
  repeated waits. Shared contexts are allocated by the caller and retained
  until worker joins. Callbacks allocate nothing. No sleep controls ordering.
- PORTGAP plus existing ASYNC-003/009: explicit BLOCKED contracts for the
  unqualified executor/lifecycle, quiet observation, typed MPSC Copy/Move,
  recv pending/resume, bounded backpressure, close and cancellation paths.

Native pool APIs use their verified existing exported spelling; camelCase
local aliases do not create new library APIs. No test equates an OS worker pool
with generic language-task or coroutine conformance.

## Run and registration

```sh
bash run_tests.sh 22
bash run_tests.sh 23
for level in 0 1 2 3; do
    ./bin/vir-test --manifest tests/async_contract/manifest.tsv \
        --fixtures tests/async_contract --virc ./bin/virc \
        --target macos-arm64 --opt-level "-O$level" --machine --require-metadata -v
    bash tests/async_contract/testSemanticRejections.sh ALL "-O$level"
done
bash tests/async_contract/testOracleControls.sh
```

Group 22 registers async/worker prefixes, semantic checks, the two existing
executor/quiet BLOCKED contracts, and oracle controls. Group 23 registers port
prefixes, the receive-context semantic test and the MPSC/lifecycle BLOCKED row.
Both registrations run in min/full/individual modes. Legacy group-22 synchronous
fixtures and group-23's import placeholder are retained on disk for historical
context but no longer certify concurrency.

The oracle controls deliberately simulate a compiler solely to validate the
negative-test harness: correct classified diagnostics must pass; a keyword
appearing only in a filename, a parser error, missing phase, an emitted artifact
or crash must fail. These controls do not certify compiler behavior.

## Verified snapshot

On macOS ARM64, virc 2026.2.37, each O0/O1/O2/O3 tier is 14 PASS / 13 FAIL /
1 BLOCKED in the 28-row native manifest. All five native worker cases pass at
every tier. The seven semantic rejection probes all FAIL at each tier: invalid
constructs are accepted or rejected for an unrelated/parser reason. No failing
positive case is converted into an expected compile rejection.

Registered group totals are 12/23 PASS for group 22 and 3/15 PASS for group 23;
their FAIL columns include 2 and 1 BLOCKED cases respectively. The oracle suite
is one group-level check containing six controls. Group 31 remains 16/16 PASS,
including the new exact BLOCKED-accounting regression. Full results, diagnostic
JSON and source/executable hashes are in
`docs/evidence/acceptance-2026-11-19/async-contract-expansion/` and VIRC-RPT-0116.
