---
id: "STLB-PLN-0013"
type: "PLAN"
domain: "STLB"
title: "Implement parameterized SQL construction parsing and PostgreSQL SQLite dialects"
status: "COMPLETED"
created: "2026-10-27"
updated: "2026-10-27"
owners:
  - "stdlib"
components:
  - "sql"
  - "parameterization"
  - "postgresql"
  - "sqlite"
related:
  issues:
    - "STLB-ISS-0049"
  plans: []
  reports:
    - "STLB-RPT-0013"
supersedes: null
superseded_by: null
tags: []
---

# STLB-PLN-0013 — Implement parameterized SQL construction parsing and PostgreSQL SQLite dialects

## 1. Objective

Deliver STLB-ISS-0049 with a driver-independent SQL processing API. Prioritize
safe construction, typed bound values and PostgreSQL/SQLite output. The user
explicitly authorized implementation and SQL-injection prevention on 2026-10-27.

## 2. Source Issues

- STLB-ISS-0049

The PLAN entered ACTIVE under that implementation authorization, without a
separate user approval gate; completion is recorded in Revision History.

## 3. Scope

### In Scope

- Owned typed parameters; checked identifiers/operators; structured builders.
- A documented SQL grammar profile, lexer, source spans, expression/clause AST,
  single-statement parsing and dialect-aware rendering.
- PostgreSQL and SQLite output, with a separately identified MySQL output profile.
- Native tests, actual prepared-statement database tests and API/migration docs.

### Out of Scope

- Database drivers, ORM, storage, query execution and the pure SQLite engine.
- Full vendor SQL grammars and treating arbitrary SQL text as sanitized input.

## 4. Current Architecture

At activation, the registered sql source wraps native_sqlite3_*; db.query is an independent
legacy string-based builder. No canonical standalone parser was identified.
Current Buffer grows dynamically and string.legacy supplies length-bearing
byte-copy/free primitives. The baseline compiler is bin/virc 2026.2.27.

## 5. Proposed Architecture

sql.core owns values, statements, errors, dialects and checked identifier paths.
sql.syntax owns growable tokens, AST nodes and source copies. sql.parser validates
an explicit statement/expression profile. sql.builder constructs syntax and owns
parameters; sql is the public facade. Compilation creates an independent statement
with SQL text and typed parameter copies. No value is interpolated into SQL text.

## 6. Design Decisions

Prepared parameters are the value boundary. Identifier paths use validation and
quoting; comparison and sort choices use closed enums/namespace constructors.
Raw SQL is an explicit developer-trusted escape hatch. Escaping values into SQL
strings was rejected because binding preserves the syntax/data boundary.

Tokens and AST use stable indices into growable buffers. Parameters own copied
text/blob bytes and preserve integer, real, boolean and NULL types. Builders,
compiled statements and returned parameter copies have independent ownership.
An explicit configurable parse nesting budget bounds recursion; buffer capacities
do not become token, parameter or source-size limits.

## 7. Implementation Plan

1. Preserve the existing sql adapter under sql.legacy; register new modules.
2. Implement values, lexer/parser/AST and single-statement errors with byte spans.
3. Implement builders and dialect placeholders with arity/index validation.
4. Add native API, adversarial, growth, ownership and actual database fixtures.
5. Document verified usage, support profiles and compatibility; report evidence.

## 8. Compatibility

The existing sql source is preserved verbatim in sql.legacy before replacement.
Existing db.sqlite and db.query mappings are not silently redirected to the new
API. Canonical sql becomes processing-only; old SQLite adapter consumers must
migrate explicitly or select sql.legacy during the deprecation window.

## 9. Migration

Publish a migration map from old sql database operations to db.sqlite/sql.legacy
and from legacy db.query to structured sql builders. Mark old string-fragment
builder behavior as outside the new injection-prevention contract.

## 10. Validation Plan

- Native consumer matrix at O0/O1/O2/O3 and include/whole/selective-import fixtures.
- Injection payloads, malformed SQL, identifier/operator rejection, arity/gaps,
  repeated/reordered parameters, quoted delimiters, Unicode and binary NUL.
- Growth beyond initial buffers, >128 parameters, independent clone/free order,
  configurable depth-budget success/failure, AST precedence and round trips.
- Actual SQLite and isolated PostgreSQL prepared execution where local providers
  are available; distinguish output-profile tests from live-driver evidence.
- Relevant repository module/stdlib gates, no foreign database dependencies in
  a pure builder executable, paper registry and VPS validation.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Raw SQL misuse | Medium | Injection | Explicit trusted escape hatch and binding examples |
| Vendor grammar differences | High | Rejected or different SQL | Narrow documented profile and live tests |
| Ownership defects | Medium | Invalid memory | Independent ownership and free-order matrix |
| Recursive input | Medium | Stack growth | Explicit configurable nesting budget |

## 12. Rollback Strategy

Keep sql.legacy and existing database adapters intact. Revert only the new sql
module mappings/facade and added sources/tests if necessary; preserve unrelated
working-tree edits. Never roll back by rewriting generated compiler sources.

## 13. Exit Criteria

- [x] All source ISSUE criteria have an implementation/evidence mapping.
- [x] Focused native and actual prepared-execution tests pass at supported levels.
- [x] API and migration docs name verified support and unsupported features.
- [x] An accepted REPORT records results, deviations and remaining work.
- [x] Registry and VPS validation pass before closure.

## 14. Related Papers

- STLB-ISS-0049 owns generic SQL processing.
- STLB-ISS-0050 owns the separate pure-Vir SQLite engine.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-27 | Activated under explicit user implementation authorization; recorded source-based design, compatibility and verification gates |
| 2026-10-27 | Completed with accepted STLB-RPT-0013: 36/36 matrix, four structural AST reruns, 102/102 module and 46/46 group-12 checks; deviations retained in REPORT |
| 2026-10-27 | Linked STLB-RPT-0013 |
