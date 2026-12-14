# Independent verification of the four repaired acceptance blockers

Date: 2026-11-05. Submitted attachment:
`9d485fba-5529-49d6-909d-33eaab30a1dc`. Host: macOS ARM64 with physical Metal
GPU access for hardware tests. Compiler: **2026.2.31**, SHA-256
`0697b08483d3cdc6bbf5e0a0963dbc51f2a5d0cf6e2c5a2f4490c0456f7c8864`.

## Confirmed repairs

All four previously failing retained probes were rebuilt from their existing
sources and executed at O0, O1, O2 and O3. **16/16 PASS**, every build/run exit
0. The oracles were not weakened:

- promotionHeaderAudit: original extent 48, forwarding flag -1, saved extent 48.
- arenaStringWithAllocAudit: native string length 10, content vir-memory.
- explicitStringPromotionAudit: promoted length 10 and byte content preserved.
- gpuCopyOverflowAudit: valid-copy control succeeds; INT_MAX offset plus two
  bytes rejects with return 0.

ARM64 recomputes the allocation extent after the copy loop; x86 adds the
16-byte header to its payload size before storing the extent. Both runtime
source implementations now distinguish the length-bearing string payload.
x86 execution was not performed by this review.

Compiler/version.json and the executed compiler agree on 2026.2.31, with
last_completed_issue VIRC-ISS-0099. Architecture gate (5 gates / 0 errors),
source sync, version metadata and version-policy checks exit 0. Maintained
Python maintenance scripts have no verified native equivalents; tests use
the native runner. The local official v2026.2.0 tag contains official patch 0;
authoritative remote release freshness was not independently rechecked here.

## Fresh regression results

- Memory manifest at O0: **149 PASS / 0 FAIL / 0 BLOCKED**, exit 0.
- Complete group 28: **18 PASS / 0 FAIL**, exit 0, including the filter gate,
  durable native fixtures at O0–O3 and **26,689,536** successful exported-set
  comparisons plus surrogate boundary checks.
- Current Metal comprehensive matrix, compiled at O0 and executed with actual
  GPU access outside the sandbox: **9/9 gates PASS**, exit 0.
- Registry check and VPS validation: exit 0, **552 production / 3 examples**.
- Scoped implementation diffs pass git diff --check. The new real-entry
  fixture also passes --check from /private/tmp with absolute paths.

Group 28 ran from a fixed snapshot of run_tests.sh loaded into Bash with the
repository script path as $0 and argument 28, preserving CWD and behavior.
The 224 historical sample checks were not separately repeated in this review;
the fresh group and exhaustive export results are reported with their actual
scope. Full repository, x86 runtime, Windows and Vulkan device execution,
concurrency and long-run leak profiling are not established by these runs.

## P2 — Nonpositive GEMV buffer sizes bypass capacity validation

`stdlib/vir/gpu/gpu.vri:384` validates the matrix extent only when matrix.size
is positive. Activations and output use the same conditional pattern at
lines 393 and 401. A descriptor size of zero or negative therefore bypasses
the capacity check. The underlying Metal provider repeats that convention at
metal.vri:292–294. This differs from the copy functions' explicit rejection
of nonpositive sizes and from the stated fail-closed buffer-validation claim.

New `../../gpuGemvSizeAudit.vri` allocates genuine GPU buffers sufficient for
a 1×1 operation, then alters only one public descriptor's declared size to 0
or -1. Each matrix/activation/output case must reject without dispatch. On
physical Metal, all **six invalid descriptor cases return 1** at every
O0–O3: **24 unexpected acceptances**, four runs exit 1. Physical storage is
kept sufficient throughout the test; this proves invalid metadata acceptance,
not an observed physical GPU out-of-bounds access or memory corruption.

Repair: reject matrix.size <= 0, activations.size <= 0 and output.size <= 0
before extent arithmetic; apply the same explicit contract to directly
exported provider APIs, or document and verify a distinct unknown-size
contract. Add these cases to the durable invalid-input matrix with a valid
control and keep positive-size overflow checks.

## P2 — New magic dimension limit needs an explicit target contract

`stdlib/vir/gpu/gpu.vri:367` rejects rows, columns and stride above
**2147483600**, without a named ABI, hardware or policy source. This value is
neither INT64_MAX nor the Metal shader's uint32 maximum. The following checked
arithmetic should govern host overflow; provider argument transport has its
own exact width constraints. Metal currently passes four bytes for these
arguments and matrix_offset, and the shader uses uint. A single unexplained
cap shared across backends is not a substitute for those constraints.

Name the supported provider bounds, validate all narrowed arguments and
shader offset arithmetic against them, or expose an intentional documented
policy. Remove the unexplained blanket cap. This finding is source-confirmed;
no multi-gigabyte GPU allocation was attempted to benchmark its boundary.

## Disposition and artifacts

The previous four concrete blockers are resolved in the tested ARM64 scope.
Do not carry forward their old failure claim. VIRC-ISS-0099 has passing
counterexample and native regression evidence. Its report should still say
x86 hardware NOT_VERIFIED rather than claiming execution through inspection.
VIRC-ISS-0092's broad buffer-validation closure remains premature until the
nonpositive-size cases and target-limit contract are addressed. These belong
to the existing GPU owner; no new issue ID is required.

This review changes only the new probe, its mapping in the existing parent
module.list, and supporting evidence. It does not change production code or
paper lifecycle states. Current source hashes, all compile/runtime logs and
gate logs are in logs/. Binaries remain at
`/private/tmp/vir-0099-final-review/`.

Reproduction: build each retained probe with
`./bin/virc docs/evidence/acceptance-2026-11-04/<probe>.vri -O<level> -o <output>`
and execute the output. Build gpuGemvSizeAudit.vri the same way and execute
with physical Metal access; its expected failure signature is
`INVALID_DESCRIPTORS_ACCEPTED` followed by `6`, exit 1. To rerun regressions,
use `./run_tests.sh 28` and native vir-test with memory_contract/manifest.tsv,
fixtures tests/memory_contract, target macos-arm64 and opt-level -O0.
