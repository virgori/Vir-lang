---
id: "VIRC-RPT-0154"
type: "REPORT"
domain: "VIRC"
title: "Verification of fast-path direct and binary-search probing in mir_find_block_index"
status: "ACCEPTED"
created: "2026-12-14"
updated: "2026-12-14"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
related:
  issues:
    - "VIRC-ISS-0149"
  plans:
    - "VIRC-PLN-0127"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "mir"
---

# VIRC-RPT-0154 — Verification of fast-path direct and binary-search probing in mir_find_block_index

## 1. Executive Summary

Adding a stateless O(1) direct-slot probe plus O(log B) binary-search probe (with exact linear fallback) in `mir_find_block_index` reduced self-compile time from `59.39 s` (`user 57.56 s`) on `2026.2.67` to `57.72 s` (`user 55.19 s`) on `2026.2.68` while producing bit-identical machine code (`Stage 1 == Stage 2` SHA-256 `f64ed16d52a525b5ec822074c237231bec3f7da44ea7d1280aff28a7f4704f5d`). Promoted `virc 2026.2.68`, rebuilt `vir-lsp` and `viron`, and verified all targeted suites pass.

## 2. Source Issues

- `VIRC-ISS-0149`

## 3. Source Plans

- `VIRC-PLN-0127`

## 4. Implementation Summary

Updated `mir_find_block_index` in `compiler/src/ir/mir/opt/context.vri` and bumped internal compiler version to `2026.2.68`.

## 5. Changes by Component

- `compiler/src/ir/mir/opt/context.vri`: added O(1) `blocks[block_id]` probe and O(log B) binary-search probe before the linear scan fallback.

## 6. Deviations from Plan

Added the O(log B) binary-search probe between the direct-slot probe and linear fallback so compacted block lists after DCE/unreachable-block removal also avoid O(B) scans.

## 7. Verification

| Check | Result |
|---|---|
| `sync_virc.py --check`, `vir-pass-check` | **PASS** (0 errors across 5 gates) |
| Stage 1 (`2026.2.67`) vs Stage 2 (`2026.2.68`) raw SHA-256 | **IDENTICAL** `f64ed16d52a525b5ec822074c237231bec3f7da44ea7d1280aff28a7f4704f5d` |
| Self-compile `-O2`, `2026.2.67` | real `59.39 s`, user `57.56 s` |
| Self-compile `-O2`, `2026.2.68` | real `57.72 s`, user `55.19 s` |
| Rebuilt `./bin/vir-lsp` (`1.3.2`) | SHA-256 `6c6945f726541565b8645d76776e87d434cbc3c6c839f467ffe181ea3183ed15` |
| Rebuilt `./bin/viron` | SHA-256 `1ba185618b03604473c1436184d1777274707b12cda69d96e005e1dba3170aad` |
| `./run_tests.sh 30` / `10` / `9` | **54/54**, **63/63**, **91/91 PASS** |
| `./bin/module-resolver-test` | **20/20 PASS** |
| `./run_tests.sh lsp-completion` | **PASS** (handshake 4 + completion 7 checks) |

## 8. Acceptance Criteria

- [x] `mir_find_block_index` avoids linear scans for direct and ascending-ID block lists.
- [x] Bit-exact Stage 1 == Stage 2 output verified.
- [x] Targeted suites pass on promoted `virc 2026.2.68`.

## 9. Known Limitations

- Remaining backend time is distributed across general vector accesses (`vec_get_rt`/`vec_len_rt`), bitset dataflow liveness (`lirExtendCfgIntervals`), and unprofiled machine-code emission/linking; further gains require algorithmic redesign rather than lookup-index fixes.

## 10. Remaining Work

None for `VIRC-ISS-0149`.

## 11. Conclusion

`READY_FOR_CLOSE`.

## 12. Related Papers

- `VIRC-ISS-0149`
- `VIRC-PLN-0127`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-14 | Initial report accepted (`READY_FOR_CLOSE`). |
