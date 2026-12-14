---
id: "STLB-ISS-0049"
type: "ISSUE"
domain: "STLB"
title: "Canonical SQL statement processing must separate parsing building and parameterization from database execution"
status: "CLOSED"
severity: "S4"
priority: "P1"
created: "2026-10-27"
updated: "2026-10-27"
owners:
  - "stdlib"
components:
  - "sql"
  - "parser"
  - "query-builder"
  - "parameters"
  - "database-boundary"
related:
  issues:
    - "STLB-ISS-0050"
    - "STLB-ISS-0051"
  plans:
    - "STLB-PLN-0013"
  reports:
    - "STLB-RPT-0013"
supersedes: null
superseded_by: null
tags:
  - "web-framework"
  - "user-request"
---

# STLB-ISS-0049 — Canonical SQL statement processing must separate parsing building and parameterization from database execution

## 1. Summary

Resolution (2026-10-27): canonical sql processing, parameterized builders and
typed dialect compilation are implemented and verified under accepted
STLB-RPT-0013. The opening observations below describe the pre-implementation
checkout. Draft API maturity and the documented grammar/dialect profile remain
explicit limitations; no database engine or production driver is certified here.

The user requests SQL statement processing. Provide a reusable pure-Vir SQL tokenizer/parser, statement representation and safe builder/serializer, separate from a database driver or query executor.

## 2. Context

Requested on 2026-10-27 following the web-framework library survey. Inspected
working checkout baseline: `1e3ffa9253050f5cee993573e78e7bd774c392d2`. Both checkouts have existing local
changes; the baseline hash is provenance, not a claim that inspected files
are identical to that commit. External InterVir checkout: `/Users/gengyang/Desktop/Repo/intervir`,
HEAD `ee2ef624b096a73a93ebcc53229396d27488025d`. This paper records requested work; no library
implementation or runtime certification is delivered by opening it.

## 3. Expected Behavior

SQL text can be parsed into a documented supported syntax tree, constructed programmatically and serialized with typed bound values and a selected dialect. Execution remains an explicit driver/engine responsibility.

## 4. Actual Behavior

The registered sql module is currently a SQLite access wrapper with native_sqlite3_* externs, Connection and Statement. A separate db.query module already builds SELECT/INSERT/UPDATE/DELETE SQL using string parameters and $n placeholders. Neither source establishes a standalone parser/AST and dialect-aware typed-parameter contract. Existing query-builder work must be reviewed and reused or migrated rather than ignored.

## 5. Reproduction

Source inspection from the Vir repository root; external paths refer to the
checkout named above. These commands establish source observations, not a
runtime failure reproduction:

```sh
rg -n '^sql =|^db.query =|^db.sqlite =' stdlib/stdlib.vri
rg -n '^extern|^entity Connection' stdlib/vir/sql/sql.vri
rg -n 'entity QueryBuilder|func qb_|w.column|w.op' stdlib/vir/db/query.vri
```

## 6. Evidence

- CONFIRMED: stdlib/stdlib.vri registers sql, db.query and db.sqlite separately.
- CONFIRMED: sql/sql.vri:72-91 declares SQLite native calls; it is not a standalone SQL parser.
- CONFIRMED: db/query.vri defines QueryBuilder with Vec-of-string parameters, qb_to_sql and qb_params; _qb_where_sql concatenates column/operator strings.
- NOT_VERIFIED: current query-builder runtime behavior or a parser outside the inspected modules.

## 7. Scope

Pure SQL statement processing and compatibility cleanup. SQLite execution belongs to the separate pure-engine issue; InterVir consumes the resulting SQL/parameters.

Public names and signatures not already exported are proposals pending the
implementation design. No language SPEC change is authorized by this issue.

## 8. Impact

Consumers of sql currently encounter SQLite execution dependencies when requesting SQL text processing. Separate, partially overlapping builders make dialect, parameter typing and syntax ownership unclear.

## 9. Preliminary Analysis

- CONFIRMED: the source observations and user request described above.
- HYPOTHESIS: A shared AST and serializer may underpin both the query builder and a SQLite frontend, but dialect differences and parser scope need an explicit design.
- NOT_VERIFIED: complete implementation feasibility, cross-target runtime
  behavior, performance and production security; no subsystem tests were run
  while opening this issue.

## 10. Acceptance Criteria

- [x] Publish a canonical SQL-processing API and explicit grammar/dialect profile, with a migration map for current sql and db.query consumers.
- [x] Provide lexer/parser/AST with source spans and stable errors; handle quoted text/identifiers, comments, placeholders, nesting and statement boundaries.
- [x] Support a documented useful statement subset including SELECT/INSERT/UPDATE/DELETE and CREATE TABLE; reject unsupported syntax rather than guessing.
- [x] Provide construction and serialization with explicit dialect selection and parameter output; preserve typed null/integer/real/text/blob values.
- [x] Keep identifiers/operators separate from values; validate or quote identifiers and make raw SQL an explicit escape hatch. Do not split statements using semicolons inside quoted text.
- [x] Test parse/serialize structural round trips, placeholder order, precedence, Unicode, NUL policy, injection strings, malformed input and growth beyond default capacities.
- [x] Run without opening a database or linking SQLite; keep ORM, query planning/execution and storage outside the processing library.
- [x] Link a PLAN and an accepted verification REPORT evaluating every
  criterion before closure; document unsupported targets and remaining work.

## 11. Related Papers

### Issues

See reciprocal `related.issues` metadata; linked papers retain their own scope.

### Plans

- STLB-PLN-0013 — completed implementation plan.

### Reports

- STLB-RPT-0013 — ACCEPTED; READY_FOR_CLOSE with per-criterion evidence.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-27 | Opened from the user request with source evidence, explicit scope and measurable acceptance criteria |
| 2026-10-27 | Linked STLB-ISS-0050 |
| 2026-10-27 | Linked STLB-PLN-0013 |
| 2026-10-27 | User prioritized PostgreSQL/SQLite SQL-injection prevention and authorized implementation; moved to IMPLEMENTING under STLB-PLN-0013 |
| 2026-10-27 | Linked STLB-RPT-0013 |
| 2026-10-27 | Linked STLB-ISS-0051 |
| 2026-10-27 | Moved through VERIFYING to RESOLVED after all scoped criteria passed and STLB-RPT-0013 was accepted; independent engine/env issues remain open |
| 2026-10-27 | CLOSED after clean registry/VPS closure gates; every criterion is evaluated by accepted STLB-RPT-0013 |
