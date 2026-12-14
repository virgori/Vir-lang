---
id: "VLSP-RPT-0003"
type: "REPORT"
domain: "VLSP"
title: "Canonical Saga transfer keyword completion and vir-lsp 1.3.2 verification report"
status: "ACCEPTED"
created: "2026-11-28"
updated: "2026-11-28"
owners:
  - "lsp"
components:
  - "completion"
  - "protocol"
  - "versioning"
related:
  issues:
    - "VLSP-ISS-0003"
  plans:
    - "VIR-PLN-0016"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "saga"
  - "completion"
  - "vir-lsp"
  - "semver"
---

# VLSP-RPT-0003 — Canonical Saga transfer keyword completion and vir-lsp 1.3.2 verification report

## 1. Executive Summary

Verified that native `vir-lsp 1.3.2` (`bin/vir-lsp`, SHA-256 `ba160240a123c8a042d2482f76a3c638faef4b025e01440e7ca37b08b4023eb8`) returns both canonical Saga transfer keywords (`retry` and `rethrow`, LSP CompletionItemKind `14`) in `textDocument/completion` while preserving local symbol completion, agrees across CLI `--version`, `initialize` `serverInfo.version`, and `tools/vir-lsp/version.json`, and passes the registered `./run_tests.sh lsp-completion` regression suite (`handshake` 4/4 PASS, `completion_contract` 6/6 PASS). Also hardened `tests/test_lsp_saga_completion.sh` with a `grep -F` fallback when `rg` is absent on the host.

## 2. Source Issues

- `VLSP-ISS-0003` — Canonical Saga transfers are missing from native keyword completion.
- `VIR-ISS-0003` — Canonical Saga implementation and migration (tooling parity dependency).

## 3. Source Plans

- `VIR-PLN-0016` — Complete canonical identities and implementation closure for seven language issues.

## 4. Implementation Summary

- Confirmed `tools/vir-lsp/src/main.vri` emits `"retry"` and `"rethrow"` with `kind: 14` in the keyword completion list while retaining lexical symbol completion.
- Confirmed `tools/vir-lsp/version.json` and all synchronized version literals were bumped once to `1.3.2` (`python3 tools/bump_vir_lsp_version.py --check` PASS).
- Fixed `tests/test_lsp_saga_completion.sh:19` to fall back from `rg -F` to `grep -F` when `rg` is not installed on macOS hosts so the registered negative mutation check executes reliably.
- Rebuilt production native `./bin/vir-lsp` via `python3 tools/build_vir_lsp.py` using synchronized `compiler/generated/virc.vri` and `./bin/virc 2026.2.38`, recording build provenance in `bin/vir-lsp.build.json`.

## 5. Changes by Component

### `tools/vir-lsp/` & `bin/vir-lsp`
- change: Rebuilt `./bin/vir-lsp` (`1.3.2`, SHA-256 `ba160240a123c8a042d2482f76a3c638faef4b025e01440e7ca37b08b4023eb8`) from synchronized canonical sources (`tools/vir-lsp/src/main.vri`, `compiler/src/ide/ide_session.vri`, `compiler/generated/virc.vri`).
- reason: Satisfy `VLSP-ISS-0003` AC3 requiring the shipped native binary CLI and LSP `initialize` handshake to agree on `1.3.2` after the single SemVer patch bump.
- impact: Shipped `bin/vir-lsp` now exposes canonical Saga keywords (`retry`, `rethrow`) and reports `1.3.2`.

### `tests/test_lsp_saga_completion.sh`
- change: Added `command -v rg` check with `grep -F` fallback when mutating out `retry`/`rethrow` in the negative contract test.
- reason: Hosts without `rg` previously failed the negative check before invoking `vir-lsp-test`.
- impact: `./run_tests.sh lsp-completion` runs portably on macOS and Linux hosts.

## 6. Deviations from Plan

No material deviations. No additional version bump was performed beyond the existing `1.3.2` bump allocated to `VLSP-ISS-0003`.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| `python3 tools/bump_vir_lsp_version.py --check` | PASS | `vir-lsp version metadata is synchronized.` (`1.3.2`) |
| `python3 tools/build_vir_lsp.py` | PASS | Built `/Users/gengyang/Vir-3.0/bin/vir-lsp` (`sha256: ba160240a123c8a042d2482f76a3c638faef4b025e01440e7ca37b08b4023eb8`) with `0 errors` |
| `./bin/vir-lsp --version` | PASS | `vir-lsp 1.3.2 (Language Server Protocol daemon - standalone pure vir)` |
| `./run_tests.sh lsp-completion` | PASS | `handshake` 4/4 PASS (`canonical serverInfo version`); `completion_contract` 6/6 PASS (`canonical retry keyword`, `canonical rethrow keyword`, `local variable completion`, negative omission detection verified) |
| `./bin/vir-lsp-test` | PASS | Full native LSP suite: `ALL LSP SUITES PASSED (121 checks)` against rebuilt `./bin/vir-lsp` (`1.3.2`) |

### Regression & Conformance

- `test_lsp_saga_completion.sh` verifies both positive completion on `./bin/vir-lsp` and negative detection when `retry`/`rethrow` are stripped from the source keyword table.
- Compiler version remains independently governed (`virc 2026.2.38`), respecting `tools/vir-lsp/VERSIONING.md`.

## 8. Acceptance Criteria

- [x] Native completion returns both `retry` and `rethrow` with keyword kind (`14`) and preserves local symbols.
- [x] Registered `completion_contract` mode (`./run_tests.sh lsp-completion`) detects omission and passes after fix.
- [x] Rebuilt server CLI (`./bin/vir-lsp --version` -> `1.3.2`) and `initialize` (`handshake` 4/4 PASS) agree after one independent version bump (`1.3.1` -> `1.3.2`).

## 9. Known Limitations

- Compiler-side Saga lowering and full `VIR-ISS-0003` language closure remain tracked separately under `VIR-ISS-0003` and `VIR-PLN-0016`.

## 10. Remaining Work

None within `VLSP-ISS-0003` scope.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VLSP-ISS-0003`
- `VIR-ISS-0003`
- `VIR-PLN-0016`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-28 | Created and accepted verification report after rebuilding `./bin/vir-lsp` `1.3.2` and verifying `./run_tests.sh lsp-completion` and version synchronization; concluded `READY_FOR_CLOSE`. |
