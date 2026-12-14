#!/usr/bin/env bash
# Quantitative dense-case scaling, x26 callee-saved pruning, Windows ARM64 unwind
# preservation, and mutation negative control oracle for VIRC-ISS-0135 (VIRC-ISS-0136).
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
cd "$root"
compiler=${VIRC:-./bin/virc}

if ! command -v python3 >/dev/null 2>&1; then
    echo "BLOCKED: missing python3"
    exit 77
fi

work=$(mktemp -d "$root/scratch/oracle-case-x26.XXXXXX")
trap 'rm -rf "$work"' EXIT

SRC="tests/external_oracles/bench_case_and_x26.vri"

# 1. Quantitative benchmark at -O1 and -O3 (warmup + 3 reps each)
for opt in -O1 -O3; do
    tag="${opt#-}"
    bin="$work/bench_${tag}"
    "$compiler" --sysroot "$root" "$SRC" "$opt" -o "$bin" >/dev/null
    if [ "$(uname -s)" = Darwin ]; then codesign -s - -f "$bin" >/dev/null 2>&1; fi
    "$bin" > "$work/bench_${tag}.log"
    echo "=== bench_case_and_x26 ($opt) ==="
    cat "$work/bench_${tag}.log"
    grep -Fq "BENCH_CASE_X26_PASS" "$work/bench_${tag}.log"
done

python3 - "$work/bench_O1.log" "$work/bench_O3.log" <<'PY'
import re, statistics, sys

for label, path in [("O1", sys.argv[1]), ("O3", sys.argv[2])]:
    txt = open(path).read()
    cases, ifs, leafs = [], [], []
    for m in re.finditer(r"case_us=\s*(\d+)\s+if_us=\s*(\d+)\s+leaf_us=\s*(\d+)", txt):
        cases.append(int(m.group(1)))
        ifs.append(int(m.group(2)))
        leafs.append(int(m.group(3)))
    assert len(cases) == 3, f"{label}: expected 3 reps, got {len(cases)}"
    c_med = statistics.median(cases)
    i_med = statistics.median(ifs)
    l_med = statistics.median(leafs)
    speedup = i_med / max(c_med, 1)
    print(f"PASS {label}: case_median={c_med/1000:.2f}ms if_median={i_med/1000:.2f}ms speedup={speedup:.2f}x leaf_median={l_med/1000:.2f}ms")
    assert c_med < i_med, f"{label}: dense case ({c_med}us) was not faster than if-chain ({i_med}us)"
PY

# 2. Multi-target assembly & Windows ARM64 .xdata callee-saved unwind preservation controls
"$compiler" --sysroot "$root" "$SRC" -O2 --target macos-arm64 -S -o "$work/arm64.s" >/dev/null
grep -Fq "adr x16," "$work/arm64.s"
grep -Fq "br x16" "$work/arm64.s"
LEAF_MAC=$(awk '/^_benchCaseAndX26\.leafStep:/,/^_benchCaseAndX26\.zigzagCase64:/' "$work/arm64.s")
if printf '%s\n' "$LEAF_MAC" | grep -q "stp x26, x27"; then
    echo "FAIL: macos-arm64 leafStep unexpectedly saved x26, x27" >&2
    exit 1
fi
echo "PASS macos-arm64 O(1) adr+br jump table and pruned leafStep prologue (no stp x26, x27)"

"$compiler" --sysroot "$root" "$SRC" -O2 --target windows-arm64 -S -o "$work/win_arm64.s" >/dev/null
LEAF_WIN=$(awk '/^_benchCaseAndX26\.leafStep:/,/^_benchCaseAndX26\.zigzagCase64:/' "$work/win_arm64.s")
if ! printf '%s\n' "$LEAF_WIN" | grep -q "stp x26, x27"; then
    echo "FAIL: windows-arm64 leafStep failed to preserve x26, x27 for .xdata unwind" >&2
    exit 1
fi
echo "PASS windows-arm64 leafStep preserves full callee-saved pairs (stp x26, x27 present)"

"$compiler" --sysroot "$root" "$SRC" -O2 --target linux-x86_64 -o "$work/x86.elf" >/dev/null
"$compiler" --sysroot "$root" "$SRC" -O2 --target windows-x86_64 -o "$work/win.exe" >/dev/null
if command -v objdump >/dev/null 2>&1; then
    objdump -d --x86-asm-syntax=intel "$work/x86.elf" > "$work/x86.dis"
    objdump -d --x86-asm-syntax=intel "$work/win.exe" > "$work/win.dis"
    grep -q "jmp.*r11" "$work/x86.dis"
    grep -q "jmp.*r11" "$work/win.dis"
    echo "PASS linux-x86_64 ELF & windows-x86_64 PE indirect jmp r11 jump tables verified"
fi

# 3. Negative / mutation control: swap two arms in zigzagCase64 -> MUST fail with exit 61
awk '{if ($0 == "        0: z = 0") print "        0: z = 1"; else if ($0 == "        1: z = 1") print "        1: z = 0"; else print}' "$SRC" > "$work/mutant.vri"
"$compiler" --sysroot "$root" "$work/mutant.vri" -O1 -o "$work/mutant" >/dev/null
if [ "$(uname -s)" = Darwin ]; then codesign -s - -f "$work/mutant" >/dev/null 2>&1; fi
rc=0
"$work/mutant" > "$work/mutant.log" 2>&1 || rc=$?
if [ "$rc" -ne 61 ] || ! grep -Fq "FAIL_CASE_ARM_MISMATCH" "$work/mutant.log"; then
    echo "FAIL: swapped-arm negative control did not fail as expected (rc=$rc)" >&2
    exit 1
fi
echo "PASS negative-control-swapped-arm rejected (exit=61)"
echo "CASE_X26_BENCH_ORACLE_PASS"
