#!/usr/bin/env bash
# Bounded native regressions for VIRC-ISS-0138, VIRC-ISS-0139,
# VIRC-ISS-0140, VIRC-ISS-0141, VIRC-ISS-0142, VIRC-ISS-0143,
# VIRC-ISS-0144, VIRC-ISS-0145 and VIRC-ISS-0041.
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
cd "$root"
compiler=${VIRC:-./bin/virc}
if [ "$(uname -s)-$(uname -m)" != Darwin-arm64 ]; then
    printf '%s\n' 'BLOCKED: perf-hotspots currently requires native macOS ARM64.'
    exit 77
fi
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
jq -e '.success and ([.diagnostics[] | select(.code | test("^W0*302$"))] | length) == 3' "$work/cfa-positive.json" > /dev/null
if perl -e 'alarm 5; exec @ARGV' "$compiler" --sysroot "$root" -O1 --check "$negative" > "$work/cfa-negative.json"; then
    echo 'FAIL: duplicate or foreign isolate name accepted'
    exit 1
else
    test "$?" -eq 1
fi
jq -e '(.success | not) and ([.diagnostics[] | select(.code == "E3071")] | length) == 2' "$work/cfa-negative.json" > /dev/null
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

perl -e 'alarm 10; exec @ARGV' "$compiler" --sysroot "$root" -O2 -S \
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
