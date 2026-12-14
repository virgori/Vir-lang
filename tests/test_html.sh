#!/usr/bin/env bash
# Native HTML public API, official entity corpus and integration matrix.
set -euo pipefail
cd "$(dirname "$0")/.."
virc="${VIRC:-./bin/virc}"
evidence="${HTML_TEST_LOG_DIR:-$(mktemp -d "${TMPDIR:-/tmp}/vir-html.XXXXXX")}"
mkdir -p "$evidence"
echo "HTML evidence: $evidence"
run_case() {
    local source="$1" level="$2" name status expected_exit
    name="$(basename "$source" .vri)-O$level"
    "$virc" "-O$level" "$source" -o "$evidence/$name" >"$evidence/$name.compile.log" 2>&1
    if [ "$(uname -s)" = Darwin ]; then codesign -f -s - "$evidence/$name" >/dev/null 2>&1; fi
    expected_exit="$(awk '/^# EXPECT_EXIT:/{print $3}' "$source")"
    expected_exit="${expected_exit:-0}"
    status=0
    "$evidence/$name" >"$evidence/$name.run.log" 2>&1 || status=$?
    if [ "$status" -ne "$expected_exit" ]; then cat "$evidence/$name.run.log"; echo "FAIL $name exit=$status"; exit 1; fi
    if [ "$expected_exit" -eq 0 ]; then
        awk '/^# EXPECT_START/{capture=1;next}/^# EXPECT_END/{capture=0}capture{sub(/^# ?/,"");print}' "$source" >"$evidence/$name.expected"
        diff -u "$evidence/$name.expected" "$evidence/$name.run.log"
    fi
    echo "PASS $name"
}
for level in ${HTML_OPT_LEVELS:-0 1 2 3}; do
    for source in tests/strict_v2/html_processing_e2e.vri tests/strict_v2/html_dom_api_e2e.vri tests/strict_v2/html_growth_e2e.vri tests/strict_v2/html_large_file_e2e.vri tests/strict_v2/html_entities_corpus_e2e.vri tests/strict_v2/html_node_bounds_trap_e2e.vri tests/strict_v2/html_selector_syntax_trap_e2e.vri; do
        run_case "$source" "$level"
    done
    if [ -n "${INTERVIR_ROOT:-}" ]; then
        run_case "$INTERVIR_ROOT/tests/unit/test_template_engine.vri" "$level"
        run_case "$INTERVIR_ROOT/tests/unit/test_template_html_integration.vri" "$level"
        run_case "$INTERVIR_ROOT/tests/unit/test_template_public_api.vri" "$level"
    fi
done
echo "PASS HTML matrix"
