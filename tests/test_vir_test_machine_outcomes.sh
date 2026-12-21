#!/bin/bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT_DIR"

RUNNER=${VIR_TEST:-"$ROOT_DIR/bin/vir-test"}
VIRC_BIN=${VIRC:-"$ROOT_DIR/bin/virc"}
MANIFEST="tests/vir_test_contract/outcome_mutations.tsv"
FIXTURES="tests/vir_test_contract"

if [ ! -x "$RUNNER" ] || [ ! -x "$VIRC_BIN" ]; then
    echo "FAIL: vir-test or virc is unavailable" >&2
    exit 1
fi

expect_category() {
    local test_id=$1
    local target=$2
    local category=$3
    local filter="| MACHINE \$- ${test_id#MACHINE-} |"
    local output
    local rc

    set +e
    output=$("$RUNNER" \
        --manifest "$MANIFEST" \
        --fixtures "$FIXTURES" \
        --virc "$VIRC_BIN" \
        --target "$target" \
        --filter "$filter" \
        --require-metadata \
        --machine 2>&1)
    rc=$?
    set -e

    if [ "$rc" -eq 0 ]; then
        echo "FAIL: mutation $test_id unexpectedly passed" >&2
        echo "$output" >&2
        exit 1
    fi
    if ! printf '%s\n' "$output" | grep -Fq $'RESULT\t'"$test_id"$'\t'; then
        echo "FAIL: no machine RESULT for $test_id" >&2
        echo "$output" >&2
        exit 1
    fi
    if ! printf '%s\n' "$output" | grep -Fq $'\tFAIL\t'"$category"$'\t'; then
        echo "FAIL: $test_id did not report category $category" >&2
        echo "$output" >&2
        exit 1
    fi
}

HOST_TARGET="macos-arm64"
case "$(uname -s):$(uname -m)" in
    Linux:aarch64|Linux:arm64) HOST_TARGET="linux-arm64" ;;
    Linux:x86_64|Linux:amd64) HOST_TARGET="linux-x86_64" ;;
    MINGW*:x86_64|MSYS*:x86_64|CYGWIN*:x86_64) HOST_TARGET="windows-x86_64" ;;
esac

expect_category MACHINE-STDOUT "$HOST_TARGET" stdout_mismatch
expect_category MACHINE-RUNTIME "$HOST_TARGET" runtime_nonzero
expect_category MACHINE-COMPILE "$HOST_TARGET" compile_failure
expect_category MACHINE-DIAG "$HOST_TARGET" diagnostic_mismatch
expect_category MACHINE-ARTIFACT "$HOST_TARGET" artifact_unexpected
expect_category MACHINE-UNSUPPORTED macos-x86_64 unsupported_target

set +e
metadata_output=$("$RUNNER" \
    --manifest tests/vir_test_contract/missing_metadata.tsv \
    --fixtures "$FIXTURES" \
    --virc "$VIRC_BIN" \
    --target "$HOST_TARGET" \
    --require-metadata \
    --machine 2>&1)
metadata_rc=$?
set -e

if [ "$metadata_rc" -ne 2 ] || ! printf '%s\n' "$metadata_output" | grep -Fq "lacks owner/targets/opt_levels metadata"; then
    echo "FAIL: missing manifest metadata did not fail closed" >&2
    echo "$metadata_output" >&2
    exit 1
fi

echo "PASS: vir-test machine outcomes and oracle mutations"
