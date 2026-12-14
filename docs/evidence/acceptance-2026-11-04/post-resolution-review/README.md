# Independent review after RESOLUTION.md — 2026-11-04

Conclusion: the retained failures were repaired on the installed compiler, but
the claim that all memory and concurrency blockers are completely resolved is
not supported. This review changes only evidence and registered review fixtures.
It does not modify the compiler, runtime, SPECs, installed tools or ISSUE status.

## Compiler identity

- Host: macOS ARM64; `uname -m` reports `arm64`.
- Compiler: `./bin/virc`, CLI `2026.2.30`.
- SHA-256: `ccb3d28a310038d1202b31fde6f660092edcef9c0acd26943f2f9159c590fc72`.
- Installed compiler matches `/private/tmp/virc-new-stage2` byte hash.
- The older `/private/tmp/vir-review-20261104/virc-stage2` and `virc-stage3`
  still hash `7192a9fc45e02bc9a81ee94af49f738df79bfe61bd700575102b05122f291313`.
  They do not establish a fixed point for the newly installed compiler.
  This review did not perform a new compiler bootstrap.

## CONFIRMED: P1 — port capacity arithmetic can corrupt storage

Repro: `port_overflow.vri` imports the public `sync.port` namespace and calls
`port_new(2305843009213693951)`, sends one integer, then frees the port.
All four builds O0/O1/O2/O3 print:

```text
LARGE_CAPACITY_CONSTRUCTOR_RETURNED
true
```

All four terminate with exit **133**. The reproducer performs no native writes
or forged-pointer operations: it uses the public constructor, send and free APIs.

`stdlib/vir/sync/port.vri:44` adds one without checking overflow.
`stdlib/vir/embedded/ring_buffer.vri:14` multiplies capacity by eight without
checking overflow or allocation failure. For this input, `(capacity + 1) * 8`
wraps to zero in 64-bit arithmetic. The resulting buffer is then treated as a
queue with an enormous capacity. A successful first send is not proof of a
valid allocation. Other large inputs can wrap the addition itself.

Required follow-up: checked addition and multiplication before allocation,
consistent failure propagation, cleanup on partial allocation failure, and
boundary/OOM tests. Reject unrepresentable or unavailable storage cleanly;
do not introduce an unrelated arbitrary language limit.

## CONFIRMED: P2 — header plausibility is not allocation provenance

Repro: `arena_forged_header.vri` creates a real 64-byte allocation, writes
`[32, 1, 12345, 67890]` into its payload, then passes the interior pointer
`owner + 16` to registered `heap_realloc`.

At O0/O1/O2/O3 it prints:

```text
INTERIOR_POINTER_WITH_FORGED_HEADER_ACCEPTED
12345
```

The probe returns **1** to flag acceptance of the invalid interior pointer.
It does not reach the promised invalid-pointer rejection path (exit 134).
This is an adversarial invalid-pointer test, not an ordinary valid allocation
regression. It tests the explicit hardening AC in STLB-ISS-0042 §10.

`stdlib/vir/rt/alloc.vri:173` checks alignment and two readable words;
`heap_realloc` at line 958 then trusts that result as an arena allocation and
uses the apparent size for copying. No ownership-range or allocation-boundary
proof distinguishes this payload from a true header. The helper also reads
the candidate address before establishing that it belongs to a mapped arena.
The same implementation is copied into compiler runtime and bootstrap prelude.

Required follow-up: establish arena membership and a real allocation boundary
before interpreting metadata, validate the full copy extent, distinguish
forwarding metadata from size metadata, and retain invalid/interior-pointer
regressions. Keep STLB-ISS-0042 REOPENED until its ACs are evaluated honestly.

## NOT_VERIFIED: concurrent SPSC operation and MPSC migration equivalence

The revised docstring accurately states an SPSC restriction. It does not
implement MPSC synchronization. `VIR-SPC-0017` §23 defines MPSC task semantics;
`VIR-SPC-0026` §7.2 describes equivalent semantics when migrating to `sync.port`.
An SPSC implementation can be a separate supported profile, but the difference
must be documented and tracked rather than certified as an equivalent migration.

The ring still uses ordinary native head/tail reads and writes. Its `dmb()`
calls are after payload access; the consumer has no acquire operation between
observing publication and reading the payload. Source/backend inspection shows
ordinary ARM64 LDR/STR for native reads/writes and DMB ISH for `dmb`, not an
implicit acquire on every read. This needs an explicit ordering argument and
two-thread tests before certifying even the SPSC cross-thread claim. No actual
multi-thread stress was run in this review; no observed stress failure is claimed.
Close/free must also have a defined relationship to active producers/consumers.

## Independently verified positive results

- Seven retained fixtures at each O0/O1/O2/O3: **28/28 exit 0**:
  `large_arena_realloc`, `arena_below_limit`, `large_arena_free`, `port_capacity`,
  `port_import`, `allocator_realloc_growth_e2e`, and `deep/documented_sort`.
- Public-namespace port tests: usable capacity one, rejection of a second message,
  receive and count, close then send, and 100 send/receive wraparounds:
  **12/12 exit 0** across O0–O3 (`port_lifecycle`, `port_close`, `port_reuse`).
- Eleven deep audit probes rebuilt with the installed compiler at O0:
  **11/11 exit 0** (`tensor_negative`, `pg_truncated`, `sqlite_busy_close`,
  `lru_edges`, `log_json`, `metrics_negative`, `ffi_float`, `multipart_collision`,
  `socket_read_error`, `session_capacity`, `test_client_large`). This verifies
  those retained failures, not every acceptance criterion of their ISSUEs.
- Native heap manifest subset at O0: **PASS 8, FAIL 0, BLOCKED 0**. This includes
  ordinary reuse, RSS reuse, complexity, size validation, double free, realloc,
  direct-map deletion and segment-registry growth. These existing tests do not
  cover the forged arena-header case.
- Source sync, compiler metadata check, compiler version policy: **exit 0**.
  These checks establish synchronization; they do not independently audit the
  completed-ISSUE version ledger.
- `./bin/vir-pass-check`: **5/5 gates, 0 errors**, exit 0.
- `./paper registry --check` and `./paper validate`: **exit 0**;
  **547 production papers and 3 examples** validate structurally.

## Reproduction commands

Run from `/Users/gengyang/Vir-3.0`:

```sh
./bin/virc docs/evidence/acceptance-2026-11-04/post-resolution-review/port_overflow.vri -O0 -o /private/tmp/port-overflow-review
/private/tmp/port-overflow-review
./bin/virc docs/evidence/acceptance-2026-11-04/post-resolution-review/arena_forged_header.vri -O0 -o /private/tmp/arena-header-review
/private/tmp/arena-header-review
./bin/vir-test --manifest tests/memory_contract/manifest.tsv --fixtures tests/memory_contract --virc ./bin/virc --target macos-arm64 --filter '| MEM $- HEAP $- @0!3 |' --opt-level -O0
```

Repeat the two repro builds with `-O1`, `-O2` and `-O3`. Run output and source
hashes are retained in `logs/`; compiled executables and build logs are under
`/private/tmp/vir-final-review-20261104/`. The full repository suite, all-target
coverage and a fresh self-hosting fixed point were not run here.
