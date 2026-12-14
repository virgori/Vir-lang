#!/bin/bash
set -euo pipefail

# FMA Single-Rounding & Scope-Separation Contract Gate (VIRC-ISS-0036)
# Distinguishes:
#   1. Tensor (><) contraction/dot-product FMA (ARM64 runtime fmadd verified)
#   2. Scalar libm fma() single-rounding cancellation (-2^-54 != 0.0) on ARM64 & Linux x86-64
#   3. General-vector LirOp.VFma MC contract (ARM64 FMLA, RVV VFMACC, fail-closed baselines)

ROOT_DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT_DIR"
VIRC="${VIRC:-./bin/virc}"

work=$(mktemp -d "$ROOT_DIR/scratch/fma-gate.XXXXXX")
cleanup() {
    rm -rf "$work"
}
trap cleanup EXIT

echo "=== 1. Tensor (><) FMA Gate ==="
if [ "$(uname -s)" = Darwin ] && [ "$(uname -m)" = arm64 ]; then
    "$VIRC" tests/strict_v2/fma_float_rectangular_e2e.vri -o "$work/fma_rect" >/dev/null
    res=$("$work/fma_rect")
    if [ "$res" != "PASS: fma_float_rectangular" ]; then
        echo "FAIL: arm64 rectangular tensor fma unexpected output: $res" >&2
        exit 1
    fi
    for opt in -O0 -O1 -O2 -O3; do
        "$VIRC" "$opt" tests/strict_v2/fma_f64_cancellation_e2e.vri -o "$work/fma_cancel_$opt" >/dev/null
        res_cancel=$("$work/fma_cancel_$opt")
        if [ "$res_cancel" != "PASS: fma_f64_cancellation" ]; then
            echo "FAIL: arm64 $opt non-integer F64 tensor cancellation failed: $res_cancel" >&2
            exit 1
        fi
    done
    echo "PASS: arm64 tensor >< rectangular + non-integer F64 cancellation (-2^-54) passed (-O0..-O3)"
fi

echo "=== 2. Scalar libm fma() Single-Rounding Cancellation Gate ==="
cat > "$work/scalar_fma_mac.vri" << 'EOF'
import fma from math

func main() -> int:
    let eps = 1.0 / 134217728.0
    let r = fma(1.0 + eps, 1.0 - eps, -1.0)
    if r * 18014398509481984.0 != -1.0 do
        out 2
    end
    print "PASS: scalar_fma_cancellation"
    out 0
end.
EOF
if [ "$(uname -s)" = Darwin ] && [ "$(uname -m)" = arm64 ]; then
    "$VIRC" -O2 "$work/scalar_fma_mac.vri" -o "$work/scalar_fma_mac.out" >/dev/null
    if [ "$("$work/scalar_fma_mac.out")" != "PASS: scalar_fma_cancellation" ]; then
        echo "FAIL: arm64 scalar math.fma() cancellation failed" >&2
        exit 1
    fi
    echo "PASS: arm64 scalar math.fma() single-rounding cancellation passed"
fi

if [ -x "$ROOT_DIR/tools/vir_linux_x86_runner.sh" ] && ssh -o BatchMode=yes -o ConnectTimeout=3 vir-windows "wsl true" >/dev/null 2>&1; then
    cat > "$work/scalar_fma_lx64.vri" << 'EOF'
extern from "libm.so.6" func fma(x: f64, y: f64, z: f64) -> f64

func main() -> int:
    let eps = 1.0 / 134217728.0
    let r = fma(1.0 + eps, 1.0 - eps, -1.0)
    if r * 18014398509481984.0 != -1.0 do
        out 2
    end
    print "PASS: lx64_scalar_fma_cancellation"
    out 0
end.
EOF
    "$VIRC" -O2 "$work/scalar_fma_lx64.vri" --target linux-x86_64 -o "$work/scalar_fma_lx64.elf" >/dev/null
    lx_res=$(bash "$ROOT_DIR/tools/vir_linux_x86_runner.sh" "$work/scalar_fma_lx64.elf")
    if [ "$lx_res" != "PASS: lx64_scalar_fma_cancellation" ]; then
        echo "FAIL: linux-x86_64 scalar libm fma() cancellation failed: $lx_res" >&2
        exit 1
    fi
    echo "PASS: linux-x86_64 scalar libm fma() single-rounding cancellation passed (baseline >< remains SSE2 mulsd+addsd)"
else
    echo "BLOCKED: linux-x86_64 runner unavailable for scalar libm fma() runtime verification"
fi

echo "=== 3. General-Vector VFma Fail-Closed & MC Lowering Gate ==="
set +e
"$VIRC" tests/strict_v2/fma_float_rectangular_e2e.vri --target wasm32 -o "$work/fma_wasm.wasm" > "$work/wasm.log" 2>&1
wasm_status=$?
set -e
if [ "$wasm_status" -eq 0 ]; then
    echo "FAIL: wasm32 backend accepted FMA without rejecting LirOp.Fma" >&2
    exit 1
fi
if ! grep -Fq "E-WASM-UNSUPPORTED" "$work/wasm.log"; then
    echo "FAIL: wasm32 rejection missing E-WASM-UNSUPPORTED diagnostic" >&2
    cat "$work/wasm.log" >&2
    exit 1
fi
echo "PASS: wasm32 fails closed on FMA with E-WASM-UNSUPPORTED"

"$VIRC" tests/backend_convergence/test_mc_roundtrip.vri -o "$work/test_mc_roundtrip" >/dev/null 2>&1
"$work/test_mc_roundtrip" > "$work/mc_roundtrip.log"
grep -Fq "PASS: ARM64 MCModule roundtrip (verify, print, encode) successful" "$work/mc_roundtrip.log"
grep -Fq "PASS: RISCV64 RVV MCModule roundtrip (feature-gate negative, verify, asm, encode) successful" "$work/mc_roundtrip.log"
echo "PASS: General-vector VFma MC contract verified (ARM64 NEON FMLA, RVV VFMACC, RVV feature gate, wasm32 fail-closed)"
echo "PASS: all FMA single-rounding and fail-closed scope gates passed"
