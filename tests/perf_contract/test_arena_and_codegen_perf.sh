#!/bin/bash
# ==============================================================================
# tests/perf_contract/test_arena_and_codegen_perf.sh
# Native regression gate for VIRC-ISS-0123 / VIRC-PLN-0105:
#   1. Bare void `out` inside `arena:` resets bump pointer without leaking (10k x 64 KB)
#   2. Iterative Cheney-BFS `rt_promote_graph` promotes deep 5,000-node graphs
#   3. Nested sub-arena scoped promotion preserves outer arena identity without copying
#   4. `test_mc_roundtrip.vri -O0` codegen & total compile latency budget
# ==============================================================================
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"

VIRC="${VIRC:-./bin/virc}"
if [ ! -x "$VIRC" ]; then
    echo "Error: compiler executable not found at $VIRC" >&2
    exit 1
fi

MAX_CODEGEN_MS="${MAX_CODEGEN_MS:-1500}"
case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) MAX_TOTAL_MS="${MAX_TOTAL_MS:-12000}" ;;
    *) MAX_TOTAL_MS="${MAX_TOTAL_MS:-6000}" ;;
esac

TMP_DIR="$(mktemp -d -t arena_codegen_perf.XXXXXX)"
trap 'rm -rf "$TMP_DIR"' EXIT

run_bin() {
    local bin_path="$1"
    chmod +x "$bin_path"
    if [ "$(uname -s)" = "Darwin" ] && command -v codesign >/dev/null 2>&1; then
        codesign -s - -f "$bin_path" >/dev/null 2>&1 || true
    fi
    "$bin_path"
}

echo "=== Running VIRC-ISS-0123 Arena Algorithm & Codegen Latency Gate ==="

# ── Test 1-3: Arena runtime, promotion & lowering regression fixture ──
ARENA_SRC="$TMP_DIR/arena_algo_gate.vri"
cat > "$ARENA_SRC" << 'EOF'
entity LinkNode:
    val: int,
    next: LinkNode
end.

func void_early_out_arena(step: int):
    arena:
        let buf = alloc(65536)
        if buf == 0 do
            print("FAIL: arena allocation returned null")
            out
        end
        if step >= 0 do out end
    end
end.

func build_deep_list(count: int) -> LinkNode:
    arena:
        var head = 0 as LinkNode
        var i = 1
        when i <= count loop
            let node = LinkNode(val: i, next: head)
            head = node
            i = i + 1
        end
        out head
    end
end.

func wrap_outer_in_inner_arena(outer: LinkNode) -> LinkNode:
    arena:
        let inner = LinkNode(val: 42, next: outer)
        out inner
    end
end.

func test_nested_scoped_promotion() -> int:
    arena:
        var outer = LinkNode(val: 777, next: 0 as LinkNode)
        let wrapped = wrap_outer_in_inner_arena(outer)
        outer.val = 888
        if wrapped.val != 42 do out 0 end
        if wrapped.next.val != 888 do out 0 end
        out 1
    end
end.

func main():
    # 1. Bare void `out` inside arena: 10,000 x 64 KB = 640 MB (> 256 MB arena)
    var i = 0
    when i < 10000 loop
        void_early_out_arena(i)
        i = i + 1
    end

    # 2. Iterative Cheney-BFS deep graph promotion (5,000 nodes)
    var cur = build_deep_list(5000)
    var sum = 0
    var seen = 0
    when (cur as i64) != 0 loop
        if cur.val != 5000 - seen do
            print("FAIL: deep promotion changed node order/value")
            out
        end
        sum = sum + cur.val
        seen = seen + 1
        cur = cur.next
    end

    # 3. Sub-arena scoped promotion keeps outer-arena references intact
    let scoped_ok = test_nested_scoped_promotion()

    print(seen)
    print(sum)
    print(scoped_ok)
end.
EOF

"$VIRC" --sysroot "$ROOT" -O0 "$ARENA_SRC" -o "$TMP_DIR/arena_algo_o0" >/dev/null
OUT_O0="$(run_bin "$TMP_DIR/arena_algo_o0" | tr '\n' ' ' | sed 's/ *$//')"
if [ "$OUT_O0" != "5000 12502500 1" ]; then
    echo "FAIL: -O0 arena algorithm gate output '$OUT_O0' != '5000 12502500 1'" >&2
    exit 1
fi
echo "  [PASS] -O0 arena algorithms (void out reset, 5000-node BFS promote, sub-arena scope): $OUT_O0"

"$VIRC" --sysroot "$ROOT" -O1 "$ARENA_SRC" -o "$TMP_DIR/arena_algo_o1" >/dev/null
OUT_O1="$(run_bin "$TMP_DIR/arena_algo_o1" | tr '\n' ' ' | sed 's/ *$//')"
if [ "$OUT_O1" != "5000 12502500 1" ]; then
    echo "FAIL: -O1 arena algorithm gate output '$OUT_O1' != '5000 12502500 1'" >&2
    exit 1
fi
echo "  [PASS] -O1 arena algorithms parity: $OUT_O1"

# ── Test 4: test_mc_roundtrip.vri -O0 codegen & total compile latency ──
TIMING_LOG="$TMP_DIR/mc_roundtrip.timings"
"$VIRC" --sysroot "$ROOT" -O0 --timings tests/backend_convergence/test_mc_roundtrip.vri -o "$TMP_DIR/mc_roundtrip" >"$TIMING_LOG" 2>&1

CODEGEN_MS="$(awk '
    /Phase timings \(ms\):/ {
        for (i = 1; i <= NF; i++) {
            if ($i ~ /^codegen=[0-9]+/) {
                sub(/^codegen=/, "", $i)
                printf "%d", int($i + 0.5)
                exit
            }
        }
    }
' "$TIMING_LOG")"
TOTAL_MS="$(awk '
    /Compile time:/ {
        for (i = 1; i <= NF; i++) {
            if ($i ~ /^[0-9]+(\.[0-9]+)?$/ && $(i+1) == "ms") {
                printf "%d", int($i + 0.5)
                exit
            }
        }
    }
' "$TIMING_LOG")"

if [ -z "$CODEGEN_MS" ] || [ -z "$TOTAL_MS" ]; then
    echo "FAIL: Could not parse --timings output from $TIMING_LOG" >&2
    cat "$TIMING_LOG" >&2
    exit 1
fi

echo "  [PERF] test_mc_roundtrip.vri -O0: codegen=${CODEGEN_MS}ms (<= ${MAX_CODEGEN_MS}ms), total=${TOTAL_MS}ms (<= ${MAX_TOTAL_MS}ms)"

if [ "$CODEGEN_MS" -gt "$MAX_CODEGEN_MS" ]; then
    echo "FAIL: codegen latency ${CODEGEN_MS}ms exceeded budget ${MAX_CODEGEN_MS}ms" >&2
    exit 1
fi
if [ "$TOTAL_MS" -gt "$MAX_TOTAL_MS" ]; then
    echo "FAIL: total compile latency ${TOTAL_MS}ms exceeded budget ${MAX_TOTAL_MS}ms" >&2
    exit 1
fi

echo "=== VIRC-ISS-0123 Arena Algorithm & Codegen Latency Gate PASSED ==="
