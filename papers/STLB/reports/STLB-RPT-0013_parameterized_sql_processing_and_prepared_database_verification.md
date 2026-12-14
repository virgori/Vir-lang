---
id: "STLB-RPT-0013"
type: "REPORT"
domain: "STLB"
title: "Parameterized SQL processing and prepared database verification"
status: "ACCEPTED"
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
  plans:
    - "STLB-PLN-0013"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "native-verification"
  - "prepared-statements"
---

# STLB-RPT-0013 — Parameterized SQL processing and prepared database verification

## 1. Executive Summary

Implemented canonical standalone sql processing in pure Vir. Structured builders
produce checked SQL syntax and separately owned typed parameters for PostgreSQL,
SQLite and a MySQL output profile. A lexer/parser supplies a documented structural
AST, byte spans, expression precedence, aliases and single-statement errors.

CONFIRMED: the native O0–O3 matrix passed 36/36 executions, including actual
prepared execution on SQLite and an isolated PostgreSQL 17.9 instance. Both
oracles preserved all six supported value types and treated injection/Unicode
payloads as data. These are scoped regression results, not a comprehensive
security audit or a general database-driver certification.

## 2. Source Issues

- STLB-ISS-0049 — generic SQL processing, typed parameters and safe construction.

## 3. Source Plans

- STLB-PLN-0013 — active implementation design and compatibility/verification gates.

## 4. Implementation Summary

Canonical sql no longer imports or declares native SQLite symbols. The old
adapter source was preserved verbatim in sql.legacy. The new modules are:

- sql.core: owned typed values, compiled statements, errors and identifier checks;
- sql.syntax: growable lexical tokens, structural nodes and source copies;
- sql.parser: statement/expression grammar profile and configured nesting budget;
- sql.builder: checked SELECT/INSERT/UPDATE/DELETE/CREATE TABLE construction;
- sql: public namespace, value/dialect/operator/type selectors and parsing facade.

No external value is serialized into SQL text. Parameter count, index gaps and
unused bindings fail explicitly. PostgreSQL/SQLite preserve numbered slots;
MySQL positional output duplicates/reorders parameter copies by occurrence.

Inputs are copied. A builder, each compiled statement and each returned parameter
copy has independent ownership. String/blob byte lengths remain explicit. Source,
AST, parameter and SQL buffers grow; tests exceed 64 KiB and 128 parameters. The
recursive-expression budget defaults to an explicit configurable 128, with tested
success above that default when configured to 512.

## 5. Changes by Component

### Standard library

Added core/syntax/parser/builder modules and replaced the sql facade. Registered
all module identities. Existing db.sqlite and db.query mappings remain distinct;
db.query now carries a legacy-security-boundary comment. Foreign database APIs
occur only in preserved legacy code and opt-in oracle fixtures, not import sql.

### Public API and migration

stdlib/registry/sql.md documents 81 API entries, ownership, errors, supported
syntax, dialect differences and migration. stdlib/vir/sql/README.md provides the
entry-point guide. Structured names accept checked identifier paths; comparison,
sort and column-type choices use closed selectors. Explicit raw SQL remains a
trusted-developer escape hatch, not a sanitizer. Applications must use driver
prepared binding and enforce their own table/column access authorization.

### Tests

Added seven strict native fixtures plus SQLite/PostgreSQL prepared-execution
fixtures under tests/sql/module.list. tests/test_sql.sh owns the O0–O3 matrix;
run_tests.sh group 12 includes the seven driver-independent fixtures. Oracle
providers currently target macOS and are opt-in; the runner fails explicitly on
unsupported live-oracle hosts. Exact source/compiler hashes are recorded in
[verification_2026-10-27.sha256](../../../tests/sql/verification_2026-10-27.sha256).

## 6. Deviations from Plan

- Added a MySQL output profile with closed dialect errors and parameter-order
  tests; no live MySQL result is claimed.
- Used explicit imports between implementation modules after whole-module
  consumer verification exposed visibility loss through nested include paths.
  The final public import/include/selective-import fixtures all pass without a
  compiler change.
- Added an isolated STLB-ISS-0051 for the public env string-header defect found
  in initial PostgreSQL fixture setup. The oracle now treats libc getenv output
  as a borrowed C string. The SQL library has no env dependency; this workaround
  does not close the environment issue.
- The registry naming gate remains a maintained Python documentation workflow;
  no native replacement is registered for that check. Compiler/tests/module
  verification all use the native Vir stack and shell runner.

## 7. Verification

Environment: macOS ARM64; working HEAD 1e3ffa9253050f5cee993573e78e7bd774c392d2
with pre-existing local edits. Compiler bin/virc 2026.2.27, SHA-256
ac927d9f7d277cdfba8405070c977ad504e95b604f5608e69f0f728399f47aac.
No compiler source or version was changed by this task.

### Native and database matrix

```sh
SQL_TEST_SQLITE=1 SQL_TEST_POSTGRES=1 \
SQL_TEST_PG_CONNINFO='host=<isolated-test-socket> port=55439 dbname=postgres user=<test-owner>' \
SQL_TEST_LOG_DIR=/private/tmp/vir-sql-matrix-final bash tests/test_sql.sh
```

Exit 0, 36/36 executions: seven pure fixtures plus two database fixtures at each
of O0/O1/O2/O3. Logs: /private/tmp/vir-sql-matrix-final and
/private/tmp/vir-sql-matrix-final.log. PostgreSQL ran only on a newly initialized
Unix socket in /private/tmp with TCP listening disabled. System SQLite/libpq are
test-only oracles; production user databases were not used.

Covered: injection payloads in values; invalid identifiers/operators; NUL and
invalid UTF-8 handling; exact arity; missing/extra/gap/overflow slots; repeated and
reordered placeholders; comments/quoted delimiters/dollar strings; NULL predicate
semantics; dialect failures without poisoning reusable builders; binary/Unicode;
independent ownership/free order; growth and configurable recursion budget.

The parser fixture was subsequently strengthened to compare every round-tripped
node kind, operator token, left/right child and sibling link. All four targeted
O0–O3 runs passed; logs: /private/tmp/vir-sql-ast-final. Span and precedence checks
are separate assertions, because normalized whitespace changes byte positions.

The PostgreSQL oracle tests six tags through test-only text-format marshaling;
its real fixture is the exactly representable -1.125. This does not certify a
shipped general-purpose floating-point/PostgreSQL wire adapter.

### Repository and packaging gates

- ./run_tests.sh 3: exit 0, 102/102; native module registry/resolver, compiler
  dependency closure and pass architecture contracts passed. Log:
  /private/tmp/vir-sql-group3.log.
- ./run_tests.sh 12: exit 0, 46/46 including the seven new SQL fixtures. Log:
  /private/tmp/vir-sql-group12.log.
- Absolute real-entry virc --check from /private/tmp: exit 0 for
  tests/sql/sqlite_prepared.vri; confirms project registry/CWD independence.
- otool -L on sql_import_e2e-O0: only /usr/lib/libSystem.B.dylib; no SQLite,
  libpq or other database runtime dependency.
- bash -n tests/test_sql.sh and git diff --check on changed tracked paths: exit 0.
- python3 tools/check_registry_naming.py stdlib/registry/sql.md: exit 0,
  1 file accepted.
- ./paper registry --check and ./paper validate: passed before closure; the
  closing revision records the final gate result.

### Independent defect reproduction

The separate env_get_native_header_repro.vri compiled at O0 and exited 134 as
expected. It is evidence for STLB-ISS-0051, not part of the green SQL matrix and
not a production regression introduced by sql.

## 8. Acceptance Criteria

- PASS: canonical public processing API, explicit dialect/grammar profile and
  migration map — registry/sql.md, facade and import/include fixtures.
- PASS: lexer/parser/AST with byte spans and stable SqlError codes — parser
  fixture, malformed/security inputs and structural round trips.
- PASS: documented SELECT/INSERT/UPDATE/DELETE/CREATE TABLE profile with explicit
  unsupported-syntax rejection — parser/builder fixtures and actual DDL/INSERT/
  SELECT prepared execution.
- PASS: dialect-aware construction/serialization and typed NULL/integer/real/
  text/blob/boolean parameters — builder/security fixtures and both real oracles.
- PASS: identifier/operator/value separation and explicit raw escape hatch —
  source review, negative cases and actual injection execution tests.
- PASS: structure/precedence, placeholder order, Unicode/NUL, malformed input,
  ownership, growth and configurable policy — strict native matrix plus targeted
  parser reruns.
- PASS: standalone processing without opening/linking a database — pure consumer
  fixtures, source dependency boundary and otool output.
- PASS: PLAN/ISSUE/REPORT reciprocal links and explicit evaluation — this report
  and final VPS validation.

## 9. Known Limitations

- Namespace documentation remains draft. Verification is macOS ARM64; other OS/
  target runtimes and production security/performance are not certified here.
- The parser accepts an explicit subset, not full PostgreSQL/SQLite/MySQL SQL.
  Vendor casts, CTE/UNION/UPSERT, named parameters, string backslash escape
  dialects and unlisted constructs are rejected. Vendor semantic/type checks
  remain the database's responsibility.
- AST is structural/read-only and rendering uses its validated token stream;
  it is not an optimizer, complete semantic IR or arbitrary dialect translator.
- MySQL has output/ordering/negative coverage, not a live-server result. MySQL
  RETURNING and portable || are rejected; dollar strings require PostgreSQL.
- The library supplies SQL and values, not execution. A caller that substitutes
  values into text loses the prepared-binding protection.
- Preserved sql.legacy, db.query, db.sqlite and other database SDKs retain their
  previous support status. This change does not certify those implementations.

## 10. Remaining Work

No remaining work inside STLB-ISS-0049's documented processing profile.
STLB-ISS-0050 owns the pure-Vir SQLite engine. STLB-ISS-0051 owns the independent
env producer defect. Both remain open and are not hidden behind this closure.
Broader vendor syntax or production driver certification requires separate work.

## 11. Conclusion

READY_FOR_CLOSE

The scoped source ISSUE criteria have implementation and executed evidence.
The accepted closing revision does not promote draft APIs to stable or claim a
full vendor parser/database engine.

## 12. Related Papers

STLB-ISS-0049 and STLB-PLN-0013 are linked reciprocally. Independent follow-ups
are linked from the source ISSUE.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-27 | Recorded implementation, 36/36 native/database matrix, repository gates, explicit limitations and READY_FOR_CLOSE evaluation |
| 2026-10-27 | Accepted after source review, four structural AST reruns and clean 436-paper VPS validation; scoped conclusion remains READY_FOR_CLOSE |
| 2026-10-27 | Final registry/VPS closure gate passed; source ISSUE closed, PLAN completed, and the isolated PostgreSQL test server stopped successfully |
