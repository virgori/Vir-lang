---
id: "VIRC-RPT-0068"
type: "REPORT"
domain: "VIRC"
title: "Reproducible VPS committed snapshot verification"
status: "ACCEPTED"
created: "2026-10-12"
updated: "2026-10-12"
owners:
  - "compiler"
components:
  - "paper-tooling"
  - "repository-governance"
related:
  issues:
    - "VIRC-ISS-0067"
  plans:
    - "VIRC-PLN-0051"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "vps"
  - "registry"
  - "clean-checkout"
---

# VIRC-RPT-0068 — Reproducible VPS committed snapshot verification

## 1. Executive Summary

VIRC-ISS-0067 is resolved. Commit
`00259b90b53ec1276d95237d72969abcf2d5e97c` records the complete paper-only
snapshot: 308 production papers and 3 examples. Both VPS gates pass from a
fresh `git archive` extraction with no working-tree overlay.

## 2. Source Issues

- VIRC-ISS-0067

## 3. Source Plans

- VIRC-PLN-0051

## 4. Implementation Summary

- Inventoried every modified and untracked path below `papers/`.
- Preserved existing paper identities, domain ownership, links, and revision
  history while synchronizing the registry.
- Created an atomic paper-only snapshot containing 175 paths: 118 newly
  tracked and 57 updated.
- Audited the staged path list before commit; every path was below `papers/`.
- Validated the immutable snapshot commit from a fresh archive extraction; no
  compiler, test, binary, or application path was included.

## 5. Changes by Component

### `papers/**`

- change: include the complete validated production paper set in Git;
- reason: working-tree validation cannot prove clean-snapshot reproducibility;
- impact: `git archive` can reproduce the VPS registry and link graph.

### `papers/REGISTRY.yaml`

- change: deterministically synchronize every production paper entry;
- reason: registry/filesystem parity is the canonical VPS gate;
- impact: registry checks no longer depend on untracked overlays.

## 6. Deviations from Plan

No material deviations from the approved plan.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| Working-tree registry check | PASS | `./paper registry --check`: synchronized |
| Working-tree VPS validation | PASS | `./paper validate`: 308 production papers, 3 examples |
| Staged-path scope audit | PASS | 175 paths; 118 added, 57 modified; all below `papers/` |
| Clean archive registry check | PASS | commit `00259b90b53ec1276d95237d72969abcf2d5e97c`; synchronized |
| Clean archive VPS validation | PASS | same commit; 308 production papers, 3 examples |

### Regression

No compiler or runtime regression suite is required because this change only
tracks and validates governance documents.

### Conformance

VPS 1.1 sections 11, 14, and 15 govern reciprocal links, registry parity, and
closure evidence. The canonical `./paper` validator is the conformance gate.

## 8. Acceptance Criteria

- [x] Every production paper referenced by the committed registry is tracked
  in the same commit.
- [x] A clean archive of that commit passes both paper gates without overlays.
- [x] Domain ownership, reciprocal links, and revision history validate.
- [x] The immutable snapshot commit identifier and exact counts are recorded.

## 9. Known Limitations

The closure commit cannot embed its own hash. This report therefore records the
preceding immutable snapshot commit containing the complete registered paper
set. The closure commit changes only already-tracked VPS lifecycle metadata and
the deterministic registry statuses.

## 10. Remaining Work

None for VIRC-ISS-0067.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- VIRC-ISS-0067
- VIRC-PLN-0051

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-12 | Created the verification report before immutable snapshot validation |
| 2026-10-12 | Accepted after clean-archive verification of commit 00259b90b53ec1276d95237d72969abcf2d5e97c |
