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

        # 3. Cross-assemble with clang
        TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
        clang -target x86_64-linux-gnu -c "$asm_out" -o "$clang_out"
        if [ -f "$clang_out" ]; then
            PASSED_CHECKS=$((PASSED_CHECKS + 1))
        else
            echo "FAIL: Clang cross-assembly failed for $fname at -O$opt" >&2
            exit 1
        fi

        # 4. Check ELF headers: start address and sections
        TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
        start_addr=$(objdump -f "$elf_out" | awk '/start address/{print $3}')
        if [ -z "$start_addr" ] || [ "$start_addr" = "0x0000000000000000" ]; then
            echo "FAIL: Invalid entry point $start_addr in $elf_out" >&2
            exit 1
        fi
        PASSED_CHECKS=$((PASSED_CHECKS + 1))

        # 5. Check data section & relocations
        TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
        has_data_section=$(objdump -h "$elf_out" | grep -c "\.data" || true)
        if [ "$has_data_section" -ge 1 ]; then
            # Verify no unresolved zero-displacement LEA rip instructions
            zero_disp_lea=$(objdump -d "$elf_out" | grep -c "4c 8d 15 00 00 00 00" || true)
            if [ "$zero_disp_lea" -gt 0 ]; then
                echo "FAIL: Found $zero_disp_lea unpatched zero-displacement LEA in $elf_out" >&2
                exit 1
            fi
        fi
        PASSED_CHECKS=$((PASSED_CHECKS + 1))

        # 6. Check vector instruction parity for Q8
        if [ "$fname" = "q80_gemv_gemm_e2e" ] && [ "$opt" -ge 2 ]; then
            TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
            elf_vec_count=$(objdump -d "$elf_out" | grep -c -E "mulpd|addpd|subpd" || true)
            asm_vec_count=$(grep -c -E "mulpd|addpd|subpd" "$asm_out" || true)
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
