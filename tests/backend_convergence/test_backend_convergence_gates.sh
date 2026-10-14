#!/bin/bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT_DIR"

MANIFEST="$ROOT_DIR/tests/backend_convergence/ownership_manifest.tsv"
XFAIL_MANIFEST="$ROOT_DIR/tests/backend_convergence/expected_failures_manifest.tsv"

if [ ! -f "$MANIFEST" ]; then
    echo "FAIL: ownership manifest not found at $MANIFEST" >&2
    exit 1
fi

if [ ! -f "$XFAIL_MANIFEST" ]; then
    echo "FAIL: expected failures manifest not found at $XFAIL_MANIFEST" >&2
    exit 1
fi

echo "Verifying backend ownership manifest schema and integrity..."

ALLOWED_JUSTIFICATIONS="SHARED|ISA_LEGALITY|FEATURE_COST|ABI_REGISTER|SCHEDULING_HAZARD|ENCODING_RELOCATION|ASM_DIALECT"

seen_ids=""
row_count=0
while IFS=$'\t' read -r category id stage component source_file owner target_dep opt_tier justification notes; do
    # Skip comments and empty lines
    [[ "$category" =~ ^#.*$ ]] && continue
    [ -z "$category" ] && continue
    
    row_count=$((row_count + 1))
    
    # Check duplicate ID
    if echo "$seen_ids" | grep -qw "$id"; then
        echo "FAIL: duplicate ID in ownership manifest: $id" >&2
        exit 1
    fi
    seen_ids="$seen_ids $id"

    # Check justification
    if ! echo "$justification" | grep -Eq "^($ALLOWED_JUSTIFICATIONS)$"; then
        echo "FAIL: invalid justification '$justification' for id '$id'" >&2
        exit 1
    fi

    # Check source file existence
    if [ ! -f "$ROOT_DIR/$source_file" ]; then
        echo "FAIL: source file '$source_file' does not exist for id '$id'" >&2
        exit 1
    fi
done < "$MANIFEST"

if [ "$row_count" -lt 20 ]; then
    echo "FAIL: ownership manifest has fewer rows than expected ($row_count)" >&2
    exit 1
fi
echo "PASS: ownership manifest verified ($row_count registered entries with valid justification categories)"

# Run mutation and fast assembly checks
tests/test_q80_codegen_contract.sh --test-mutation >/dev/null 2>&1
echo "PASS: opcode removal mutation detection verified"

tests/test_q80_codegen_contract.sh --asm-only >/dev/null 2>&1
echo "PASS: target-independent Q8 divergence assertion verified with explicit VIRC-ISS-0073 record"

# Run MCModule roundtrip & coverage manifest verification (Phase 3)
tests/backend_convergence/test_mc_roundtrip.sh

# Run stack argument boundary regression tests (4080/4096 bytes and > 32760 bytes)
echo "Running native stack argument boundary regression tests..."
"$ROOT_DIR/bin/virc" "$ROOT_DIR/tests/backend_convergence/fixtures/stack_args_521.vri" -o "$ROOT_DIR/bin/test_stack_args_521"
"$ROOT_DIR/bin/test_stack_args_521"
rm -f "$ROOT_DIR/bin/test_stack_args_521"

"$ROOT_DIR/bin/virc" "$ROOT_DIR/tests/backend_convergence/fixtures/stack_args_4106.vri" -o "$ROOT_DIR/bin/test_stack_args_4106"
"$ROOT_DIR/bin/test_stack_args_4106"
rm -f "$ROOT_DIR/bin/test_stack_args_4106"

echo "PASS: stack argument boundary tests passed (4080, 4096, 32760 bytes)"

echo "PASS: all backend convergence gates passed"
