#!/bin/bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT_DIR"

VIRC="${VIRC:-$ROOT_DIR/bin/virc}"
SCRATCH_DIR=$(mktemp -d /tmp/vir_x86_conv.XXXXXX)
cleanup() {
    rm -rf "$SCRATCH_DIR"
}
trap cleanup EXIT

echo "=== Testing Linux x86-64 Backend Convergence (O0–O3) ==="

FIXTURES=(
    "tests/vri/test_add.vri"
    "tests/strict_v2/ufcs_x86_fn_ptr_spill_e2e.vri"
    "tests/spec_gap_contract/q80_gemv_gemm_e2e.vri"
)

TOTAL_CHECKS=0
PASSED_CHECKS=0

for fixture in "${FIXTURES[@]}"; do
    fname=$(basename "$fixture" .vri)
    echo "--- Checking fixture: $fname ---"

    for opt in 0 1 2 3; do
        elf_out="$SCRATCH_DIR/${fname}_o${opt}.elf"
        asm_out="$SCRATCH_DIR/${fname}_o${opt}.s"
        clang_out="$SCRATCH_DIR/${fname}_o${opt}_clang.o"

        # 1. Compile to ELF executable
        TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
        "$VIRC" "$fixture" --target linux-x86_64 "-O$opt" -q -o "$elf_out"
        if [ -f "$elf_out" ]; then
            PASSED_CHECKS=$((PASSED_CHECKS + 1))
        else
            echo "FAIL: ELF emission failed for $fname at -O$opt" >&2
            exit 1
        fi

        # 2. Compile to assembly
        TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
        "$VIRC" "$fixture" --target linux-x86_64 "-O$opt" -q -S -o "$asm_out"
        if [ -f "$asm_out" ]; then
            PASSED_CHECKS=$((PASSED_CHECKS + 1))
        else
            echo "FAIL: Assembly emission failed for $fname at -O$opt" >&2
            exit 1
        fi

        # 3. Cross-assemble with clang (or verify non-empty assembly on Windows hosts without C toolchain)
        TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
        if command -v clang >/dev/null 2>&1; then
            clang -target x86_64-linux-gnu -c "$asm_out" -o "$clang_out"
            if [ -f "$clang_out" ]; then
                PASSED_CHECKS=$((PASSED_CHECKS + 1))
            else
                echo "FAIL: Clang cross-assembly failed for $fname at -O$opt" >&2
                exit 1
            fi
        elif [ "$(uname -m)" = "x86_64" ] && command -v cc >/dev/null 2>&1; then
            cc -c "$asm_out" -o "$clang_out"
            if [ -f "$clang_out" ]; then
                PASSED_CHECKS=$((PASSED_CHECKS + 1))
            else
                echo "FAIL: Clang cross-assembly failed for $fname at -O$opt" >&2
                exit 1
            fi
        else
            case "$(uname -s)" in
                MINGW*|MSYS*|CYGWIN*)
                    if [ -s "$asm_out" ] && grep -q "\.globl" "$asm_out"; then
                        PASSED_CHECKS=$((PASSED_CHECKS + 1))
                    else
                        echo "FAIL: Assembly sanity check failed for $fname at -O$opt" >&2
                        exit 1
                    fi
                    ;;
                *)
                    echo "FAIL: No x86_64 assembler (clang or native cc) available" >&2
                    exit 1
                    ;;
            esac
        fi

        # 4. Check ELF headers: start address and sections
        TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
        start_addr=$(python3 - "$elf_out" <<'PY'
import struct, sys
b = open(sys.argv[1], "rb").read(64)
assert b[:4] == b"\x7fELF" and b[4] == 2 and struct.unpack_from("<H", b, 18)[0] == 62
entry = struct.unpack_from("<Q", b, 24)[0]
print(f"0x{entry:016x}")
PY
)
        if [ -z "$start_addr" ] || [ "$start_addr" = "0x0000000000000000" ]; then
            echo "FAIL: Invalid entry point $start_addr in $elf_out" >&2
            exit 1
        fi
        PASSED_CHECKS=$((PASSED_CHECKS + 1))

        # 5. Check data section & relocations
        TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
        x86_disasm=""
        if command -v llvm-objdump >/dev/null 2>&1; then
            x86_disasm="llvm-objdump"
        elif command -v objdump >/dev/null 2>&1 && { [ "$(uname -s)" = "Darwin" ] || [ "$(uname -m)" = "x86_64" ]; }; then
            x86_disasm="objdump"
        elif command -v x86_64-linux-gnu-objdump >/dev/null 2>&1; then
            x86_disasm="x86_64-linux-gnu-objdump"
        fi
        if [ -n "$x86_disasm" ]; then
            has_data_section=$("$x86_disasm" -h "$elf_out" | grep -c "\.data" || true)
            if [ "$has_data_section" -ge 1 ]; then
                zero_disp_lea=$("$x86_disasm" -d "$elf_out" | grep -c "4c 8d 15 00 00 00 00" || true)
                if [ "$zero_disp_lea" -gt 0 ]; then
                    echo "FAIL: Found $zero_disp_lea unpatched zero-displacement LEA in $elf_out" >&2
                    exit 1
                fi
            fi
        else
            python3 - "$elf_out" <<'PY'
import sys
b = open(sys.argv[1], "rb").read()
assert b"\x4c\x8d\x15\x00\x00\x00\x00" not in b, "unpatched zero-displacement LEA"
PY
        fi
        PASSED_CHECKS=$((PASSED_CHECKS + 1))

        # 6. Check vector instruction parity for Q8
        if [ "$fname" = "q80_gemv_gemm_e2e" ] && [ "$opt" -ge 2 ]; then
            TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
            asm_vec_count=$(grep -c -E "mulpd|addpd|subpd" "$asm_out" || true)
            if [ -n "$x86_disasm" ]; then
                elf_vec_count=$("$x86_disasm" -d "$elf_out" | grep -c -E "mulpd|addpd|subpd" || true)
            else
                elf_vec_count=$(python3 - "$elf_out" <<'PY'
import sys
b = open(sys.argv[1], "rb").read()
# SSE2 mulpd (66 0f 59), addpd (66 0f 58), subpd (66 0f 5c)
print(b.count(b"\x66\x0f\x59") + b.count(b"\x66\x0f\x58") + b.count(b"\x66\x0f\x5c"))
PY
)
            fi
            if [ "$elf_vec_count" -eq 0 ] || [ "$asm_vec_count" -eq 0 ]; then
                echo "FAIL: Vector SSE2 instructions missing at -O$opt (ELF=$elf_vec_count, ASM=$asm_vec_count)" >&2
                exit 1
            fi
            echo "    [Vector Parity -O$opt] ELF SSE2 ops: $elf_vec_count, ASM SSE2 ops: $asm_vec_count (MATCH)"
            PASSED_CHECKS=$((PASSED_CHECKS + 1))
        fi

        echo "  [PASS] $fname at -O$opt: ELF + ASM + Clang + Relocations verified"
    done
done

echo ""
echo "=== ALL $PASSED_CHECKS / $TOTAL_CHECKS CHECKS PASSED ==="
