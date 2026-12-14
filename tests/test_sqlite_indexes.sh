#!/usr/bin/env bash
# Index page compatibility; the SQL schema executor is integrated separately.
set -euo pipefail
cd "$(dirname "$0")/.."
virc="${VIRC:-./bin/virc}"
oracle="${SQLITE_ORACLE:-/opt/homebrew/opt/sqlite/bin/sqlite3}"
evidence="${SQLITE_INDEX_LOG_DIR:-$(mktemp -d "${TMPDIR:-/tmp}/vir-sqlite-index.XXXXXX")}"
mkdir -p "$evidence"
"$oracle" --version > "$evidence/oracle-version.txt"
"$virc" --version > "$evidence/compiler-version.txt"
executions=0
checks=0
for level in ${SQLITE_OPT_LEVELS:-0 1 2 3}; do
    root="$evidence/O$level"
    mkdir -p "$root/native" "$root/upstream"
    "$virc" "-O$level" tests/sqlite/indexes.vri -o "$root/indexes" > "$root/compile.log" 2>&1 || { cat "$root/compile.log"; exit 1; }
    codesign -f -s - "$root/indexes" >/dev/null 2>&1
    VIR_SQLITE_TEST_ROOT="$root/native" "$root/indexes" > "$root/native.run.log"
    awk '/^# EXPECT_START/{capture=1;next}/^# EXPECT_END/{capture=0}capture{sub(/^# ?/,"");print}' tests/sqlite/indexes.vri > "$root/expected"
    diff -u "$root/expected" "$root/native.run.log"
    "$oracle" -bail "$root/native/vir-sqlite-index.db" 'PRAGMA integrity_check; SELECT count(*),min(id),max(id) FROM items INDEXED BY idx_value; SELECT length(value) FROM items INDEXED BY idx_value WHERE value>="00000017" AND value<"00000018";' > "$root/native.oracle.log"
    printf 'ok\n2000|1|2000\n10008\n' > "$root/native.oracle.expected"
    diff -u "$root/native.oracle.expected" "$root/native.oracle.log"
    "$oracle" -bail "$root/upstream/vir-sqlite-index.db" <<'SQL'
PRAGMA page_size=512;
PRAGMA auto_vacuum=NONE;
CREATE TABLE items(id INTEGER PRIMARY KEY, value TEXT NOT NULL);
CREATE INDEX idx_value ON items(value);
WITH RECURSIVE seq(x) AS (VALUES(1) UNION ALL SELECT x+1 FROM seq WHERE x<2300)
INSERT INTO items SELECT x, printf('%08d',x)||CASE WHEN x%17=0 THEN replace(hex(zeroblob(5000)),'0','A') ELSE '' END FROM seq;
DELETE FROM items WHERE id>2000;
SQL
    VIR_SQLITE_TEST_ROOT="$root/upstream" VIR_SQLITE_INDEX_READ=existing "$root/indexes" > "$root/upstream.run.log"
    diff -u "$root/expected" "$root/upstream.run.log"
    executions=$((executions + 2))
    checks=$((checks + 1))
    echo "PASS SQLite index native/upstream leaf/interior/overflow O$level"
done
echo "PASS SQLite index matrix: $executions native executions and $checks upstream integrity/index checks"
