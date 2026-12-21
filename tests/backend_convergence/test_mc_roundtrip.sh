#!/bin/bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT_DIR"
VIRC=${VIRC:-./bin/virc}

COV_MANIFEST="$ROOT_DIR/tests/backend_convergence/coverage_manifest.tsv"

if [ ! -f "$COV_MANIFEST" ]; then
    echo "FAIL: coverage manifest not found at $COV_MANIFEST" >&2
    exit 1
fi

echo "Verifying coverage manifest schema and integrity..."
seen_opcodes=""
row_count=0
while IFS=$'\t' read -r opc_name opc_id arch has_ver has_enc has_print status; do
    [[ "$opc_name" =~ ^#.*$ ]] && continue
    [ -z "$opc_name" ] && continue

    row_count=$((row_count + 1))

    # Check duplicate opcode name
    if echo "$seen_opcodes" | grep -qw "$opc_name"; then
        echo "FAIL: duplicate opcode name in coverage manifest: $opc_name" >&2
        exit 1
    fi
    seen_opcodes="$seen_opcodes $opc_name"

    # Verify coverage flags are 1
    if [ "$has_ver" != "1" ] || [ "$has_enc" != "1" ] || [ "$has_print" != "1" ]; then
        echo "FAIL: incomplete coverage for opcode $opc_name (ver=$has_ver, enc=$has_enc, print=$has_print)" >&2
        exit 1
    fi
done < "$COV_MANIFEST"

if [ "$row_count" -lt 90 ]; then
    echo "FAIL: coverage manifest has fewer rows than expected ($row_count)" >&2
    exit 1
fi
echo "PASS: coverage manifest verified ($row_count registered opcodes with total verifier+encoder+printer coverage)"

echo "Compiling and running native MCModule roundtrip test..."
"$VIRC" tests/backend_convergence/test_mc_roundtrip.vri -o bin/test_mc_roundtrip >/dev/null 2>&1
./bin/test_mc_roundtrip
test ! -e scratch/vir-0073-elf-invalid-should-not-exist

echo "Checking RISC-V scalar direct ELF and assembly at O0-O3..."
riscv_work=$(mktemp -d "$ROOT_DIR/scratch/vir-riscv-sltu.XXXXXX")
cleanup_riscv() {
    result=$?
    if [ "$result" -eq 0 ]; then
        rm -f "$riscv_work"/*
        rmdir "$riscv_work"
    else
        echo "RISC-V scalar evidence retained at $riscv_work" >&2
    fi
}
trap cleanup_riscv EXIT
for opt in 0 1 2 3; do
    "$VIRC" "-O$opt" tests/vri/test_add.vri --target linux-riscv64 \
        -o "$riscv_work/test_add_O$opt.elf" > "$riscv_work/O$opt.elf.log" 2>&1
    "$VIRC" "-O$opt" tests/vri/test_add.vri --target linux-riscv64 \
        -S -o "$riscv_work/test_add_O$opt.s" > "$riscv_work/O$opt.asm.log" 2>&1
    test -s "$riscv_work/test_add_O$opt.elf"
    test -s "$riscv_work/test_add_O$opt.s"
    if command -v file >/dev/null 2>&1; then
        file "$riscv_work/test_add_O$opt.elf" | grep -E -q 'ELF 64-bit.*RISC-V, double-float ABI'
    else
        python3 - "$riscv_work/test_add_O$opt.elf" <<'PY'
import struct, sys
b = open(sys.argv[1], "rb").read(64)
assert b[:4] == b"\x7fELF" and b[4] == 2 and b[5] == 1, "not ELF64 LE"
e_machine = struct.unpack_from("<H", b, 18)[0]
e_flags = struct.unpack_from("<I", b, 48)[0]
assert e_machine == 243, f"expected RISC-V (243), got {e_machine}"
assert (e_flags & 0x6) == 0x4, f"expected double-float ABI (0x4), got {hex(e_flags)}"
PY
    fi
    grep -E -q '^[[:space:]]*sltu ' "$riscv_work/test_add_O$opt.s"
done
echo "PASS: RISC-V scalar direct ELF and assembly O0-O3 retain SLTU"

echo "Compiling and running native ARM64 branch relaxation test across -O0..-O3..."
for opt in -O0 -O1 -O2 -O3; do
    "$VIRC" "$opt" tests/backend_convergence/test_arm64_branch_relaxation.vri -o bin/test_arm64_branch_relaxation >/dev/null 2>&1
    ./bin/test_arm64_branch_relaxation
done
rm -f bin/test_arm64_branch_relaxation

if [ "$(uname -s)" = Darwin ] && [ "$(uname -m)" = arm64 ]; then
    VIRC="$VIRC" bash tests/backend_convergence/test_arm64_branch_execution.sh
fi

echo "PASS: MCModule roundtrip and mutation tests complete"
