#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$root"
virc="${VIRC:-$root/bin/virc}"
work="${VPS_UNICODE_LOG_DIR:-$(mktemp -d "${TMPDIR:-/tmp}/vir-vps-unicode.XXXXXX")}"
mkdir -p "$work"
echo "Unicode export evidence: $work"
for level in ${VPS_UNICODE_OPT_LEVELS:-0 1 2 3}; do
    executable="$work/export-O$level"
    "$virc" tests/virgex_unicode/exportClasses.vri "-O$level" -o "$executable" >"$work/export-O$level.compile.log" 2>&1
    "$executable" >"$work/export-O$level.run.log"
    node tests/virgex_unicode/checkExport.cjs "$work/export-O$level.run.log" >"$work/export-O$level.check.log" 2>&1
    cat "$work/export-O$level.check.log"
done
