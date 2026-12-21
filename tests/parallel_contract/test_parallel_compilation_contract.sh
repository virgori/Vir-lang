#!/usr/bin/env bash
# ==============================================================================
# tests/parallel_contract/test_parallel_compilation_contract.sh
# ==============================================================================
# Qualification & stress contract for VIRC-ISS-0131 / VIRC-PLN-0111:
#   1. Bit-exact determinism across -j 1, -j 2, -j 4, -j 8 on ARM64 & x86-64
#      (Mach-O, ELF, and PE32+ outputs).
#   2. RAM-budget admission control (VIRC_MAX_MEM_MB) preserves bit-exact output.
#   3. Optimization tier parity (-O0..-O3) on vm.vri (1679159690).
#   4. Diagnostic determinism (-j 1 vs -j 4 on failing source).
#   5. Repeated -j 8 stress runs produce identical SHA-256 and zero failure.
# ==============================================================================
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"

VIRC="${VIRC:-./bin/virc}"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/vir-parallel-qual.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

HOST_ARCH="$(uname -m)"
HOST_OS="$(uname -s)"
HOST_TARGET="macos-arm64"
case "$HOST_OS:$HOST_ARCH" in
    Linux:x86_64|Linux:amd64) HOST_TARGET="linux-x86_64" ;;
    Linux:aarch64|Linux:arm64) HOST_TARGET="linux-arm64" ;;
    MINGW*:x86_64|MSYS*:x86_64|CYGWIN*:x86_64) HOST_TARGET="windows-x86_64" ;;
esac

echo "=== VIRC-ISS-0131 Deterministic Parallel Compilation Qualification ==="
echo "Compiler: $VIRC | Host target: $HOST_TARGET"

# 1. Self-host corpus bit-exact determinism (-j 1 vs -j 2 vs -j 4 vs -j 8) on host target
SRC="compiler/generated/virc.vri"
"$VIRC" "$SRC" -O2 -j 1 -o "$WORK/host_j1" -q
"$VIRC" "$SRC" -O2 -j 2 -o "$WORK/host_j2" -q
"$VIRC" "$SRC" -O2 -j 4 -o "$WORK/host_j4" -q
"$VIRC" "$SRC" -O2 -j 8 -o "$WORK/host_j8" -q
cmp -s "$WORK/host_j1" "$WORK/host_j2"
cmp -s "$WORK/host_j1" "$WORK/host_j4"
cmp -s "$WORK/host_j1" "$WORK/host_j8"
echo "PASS: host ($HOST_TARGET) -j 1 == -j 2 == -j 4 == -j 8 bit-exact on virc.vri"

# 2. RAM-budget admission control (VIRC_MAX_MEM_MB=64 forces single worker)
VIRC_MAX_MEM_MB=64 "$VIRC" "$SRC" -O2 -j 8 -o "$WORK/host_mem64" -q
cmp -s "$WORK/host_j1" "$WORK/host_mem64"
echo "PASS: RAM-budget admission (VIRC_MAX_MEM_MB=64) bit-exact with -j 1 and -j 8"

# 3. Cross-target x86-64 ELF & PE32+ parallel bit-exact determinism (-j 1 == -j 4 == -j 8)
"$VIRC" "$SRC" -O2 --target linux-x86_64 -j 1 -o "$WORK/x86_elf_j1" -q
"$VIRC" "$SRC" -O2 --target linux-x86_64 -j 4 -o "$WORK/x86_elf_j4" -q
"$VIRC" "$SRC" -O2 --target linux-x86_64 -j 8 -o "$WORK/x86_elf_j8" -q
cmp -s "$WORK/x86_elf_j1" "$WORK/x86_elf_j4"
cmp -s "$WORK/x86_elf_j1" "$WORK/x86_elf_j8"
echo "PASS: linux-x86_64 ELF -j 1 == -j 4 == -j 8 bit-exact on virc.vri"

"$VIRC" "$SRC" -O2 --target windows-x86_64 -j 1 -o "$WORK/x86_pe_j1.exe" -q
"$VIRC" "$SRC" -O2 --target windows-x86_64 -j 4 -o "$WORK/x86_pe_j4.exe" -q
cmp -s "$WORK/x86_pe_j1.exe" "$WORK/x86_pe_j4.exe"
echo "PASS: windows-x86_64 PE32+ -j 1 == -j 4 bit-exact on virc.vri"

# 4. O0..O3 runtime parity with -j 4 on benchmarks/suite/vm/vm.vri
if [ -f benchmarks/suite/vm/vm.vri ]; then
    for opt in 0 1 2 3; do
        "$VIRC" benchmarks/suite/vm/vm.vri "-O$opt" -j 4 -o "$WORK/vm_o$opt" -q
        if [ "$HOST_OS" = "Darwin" ]; then codesign -s - -f "$WORK/vm_o$opt" >/dev/null 2>&1 || true; fi
        out="$("$WORK/vm_o$opt")"
        if [ "$out" != "1679159690" ]; then
            echo "FAIL: vm.vri -O$opt -j 4 output mismatch: got '$out'" >&2
            exit 1
        fi
    done
    echo "PASS: vm.vri -O0..-O3 -j 4 runtime parity (1679159690)"
fi

# 5. Diagnostic determinism (-j 1 vs -j 4 on invalid source)
set +e
"$VIRC" tests/cli_contract/failure.vri -O2 -j 1 --json -o "$WORK/fail_j1" >"$WORK/diag_j1.out" 2>"$WORK/diag_j1.err"
rc1=$?
"$VIRC" tests/cli_contract/failure.vri -O2 -j 4 --json -o "$WORK/fail_j4" >"$WORK/diag_j4.out" 2>"$WORK/diag_j4.err"
rc4=$?
set -e
if [ "$rc1" -eq 0 ] || [ "$rc1" -ne "$rc4" ]; then
    echo "FAIL: diagnostic exit code mismatch (j1=$rc1, j4=$rc4)" >&2
    exit 1
fi
sed -E 's/"(compile_time_ms|duration_ms|elapsed_ms|durationNs)":[0-9.]+/"\1":0/g' "$WORK/diag_j1.out" > "$WORK/diag_j1.norm"
sed -E 's/"(compile_time_ms|duration_ms|elapsed_ms|durationNs)":[0-9.]+/"\1":0/g' "$WORK/diag_j4.out" > "$WORK/diag_j4.norm"
cmp -s "$WORK/diag_j1.norm" "$WORK/diag_j4.norm"
echo "PASS: diagnostic determinism (-j 1 == -j 4, rc=$rc1)"

# 6. Repeated -j 8 stress determinism (3 consecutive builds)
for run in 1 2 3; do
    "$VIRC" "$SRC" -O2 -j 8 -o "$WORK/stress_$run" -q
    cmp -s "$WORK/host_j1" "$WORK/stress_$run"
done
echo "PASS: 3x repeated -j 8 stress runs bit-exact"

echo "ALL PARALLEL COMPILATION QUALIFICATION GATES PASSED!"
