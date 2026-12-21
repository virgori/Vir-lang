#!/bin/bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT_DIR"
VIRC=${VIRC:-"$ROOT_DIR/bin/virc"}
SRC="$ROOT_DIR/tests/backend_convergence/test_case_jump_table.vri"
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

# 1. Native execution parity across -O0, -O1, -O2, -O3
for opt in -O0 -O1 -O2 -O3; do
    BIN="$TMP_DIR/jt_${opt#-}"
    "$VIRC" "$SRC" "$opt" -o "$BIN" >/dev/null
    OUT=$("$BIN")
    if ! printf '%s\n' "$OUT" | grep -q "PASS: case jump table and callee-saved pruning"; then
        echo "FAIL: test_case_jump_table failed at $opt: $OUT" >&2
        exit 1
    fi
done

# 2. ARM64 assembly checks: O(1) jump table + pruned callee-saved prologue on non-Windows ARM64
"$VIRC" "$SRC" -O2 --target macos-arm64 -S -o "$TMP_DIR/jt_arm64.s" >/dev/null
if ! grep -q "adr x16," "$TMP_DIR/jt_arm64.s" || ! grep -q "br x16" "$TMP_DIR/jt_arm64.s"; then
    echo "FAIL: macos-arm64 missing O(1) adr+br jump table" >&2
    exit 1
fi
LEAF_ASM=$(awk '/^_test_case_jump_table\.leafAdd:/,/^_test_case_jump_table\.zigzag64:/' "$TMP_DIR/jt_arm64.s")
if printf '%s\n' "$LEAF_ASM" | grep -q "stp x26, x27"; then
    echo "FAIL: macos-arm64 leafAdd unnecessarily saved x26, x27" >&2
    exit 1
fi

# 3. Windows ARM64 must preserve all 4 callee-saved pairs for fixed .xdata unwind records
"$VIRC" "$SRC" -O2 --target windows-arm64 -S -o "$TMP_DIR/jt_win_arm64.s" >/dev/null
WIN_LEAF_ASM=$(awk '/^_test_case_jump_table\.leafAdd:/,/^_test_case_jump_table\.zigzag64:/' "$TMP_DIR/jt_win_arm64.s")
if ! printf '%s\n' "$WIN_LEAF_ASM" | grep -q "stp x26, x27"; then
    echo "FAIL: windows-arm64 did not preserve full x20..x27 unwind save pairs" >&2
    exit 1
fi

# 4. x86_64 ELF & Windows x86_64 PE32+ codegen + O(1) jump table verification
"$VIRC" "$SRC" -O2 --target linux-x86_64 -o "$TMP_DIR/jt_x86.elf" >/dev/null
"$VIRC" "$SRC" -O2 --target windows-x86_64 -o "$TMP_DIR/jt_win.exe" >/dev/null
check_x86_jmp_r11() {
    local bin="$1"
    local label="$2"
    local dis="$3"
    if command -v llvm-objdump >/dev/null 2>&1; then
        llvm-objdump -d --x86-asm-syntax=intel "$bin" > "$dis" 2>/dev/null && grep -q "jmp.*r11" "$dis" && return 0
    fi
    if [ "$(uname -s)" = "Darwin" ] && command -v objdump >/dev/null 2>&1; then
        objdump -d --x86-asm-syntax=intel "$bin" > "$dis" 2>/dev/null && grep -q "jmp.*r11" "$dis" && return 0
    fi
    if [ "$(uname -m)" = "x86_64" ] && command -v objdump >/dev/null 2>&1; then
        objdump -d -M intel "$bin" > "$dis" 2>/dev/null && grep -q "jmp.*r11" "$dis" && return 0
    fi
    if command -v x86_64-linux-gnu-objdump >/dev/null 2>&1; then
        x86_64-linux-gnu-objdump -d -M intel "$bin" > "$dis" 2>/dev/null && grep -q "jmp.*r11" "$dis" && return 0
    fi
    # Portable raw opcode oracle: x86-64 `jmp r11` is 41 ff e3
    if python3 -c 'import sys; b=open(sys.argv[1],"rb").read(); sys.exit(0 if b"\x41\xff\xe3" in b else 1)' "$bin"; then
        return 0
    fi
    echo "FAIL: $label missing indirect jmp r11 jump table" >&2
    exit 1
}
check_x86_jmp_r11 "$TMP_DIR/jt_x86.elf" "linux-x86_64 ELF" "$TMP_DIR/jt_x86.dis"
check_x86_jmp_r11 "$TMP_DIR/jt_win.exe" "windows-x86_64 PE" "$TMP_DIR/jt_win.dis"

# 5. RISC-V64 portable fallback
"$VIRC" "$SRC" -O2 --target linux-riscv64 -S -o "$TMP_DIR/jt_rv64.s" >/dev/null
if [ ! -s "$TMP_DIR/jt_rv64.s" ]; then
    echo "FAIL: linux-riscv64 assembly empty" >&2
    exit 1
fi

echo "PASS: case jump table (ARM64/x86_64/Windows/RISC-V64) and ARM64 callee-saved pruning verified"
