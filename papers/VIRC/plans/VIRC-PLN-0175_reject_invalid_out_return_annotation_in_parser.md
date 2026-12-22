---
id: "VIRC-PLN-0175"
type: "PLAN"
domain: "VIRC"
title: "Reject Invalid out Return Type Annotation on Function Headers in Parser"
status: "COMPLETED"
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
  plans: []
  reports:
    - "VIRC-RPT-0206"
supersedes: null
superseded_by: null
tags:
  - "parser"
  - "diagnostics"
  - "fail-closed"
---

# VIRC-PLN-0175 — Reject Invalid out Return Type Annotation on Function Headers in Parser

## 1. Objective

Replace silent `skip_out_return_type(p2)` in `func_def.vri:253` with an explicit parser error `[E1001]` directing users to `-> Type`, and migrate the 5 legacy `out(Vec):` headers in `stdlib/vir/collections/vec.vri`.

## 2. Source Issues

- `VIRC-ISS-0198`

## 3. Scope

- `compiler/src/frontend/parser/stmt_decl/func_def.vri`
- `stdlib/vir/collections/vec.vri`
- `compiler/src/main/driver/config.vri` (`2026.2.119`)

## 4. Current Architecture

`func_def.vri:253` silently calls `skip_out_return_type(p2)`, allowing invalid `func getName() out string:` to compile with 0 errors and skip return typechecking.

## 5. Proposed Architecture

Emit `parse_error_at(p2, "invalid 'out' return annotation on function header; use '-> Type'", peek(p2).line)` whenever `TokType.Out` appears on a function header before `:`, then skip tokens for clean error recovery.

## 6. Design Decisions

Retaining `skip_out_return_type(p2)` strictly as error recovery after emitting `parse_error_at` prevents cascading parse errors while guaranteeing compilation fails closed.

## 7. Implementation Plan

1. Update `func_def.vri` to emit `parse_error_at` on `TokType.Out` at function header.
2. Migrate 5 legacy `out(Vec):` declarations in `stdlib/vir/collections/vec.vri` to `-> Vec:`.
3. Bump `virc` to `2026.2.119`, run 3-stage bit-exact bootstrap, verify rejection of `func getName() out string:`, and run `vir-test`.

## 8. Compatibility

Rejects non-spec `out TYPE` / `out(TYPE)` on function headers; canonical `-> Type` and block `out` parameter groups (`func f:\n out x: int`) remain unaffected.

## 9. Migration

5 legacy `out(Vec):` headers in `stdlib/vir/collections/vec.vri` migrated to `-> Vec:`.

## 10. Validation Plan

- Verify `/tmp/demo_0198_bad.vri` fails with `[E1001]`.
- 3-stage bit-exact bootstrap (`virc 2026.2.119`).
- Full `./bin/vir-test` (`120/120 PASS`).

## 11. Risks

None; audited entire repo for legacy `out(` headers.

## 12. Rollback Strategy

Revert the single `VIRC-ISS-0198` commit.

## 13. Exit Criteria

`demo_0198_bad.vri` rejected with `[E1001]`, 3-stage bootstrap bit-exact, `vir-test` 120/120 PASS.

## 14. Related Papers

- Issue: `VIRC-ISS-0198`
- Report: `VIRC-RPT-0206`

## 15. Revision History

- 2026-12-22: Created and completed.
