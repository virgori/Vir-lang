#!/bin/bash
set -euo pipefail
repo_root=$(cd "$(dirname "$0")/.." && pwd)
cd "$repo_root"
compiler=${VIRC:-./bin/virc}
work=$(mktemp -d "$repo_root/scratch/saga-diagnostics.XXXXXX")
trap 'rm -rf "$work"' EXIT

# 1. Legacy 'resume retry' and 'resume revert' MUST fail closed with E3062 (VIRC-ISS-0206)
for fixture in sagaLegacyRetry sagaLegacyRethrow; do
    if "$compiler" "tests/language_closure/$fixture.vri" --check > "$work/$fixture.json" 2>&1; then
        echo "FAIL: legacy fixture $fixture.vri unexpectedly succeeded" >&2
        cat "$work/$fixture.json" >&2
        exit 1
    fi
    python3 -c '
import json, sys
data = json.load(open(sys.argv[1]))
fname = sys.argv[2]
diags = [d for d in data.get("diagnostics", []) if d.get("code") == "E3062"]
assert data.get("success") is False and data.get("error_count", 0) >= 1, data
assert len(diags) >= 1, data
d = diags[0]
sp = d.get("primary_span", {})
assert d.get("severity") == "error", d
assert sp.get("file", "").endswith(fname), sp
assert sp.get("start_line", 0) > 0, sp
' "$work/$fixture.json" "$fixture.vri"
done

# 2. Canonical Saga transfers MUST compile cleanly with 0 errors and no W4010
for fixture in sagaRetry sagaRethrow sagaNestedCompensation sagaIsolateMultiVar; do
    "$compiler" "tests/language_closure/$fixture.vri" --check > "$work/$fixture.json"
    python3 -c '
import json, sys
data = json.load(open(sys.argv[1]))
assert data.get("success") is True and data.get("error_count", 0) == 0, data
assert all(d.get("code") != "W4010" for d in data.get("diagnostics", [])), data
' "$work/$fixture.json"
done

# 3. W302 dirty-state warning on unisolated mutation across retry
"$compiler" "tests/language_closure/sagaDirtyStateWarning.vri" --check > "$work/dirty.json"
python3 -c '
import json, sys
data = json.load(open(sys.argv[1]))
assert data.get("success") is True and data.get("error_count", 0) == 0, data
w302 = [d for d in data.get("diagnostics", []) if d.get("code") in ("W0302", "W302")]
assert len(w302) >= 1 and w302[0].get("severity") == "warning", data
' "$work/dirty.json"

echo "PASS: legacy Saga forms rejected with E3062; canonical Saga transfers clean; W302 verified"
