#!/bin/bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT_DIR"

VIRC_BIN=${VIRC:-"$ROOT_DIR/bin/virc"}
FIXTURE="tests/spec_gap_contract/q80_gemv_gemm_e2e.vri"
OUT_DIR="$ROOT_DIR/scratch/q80_codegen_contract.$$"
EXPECTED=$'32.0\n-64.0\n32.0\n-64.0\n32.0\n-64.0\n32.0\n-64.0\n64.0\n-128.0\n3\n3.0\n7.0'

cleanup() {
    if [ -d "$OUT_DIR" ]; then
        rm -r -- "$OUT_DIR"
    fi
}
trap cleanup EXIT
mkdir -p "$OUT_DIR"

if [ "$(uname -s)" != "Darwin" ] || [ "$(uname -m)" != "arm64" ]; then
    echo "UNSUPPORTED_TARGET: q80 ARM64 opcode gate requires macOS arm64" >&2
    exit 77
fi
if ! command -v otool >/dev/null 2>&1; then
    echo "UNSUPPORTED_TARGET: otool is unavailable" >&2
    exit 77
fi

extract_dispatch() {
    local assembly=$1
    awk '
        $0 == "_q80Gemv:" { inside = 1; next }
        inside && /^\.globl / { exit }
        inside { print }
    ' "$assembly"
}

for opt in 0 1 2 3; do
    default_bin="$OUT_DIR/q80_default_o$opt"
    scalar_bin="$OUT_DIR/q80_scalar_o$opt"
    default_asm="$OUT_DIR/q80_default_o$opt.s"
    scalar_asm="$OUT_DIR/q80_scalar_o$opt.s"
    default_dis="$OUT_DIR/q80_default_o$opt.dis"
    scalar_dis="$OUT_DIR/q80_scalar_o$opt.dis"

    "$VIRC_BIN" "$FIXTURE" --target macos-arm64 "-O$opt" -q -o "$default_bin"
    "$VIRC_BIN" "$FIXTURE" --target macos-arm64 "-O$opt" --no-simd -q -o "$scalar_bin"
    "$VIRC_BIN" "$FIXTURE" --target macos-arm64 "-O$opt" -q -S -o "$default_asm"
    "$VIRC_BIN" "$FIXTURE" --target macos-arm64 "-O$opt" --no-simd -q -S -o "$scalar_asm"

    if [ "$("$default_bin")" != "$EXPECTED" ] || [ "$("$scalar_bin")" != "$EXPECTED" ]; then
        echo "FAIL: Q8_0 default/--no-simd output mismatch at -O$opt" >&2
        exit 1
    fi

    default_dispatch=$(extract_dispatch "$default_asm")
    scalar_dispatch=$(extract_dispatch "$scalar_asm")
    if ! printf '%s\n' "$default_dispatch" | grep -Fq "bl _q80GemvSimd"; then
        echo "FAIL: default q80Gemv dispatch is not scoped to q80GemvSimd at -O$opt" >&2
        exit 1
    fi
    if ! printf '%s\n' "$scalar_dispatch" | grep -Fq "bl _q80GemvScalar"; then
        echo "FAIL: --no-simd q80Gemv dispatch is not scoped to q80GemvScalar at -O$opt" >&2
        exit 1
    fi

    otool -tvV "$default_bin" >"$default_dis"
    otool -tvV "$scalar_bin" >"$scalar_dis"
    default_fmul=$(grep -c 'fmul\.2d' "$default_dis" || true)
    default_fadd=$(grep -c 'fadd\.2d' "$default_dis" || true)
    scalar_fmul=$(grep -c 'fmul\.2d' "$scalar_dis" || true)
    scalar_fadd=$(grep -c 'fadd\.2d' "$scalar_dis" || true)
    if [ "$default_fmul" -lt 1 ] || [ "$default_fadd" -lt 1 ]; then
        echo "FAIL: Q8_0 SIMD opcode pair absent at -O$opt" >&2
        exit 1
    fi
    if [ "$scalar_fmul" -ne 0 ] || [ "$scalar_fadd" -ne 0 ]; then
        echo "FAIL: --no-simd retained Q8_0 vector opcode pair at -O$opt" >&2
        exit 1
    fi
    echo "EVIDENCE: -O$opt default=q80GemvSimd fmul.2d=$default_fmul fadd.2d=$default_fadd no-simd=q80GemvScalar fmul.2d=$scalar_fmul fadd.2d=$scalar_fadd"
done

echo "PASS: Q8_0 scoped dispatch/opcode and --no-simd mutation gates O0-O3"
