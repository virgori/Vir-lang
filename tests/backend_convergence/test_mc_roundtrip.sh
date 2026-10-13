#!/bin/bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT_DIR"

COV_MANIFEST="$ROOT_DIR/tests/backend_convergence/coverage_manifest.tsv"

if [ ! -f "$COV_MANIFEST" ]; then
    echo "FAIL: coverage manifest not found at $COV_MANIFEST" >&2
    exit 1
fi

echo "Verifying coverage manifest schema and integrity..."
seen_opcodes=""
row_count=0
while IFS=$'\t' read -r opc_name opc_id arch has_ver has_enc has_print status; do
    [[ "$opc_name" =~ ^#.*$ ]] && continue
    [ -z "$opc_name" ] && continue

    row_count=$((row_count + 1))

    # Check duplicate opcode name
    if echo "$seen_opcodes" | grep -qw "$opc_name"; then
        echo "FAIL: duplicate opcode name in coverage manifest: $opc_name" >&2
        exit 1
    fi
    seen_opcodes="$seen_opcodes $opc_name"

    # Verify coverage flags are 1
    if [ "$has_ver" != "1" ] || [ "$has_enc" != "1" ] || [ "$has_print" != "1" ]; then
        echo "FAIL: incomplete coverage for opcode $opc_name (ver=$has_ver, enc=$has_enc, print=$has_print)" >&2
        exit 1
    fi
done < "$COV_MANIFEST"

if [ "$row_count" -lt 90 ]; then
    echo "FAIL: coverage manifest has fewer rows than expected ($row_count)" >&2
    exit 1
fi
echo "PASS: coverage manifest verified ($row_count registered opcodes with total verifier+encoder+printer coverage)"

echo "Compiling and running native MCModule roundtrip test..."
./bin/virc tests/backend_convergence/test_mc_roundtrip.vri -o bin/test_mc_roundtrip >/dev/null 2>&1
./bin/test_mc_roundtrip

echo "PASS: MCModule roundtrip and mutation tests complete"
