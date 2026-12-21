#!/bin/bash
# ==============================================================================
# tests/perf_contract/test_o0_regalloc_scalability.sh
# Deterministic large-function -O0 register allocator scalability & parity gate
# Governed by VIRC-ISS-0109 / VIRC-PLN-0103 / VIRC-SPC-0003
# ==============================================================================
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"

VIRC="${VIRC:-./bin/virc}"
if [ ! -x "$VIRC" ]; then
    echo "Error: compiler executable not found at $VIRC" >&2
    exit 1
fi

MAX_O0_SECONDS="${MAX_O0_SECONDS:-15}"
MAX_O0_RSS_MIB="${MAX_O0_RSS_MIB:-512}"
MIN_MIR_INSTRS="${MIN_MIR_INSTRS:-12000}"
STMT_COUNT="${STMT_COUNT:-2400}"

TMP_DIR="$(mktemp -d -t o0_regalloc_scale.XXXXXX)"
trap 'rm -rf "$TMP_DIR"' EXIT

SRC="$TMP_DIR/o0_large_fn_stress.vri"

# Generate deterministic single-function stress fixture (>8,500 virtual registers,
# 12 loop-carried accumulators forcing spilling on ARM64 K=8 / Win64 K=5 / x86_64 K=3,
# and helper calls inside loop exercising crosses_call liveness).
awk -v n_stmts="$STMT_COUNT" 'BEGIN {
    print "func step_mix(x: int, y: int) -> int:"
    print "    out ((x * 3) + (y * 5) + 7) mod 1000003"
    print "end."
    print ""
    print "func stress_large_o0(iters: int) -> int:"
    print "    var"
    print "        a0 = 11"
    print "        a1 = 17"
    print "        a2 = 23"
    print "        a3 = 29"
    print "        a4 = 31"
    print "        a5 = 37"
    print "        a6 = 41"
    print "        a7 = 43"
    print "        a8 = 47"
    print "        a9 = 53"
    print "        a10 = 59"
    print "        a11 = 61"
    print "        iter = 0"
    print "    when iter < iters loop"
    print "        let m0 = step_mix(a0 + iter, a11 + 1)"
    print "        let m1 = step_mix(a3 + m0, a8 + iter)"
    print "        a0 = (a0 + m0 + a6) mod 1000003"
    print "        a1 = (a1 + a2 + m1) mod 1000003"
    print "        a2 = (a2 + a4 + iter) mod 1000003"
    print "        a3 = (a3 + a5 + m0) mod 1000003"
    print "        a4 = (a4 + a7 + m1) mod 1000003"
    print "        a5 = (a5 + a9 + iter) mod 1000003"
    print "        a6 = (a6 + a10 + m0) mod 1000003"
    print "        a7 = (a7 + a11 + m1) mod 1000003"
    print "        a8 = (a8 + a0 + iter) mod 1000003"
    print "        a9 = (a9 + a1 + m0) mod 1000003"
    print "        a10 = (a10 + a2 + m1) mod 1000003"
    print "        a11 = (a11 + a3 + m0 + m1) mod 1000003"
    print "        iter = iter + 1"
    print "    end"
    for (i = 0; i < n_stmts; i++) {
        r = i % 12
        r2 = (i + 5) % 12
        r3 = (i + 9) % 12
        printf "    let t%d = (a%d + a%d + %d) * 3\n", i, r, r2, (i % 97) + 1
        printf "    a%d = (a%d + t%d + a%d) mod 1000003\n", r, r, i, r3
        if (i % 400 == 199) {
            printf "    a%d = step_mix(a%d, a%d)\n", r2, r, r3
        }
    }
    print "    let total = (a0 + a1 + a2 + a3 + a4 + a5 + a6 + a7 + a8 + a9 + a10 + a11) mod 1000003"
    print "    out total"
    print "end."
    print ""
    print "func main():"
    print "    print(stress_large_o0(4))"
    print "end."
}' > "$SRC"

echo "=== Running -O0 Large-Function Register Allocator Scalability Gate ==="

# Verify generated function actually exceeds the historical 8,000-vreg cliff.
"$VIRC" --sysroot "$ROOT" -O0 --dump-mir "$SRC" > "$TMP_DIR/mir.dump" 2>/dev/null
MIR_INSTRS="$(awk '
    /^func stress_large_o0/ { in_fn = 1; next }
    /^func / { in_fn = 0 }
    in_fn && /^    [A-Za-z]/ { n++ }
    END { print n + 0 }
' "$TMP_DIR/mir.dump")"
if [ "$MIR_INSTRS" -lt "$MIN_MIR_INSTRS" ]; then
    echo "FAIL: Generated stress function has $MIR_INSTRS MIR instrs < required $MIN_MIR_INSTRS" >&2
    exit 1
fi
echo "  [INFO] Stress function stress_large_o0 MIR instrs = $MIR_INSTRS (threshold >= $MIN_MIR_INSTRS)"

# Measure -O0 compile wall time and peak RSS.
TIME_LOG="$TMP_DIR/o0.time"
START_S="$(date +%s)"
if [ "$(uname -s)" = "Darwin" ]; then
    /usr/bin/time -l "$VIRC" --sysroot "$ROOT" -O0 "$SRC" -o "$TMP_DIR/bin_o0" >"$TMP_DIR/o0.out" 2>"$TIME_LOG"
    RSS_BYTES="$(awk '/maximum resident set size/ { print $1; exit }' "$TIME_LOG")"
    RSS_MIB=$(( (RSS_BYTES + 1048575) / 1048576 ))
    ELAPSED_STR="$(awk '/ real / { print $1; exit }' "$TIME_LOG")"
elif [ -x /usr/bin/time ]; then
    /usr/bin/time -v "$VIRC" --sysroot "$ROOT" -O0 "$SRC" -o "$TMP_DIR/bin_o0" >"$TMP_DIR/o0.out" 2>"$TIME_LOG"
    RSS_KIB="$(awk -F: '/Maximum resident set size/ { gsub(/^[ \t]+/, "", $2); print $2; exit }' "$TIME_LOG")"
    RSS_MIB=$(( (RSS_KIB + 1023) / 1024 ))
    ELAPSED_STR="$(( $(date +%s) - START_S ))"
else
    RSS_KIB="$(python3 - "$VIRC" "$ROOT" "$SRC" "$TMP_DIR/bin_o0" "$TMP_DIR/o0.out" <<'PY'
import subprocess, sys
try:
    import resource
except ImportError:
    resource = None
virc, root, src, out_bin, out_log = sys.argv[1:6]
with open(out_log, "wb") as f:
    rc = subprocess.call([virc, "--sysroot", root, "-O0", src, "-o", out_bin], stdout=f, stderr=subprocess.STDOUT)
if rc != 0:
    sys.exit(rc)
print(int(resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss) if resource is not None else 0)
PY
)"
    RSS_MIB=$(( (RSS_KIB + 1023) / 1024 ))
    ELAPSED_STR="$(( $(date +%s) - START_S ))"
fi
END_S="$(date +%s)"
ELAPSED_INT=$(( END_S - START_S ))

echo "  [PERF] -O0 compile: elapsed=${ELAPSED_STR}s (wall=${ELAPSED_INT}s <= ${MAX_O0_SECONDS}s), max_rss=${RSS_MIB} MiB (<= ${MAX_O0_RSS_MIB} MiB)"

if [ "$ELAPSED_INT" -gt "$MAX_O0_SECONDS" ]; then
    echo "FAIL: -O0 compile wall time ${ELAPSED_INT}s exceeded budget ${MAX_O0_SECONDS}s" >&2
    exit 1
fi
if [ "$RSS_MIB" -gt "$MAX_O0_RSS_MIB" ]; then
    echo "FAIL: -O0 compile max RSS ${RSS_MIB} MiB exceeded budget ${MAX_O0_RSS_MIB} MiB" >&2
    exit 1
fi

run_bin() {
    local bin_path="$1"
    chmod +x "$bin_path"
    if [ "$(uname -s)" = "Darwin" ] && command -v codesign >/dev/null 2>&1; then
        codesign -s - -f "$bin_path" >/dev/null 2>&1 || true
    fi
    "$bin_path"
}

OUT_O0="$(run_bin "$TMP_DIR/bin_o0")"
EXPECTED_OUTPUT=$(awk -v n="$STMT_COUNT" '
function mix(x,y) { return (x*3+y*5+7)%1000003 }
BEGIN {
    split("11 17 23 29 31 37 41 43 47 53 59 61", initial, " ")
    for (i=0;i<12;i++) a[i]=initial[i+1]
    for (iter=0;iter<4;iter++) {
        m0=mix(a[0]+iter,a[11]+1); m1=mix(a[3]+m0,a[8]+iter)
        a[0]=(a[0]+m0+a[6])%1000003; a[1]=(a[1]+a[2]+m1)%1000003
        a[2]=(a[2]+a[4]+iter)%1000003; a[3]=(a[3]+a[5]+m0)%1000003
        a[4]=(a[4]+a[7]+m1)%1000003; a[5]=(a[5]+a[9]+iter)%1000003
        a[6]=(a[6]+a[10]+m0)%1000003; a[7]=(a[7]+a[11]+m1)%1000003
        a[8]=(a[8]+a[0]+iter)%1000003; a[9]=(a[9]+a[1]+m0)%1000003
        a[10]=(a[10]+a[2]+m1)%1000003; a[11]=(a[11]+a[3]+m0+m1)%1000003
    }
    for(i=0;i<n;i++) {
        r=i%12; r2=(i+5)%12; r3=(i+9)%12
        t=(a[r]+a[r2]+i%97+1)*3
        a[r]=(a[r]+t+a[r3])%1000003
        if(i%400==199) a[r2]=mix(a[r],a[r3])
    }
    for(i=0;i<12;i++) total+=a[i]
    printf "%.0f", total%1000003
}')
if [ "$OUT_O0" != "$EXPECTED_OUTPUT" ]; then
    echo "FAIL: -O0 output '$OUT_O0' != independent scalar oracle '$EXPECTED_OUTPUT'" >&2
    exit 1
fi
echo "  [PASS] -O0 output = $OUT_O0"

for opt in O1 O2 O3; do
    "$VIRC" --sysroot "$ROOT" "-$opt" "$SRC" -o "$TMP_DIR/bin_$opt" >/dev/null
    OUT_OPT="$(run_bin "$TMP_DIR/bin_$opt")"
    if [ "$OUT_OPT" != "$OUT_O0" ]; then
        echo "FAIL: -${opt} output ($OUT_OPT) != -O0 output ($OUT_O0)" >&2
        exit 1
    fi
    echo "  [PASS] -${opt} parity = $OUT_OPT"
done

echo "=== -O0 Large-Function Register Allocator Scalability & Parity Gate PASSED ==="
