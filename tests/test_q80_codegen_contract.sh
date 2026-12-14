#!/bin/bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT_DIR"

VIRC_BIN=${VIRC:-"$ROOT_DIR/bin/virc"}
FIXTURE="tests/spec_gap_contract/q80_gemv_gemm_e2e.vri"
OUT_DIR="$ROOT_DIR/scratch/q80_codegen_contract.$$"
EXPECTED=$'32.0\n-64.0\n32.0\n-64.0\n32.0\n-64.0\n32.0\n-64.0\n64.0\n-128.0\n3\n3.0\n7.0'
XFAIL_MANIFEST="tests/backend_convergence/expected_failures_manifest.tsv"

MODE="full"
if [ "${1:-}" = "--asm-only" ]; then
    MODE="asm-only"
elif [ "${1:-}" = "--test-mutation" ]; then
    MODE="mutation"
fi

cleanup() {
    if [ -d "$OUT_DIR" ]; then
        rm -r -- "$OUT_DIR"
    fi
}
trap cleanup EXIT
mkdir -p "$OUT_DIR"

extract_dispatch() {
    local assembly=$1
    awk '
        $0 ~ /^_([A-Za-z0-9_]+\.)*q80Gemv:$/ { inside = 1; next }
        inside && /^\.globl / { exit }
        inside { print }
    ' "$assembly"
}

check_xfail_registered() {
    local issue_id=$1
    local test_id=$2
    if [ ! -f "$XFAIL_MANIFEST" ]; then
        return 1
    fi
    grep -E "^${issue_id}[[:space:]]+${test_id}[[:space:]]+[^[:space:]]+[[:space:]]+[^[:space:]]+[[:space:]]+XFAIL\b" "$XFAIL_MANIFEST" >/dev/null 2>&1
}

run_mutation_gate() {
    echo "Running negative mutation checks..."
    local dummy_asm="$OUT_DIR/mutation_dummy.s"
    cat << 'EOF' > "$dummy_asm"
.globl _q80Gemv
_q80Gemv:
    sub sp, sp, #16
    ret
EOF
    local dispatch
    dispatch=$(extract_dispatch "$dummy_asm")
    if printf '%s\n' "$dispatch" | grep -Eq "bl _([A-Za-z0-9_]+\.)*q80GemvSimd($|[[:space:]])"; then
        echo "FAIL: mutation check failed to detect missing bl _q80GemvSimd" >&2
        exit 1
    fi

    # Mutation 2: missing expected failure or resolved entry must not match active XFAIL
    local fake_issue="NONEXISTENT-ISSUE-9999"
    if check_xfail_registered "$fake_issue" "Q80-ARM64-ASM-VECTOR"; then
        echo "FAIL: mutation check falsely found unregistered issue $fake_issue" >&2
        exit 1
    fi
    if check_xfail_registered "VIRC-ISS-0073" "Q80-ARM64-ASM-VECTOR"; then
        echo "FAIL: mutation check falsely treated resolved VIRC-ISS-0073 as active XFAIL" >&2
        exit 1
    fi

    echo "PASS: negative mutation checks successfully detected missing opcodes and unregistered issues"
    exit 0
}

if [ "$MODE" = "mutation" ]; then
    run_mutation_gate
fi

# ── Target-independent assembly check (runs in fast suite on all hosts) ──
for opt in 0 1 2 3; do
    default_asm="$OUT_DIR/q80_default_o$opt.s"
    scalar_asm="$OUT_DIR/q80_scalar_o$opt.s"

    "$VIRC_BIN" "$FIXTURE" --target macos-arm64 "-O$opt" -q -S -o "$default_asm"
    "$VIRC_BIN" "$FIXTURE" --target macos-arm64 "-O$opt" --no-simd -q -S -o "$scalar_asm"

    default_dispatch=$(extract_dispatch "$default_asm")
    scalar_dispatch=$(extract_dispatch "$scalar_asm")
    if ! printf '%s\n' "$default_dispatch" | grep -Eq "bl _([A-Za-z0-9_]+\.)*q80GemvSimd($|[[:space:]])"; then
        echo "FAIL: default q80Gemv dispatch is not scoped to q80GemvSimd at -O$opt" >&2
        exit 1
    fi
    if ! printf '%s\n' "$scalar_dispatch" | grep -Eq "bl _([A-Za-z0-9_]+\.)*q80GemvScalar($|[[:space:]])"; then
        echo "FAIL: --no-simd q80Gemv dispatch is not scoped to q80GemvScalar at -O$opt" >&2
        exit 1
    fi

    # Inspect assembly for vector operations
    default_asm_vec=$( (grep -E 'fmul.*\.2d|fadd.*\.2d|fmla.*\.2d' "$default_asm" || true) | wc -l | tr -d ' ' )
    if [ "$default_asm_vec" -eq 0 ]; then
        # Known divergence tracked by VIRC-ISS-0073
        if check_xfail_registered "VIRC-ISS-0073" "Q80-ARM64-ASM-VECTOR"; then
            echo "EVIDENCE: -O$opt assembly vector ops count=0 (XFAIL registered in $XFAIL_MANIFEST: VIRC-ISS-0073)"
        else
            echo "FAIL: Q8_0 assembly vector ops count=0 at -O$opt but not registered in $XFAIL_MANIFEST" >&2
            exit 1
        fi
    else
        echo "EVIDENCE: -O$opt assembly vector ops count=$default_asm_vec (CONVERGED)"
    fi
done

if [ "$MODE" = "asm-only" ]; then
    echo "PASS: Q8_0 target-independent assembly dispatch & divergence gate O0-O3"
    exit 0
fi

# ── Host-gated execution and disassembly checks (Darwin arm64 only) ──
if [ "$(uname -s)" != "Darwin" ] || [ "$(uname -m)" != "arm64" ]; then
    echo "UNSUPPORTED_TARGET: q80 ARM64 host runtime gate requires macOS arm64" >&2
    exit 77
fi
if ! command -v otool >/dev/null 2>&1; then
    echo "UNSUPPORTED_TARGET: otool is unavailable" >&2
    exit 77
fi

for opt in 0 1 2 3; do
    default_bin="$OUT_DIR/q80_default_o$opt"
    scalar_bin="$OUT_DIR/q80_scalar_o$opt"
    default_dis="$OUT_DIR/q80_default_o$opt.dis"
    scalar_dis="$OUT_DIR/q80_scalar_o$opt.dis"

    "$VIRC_BIN" "$FIXTURE" --target macos-arm64 "-O$opt" -q -o "$default_bin"
    "$VIRC_BIN" "$FIXTURE" --target macos-arm64 "-O$opt" --no-simd -q -o "$scalar_bin"

    if [ "$("$default_bin")" != "$EXPECTED" ] || [ "$("$scalar_bin")" != "$EXPECTED" ]; then
        echo "FAIL: Q8_0 default/--no-simd output mismatch at -O$opt" >&2
        exit 1
    fi

    otool -tvV "$default_bin" >"$default_dis"
    otool -tvV "$scalar_bin" >"$scalar_dis"
    default_fmul=$(grep -c 'fmul\.2d' "$default_dis" || true)
    default_fadd=$(grep -c 'fadd\.2d' "$default_dis" || true)
    scalar_fmul=$(grep -c 'fmul\.2d' "$scalar_dis" || true)
    scalar_fadd=$(grep -c 'fadd\.2d' "$scalar_dis" || true)
    if [ "$default_fmul" -lt 1 ] || [ "$default_fadd" -lt 1 ]; then
        echo "FAIL: Q8_0 SIMD opcode pair absent in binary at -O$opt" >&2
        exit 1
    fi
    if [ "$scalar_fmul" -ne 0 ] || [ "$scalar_fadd" -ne 0 ]; then
        echo "FAIL: --no-simd retained Q8_0 vector opcode pair at -O$opt" >&2
        exit 1
    fi
    echo "EVIDENCE: -O$opt binary default=q80GemvSimd fmul.2d=$default_fmul fadd.2d=$default_fadd no-simd=q80GemvScalar fmul.2d=$scalar_fmul fadd.2d=$scalar_fadd"
done

echo "PASS: Q8_0 scoped dispatch/opcode and --no-simd mutation gates O0-O3"
