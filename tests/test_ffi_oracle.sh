#!/bin/bash
set -euo pipefail
ROOT_DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT_DIR"
COMPILER=${BOOTSTRAP_VIRC:-${VIRC:-./bin/virc}}
TEST_DIR=$(mktemp -d "${TMPDIR:-/tmp}/vir-ffi-oracle.XXXXXX")
trap 'rm -rf "$TEST_DIR"' EXIT
"$COMPILER" tools/vir-test/src/tests/ffi008_oracle.vri -O1 -o "$TEST_DIR/oracle" > "$TEST_DIR/build.log" 2>&1 || { cat "$TEST_DIR/build.log"; exit 1; }
if [ "$(uname -s)" = Darwin ]; then codesign --force --sign - "$TEST_DIR/oracle" >/dev/null 2>&1; fi
result=$("$TEST_DIR/oracle")
if [ "$result" != 29 ]; then
    echo "FAIL: expected 29 native ABI oracle controls, got $result" >&2
    exit 1
fi
echo "PASS: 29 native FFI ABI register-flow and mutation controls"
