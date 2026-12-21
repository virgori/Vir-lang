#!/bin/bash
set -euo pipefail
repo_root=$(cd "$(dirname "$0")/.." && pwd)
cd "$repo_root"
compiler=${VIRC:-./bin/virc}
work=$(mktemp -d "$repo_root/scratch/saga-diagnostics.XXXXXX")
trap 'rm -rf "$work"' EXIT
for fixture in sagaLegacyRetry sagaLegacyRethrow; do
    "$compiler" "tests/language_closure/$fixture.vri" --check > "$work/$fixture.json"
    python3 -c '
import json, sys
data = json.load(open(sys.argv[1]))
fname = sys.argv[2]
diags = [d for d in data.get("diagnostics", []) if d.get("code") == "W4010"]
assert data.get("success") is True and data.get("error_count") == 0
assert len(diags) == 1
d = diags[0]
sp = d.get("primary_span", {})
assert d.get("severity") == "warning"
assert sp.get("file", "").endswith(fname)
assert sp.get("start_line", 0) > 0 and sp.get("start_column", 0) > 0
' "$work/$fixture.json" "$fixture.vri"
done
for fixture in sagaRetry sagaRethrow; do
    "$compiler" "tests/language_closure/$fixture.vri" --check > "$work/$fixture.json"
    python3 -c '
import json, sys
data = json.load(open(sys.argv[1]))
assert data.get("success") is True
assert all(d.get("code") != "W4010" for d in data.get("diagnostics", []))
' "$work/$fixture.json"
done
echo "PASS: legacy Saga transfers warn once; canonical transfers do not"
