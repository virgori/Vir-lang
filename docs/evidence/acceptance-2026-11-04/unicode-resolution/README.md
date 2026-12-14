# Canonical Unicode export and actual-byte fixture repair

Date: 2026-11-05, Asia/Ho_Chi_Minh. Native host: macOS ARM64.
Compiler: installed `bin/virc`, 2026.2.30; exact source/binary hashes are in
`logs/sources.sha256`. This repair does not change compiler sources or install
a new compiler. Windows/GPU implementation is separate work.

## Implementation

The independent `../unicode-codec-recheck/README.md` found U+16EA0 mismatch
between canonical UCD 17 native predicates and Node's Unicode 16 property
escapes. The generator now emits private immutable Letter, Nd, and White_Space
range classes from the same pinned input arrays as `str.ucd`. `toRegex` uses
those classes for property kinds 5..7, including scalar-only negations.
External property tables are no longer involved. Script block ranges and
byte-mode translation are unchanged by this repair.

The previous malformed probe's `\xHH` spellings were ASCII, not invalid UTF-8.
The durable replacement constructs bytes through native writes and
`stringFromBytes`, then verifies payload lengths and exact bytes before use.
It covers ten malformed sequences under both scalar polarities, two recovery
cases, and one valid CJK control. Scratch buffers and copied general-heap
strings are explicitly released after synchronous matching.

New fixtures have a scoped `tests/virgex_unicode/module.list`; the private
generated fragment has an exact stdlib registry mapping. Group 28 runs the
two native rows and the export oracle at every O0–O3 level. Runner freshness
checks include all Virgex fragments and the stdlib registry.

## Executed verification

- Exhaustive ECMAScript `u` export oracle: **6,672,384 comparisons per level**,
  **26,689,536 total**, all PASS at O0–O3. It independently reads vendored UCD
  input, including First/Last ranges, and checks all 1,112,064 valid scalars
  against positive and negative Letter/Nd/White_Space sets. Additional isolated
  surrogate boundary checks pass. Actual consumer: Node v22.14.0, Unicode 16.0.
- Durable native rows: **8 PASS / 0 FAIL / 0 BLOCKED** in aggregate, two rows
  at each O0–O3; every invocation exits 0. Includes native U+16EA0 checks.
- Retained five probes at O0–O3: **224/224 PASS** (48 parity comparisons,
  32 export cases, 16 ring reuse, 84 closure/capture checks, 44 atom checks).
- Formerly failing `unicodeVersionParity.vri`: **8/8 comparisons PASS**,
  two per level. Both executable and independent Node oracle exit 0.
- Seven native regression rows from `../unicode-codec-recheck/regressions.tsv`:
  **7 PASS / 0 FAIL / 0 BLOCKED**, O0, runner exit 0.
- Real project entry check from `/private/tmp`, using absolute compiler and
  fixture paths: exit 0; see `logs/alternate-cwd.log`.
- Standalone `stdlib/vir/virgex/virgex.vri --check`, Bash syntax checks for the
  changed runners, and Node syntax check for the oracle: exit 0. Scoped tracked
  diffs pass `git diff --check`.
- Native architecture checker: **5 gates, 0 errors**, exit 0. Maintained source
  sync, version metadata, and compiler version policy checks exit 0 at
  2026.2.30. These maintenance scripts have no verified native replacement.
- Paper registry check and VPS validation: exit 0, **550 production papers /
  3 examples**. The independent memory issue and revised lifecycle states are
  registered with reciprocal report links.
- Maintained offline Unicode generation: exit 0; new fragment is byte-identical
  on regeneration. Existing ucd/uca, input hashes and official-vector fixtures
  are byte-identical to the pre-repair snapshot. Retained SHA lists show this.

## Required gate failure retained

Complete group 28 is **17 PASS / 1 FAIL**, exit 1. All new Unicode rows, export
checks, existing integration fixtures, and parser checks pass. The remaining
filter regression executes existing memory contracts and fails `MEM-ESC-006`.
The anchor and alternation selection counts are correct (28 and 3); the group
repetition selection contains 43 rows, with **42 PASS / 1 FAIL**. The script
stops at that nonzero result; later filter checks are not claimed as executed.

Directly compiling the import-free `tests/memory_contract/arena_string_escape.vri`
at all four levels confirms output `0A` (only a newline) instead of
`vir-memory\n`, with build/runtime exits 0. This direct fixture does not use
Virgex or the generated Unicode classes. Exact native selection of the one row
also reports **0 PASS / 1 FAIL / 0 BLOCKED**, exit 1. `VIRC-ISS-0099` records
this independent compiler/lifetime finding and its unverified root cause.
No expected output or gate has been weakened to obtain a green result.

Accordingly `STLB-ISS-0056` is **RESOLVED, pending closure** and the revised
`STLB-RPT-0049` is **REVIEW / REQUIRES_FOLLOWUP**. Prior accepted claims and
counterexamples remain in their history. A fresh green required regression
gate is needed before report acceptance and closure.

The initial group 28 attempt was interrupted by editing its script during
execution; its log is preserved as `group28-interrupted.log` and is not used as
a successful group result. The final attempt uses a fixed snapshot of the
runner's script loaded into Bash, with the original repository script path as
`$0`, preserving its working directory and arguments.

The broader group 3 attempt passed its module-registry/dependency-closure and
architecture/hygiene gates, then entered backend convergence tests. It was
stopped by this agent (exit 143) to avoid continuing an unrelated backend and
compiler rebuild; no resolver implementation was changed for this repair.
`logs/group3.log` is partial evidence, not a full group 3 PASS. The focused
real-entry checks and independent architecture checker completed as listed
above. Compiler project ingestion and the remaining group 3 checks are not
claimed as verified by this run.

## Reproduction

```sh
./run_tests.sh 28
VPS_UNICODE_LOG_DIR=/private/tmp/vir-vps-export bash tests/virgex_unicode/testExport.sh
./bin/vir-test --manifest tests/virgex_unicode/manifest.tsv \
  --fixtures tests/virgex_unicode --virc ./bin/virc \
  --target macos-arm64 --opt-level -O0
./bin/vir-test --manifest docs/evidence/acceptance-2026-11-04/unicode-codec-recheck/regressions.tsv \
  --fixtures tests/strict_v2 --virc ./bin/virc --target macos-arm64 --opt-level -O0
```

The focused durable fixture command can be repeated with O1/O2/O3. To repeat
the retained sample matrix, compile each `unicodeRegexParity`,
`unicodeRegexExport`, `unicodeRingReuse`, `unicodeClosureEdges`, and
`unicodeAtomMatching` fixture under the parent evidence directory at each
level. Run the existing `unicode-epoch-export-recheck/checkRegexParity.cjs`
and `unicode-followup-recheck/checkRegexExport.cjs` oracles on the actual
export stdout. All build/run/oracle logs are retained in `logs/`.

## Limits

The exhaustive result proves the six exported category sets on the tested
ECMAScript engine. It does not exhaustively prove NFA search/capture, every
malformed-stream recovery path, or general regex dialect equivalence. Native
integration samples exclude embedded NUL; the pattern text helpers still
scan to NUL despite the length-bearing string ABI. PCRE, other native targets,
concurrent execution, and long-running allocation/performance profiling are
not verified here. The static class selector adds no mutable cache or dynamic
range construction, but parser, tagged capture and serializer allocations
remain. The standalone memory failure prevents a general memory-safety claim.
