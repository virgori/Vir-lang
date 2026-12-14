#!/usr/bin/env bash
# Native SQL processing contract; optional live database profiles below.
set -euo pipefail
cd "$(dirname "$0")/.."
virc="${VIRC:-./bin/virc}"
evidence="${SQL_TEST_LOG_DIR:-$(mktemp -d "${TMPDIR:-/tmp}/vir-sql.XXXXXX")}"
mkdir -p "$evidence"
if [ "${SQL_TEST_SQLITE:-0}" = 1 ] || [ "${SQL_TEST_POSTGRES:-0}" = 1 ]; then
    if [ "$(uname -s)" != Darwin ]; then echo "Live oracle fixtures currently require macOS providers" >&2; exit 1; fi
fi
echo "SQL evidence: $evidence"
passed=0
run_case() {
    local source="$1" level="$2" name status
    name="$(basename "$source" .vri)-O$level"
    if ! "$virc" "-O$level" "$source" -o "$evidence/$name" >"$evidence/$name.compile.log" 2>&1; then
        cat "$evidence/$name.compile.log"
        return 1
    fi
    if [ "$(uname -s)" = Darwin ]; then codesign -f -s - "$evidence/$name" >/dev/null 2>&1; fi
    status=0
    "$evidence/$name" >"$evidence/$name.run.log" 2>&1 || status=$?
    if [ "$status" -ne 0 ]; then cat "$evidence/$name.run.log"; echo "FAIL $name exit=$status"; return 1; fi
    awk '/^# EXPECT_START/{capture=1;next}/^# EXPECT_END/{capture=0}capture{sub(/^# ?/,"");print}' "$source" >"$evidence/$name.expected"
    diff -u "$evidence/$name.expected" "$evidence/$name.run.log"
    echo "PASS $name"
    passed=$((passed + 1))
}
for level in ${SQL_OPT_LEVELS:-0 1 2 3}; do
    for source in tests/strict_v2/sql_value_e2e.vri tests/strict_v2/sql_parser_e2e.vri tests/strict_v2/sql_builder_e2e.vri tests/strict_v2/sql_security_e2e.vri tests/strict_v2/sql_growth_e2e.vri tests/strict_v2/sql_import_e2e.vri tests/strict_v2/sql_include_e2e.vri tests/strict_v2/sql_namespace_e2e.vri; do
        run_case "$source" "$level"
    done
    if [ "${SQL_TEST_SQLITE:-0}" = 1 ]; then run_case tests/sql/sqlite_prepared.vri "$level"; fi
    if [ "${SQL_TEST_POSTGRES:-0}" = 1 ]; then
        : "${SQL_TEST_PG_CONNINFO:?Set SQL_TEST_PG_CONNINFO to the test database}"
        run_case tests/sql/postgres_prepared.vri "$level"
    fi
done
echo "PASS SQL matrix: $passed executions"
