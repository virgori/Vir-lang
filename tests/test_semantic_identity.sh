#!/bin/bash
set -euo pipefail
ROOT_DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT_DIR"
COMPILER=${BOOTSTRAP_VIRC:-${VIRC:-./bin/virc}}
TEST_DIR=$(mktemp -d "${TMPDIR:-/tmp}/vir-semantic-identity.XXXXXX")
trap 'rm -rf "$TEST_DIR"' EXIT
if perl -e 'alarm 45; exec @ARGV' "$COMPILER" \
    compiler/src/tests/semantic_identity_contract.vri -O1 -o "$TEST_DIR/semantic" \
    > "$TEST_DIR/build.log" 2>&1; then
    :
else
    status=$?
    cat "$TEST_DIR/build.log" >&2
    if [ "$status" -eq 142 ]; then
        echo "FAIL: semantic identity compiler build exceeded 45 seconds" >&2
    fi
    exit "$status"
fi
if [ "$(uname -s)" = Darwin ]; then codesign --force --sign - "$TEST_DIR/semantic" >/dev/null 2>&1; fi
result=$(perl -e 'alarm 5; exec @ARGV' "$TEST_DIR/semantic")
if [ "$result" != 1 ]; then
    echo "FAIL: semantic binding identities, payload types or diagnostic count differ: $result" >&2
    exit 1
fi
echo "PASS: canonical pattern, tuple and reference identities with positive/negative semantic and borrow controls"
