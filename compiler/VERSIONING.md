# Vir compiler versioning

`compiler/version.json` is the canonical compiler-version record. The public
version follows the release year rather than semantic-version compatibility:

- `YYYY.R` is an official release. For example, `2026.1` is the first official
  release in 2026.
- `YYYY.R.P` is an internal patch build based on that official release. `P`
  starts at `1`; `.0` is never displayed.
- GitHub tags and release archives use the SemVer-compatible form
  `vYYYY.R.0` for an official release. Thus tag `v2026.1.0` contains compiler
  identity `2026.1`; the CLI never prints the tag's `v` prefix or official
  `.0` suffix.
- The compiler's numeric compatibility tuple is `(year, release,
  internal_patch)`, even when the public official version omits `.0`.

Every completed `VIR-ISS` or `VIRC-ISS` that changes compiler behavior, code,
generated compiler source, or shipped compiler assets must bump the compiler
version exactly once before the issue is reported complete:

```sh
python3 tools/bump_virc_version.py \
  --bump-internal VIRC-ISS-0000 \
  --official-baseline 2026.2
```

The command is idempotent when the issue already owns the current version.
Check the release ledger for earlier allocations before invoking it. The
command updates the canonical record, the compiler source metadata, and
the generated compiler bundle. The issue's verification evidence must
include the new version, generated-source sync, and a rebuilt
`bin/virc --version` result.

## Official baseline gate

Before `--bump-internal`, establish the newest official release from the
authoritative repository tag and its `compiler/version.json`. Do not assume the
current checkout or its local tag set is current. If the authoritative official
`(year, release)` tuple is newer than the working record, an internal bump from
the stale record is invalid.

Reconcile to the official baseline first, where `internal_patch` is `0`, then
replay one internal patch for each compiler-changing `VIR-ISS` or `VIRC-ISS`
completed after that release, in chronological order. The first such issue is
`YYYY.R.1`. Do not carry the prior release's patch ordinal forward. Test-only,
paper-only, application-only, and verification-only issues do not consume a
compiler patch version. Record the official tag/commit and the exact
post-release issue ledger in the correction or release evidence; do not infer
or guess the patch count. `--official-baseline` is mandatory and must equal the
verified official base; the bump tool rejects a missing or mismatched value.

An explicitly approved official release increments `R`, resets `P` to `0`, and
uses the two-component public form:

```sh
python3 tools/bump_virc_version.py --set-official 2026.3 --issue VIR-ISS-0000
```

### 2026.2 lineage correction

The authoritative `v2026.2.0` release at commit
`5d26482681f774ed21022db1b8cd2c9297bdb1d2` resets the public compiler version
to `2026.2` with internal patch `0`. The
[complete 2026.2 ledger](version-ledger-2026.2.tsv) records every observed
version from that tag through `2026.2.64`. The first nine internal allocations
were as follows.

| Version | ISSUE | Change class |
|---|---|---|
| `2026.2.1` | `VIRC-ISS-0049` | compiler/runtime behavior |
| `2026.2.2` | `VIRC-ISS-0069` | compiler name resolution and lowering |
| `2026.2.3` | `VIRC-ISS-0040` | compiler/runtime allocation path |
| `2026.2.4` | `VIRC-ISS-0017` | compiler SIMD lowering |
| `2026.2.5` | `VIRC-ISS-0003` | compiler Q8 dispatch and external-view semantics |
| `2026.2.6` | `VIRC-ISS-0041` | compiler scalar CPU code generation and throughput |
| `2026.2.7` | `VIRC-ISS-0052` | bounded-stack additive self-recursion reduction |
| `2026.2.8` | `VIRC-ISS-0027` | phase-2 affine loop tiling and measured Darwin ARM64 rollout |
| `2026.2.9` | `VIRC-ISS-0073` | native backend optimization ownership, MCModule, and machine code emission convergence |

`VIRC-ISS-0020` and `VIRC-ISS-0067` are excluded because their completed work
changes tests/governance only, not the compiler or shipped compiler assets.
`VIRC-ISS-0027` consumes `2026.2.8` after its correctness, fixed-point, and
performance rollout gates pass. Default phase-2 tiling remains limited to the
measured Darwin ARM64 target; other targets require explicit enablement.

Historical build numbers stay reserved at their original values. The
ledger's `allocation_issue` identifies the single issue that owns an
internal patch. `metadata_owner` records what a recovered version record
actually says, including earlier repeated owners. The `followup-build` and
`verification-build` rows preserve those build numbers and have no new
allocation. The `batch-build` row for `2026.2.48` records the recovered
owner VIRC-ISS-0125 alongside the two issues qualified in that same build.
`2026.2.59` is the first allocation for VIRC-ISS-0138. VIRC-RPT-0145
records the audit, user-approved treatment of the historical builds and
release verification.

Do not bump historical papers, external protocol versions, stdlib ABI versions,
or editor-extension versions merely because the compiler version changes.

Before completion, run:

```sh
python3 tools/bump_virc_version.py --check
python3 tools/sync_virc.py --check
python3 tests/test_virc_version_policy.py
```

`2026.2.60` is the first allocation for VIRC-ISS-0139. VIRC-RPT-0146
records the indexed spill queue and its release verification.

`2026.2.61` is the first allocation for VIRC-ISS-0140. VIRC-RPT-0147
records the scope index, BindingId lookup and release verification.

`2026.2.62` is the first allocation for VIRC-ISS-0141. VIRC-RPT-0148
records the on-demand Pass 7 declaration collection and its release checks.

`2026.2.63` is the first allocation for VIRC-ISS-0142. VIRC-RPT-0149
records the RPO dominator solver, ordered CFG parity and release verification.

`2026.2.64` is the first allocation for VIRC-ISS-0143. VIRC-RPT-0150
records per-function Pass 8 scope identity indexing and release verification.
