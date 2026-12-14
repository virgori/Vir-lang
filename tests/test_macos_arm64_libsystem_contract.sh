#!/bin/bash
set -u

ROOT_DIR=$(cd "$(dirname "$0")/.." && pwd)
VIRC_BIN=${VIRC:-"$ROOT_DIR/bin/virc"}
OUT_DIR="$ROOT_DIR/scratch/macos_libsystem_contract.$$"

cleanup() {
    if [ -d "$OUT_DIR" ]; then
        rm -rf -- "$OUT_DIR"
    fi
}
trap cleanup EXIT
mkdir -p "$OUT_DIR"

if [ "$(uname -s)" != "Darwin" ] || [ "$(uname -m)" != "arm64" ]; then
    echo "SKIP: macos-arm64 tests require macOS ARM64 host"
    exit 0
fi

echo "=== Running macOS ARM64 LibSystem Runtime Provider Contract Test ==="

# Test Fixture 1: test_add.vri
FIXTURE="$ROOT_DIR/tests/vri/test_add.vri"
RAW_BIN="$OUT_DIR/test_add_raw"
LIBSYS_BIN="$OUT_DIR/test_add_libsys"

echo "[1/5] Compiling $FIXTURE under macos-arm64 and macos-arm64-libsystem..."
if ! "$VIRC_BIN" "$FIXTURE" --target macos-arm64 -o "$RAW_BIN"; then
    echo "FAIL: Failed to compile $FIXTURE for macos-arm64" >&2
    exit 1
fi

if ! "$VIRC_BIN" "$FIXTURE" --target macos-arm64-libsystem -o "$LIBSYS_BIN"; then
    echo "FAIL: Failed to compile $FIXTURE for macos-arm64-libsystem" >&2
    exit 1
fi

echo "[2/5] Verifying binary uniqueness (non-identical output)..."
RAW_HASH=$(shasum -a 256 "$RAW_BIN" | awk '{print $1}')
LIBSYS_HASH=$(shasum -a 256 "$LIBSYS_BIN" | awk '{print $1}')
echo "  macos-arm64 SHA256:         $RAW_HASH"
echo "  macos-arm64-libsystem SHA256: $LIBSYS_HASH"

if [ "$RAW_HASH" = "$LIBSYS_HASH" ]; then
    echo "FAIL: Targets macos-arm64 and macos-arm64-libsystem produced identical binaries!" >&2
    exit 1
fi

echo "[3/5] Verifying LibSystem symbols and raw syscall count..."
SVC_RAW_COUNT=$(otool -tvV "$RAW_BIN" | grep -c "svc.*0x80" || true)
SVC_LIBSYS_COUNT=$(otool -tvV "$LIBSYS_BIN" | grep -c "svc.*0x80" || true)

echo "  Raw syscalls (svc #0x80) in raw target:     $SVC_RAW_COUNT"
echo "  Raw syscalls (svc #0x80) in libsystem target: $SVC_LIBSYS_COUNT"

if [ "$SVC_RAW_COUNT" -le 0 ]; then
    echo "FAIL: Expected macos-arm64 to contain raw syscalls (svc #0x80), found 0" >&2
    exit 1
fi

if [ "$SVC_LIBSYS_COUNT" -ne 0 ]; then
    echo "FAIL: Expected macos-arm64-libsystem to contain 0 raw syscalls, found $SVC_LIBSYS_COUNT" >&2
    exit 1
fi

# Verify dynamic library linkage and imported symbols
if ! otool -L "$LIBSYS_BIN" | grep -q "/usr/lib/libSystem.B.dylib"; then
    echo "FAIL: macos-arm64-libsystem binary does not link against /usr/lib/libSystem.B.dylib" >&2
    exit 1
fi

for sym in _write _exit _mmap _getrlimit; do
    if ! nm -m "$LIBSYS_BIN" | grep -q "(undefined) external $sym"; then
        echo "FAIL: macos-arm64-libsystem binary missing dynamic import $sym" >&2
        exit 1
    fi
done

echo "[4/5] Executing both binaries..."
codesign -s - -f "$RAW_BIN" >/dev/null 2>&1
codesign -s - -f "$LIBSYS_BIN" >/dev/null 2>&1

RAW_OUT=$("$RAW_BIN")
RAW_RC=$?
if [ "$RAW_RC" -ne 0 ]; then
    echo "FAIL: Raw binary exited with status $RAW_RC" >&2
    exit 1
fi

LIBSYS_OUT=$("$LIBSYS_BIN")
LIBSYS_RC=$?
if [ "$LIBSYS_RC" -ne 0 ]; then
    echo "FAIL: LibSystem binary exited with status $LIBSYS_RC" >&2
    exit 1
fi

if [ "$RAW_OUT" != "$LIBSYS_OUT" ]; then
    echo "FAIL: Output mismatch between raw and libsystem binaries!" >&2
    echo "  Raw output:     $RAW_OUT" >&2
    echo "  Libsystem output: $LIBSYS_OUT" >&2
    exit 1
fi
echo "  Outputs matched: $LIBSYS_OUT"

echo "[5/5] Contract test passed successfully!"
exit 0
