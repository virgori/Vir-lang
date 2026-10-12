---
id: "VIRC-PLN-0051"
type: "PLAN"
domain: "VIRC"
title: "Commit reproducible VPS paper snapshot"
status: "COMPLETED"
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
  plans: []
  reports:
    - "VIRC-RPT-0068"
supersedes: null
superseded_by: null
tags:
  - "vps"
  - "registry"
  - "clean-checkout"
---

# VIRC-PLN-0051 — Commit reproducible VPS paper snapshot

## 1. Objective

Create one reviewable, paper-only Git snapshot in which every production entry
in `papers/REGISTRY.yaml` resolves to a tracked file, then verify that snapshot
from `git archive` without relying on the current working tree.

## 2. Source Issues

- VIRC-ISS-0067

## 3. Scope

### In Scope

- inventory all modified and untracked paths below `papers/`;
- preserve each paper's existing domain, ID, lifecycle metadata, reciprocal
  links, and revision history;
- synchronize `papers/REGISTRY.yaml` with the complete production paper set;
- commit only `papers/` in an atomic governance snapshot;
- validate the committed snapshot from a clean `git archive` extraction.

### Out of Scope

- compiler, standard-library, LSP, application, or test implementation changes;
- compiler version changes;
- rewriting the technical conclusions of unrelated papers;
- publishing or pushing the resulting local commits.

## 4. Current Architecture

`./paper validate` evaluates the working-tree registry and filesystem. Git
snapshot reproducibility is a separate invariant: untracked papers can satisfy
the working-tree validator while remaining absent from `git archive HEAD`.
Before this plan, the paper tree had 116 untracked and 57 modified paths across
the STLB, VIR, VIRC, and VLSP domains.

## 5. Proposed Architecture

Treat the complete validated `papers/` tree as one atomic governance snapshot.
The snapshot commit is intentionally paper-only. A second paper-only closure
commit may record the immutable snapshot commit identifier after clean-archive
verification; this avoids a self-referential commit hash in the report.

## 6. Design Decisions

### Decision 1 — Atomic paper-only snapshot

**Decision:** Commit the synchronized registry and all paper files together,
without staging any non-paper path.

**Rationale:** Registry/filesystem parity is atomic, while excluding code keeps
the governance repair separate from unrelated compiler implementation work.

**Alternatives considered:** Removing untracked papers from the registry would
discard allocated production identities. Splitting the registry across
intermediate commits would deliberately create non-reproducible snapshots.

**Trade-offs:** The commit contains multiple paper lifecycles, but their domain
ownership and individual history remain in each paper and are machine-checked.

## 7. Implementation Plan

### Phase 1 — Inventory and validation

- files/modules: `papers/**`, `papers/REGISTRY.yaml`;
- changes: inventory tracked state and validate schemas, paths, IDs, lifecycle
  metadata, reciprocal links, supersession, and registry parity;
- dependencies: `./paper` and Git;
- expected result: the working tree passes both VPS gates.

### Phase 2 — Atomic snapshot

- files/modules: paper tree only;
- changes: stage and commit every paper path while proving no non-paper path is
  staged;
- dependencies: Phase 1;
- expected result: all registry entries and their files exist in one commit.

### Phase 3 — Clean-snapshot verification and closure

- files/modules: temporary archive extraction and closure papers;
- changes: validate the committed archive, record its commit ID and counts,
  accept the report, and close the issue in a final paper-only commit;
- dependencies: Phase 2;
- expected result: clean archive validation passes without overlays.

## 8. Compatibility

- No source, ABI, parser, serialized-format, protocol, public API, or standard-
  library behavior changes.
- Existing paper IDs and paths remain stable.
- The registry format remains VPS 1.1 compatible.

## 9. Migration

No consumer migration is required. Previously untracked production papers
become part of the Git snapshot at their existing canonical paths.

## 10. Validation Plan

- `./paper registry --check` in the working tree;
- `./paper validate` in the working tree;
- staged-path audit proving every staged path is below `papers/`;
- `git archive <snapshot-commit>` into a new temporary directory;
- `./paper registry --check` and `./paper validate` inside that extraction;
- committed/untracked inventory for `papers/` after closure.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Non-paper work is accidentally committed | Low | High | Audit the staged path prefix before each commit |
| Registry and paper files are split across commits | Low | High | Stage the complete `papers/` tree atomically |
| Unrelated paper content is rewritten | Low | Medium | Preserve content; restrict edits to links and closure evidence for VIRC-ISS-0067 |
| Report cannot name its own commit | Certain | Low | Record the prior immutable snapshot commit, then use a paper-only closure commit |

## 12. Rollback Strategy

Revert the paper-only commits. No compiler binary, source, test, or runtime
artifact is modified by this plan.

## 13. Exit Criteria

- [x] every registered production paper is tracked in the snapshot commit;
- [x] working-tree registry and VPS validation pass;
- [x] clean-archive registry and VPS validation pass;
- [x] staged-path audits contain only `papers/`;
- [x] VIRC-RPT-0068 records the immutable snapshot commit and exact counts;
- [x] VIRC-ISS-0067 closes only after the report is accepted.

## 14. Related Papers

- VIRC-ISS-0067
- VIRC-RPT-0068

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-12 | Created and activated the atomic paper-only snapshot plan |
| 2026-10-12 | Linked VIRC-RPT-0068 |
| 2026-10-12 | Completed after clean-archive validation of snapshot commit 00259b90b53ec1276d95237d72969abcf2d5e97c |
