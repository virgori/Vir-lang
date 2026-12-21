#!/usr/bin/env bash
# Bounded native regressions for VIRC-ISS-0138, VIRC-ISS-0139,
# VIRC-ISS-0140, VIRC-ISS-0141, VIRC-ISS-0142, VIRC-ISS-0143,
# VIRC-ISS-0144, VIRC-ISS-0145, VIRC-ISS-0155 and VIRC-ISS-0041.
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
cd "$root"
compiler=${VIRC:-./bin/virc}
case "$(uname -s)-$(uname -m)" in
    Darwin-arm64|Linux-aarch64|Linux-x86_64) ;;
    *)
        printf '%s\n' 'BLOCKED: perf-hotspots currently requires native macOS ARM64 or Linux ARM64/x86_64.'
        exit 77
        ;;
esac
work=$(mktemp -d "${TMPDIR:-/tmp}/vir-perf-hotspots.XXXXXX")
trap 'rm -rf "$work"' EXIT

perl -e 'alarm 8; exec @ARGV' "$compiler" --sysroot "$root" -O0 \
    compiler/tests/borrowScopeIdentityProbe.vri -o "$work/borrow-scope-probe" > "$work/compile.log" 2>&1 || {
    cat "$work/compile.log"
    exit 1
}
perl -e 'alarm 3; exec @ARGV' "$work/borrow-scope-probe" > "$work/borrow-scope.log"
cat "$work/borrow-scope.log"
grep -qx 'BORROW_SCOPE_IDENTITY_OK' "$work/borrow-scope.log"
perl -e 'alarm 5; exec @ARGV' "$compiler" --sysroot "$root" -O1 \
    tests/perf_contract/borrow_scope_reentry.vri -o "$work/borrow-scope-reentry" > "$work/compile.log" 2>&1 || {
    cat "$work/compile.log"
    exit 1
}
result=$(perl -e 'alarm 3; exec @ARGV' "$work/borrow-scope-reentry")
test "$result" = 16
printf '%s\n' 'PASS VIRC-ISS-0143 scope identity, nested re-entry and bounded index work'

perl -e 'alarm 8; exec @ARGV' "$compiler" --sysroot "$root" -O0 \
    compiler/tests/mirDominatorProbe.vri -o "$work/dominator-probe" > "$work/compile.log" 2>&1 || {
    cat "$work/compile.log"
    exit 1
}
perl -e 'alarm 3; exec @ARGV' "$work/dominator-probe" > "$work/dominator.log"
awk '/^work / || /^MIR_DOMINATOR_/ { print }' "$work/dominator.log"
grep -qx 'MIR_DOMINATOR_PARITY_OK' "$work/dominator.log"
grep -qx 'MIR_DOMINATOR_WORK_OK' "$work/dominator.log"
printf '%s\n' 'PASS VIRC-ISS-0142 MIR dominator and SSA parity with bounded solver work'

perl -e 'alarm 8; exec @ARGV' "$compiler" --sysroot "$root" -O0 \
    compiler/tests/mirLoopLookupProbe.vri -o "$work/loop-lookup-probe" > "$work/compile.log" 2>&1 || {
    cat "$work/compile.log"
    exit 1
}
perl -e 'alarm 3; exec @ARGV' "$work/loop-lookup-probe" > "$work/loop-lookup.log"
awk '/^work / || /^MIR_LOOP_LOOKUP_/ { print }' "$work/loop-lookup.log"
grep -qx 'MIR_LOOP_LOOKUP_PARITY_OK' "$work/loop-lookup.log"
grep -qx 'MIR_LOOP_LOOKUP_WORK_OK' "$work/loop-lookup.log"
printf '%s\n' 'PASS VIRC-ISS-0145 MIR LICM and IVSR O(1) block lookup parity and linear work'

perl -e 'alarm 8; exec @ARGV' "$compiler" --sysroot "$root" -O0 \
    compiler/tests/lirCfgLivenessProbe.vri -o "$work/lir-liveness-probe" > "$work/compile.log" 2>&1 || {
    cat "$work/compile.log"
    exit 1
}
perl -e 'alarm 3; exec @ARGV' "$work/lir-liveness-probe" > "$work/lir-liveness.log"
awk '/^work / || /^LIR_CFG_LIVENESS_/ { print }' "$work/lir-liveness.log"
grep -qx 'LIR_CFG_LIVENESS_PARITY_OK' "$work/lir-liveness.log"
grep -qx 'LIR_CFG_LIVENESS_WORK_OK' "$work/lir-liveness.log"
printf '%s\n' 'PASS VIRC-ISS-0144 sparse LIR CFG liveness parity, linear work and scratch budget'

perl -e 'alarm 8; exec @ARGV' "$compiler" --sysroot "$root" -O0 \
    compiler/tests/semanticCfaNameProbe.vri -o "$work/cfa-probe" > "$work/compile.log" 2>&1 || {
    cat "$work/compile.log"
    exit 1
}
perl -e 'alarm 3; exec @ARGV' "$work/cfa-probe" > "$work/cfa.log"
cat "$work/cfa.log"
grep -qx 'SEMANTIC_CFA_NAME_OK' "$work/cfa.log"

positive=tests/perf_contract/cfa_error_flow_reuse.vri
negative=tests/perf_contract/cfa_error_flow_isolate_rejected.vri
perl -e 'alarm 5; exec @ARGV' "$compiler" --sysroot "$root" -O1 --check "$positive" > "$work/cfa-positive.json"
python3 - "$work/cfa-positive.json" <<'PY'
import json, re, sys
d = json.load(open(sys.argv[1]))
assert d.get("success") is True
w = [x for x in d.get("diagnostics", []) if re.match(r"^W0*302$", str(x.get("code", "")))]
assert len(w) == 3, f"expected 3 W302, got {len(w)}"
PY
if perl -e 'alarm 5; exec @ARGV' "$compiler" --sysroot "$root" -O1 --check "$negative" > "$work/cfa-negative.json"; then
    echo 'FAIL: duplicate or foreign isolate name accepted'
    exit 1
else
    test "$?" -eq 1
fi
python3 - "$work/cfa-negative.json" <<'PY'
import json, sys
d = json.load(open(sys.argv[1]))
assert not d.get("success")
e = [x for x in d.get("diagnostics", []) if x.get("code") == "E3071"]
assert len(e) == 2, f"expected 2 E3071, got {len(e)}"
PY
perl -e 'alarm 5; exec @ARGV' "$compiler" --sysroot "$root" -O1 "$positive" -o "$work/cfa-positive" > "$work/compile.log" 2>&1 || {
    cat "$work/compile.log"
    exit 1
}
perl -e 'alarm 3; exec @ARGV' "$work/cfa-positive" > "$work/cfa.out"
printf '17\n8\n2\n' > "$work/cfa.expected"
cmp "$work/cfa.expected" "$work/cfa.out"
printf '%s\n' 'PASS VIRC-ISS-0141 ordered name growth, isolate checks and retry diagnostics'

perl -e 'alarm 8; exec @ARGV' "$compiler" --sysroot "$root" -O0 \
    compiler/tests/semanticScopeLookupProbe.vri -o "$work/scope-probe" > "$work/compile.log" 2>&1 || {
    cat "$work/compile.log"
    exit 1
}
perl -e 'alarm 3; exec @ARGV' "$work/scope-probe" > "$work/scope.log"
cat "$work/scope.log"
grep -qx 'SEMANTIC_SCOPE_LOOKUP_OK' "$work/scope.log"
printf '%s\n' 'PASS VIRC-ISS-0140 local lookup order, scope isolation and bounded index growth'

perl -e 'alarm 8; exec @ARGV' "$compiler" --sysroot "$root" -O0 \
    compiler/tests/ircSpillQueueProbe.vri -o "$work/spill-probe" > "$work/compile.log" 2>&1 || {
    cat "$work/compile.log"
    exit 1
}
perl -e 'alarm 3; exec @ARGV' "$work/spill-probe" > "$work/spill.log"
cat "$work/spill.log"
grep -qx 'IRC_SPILL_QUEUE_OK' "$work/spill.log"
grep -qx 'spill-queue-work 384 18720' "$work/spill.log"
printf '%s\n' 'PASS VIRC-ISS-0139 indexed spill order and bounded pending work'

perl -e 'alarm 15; exec @ARGV' "$compiler" --sysroot "$root" -O0 \
    compiler/tests/performancePassProbe.vri -o "$work/pass-probe" > "$work/compile.log" 2>&1 || {
    cat "$work/compile.log"
    exit 1
}
perl -e 'alarm 6; exec @ARGV' "$work/pass-probe" > "$work/pass.log"
cat "$work/pass.log"
awk '
    /^1200$/ { large = 1 }
    large && /^(constant-propagation|copy-propagation|local-cse) [0-9]+$/ {
        if ($2 <= 0 || seen[$1]++) bad = 1
        ns += $2
        count++
    }
    /^PERFORMANCE_PASS_PROBE_OK$/ { ok = 1 }
    END { exit !(ok && !bad && count == 3 && ns <= 150000000) }
' "$work/pass.log"
printf '%s\n' 'PASS VIRC-ISS-0138 scalar pass work and redefinition/phi checks'

for opt in -O0 -O1 -O2 -O3; do
    perl -e 'alarm 10; exec @ARGV' "$compiler" --sysroot "$root" "$opt" \
        compiler/tests/arm64ScalarStrength.vri -o "$work/arm64" > "$work/compile.log" 2>&1 || {
        cat "$work/compile.log"
        exit 1
    }
    result=$(perl -e 'alarm 3; exec @ARGV' "$work/arm64")
    test "$result" = ARM64_SCALAR_STRENGTH_OK
    printf 'PASS VIRC-ISS-0041 ARM64 signed division, word load and select semantics %s\n' "$opt"
done

perl -e 'alarm 10; exec @ARGV' "$compiler" --sysroot "$root" -O2 --target macos-arm64 -S \
    compiler/tests/arm64ScalarStrength.vri -o "$work/arm64.s" > "$work/compile.log" 2>&1 || {
    cat "$work/compile.log"
    exit 1
}
awk '
    /^\.globl / { scope = "" }
    /^_guardedChoice:$/ { scope = "pure" }
    /^_effectfulChoice:$/ { scope = "effectful" }
    scope == "pure" && /^[[:space:]]+csel[[:space:]]/ { selected = 1 }
    scope == "effectful" && /^[[:space:]]+csel[[:space:]]/ { speculative = 1 }
    scope == "effectful" && /^[[:space:]]+bl _recordSelectedArm$/ { guarded = 1 }
    END { exit !(selected && guarded && !speculative) }
' "$work/arm64.s"
printf '%s\n' 'PASS VIRC-ISS-0041 ARM64 CSEL applied only to the pure diamond'

# VIRC-ISS-0155: Parallel Semantic Pass 6 deterministic -j 1 vs -j 4 parity
# (>= 160 top-level functions activates POSIX COW parallel Pass 6).
perl -e '
print "enum P6Mode:\n    Alpha\n    Beta\nend.\n\n";
print "func p6UseMode(m: P6Mode) -> int:\n    if m == P6Mode.Alpha do out 1 end\n    out 2\nend.\n\n";
for my $i (0..159) {
    my $m = ($i % 2 == 0) ? "P6Mode.Alpha" : "P6Mode.Beta";
    print "func p6Fn$i(x: int, y: int) -> int:\n";
    print "    var acc: int = x + y + $i\n";
    print "    if (x > 0) & (y >= 0) do\n";
    print "        acc = acc + p6UseMode($m)\n";
    print "    end\n";
    print "    out acc\n";
    print "end.\n\n";
}
print "func main():\n    var total: int = 0\n";
for my $i (0..159) {
    print "    total = total + p6Fn$i(1, 2)\n";
}
print "    if total == 13440 do\n        print(\"PASS6_PARALLEL_PARITY_OK\")\n    else\n        print(total)\n    end\nend.\n";
' > "$work/pass6_par_parity.vri"
perl -e 'alarm 10; exec @ARGV' "$compiler" --sysroot "$root" -O2 -j 1 \
    "$work/pass6_par_parity.vri" -o "$work/pass6_j1" > "$work/compile.log" 2>&1 || {
    cat "$work/compile.log"
    exit 1
}
perl -e 'alarm 10; exec @ARGV' "$compiler" --sysroot "$root" -O2 -j 4 \
    "$work/pass6_par_parity.vri" -o "$work/pass6_j4" > "$work/compile.log" 2>&1 || {
    cat "$work/compile.log"
    exit 1
}
cmp -s "$work/pass6_j1" "$work/pass6_j4"
result=$(perl -e 'alarm 3; exec @ARGV' "$work/pass6_j4")
test "$result" = PASS6_PARALLEL_PARITY_OK

perl -e '
for my $i (0..159) {
    print "func p6Err$i(x: int) -> int:\n";
    if ($i == 5 || $i == 80 || $i == 155) {
        print "    var bad: int = \"oops_$i\"\n";
    }
    print "    out x + $i\n";
    print "end.\n\n";
}
print "func main():\n    let _v = p6Err0(1)\nend.\n";
' > "$work/pass6_par_diag.vri"
if perl -e 'alarm 10; exec @ARGV' "$compiler" --sysroot "$root" --check -j 1 \
    "$work/pass6_par_diag.vri" > "$work/pass6_diag_j1.json"; then
    echo 'FAIL: pass6_par_diag unexpectedly succeeded at -j 1'
    exit 1
fi
if perl -e 'alarm 10; exec @ARGV' "$compiler" --sysroot "$root" --check -j 4 \
    "$work/pass6_par_diag.vri" > "$work/pass6_diag_j4.json"; then
    echo 'FAIL: pass6_par_diag unexpectedly succeeded at -j 4'
    exit 1
fi
python3 - "$work/pass6_diag_j1.json" "$work/pass6_diag_j4.json" <<'PY'
import json, sys
d1 = json.load(open(sys.argv[1]))
d4 = json.load(open(sys.argv[2]))
keys = ("success", "error_count", "warning_count", "diagnostics")
n1 = {k: d1.get(k) for k in keys}
n4 = {k: d4.get(k) for k in keys}
assert n1 == n4, f"j1 != j4 diagnostics: {n1} != {n4}"
assert not d4.get("success")
e = [x for x in d4.get("diagnostics", []) if x.get("code") == "E3007"]
assert len(e) == 3, f"expected 3 E3007, got {len(e)}"
PY
printf '%s\n' 'PASS VIRC-ISS-0155 parallel Pass 6 bit-exact -j 1 vs -j 4 binary and diagnostic parity'
