# Language boundary contracts

Authoritative contracts: VIR-SPC-0018 §§5, 7.3, 12, 14, 15, 16 and
VIR-SPC-0022. Oracles are explicit manifest stdout/diagnostic expectations;
the dollar/semicolon fixture uses EXPECT_START to avoid the manifest oracle's
semicolon metadata separator. Missing stdout is not substituted for an oracle.

Run with the native runner:

```sh
./bin/vir-test --manifest tests/boundary_contract/manifest.tsv \
  --fixtures tests/boundary_contract --virc ./bin/virc \
  --target macos-arm64 --opt-level -O0 -v
bash tests/boundary_contract/test_runner_integrity.sh
```

Repeat the manifest at O1/O2/O3. `run_tests.sh` registers prefix filters in
groups 5/6/7/12/15/16, and runner integrity controls in 31.

REGEDGE covers high/full-width fields, copy and dynamic masking; PACKEDGE
covers unaligned bytes, signed widths, guards, and ref controls. DECLEDGE and
PARAMEDGE distinguish declaration candidates, assignments, group termination,
immutability, typed shadowing, value copies, output assignment and ref safety.
INTERPEDGE covers nested fields, shorthand termination, dollar runs, nested
parentheses, quoted literals, malformed expressions and evaluation order.
FFIEDGE covers attribute trivia, aliases, signed integer/float ABI arguments,
and packed layout checked by the independent C memcmp provider.

The 2026.2.37 host verification passes all 40 cases at O0/O1/O2/O3.
VIRC-ISS-0112/0113 repair the former positive-case failures without changing
their expectations. Do not turn valid positive cases into compile-fail
expectations, weaken stdout, or suppress exit codes. The integrity script
simulates a broken compiler only to test whether
the runner falsely reports success. It includes a real compiler positive
control, exact selected-count checks, and row 513 growth coverage. VIRC-ISS-0111
repairs the runner: explicit empty stdout differs from an absent oracle; empty
selection, abnormal compiler exit and matching FAIL/BLOCKED baselines cannot
pass. The registered integrity test additionally covers whitespace-only output,
real signals/timeouts in native and shell helpers, 5000-byte fixture output,
and a 4101-record baseline roundtrip exceeding 64 KiB.

Evidence and audit scope:
`docs/evidence/acceptance-2026-11-19/boundary-suite-audit/README.md`.
Runner repair and revalidation:
`docs/evidence/acceptance-2026-11-19/runner-0111-fix/README.md`.
Packed i64 and escaped-literal repair, including the new extrema and literal
escape/unterminated cases:
`docs/evidence/acceptance-2026-11-19/boundary-0112-0113-fix/README.md`.
Its expanded Wasm probe retains eight explicit compile failures at each tier
under VIRC-ISS-0114; host success does not certify those target capabilities.
