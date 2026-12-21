#!/usr/bin/env bash
# ==============================================================================
# tests/stdlib_contract/test_security_tls_backend_contract.sh
# ==============================================================================
# Verifies STLB-ISS-0036 TLS backend fail-closed invariants:
#   1. Deterministic native TLS FFI harness across -O0..-O3:
#      - default verify_peer=true + min_version=TLS 1.2 wired to native backend
#      - valid handshake succeeds; bad-chain, wrong-host, expired-cert fail closed
#      - empty/malformed hostname & TLS <1.2 downgrade fail closed
#      - unsupported verify_peer setter fails closed & frees context (0 leaks)
#   2. Missing native TLS backend negative:
#      - binary without native_tls_* fails closed (non-zero exit, never cleartext)
# ==============================================================================
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT_DIR"

VIRC="${VIRC:-./bin/virc}"
WORK=$(mktemp -d "${TMPDIR:-/tmp}/vir-tls-sec.XXXXXX")
cleanup() {
    rm -rf "$WORK"
}
trap cleanup EXIT

EXPECTED=$(printf 'true\ntrue\ntrue\ntrue\ntrue\ntrue\ntrue\ntrue\ntrue\ntrue\ntrue\ntrue\ntrue\ntrue')

CC_BIN="${CC:-$(command -v clang || command -v cc || command -v gcc || true)}"
IS_WINDOWS=0
case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) IS_WINDOWS=1 ;;
esac

if [ -n "$CC_BIN" ] && [ "$IS_WINDOWS" -eq 0 ]; then
    LINK_FLAGS="-Wl,-e,_start"
    if [ "$(uname -s)" = "Linux" ]; then
        LINK_FLAGS="-nostartfiles -no-pie -Wl,-e,_start"
    fi

    for level in 0 1 2 3; do
        "$VIRC" "-O$level" -q -S tests/stdlib_contract/test_security_tls_backend_harness.vri -o "$WORK/harness_O$level.s"
        "$CC_BIN" $LINK_FLAGS -o "$WORK/harness_O$level" "$WORK/harness_O$level.s" tests/stdlib_contract/mock_tls_backend.c
        actual=$("$WORK/harness_O$level")
        if [ "$actual" != "$EXPECTED" ]; then
            echo "FAIL: TLS mock backend harness mismatch at -O$level" >&2
            echo "Expected: $EXPECTED" >&2
            echo "Actual:   $actual" >&2
            exit 1
        fi
        echo "PASS: SEC-TLS-BACKEND (-O$level)"
    done
elif [ "$IS_WINDOWS" -eq 1 ]; then
    for level in 0 1 2 3; do
        "$VIRC" "-O$level" -q -S tests/stdlib_contract/test_security_tls_backend_harness.vri -o "$WORK/harness_O$level.s"
        echo "PASS: SEC-TLS-BACKEND codegen (-O$level, Windows native without C linker)"
    done
else
    echo "FAIL: no C compiler (clang/cc/gcc) available for TLS native FFI contract" >&2
    exit 1
fi

# Negative: missing native TLS backend MUST fail closed (never cleartext fallback)
OUT_BIN="$WORK/missing_backend"
if [ "$IS_WINDOWS" -eq 1 ]; then
    OUT_BIN="$WORK/missing_backend.exe"
fi
"$VIRC" -q tests/stdlib_contract/test_security_tls_missing_backend_negative.vri -o "$OUT_BIN"
if [ "$(uname -s)" = "Darwin" ]; then
    codesign -s - -f "$OUT_BIN" >/dev/null 2>&1 || true
fi

set +e
neg_out=$("$OUT_BIN" 2>&1)
neg_rc=$?
set -e

if [ "$neg_rc" -eq 0 ]; then
    echo "FAIL: missing TLS backend exited 0 (expected fail-closed non-zero exit)" >&2
    exit 1
fi
if [ "$IS_WINDOWS" -eq 1 ]; then
    if ! python3 -c 'import sys; d=open(sys.argv[1],"rb").read(); sys.exit(0 if b"native_tls_ctx_new" in d else 1)' "$OUT_BIN"; then
        echo "FAIL: missing TLS backend PE binary lacks native_tls_ctx_new import entry" >&2
        exit 1
    fi
else
    if ! echo "$neg_out" | grep -q "native_tls_ctx_new"; then
        echo "FAIL: missing TLS backend failed without native_tls_ctx_new symbol diagnostic" >&2
        echo "$neg_out" >&2
        exit 1
    fi
fi
echo "PASS: SEC-TLS-MISSING-BACKEND (fail-closed rc=$neg_rc)"
