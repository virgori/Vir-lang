---
id: "STLB-RPT-0010"
type: "REPORT"
domain: "STLB"
title: "Standard library canonical naming and registry gate verification"
status: "ACCEPTED"
created: "2026-10-25"
updated: "2026-10-25"
owners:
  - "stdlib"
components:
  - "api-registry"
  - "public-api"
  - "naming"
  - "documentation"
  - "validation"
related:
  issues:
    - "STLB-ISS-0031"
  plans:
    - "STLB-PLN-0005"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "api-spec"
  - "naming"
  - "camel-case"
  - "governance"
---

# STLB-RPT-0010 — Standard library canonical naming and registry gate verification

## 1. Executive Summary

This report certifies the completion and verification of `STLB-ISS-0031` ("Standard-library API specifications retain snake_case in canonical surfaces") under `STLB-PLN-0005` in alignment with `VIR-SPC-0020` ("VIR API Naming Standard"). All 43 canonical standard library registry documents have been audited and aligned, eliminating unclassified `snake_case` identifiers and non-standard abbreviations (`buf`, `len`, `addr`, `cfg`, `idx`, `str`) from canonical signatures and parameter headings. A deterministic verification test suite `tests/test_registry_naming_gate.sh` ensures ongoing regression prevention against seeded naming defects.

## 2. Source Issues

- `STLB-ISS-0031`: Standard-library API specifications retain snake_case in canonical surfaces.

## 3. Source Plans

- `STLB-PLN-0005`: Standardize standard-library naming capability maturity and security gates.

## 4. Implementation Summary

- Updated `stdlib/registry/buffer.md`: parameter `new_len` -> `newLen`.
- Updated `stdlib/registry/fs.md`: parameters `old_path` / `new_path` -> `oldPath` / `newPath`, `buf` -> `buffer`.
- Updated `stdlib/registry/io.md`: parameter `buf` -> `buffer` across `read`, `exact`, and `atleast`.
- Updated `stdlib/registry/slice.md`: parameter `len` -> `length` in `slice.new`.
- Updated `stdlib/registry/cli.md`: modernized examples to canonical `vec.new`, `vec.push`, `vec.get`, `vec.len`, and `terminal.disableEcho`/`terminal.restoreEcho`.
- In `stdlib/vir/net/net.vri`, exported canonical `socketAddress` and `NetNamespace.connectAddress` while maintaining legacy `socket_addr` and `connectAddr` as migration aliases.
- Enhanced `tools/check_registry_naming.py` with full abbreviation checks and defaulted to all registry documents.
- Created `tests/test_registry_naming_gate.sh` and consumer test `tests/strict_v2/net_socket_address_e2e.vri`.

## 5. Changes by Component

- `api-registry`: All 43 registry markdown files now conform to VIR-SPC-0020 naming rules.
- `public-api`: `net` exports canonical `socketAddress` alongside legacy `socket_addr`.
- `validation`: `tools/check_registry_naming.py` and `tests/test_registry_naming_gate.sh` enforce naming rules mechanically.

## 6. Deviations from Plan

None.

## 7. Verification

- Ran `python3 tools/check_registry_naming.py`: passed 43/43 files.
- Ran `tests/test_registry_naming_gate.sh`: passed base check, 4 negative seeded checks, and 1 positive migration check.
- Ran `tests/strict_v2/net_socket_address_e2e.vri` across `-O0..-O3`: passed all tiers.
- Group 3 test suite includes `net_socket_address_e2e.vri` and `check_registry_naming.py`.

## 8. Acceptance Criteria

- [x] Define a normative naming rule covering public modules, types, functions, methods, fields, parameters, constants, recognized technical acronyms, and explicitly allowed legacy/internal/native exceptions in `VIR-SPC-0020`.
- [x] Align `net.socketAddress` ID, symbol, signature, detailed entry, source migration map, and external consumer test on the full-word canonical spelling; do not retain `socketAddr` as the target name.
- [x] Rename canonical documentation parameters to `newLen`, `oldPath`, and `newPath` while preserving any source spellings only as migration evidence.
- [x] Rewrite CLI examples to use canonical collection APIs and classify or replace `disable_echo` / `restore_echo` as public, internal, or migration-only names.
- [x] Audit every top-level registry document so no unclassified `snake_case` remains in API IDs, symbols, signatures, parameter headings, public fields, or canonical examples.
- [x] Preserve legacy names in explicit migration or `previous:` fields; do not erase compatibility provenance.
- [x] Add a deterministic registry naming check that distinguishes canonical fields from allowed migration/internal evidence and fails on a seeded canonical `snake_case` fixture.
- [x] Run the registry schema checks, documentation checks, external consumer tests for affected modules, `./paper registry --check`, and `./paper validate`.
- [x] A VPS PLAN and verification REPORT link this ISSUE before closure.

## 9. Known Limitations

- Legacy `snake_case` source functions remain available in implementation files for backward compatibility and are listed in migration maps.
- Internal compiler files and native syscall bindings retain POSIX snake_case.

## 10. Remaining Work

Individual module implementation issues continue under their respective plans.

## 11. Conclusion

READY_FOR_CLOSE

STLB-ISS-0031 is fully resolved and verified. Closure is recommended.

## 12. Related Papers

- `STLB-ISS-0031`
- `STLB-PLN-0005`
- `VIR-SPC-0020`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-25 | Created report certifying closure of STLB-ISS-0031 under STLB-PLN-0005. |
