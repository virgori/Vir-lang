#!/bin/bash
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
VIRC=${VIRC:-./bin/virc}
work=$(mktemp -d "$ROOT/scratch/async-zerocost.XXXXXX")
trap 'rm -rf "$work"' EXIT

# 1. Zero-cost absence (VIR-SPC-0007 / VIR-SPC-0028 §2.2):
# A non-async program MUST NOT contain coroutine, executor, worker pool, or MPSC port symbols.
cat << 'EOF' > "$work/plain.vri"
func add(a: int, b: int) -> int:
    out a + b
end.
func main() -> int:
    print(add(20, 22))
    out 0
end.
EOF
"$VIRC" "$work/plain.vri" -O2 --target macos-arm64 -o "$work/plain" > "$work/plain.log" 2>&1
out=$("$work/plain")
if [ "$out" != "42" ]; then
    echo "FAIL zero-cost: unexpected output '$out'"
    exit 1
fi
if nm -g "$work/plain" 2>/dev/null | grep -E "__vir_poll_|createSerialExecutor|createWorkerExecutor|thread_pool_new|createPort" > "$work/leaked.txt"; then
    echo "FAIL zero-cost: non-async binary leaked concurrency symbols:"
    cat "$work/leaked.txt"
    exit 1
fi
echo "PASS ZERO-COST-001: non-async binary links zero coroutine/executor/port symbols"

# 2. Unsupported target fail-closed rejection (VIRC-SPC-0010 §2.5 #6):
# wasm32 and linux-riscv64 MUST reject async func codegen with E3164 and emit no artifact.
for tgt in wasm32 linux-riscv64; do
    art="$work/async_${tgt}.out"
    rc=0
    "$VIRC" tests/async_contract/asyncDeclarations.vri --json -O0 --target "$tgt" -o "$art" > "$work/tgt_${tgt}.json" 2>&1 || rc=$?
    if [ "$rc" -ne 1 ] || [ -e "$art" ] || ! grep -q "E3164" "$work/tgt_${tgt}.json"; then
        echo "FAIL TARGET-REJECT-$tgt: expected E3164 fail-closed rejection without artifact (rc=$rc)"
        cat "$work/tgt_${tgt}.json"
        exit 1
    fi
    echo "PASS TARGET-REJECT-$tgt: fail-closed with E3164 and no artifact"
done
