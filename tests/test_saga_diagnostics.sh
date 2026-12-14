#!/bin/bash
set -euo pipefail
repo_root=$(cd "$(dirname "$0")/.." && pwd)
cd "$repo_root"
compiler=${VIRC:-./bin/virc}
work=$(mktemp -d "$repo_root/scratch/saga-diagnostics.XXXXXX")
trap 'rm -rf "$work"' EXIT
for fixture in sagaLegacyRetry sagaLegacyRethrow; do
    "$compiler" "tests/language_closure/$fixture.vri" --check > "$work/$fixture.json"
    jq -e --arg file "$fixture.vri" '
        .success == true and .error_count == 0 and
        ([.diagnostics[] | select(.code == "W4010")] | length) == 1 and
        all(.diagnostics[] | select(.code == "W4010");
            .severity == "warning" and (.primary_span.file | endswith($file)) and
            .primary_span.start_line > 0 and .primary_span.start_column > 0)
    ' "$work/$fixture.json" > /dev/null
done
for fixture in sagaRetry sagaRethrow; do
    "$compiler" "tests/language_closure/$fixture.vri" --check > "$work/$fixture.json"
    jq -e '.success == true and all(.diagnostics[]; .code != "W4010")' "$work/$fixture.json" > /dev/null
done
echo "PASS: legacy Saga transfers warn once; canonical transfers do not"
