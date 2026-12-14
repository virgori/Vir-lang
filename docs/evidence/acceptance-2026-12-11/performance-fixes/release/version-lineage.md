# Version lineage evidence for the clean candidate

The authoritative official baseline is `v2026.2.0` at
`5d26482681f774ed21022db1b8cd2c9297bdb1d2`. Its record has patch zero.
The remote tag listing and the local tag commit and metadata are preserved
in the parent evidence directory. The working compiler is `2026.2.58`
for VIRC-ISS-0133, as recorded in VIRC-RPT-0142 and the canonical metadata.
VIRC-ISS-0041 already owns `2026.2.6` in `compiler/VERSIONING.md`
and VIRC-RPT-0069.

The official version has the same year and release components as the working
version. An isolated candidate advanced by one patch using the ordinary bump
tool. Its embedded version, generated sync and metadata checks pass. The
initial audit identified these historical cases for reconciliation.

- VIRC-RPT-0104 and its native verification metadata attribute
  `2026.2.30` to VIRC-ISS-0036. The issue's revision history records a
  further bump to `2026.2.34`. VIRC-RPT-0131 and VIRC-RPT-0137 then report
  `2026.2.49` and `2026.2.53` for follow-up work on the same issue.
- VIRC-RPT-0130 covers VIRC-ISS-0125, VIRC-ISS-0126 and VIRC-ISS-0127
  together at `2026.2.48`. It does not identify an authoritative per-issue
  sequence of allocations.
- VIRC-RPT-0139 qualifies partial VIRC-ISS-0133 work at `2026.2.55`.
  VIRC-RPT-0142 records the subsequent explicit issue bump to
  `2026.2.58`. The report at `2026.2.55` does not establish its original
  slot owner. The Git history of `compiler/version.json` in the base checkout
  records internal history through `2026.2.9`.

This is evidence of the recorded history and its ambiguities. It preserves
both the existing `2026.2.58` allocation and the separately built candidate.

## Full slot audit from the official tag

The fresh authoritative remote listing contains two calendar release tags.
`v2026.2.0` is the newest. The recorded annotated tag and the dereferenced
commit match the local evidence. See `ledger-recheck-official-tags.log` and
`ledger-recheck-official-version.json`.

`post-release-ledger-audit.tsv` reconstructs the observed series from
`2026.2` through `2026.2.58`. Each row names its primary source. It records
52 single-issue builds, one shared historical build with a recorded owner,
four follow-up builds, and one intermediate verification build. There are
53 distinct historical internal allocation owners. Two additional issues
were verified in the shared historical build.

- `VIRC-ISS-0036` first qualified and closed with `2026.2.30`.
  The later `2026.2.34`, `2026.2.49` and `2026.2.53` builds cover
  subsequent work on the same issue.
- `VIRC-ISS-0065` is named in the official baseline and received its first
  internal patch at `2026.2.13`. `2026.2.57` is its later reaudit build.
- `VIRC-RPT-0130` and `VIRC-PLN-0110` verify `VIRC-ISS-0125`,
  `VIRC-ISS-0126` and `VIRC-ISS-0127` together on `2026.2.48`.
  The recovered Git object `20feb00343dca03db4d87a0ac1e80a7fcd19b5e5`
  identifies `VIRC-ISS-0125` as `last_completed_issue`. The other two
  issues share the report and have no independent allocation in this series.
- `VIRC-RPT-0139` evaluates `2026.2.55` with an explicit
  `REQUIRES_FOLLOWUP` verdict. `VIRC-ISS-0133` remained `IMPLEMENTING`.
  The separate `2026.2.56` assignment closes `VIRC-ISS-0121`.
  `VIRC-RPT-0142` provides the explicit 0133 completion bump at `2026.2.58`.
  The Git object scan and available evidence bundles produced no original
  metadata owner for `2026.2.55`.

`git-version-object-audit.tsv` contains exact schema-one compiler metadata
recovered from the repository object store. The copy in
`recovered-version-2026.2.48.json` hashes to the same blob. The object store
also corroborates the repeated metadata owner for `2026.2.34` and
`2026.2.49`. The historical reports remain the published provenance for
rows without a recovered object.

The isolated `2026.2.59` candidate passed the sequential rerun of the
registered hotspots gate, all seven IRC checks, and the original checksum
oracles at 300, 600 and 1,200 groups. The canonical compiler, stdlib, and
focused test files match the verified snapshot, with the expected version
declarations handled separately. This evidence is available before the
historical number handling is finalized.

## Approved reconciliation

The user confirmed preserving the old build numbers and installing
`2026.2.59` for VIRC-ISS-0138. The finalized ledger is
`compiler/version-ledger-2026.2.tsv`. It preserves .48 with 0125 as
the recorded owner and 0126 and 0127 as associated issues. It records .55
as an intermediate build with no completion allocation. The follow-up
builds do not allocate another patch to an existing issue. The final
ledger check passed with 60 version records and 54 unique internal
allocations. VIRC-RPT-0145 records the local promotion and closure.
