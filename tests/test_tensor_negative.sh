#!/bin/bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT_DIR"

RUNNER=${VIR_TEST_RUNNER:-"$ROOT_DIR/bin/vir-test"}
VIRC_BIN=${VIRC:-"$ROOT_DIR/bin/virc"}
TARGET=${TENSOR_CONTRACT_TARGET:-macos-arm64}

if [ ! -x "$RUNNER" ]; then
    echo "Error: native contract runner not found at $RUNNER" >&2
    exit 1
fi

exec "$RUNNER" \
    --manifest tests/spec_gap_contract/manifest.tsv \
    --fixtures tests/spec_gap_contract \
    --virc "$VIRC_BIN" \
    --target "$TARGET" \
    --filter 'TENSOR' \
    --require-metadata
