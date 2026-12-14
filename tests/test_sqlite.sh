#!/usr/bin/env bash
# Pure engine verification. SQLite is an independent test oracle only.
set -euo pipefail
cd "$(dirname "$0")/.."
if [ "$(uname -s)" != Darwin ]; then echo "Persistent SQLite profile requires Darwin 64-bit" >&2; exit 1; fi
virc="${VIRC:-./bin/virc}"
oracle="${SQLITE_ORACLE:-/opt/homebrew/opt/sqlite/bin/sqlite3}"
if [ ! -x "$oracle" ]; then oracle="$(command -v sqlite3)"; fi
evidence="${SQLITE_TEST_LOG_DIR:-$(mktemp -d "${TMPDIR:-/tmp}/vir-sqlite.XXXXXX")}"
mkdir -p "$evidence"
echo "SQLite evidence: $evidence"
"$oracle" --version > "$evidence/oracle-version.txt"
"$virc" --version > "$evidence/compiler-version.txt"
passed=0
run_case() {
    local source="$1" name
    name="$(basename "$source" .vri)"
    "$virc" "-O$level" "$source" -o "$root/$name" > "$root/$name.compile.log" 2>&1 || { cat "$root/$name.compile.log"; return 1; }
    codesign -f -s - "$root/$name" >/dev/null 2>&1
    "$root/$name" > "$root/$name.run.log" 2>&1 || { cat "$root/$name.run.log"; return 1; }
    awk '/^# EXPECT_START/{capture=1;next}/^# EXPECT_END/{capture=0}capture{sub(/^# ?/,"");print}' "$source" > "$root/$name.expected"
    diff -u "$root/$name.expected" "$root/$name.run.log"
    passed=$((passed + 1))
    echo "PASS $name O$level"
}
for level in ${SQLITE_OPT_LEVELS:-0 1 2 3}; do
    root="$evidence/O$level"
    mkdir -p "$root"
    export VIR_SQLITE_TEST_ROOT="$root"
    for source in errors numeric expressions scalars queries aggregates transactions sqlite_varint_e2e sqlite_codec_e2e sqlite_value_bridge_e2e sqlite_btree_e2e sqlite_io_e2e sqlite_pager_e2e sqlite_model_e2e sqlite_engine_e2e edges corruption include_smoke; do
        run_case "tests/sqlite/$source.vri"
    done
    "$virc" "-O$level" tests/sqlite/oracle_core.vri -o "$root/oracle_core" > "$root/oracle_core.compile.log" 2>&1 || { cat "$root/oracle_core.compile.log"; exit 1; }
    codesign -f -s - "$root/oracle_core" >/dev/null 2>&1
    "$root/oracle_core" > "$root/oracle_core.run.log" 2>&1 || { cat "$root/oracle_core.run.log"; exit 1; }
    "$oracle" -bail :memory: < tests/sqlite/oracle_core.sql > "$root/oracle_core.expected"
    diff -u "$root/oracle_core.expected" "$root/oracle_core.run.log"
    passed=$((passed + 1))
    echo "PASS SQL core differential oracle O$level"
    test -s "$root/vir-sqlite-pager.db-journal"
    "$oracle" "$root/vir-sqlite-pager.db" 'PRAGMA integrity_check; PRAGMA user_version;' > "$root/recovered.txt"
    printf 'ok\n73\n' > "$root/recovered.expected"
    diff -u "$root/recovered.expected" "$root/recovered.txt"
    test ! -e "$root/vir-sqlite-pager.db-journal"
    "$oracle" "$root/vir-sqlite-btree.db" 'PRAGMA integrity_check; SELECT count(*),min(id),max(id) FROM items; SELECT length(value),hex(substr(value,1,4)) FROM items WHERE id=0;' > "$root/btree.txt"
    printf 'ok\n2000|-1000|999\n100000|00010203\n' > "$root/btree.expected"
    diff -u "$root/btree.expected" "$root/btree.txt"
    "$oracle" "$root/vir-sqlite-model.db" 'PRAGMA integrity_check; SELECT count(*) FROM items;' > "$root/model.txt"
    printf 'ok\n2000\n' > "$root/model.expected"
    diff -u "$root/model.expected" "$root/model.txt"
    VIR_SQLITE_TEST_PATH="$root/api.db" "$root/sqlite_engine_e2e" > "$root/persistent.run.log"
    diff -u "$root/sqlite_engine_e2e.expected" "$root/persistent.run.log"
    "$oracle" "$root/api.db" 'PRAGMA page_size; PRAGMA integrity_check; SELECT id,name,hex(data),typeof(score),score FROM users;' > "$root/api.txt"
    printf '512\nok\n1|updated|00FF41|real|-1.125\n' > "$root/api.expected"
    diff -u "$root/api.expected" "$root/api.txt"
    "$oracle" :memory: 'SELECT 9223372036854775807 = 9223372036854775808.0, 9223372036854775807 > 9223372036854775808.0, NULL = NULL, NULL IS NULL, NULL AND 0, NULL OR 1, NOT NULL, TRUE;' > "$root/scalars.txt"
    printf '0|0||1|0|1||1\n' > "$root/scalars.expected"
    diff -u "$root/scalars.expected" "$root/scalars.txt"
    "$oracle" "$root/vir-sqlite-upstream.db" <<'SQL'
PRAGMA page_size=512;
PRAGMA auto_vacuum=NONE;
CREATE TABLE items(id INTEGER PRIMARY KEY, title TEXT, payload BLOB, score REAL);
WITH RECURSIVE seq(x) AS (VALUES(-2500) UNION ALL SELECT x+1 FROM seq WHERE x<2499)
INSERT INTO items SELECT x, 'upstream', X'00FF41', 1.5 FROM seq;
INSERT INTO items VALUES(-9223372036854775808,'Việt 😀',zeroblob(100000),7);
SQL
    run_case tests/sqlite/oracle_reader.vri
    VIR_SQLITE_EXPECT_BUSY=readonly "$root/oracle_reader" > "$root/readonly.run.log"
    diff -u "$root/oracle_reader.expected" "$root/readonly.run.log"
    # A separate native SQLite process holds the lock until its FIFO receives
    # rollback. This exercises actual process coordination, not just a registry.
    mkfifo "$root/lock.fifo"
    "$oracle" "$root/vir-sqlite-upstream.db" < "$root/lock.fifo" > "$root/lock.log" 2>&1 &
    locker=$!
    exec 3> "$root/lock.fifo"
    printf 'BEGIN EXCLUSIVE;\nSELECT 12345;\n.output %s/lock.ready\nSELECT 1;\n.output stdout\n' "$root" >&3
    for attempt in $(seq 1 100); do [ -s "$root/lock.ready" ] && break; sleep 0.05; done
    if [ ! -s "$root/lock.ready" ]; then kill "$locker"; echo "SQLite lock oracle timed out" >&2; exit 1; fi
    VIR_SQLITE_EXPECT_BUSY=busy "$root/oracle_reader" > "$root/busy.run.log"
    printf 'ROLLBACK;\n.quit\n' >&3
    exec 3>&-
    wait "$locker"
    diff -u "$root/oracle_reader.expected" "$root/busy.run.log"
    # Unsupported indexes must leave the file byte-for-byte unchanged.
    "$oracle" "$root/vir-sqlite-upstream.db" 'CREATE INDEX idx_title ON items(title);'
    shasum -a 256 "$root/vir-sqlite-upstream.db" > "$root/unsupported.before.sha256"
    VIR_SQLITE_EXPECT_BUSY=unsupported "$root/oracle_reader" > "$root/unsupported.run.log"
    shasum -a 256 "$root/vir-sqlite-upstream.db" > "$root/unsupported.after.sha256"
    diff -u "$root/unsupported.before.sha256" "$root/unsupported.after.sha256"
    diff -u "$root/oracle_reader.expected" "$root/unsupported.run.log"
    otool -L "$root/sqlite_engine_e2e" > "$root/dependencies.txt"
    if grep -q -i 'libsqlite3' "$root/dependencies.txt"; then echo "SQLite C engine dependency" >&2; exit 1; fi
    nm -u "$root/sqlite_engine_e2e" > "$root/undefined-symbols.txt"
    if grep -q 'sqlite3_' "$root/undefined-symbols.txt"; then echo "SQLite C engine symbols" >&2; exit 1; fi
    echo "PASS SQLite file/recovery/locking/oracle contracts O$level"
done
echo "PASS pure SQLite matrix: $passed native fixture executions plus oracle contracts"
