---
id: "VIRC-RPT-0206"
type: "REPORT"
domain: "VIRC"
title: "Verification of VIRC-ISS-0198 (Fail-Closed Rejection of Invalid out Return Annotation on Function Headers)"
status: "ACCEPTED"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "@antigravity"
components:
  - "compiler/src/frontend/parser"
  - "stdlib/vir/collections"
related:
  issues:
    - "VIRC-ISS-0198"
  plans:
    - "VIRC-PLN-0175"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "parser"
  - "diagnostics"
  - "verification"
---

# VIRC-RPT-0206 — Verification of VIRC-ISS-0198 (Fail-Closed Rejection of Invalid out Return Annotation on Function Headers)

## 1. Executive Summary

Patched `compiler/src/frontend/parser/stmt_decl/func_def.vri` (`virc 2026.2.119`) to emit `[E1001]` instead of silently discarding `out TYPE` / `out(TYPE)` on function headers, and migrated the 5 legacy `out(Vec):` declarations in `stdlib/vir/collections/vec.vri` to `-> Vec:`.

## 2. Source Issues

- `VIRC-ISS-0198`

## 3. Source Plans

- `VIRC-PLN-0175`

## 4. Implementation Summary

- Replaced silent `skip_out_return_type(p2)` in `func_def.vri` with `parse_error_at(p2, "invalid 'out' return annotation on function header; use '-> Type'", peek(p2).line)` followed by recovery skip.
- Updated `vec_map`, `vec_zip`, `vec_enumerate`, `vec_flatten`, `vec_dedup` in `stdlib/vir/collections/vec.vri` from `out(Vec):` to `-> Vec:`.

## 5. Changes by Component

- `compiler/src/frontend/parser/stmt_decl/func_def.vri`
- `compiler/src/main/driver/config.vri`, `compiler/generated/virc.vri`
- `stdlib/vir/collections/vec.vri`

## 6. Deviations from Plan

None.

## 7. Verification

- **Negative reproducer (`/tmp/demo_0198_bad.vri`, `func getName() out string: out 123`):**
  Rejected with `[E1001] Parser: invalid 'out' return annotation on function header; use '-> Type', found keyword 'out'`.
- **3-stage bit-exact self-host bootstrap (`virc 2026.2.119`, `-O2 -j 8`):** `BIT_EXACT_119_OK` (6,356,892 bytes code).
- **`./bin/vir-test --virc ./bin/virc`:** `120 / 120 PASS` (`0` fail, `2` blocked contract).

## 8. Acceptance Criteria

- [x] Non-spec `out TYPE` / `out(TYPE)` on function headers fails closed with `[E1001]`.
- [x] 3-stage bit-exact self-host bootstrap and `vir-test` pass with 0 regressions.

## 9. Known Limitations

None.

## 10. Remaining Work

None.

## 11. Conclusion

`READY_FOR_CLOSE`

## 12. Related Papers

- Issue: `VIRC-ISS-0198`
- Plan: `VIRC-PLN-0175`

## 13. Revision History

- 2026-12-22: Created and accepted.
