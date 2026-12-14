#!/usr/bin/env bash
# Native execution of strict UTF-8 and pinned official Unicode vectors.
set -euo pipefail
cd "$(dirname "$0")/.."
virc="${VIRC:-./bin/virc}"
work="${UNICODE_TEST_LOG_DIR:-$(mktemp -d "${TMPDIR:-/tmp}/vir-unicode.XXXXXX")}"
mkdir -p "$work"
echo "Unicode native evidence: $work"
run_positive() {
    local source="$1" level="$2" name
    name="$(basename "$source" .vri)-O$level"
    "$virc" "-O$level" "$source" -o "$work/$name" >"$work/$name.compile.log" 2>&1
    if [ "$(uname -s)" = Darwin ]; then codesign -f -s - "$work/$name" >/dev/null 2>&1; fi
    "$work/$name" >"$work/$name.run.log" 2>&1
    awk '/^# EXPECT_START/{capture=1;next}/^# EXPECT_END/{capture=0}capture{sub(/^# ?/,"");print}' "$source" >"$work/$name.expected"
    diff -u "$work/$name.expected" "$work/$name.run.log"
    echo "PASS $name"
}
run_trap() {
    local source="$1" level="$2" name status
    name="$(basename "$source" .vri)-O$level"
    "$virc" "-O$level" "$source" -o "$work/$name" >"$work/$name.compile.log" 2>&1
    if [ "$(uname -s)" = Darwin ]; then codesign -f -s - "$work/$name" >/dev/null 2>&1; fi
    status=0
    "$work/$name" >"$work/$name.run.log" 2>&1 || status=$?
    [ "$status" -eq 1 ] || { echo "FAIL $name: expected panic exit 1, got $status"; exit 1; }
    echo "PASS $name (panic)"
}
for level in ${UNICODE_OPT_LEVELS:-0 1 2 3}; do
    for source in tests/strict_v2/string_utf8_contract_e2e.vri tests/strict_v2/canonical_string_namespace_e2e.vri tests/strict_v2/string_legacy_compat_e2e.vri tests/strict_v2/unicode_algorithms_consumer_e2e.vri tests/strict_v2/unicode_buffer_growth_e2e.vri tests/strict_v2/error_text_dependency_e2e.vri; do
        run_positive "$source" "$level"
    done
    for source in tests/strict_v2/string_utf8_boundary_trap_e2e.vri tests/strict_v2/unicode_invalid_scalar_trap_e2e.vri; do
        run_trap "$source" "$level"
    done
    for source in tests/unicode_conformance/normalization_*.vri tests/unicode_conformance/collation.vri; do
        run_positive "$source" "$level"
    done
done
echo "PASS Unicode conformance matrix"
