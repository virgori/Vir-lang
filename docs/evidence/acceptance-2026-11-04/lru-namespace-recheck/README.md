# Independent verification of the LRU namespace follow-up

Date: 2026-11-04. Compiler: installed bin/virc 2026.2.30, SHA-256
`e4c916b899fe53693b67b54cf24171b57236389483933f281f6e7a52571faf3a`.

Conclusion: the reported LRU duplicate-symbol repair and SPEC metadata correction
are confirmed within the tested scope. Unicode matching remains unfinished and
is now accurately documented as OPEN. No new blocking regression was observed
in these focused checks. The reviewer did not modify implementation, SPECs,
installed tools or ISSUE status.

## Confirmed tests

- `deep/lru_edges.vri`: exit 0 at O0/O1/O2/O3.
- `deep/documented_lru.vri`: exit 0 at O0/O1/O2/O3.
- `test_stdlib_lru_contract.vri`: native vir-test oracle PASS at each O0–O3:
  PASS 1, FAIL 0, BLOCKED 0 per invocation. The filter selected exactly one row.
- All 11 retained deep repros rebuilt and executed at O0: **11/11 exit 0**.
  Structured log output also passes independent JSON parsing and exact message
  comparison.
- All three documented API examples: **3/3 exit 0**, O0.
- `lru_edges.vri --check` from `/private/tmp` using absolute compiler/source
  paths: exit 0. This tests alternate-CWD module discovery for this consumer.
- `unicodeAtomMatching.vri`, rebuilt at O0: exit 1 as expected for the known
  unfinished feature. ASCII and literal UTF-8 controls pass; nine scalar-atom
  cases still return false. This is confirmation of the recorded limitation,
  not successful Unicode feature acceptance.

The installed native runner is newer than all canonical files in its src tree.
Its module.list and entry were inspected before direct execution.

## Source and governance checks

- LRU declares `module collections.lru`, matching its active registry identity.
- Dependencies are now selective imports; the previous include/import pairs
  are removed. The new alloc facade uses the full parameter name `capacity`.
- STLB-ISS-0026 is REOPENED; STLB-ISS-0056 is OPEN. The superseding status
  document reports the same states and explicitly separates tokenization from
  scalar runtime matching.
- VIR-SPC-0025 and VIR-SPC-0026 both have version 1.1.0, updated 2026-11-04,
  and dated revision rows describing the changes. The historical 108-token
  statement remains in the old revision row; the new row records the correction.
- Source bundle sync, compiler metadata and version-policy regression: exit 0.
- Native pass checker: five gates, zero errors, exit 0.
- Paper registry check and validation: exit 0; 547 production papers and three
  examples.

These checks accept the scoped duplicate-symbol and metadata repairs. They do
not certify the entire LRU API's generic type behavior, memory/resource lifecycle,
the full native module group, full repository suite or cross-thread behavior.
Keeping STLB-ISS-0026 REOPENED is consistent with that distinction. The earlier
Pass 8 telemetry coverage limitation was not re-evaluated in this follow-up.

## Commands and evidence

Run from `/Users/gengyang/Vir-3.0`:

```sh
./bin/vir-test --manifest docs/evidence/acceptance-2026-11-03/contracts.tsv --fixtures tests/spec_gap_contract --virc ./bin/virc --target macos-arm64 --filter lru --opt-level -O0
```

Repeat at O1/O2/O3. Retained run logs, native oracle summaries and hashes are
under logs/. Build logs and compiled artifacts are under
`/private/tmp/vir-lru-namespace-recheck/`.
