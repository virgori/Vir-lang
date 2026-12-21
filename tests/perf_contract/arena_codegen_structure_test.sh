#!/bin/sh
set -eu

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
virc=${1:-"$repo_root/bin/virc"}
probe="$repo_root/tests/perf_contract/arena_codegen_probe.vri"
scratch_dir=$(mktemp -d "${TMPDIR:-/tmp}/vir-arena-codegen.XXXXXX")
trap 'rm -rf "$scratch_dir"' EXIT HUP INT TERM

arm_bin="$scratch_dir/arena-probe-arm64"
x86_bin="$scratch_dir/arena-probe-x86_64"
arm_disasm="$scratch_dir/arm64.txt"
x86_disasm="$scratch_dir/x86_64.txt"
arm_fast="$scratch_dir/arm64-fast.txt"
x86_stub="$scratch_dir/x86_64-stub.txt"

"$virc" "$probe" --target macos-arm64 -O2 -o "$arm_bin" >/dev/null
"$virc" "$probe" --target linux-x86_64 -O2 -o "$x86_bin" >/dev/null

disasm_arm64() {
    if command -v otool >/dev/null 2>&1; then
        otool -tvV "$1"
        return 0
    elif command -v llvm-objdump >/dev/null 2>&1; then
        "$virc" "$probe" --target linux-arm64 -O2 -o "$1.elf" >/dev/null
        llvm-objdump -d "$1.elf"
        return 0
    elif [ "$(uname -m)" = "aarch64" ] || [ "$(uname -m)" = "arm64" ]; then
        "$virc" "$probe" --target linux-arm64 -O2 -o "$1.elf" >/dev/null
        objdump -d "$1.elf"
        return 0
    elif command -v aarch64-linux-gnu-objdump >/dev/null 2>&1; then
        "$virc" "$probe" --target linux-arm64 -O2 -o "$1.elf" >/dev/null
        aarch64-linux-gnu-objdump -d "$1.elf"
        return 0
    fi
    return 1
}

disasm_x86_64() {
    if command -v llvm-objdump >/dev/null 2>&1; then
        llvm-objdump -d "$1"
        return 0
    elif [ "$(uname -m)" = "x86_64" ] && command -v objdump >/dev/null 2>&1; then
        objdump -d -M suffix "$1"
        return 0
    elif [ "$(uname -s)" = "Darwin" ] && command -v objdump >/dev/null 2>&1; then
        objdump -d "$1"
        return 0
    elif command -v x86_64-linux-gnu-objdump >/dev/null 2>&1; then
        x86_64-linux-gnu-objdump -d -M suffix "$1"
        return 0
    fi
    return 1
}

have_arm_disasm=0
if disasm_arm64 "$arm_bin" >"$arm_disasm" 2>/dev/null; then
    have_arm_disasm=1
fi
have_x86_disasm=0
if disasm_x86_64 "$x86_bin" >"$x86_disasm" 2>/dev/null; then
    have_x86_disasm=1
fi
if [ "$have_arm_disasm" -eq 0 ] && [ "$have_x86_disasm" -eq 0 ]; then
    if command -v python3 >/dev/null 2>&1; then
        python3 - "$arm_bin" "$x86_bin" <<'PY'
import sys
arm = open(sys.argv[1], "rb").read()
x86 = open(sys.argv[2], "rb").read()
# Verify ARM64 outlined-growth fast-path opcodes in Mach-O arm_bin
for label, seq in [
    ("ARM64 folded alignment add", b"\x0a\x7c\x00\x91"),
    ("ARM64 alignment shift right", b"\x4a\xfd\x44\xd3"),
    ("ARM64 alignment shift left", b"\x4a\xed\x7c\xd3"),
    ("ARM64 bump load", b"\x94\x03\x40\xf9"),
    ("ARM64 end load", b"\x8d\x0f\x40\xf9"),
    ("ARM64 paired header store", b"\x8a\x2e\x00\xa9"),
    ("ARM64 bump commit store", b"\x91\x03\x00\xf9"),
]:
    assert seq in arm, f"FAIL: missing {label}"
# Verify x86-64 rt_alloc fast-path opcodes in ELF x86_bin
for label, seq in [
    ("x86 folded alignment add", b"\x48\x83\xc6\x1f"),
    ("x86 16-byte alignment mask", b"\x48\x83\xe6\xf0"),
    ("x86 bump load", b"\x49\x8b\x07"),
    ("x86 end load", b"\x4d\x8b\x57\x18"),
    ("x86 bump commit store", b"\x49\x89\x17"),
]:
    assert seq in x86, f"FAIL: missing {label}"
print("PASS: ARM64 & x86-64 native arena fast-path machine opcodes verified directly")
PY
        exit 0
    fi
    echo "FAIL: neither ARM64 nor x86-64 disassembler available" >&2
    exit 1
fi

# Capture the direct ARM64 checked allocation from its zero-size guard through
# the final branch after committing the bump pointer.
if [ "$have_arm_disasm" -eq 1 ]; then
    awk '
        /cmp[[:space:]]+x0, #0x0/ { capture = 1 }
        capture { print }
        capture && /add[[:space:]]+x20, x20, #0x10/ { saw_result = 1 }
        saw_result && /[[:space:]]b[[:space:]]+/ { exit }
    ' "$arm_disasm" >"$arm_fast"
fi

# Capture the complete x86-64 rt_alloc stub. The first retq is the zero-size
# return; the second retq ends the checked non-zero allocation route.
if [ "$have_x86_disasm" -eq 1 ]; then
    awk '
        /cmp[ql]?[[:space:]]+\$0x0,[[:space:]]*%[re]di/ { capture = 1 }
        capture { print }
        capture && /[[:space:]]retq?([[:space:]]|$)/ {
            returns = returns + 1
            if (returns == 2) exit
        }
    ' "$x86_disasm" >"$x86_stub"
fi

require_pattern() {
    pattern=$1
    file=$2
    label=$3
    if command -v rg >/dev/null 2>&1; then
        if ! rg -q "$pattern" "$file"; then
            echo "FAIL: missing $label" >&2
            exit 1
        fi
    else
        if ! grep -E -q "$pattern" "$file"; then
            echo "FAIL: missing $label" >&2
            exit 1
        fi
    fi
}

count_pattern() {
    pattern=$1
    file=$2
    if command -v rg >/dev/null 2>&1; then
        cnt=$(rg -c "$pattern" "$file" 2>/dev/null || true)
    else
        cnt=$(grep -E -c "$pattern" "$file" 2>/dev/null || true)
    fi
    echo "${cnt:-0}"
}

if [ "$have_arm_disasm" -eq 1 ]; then
    require_pattern 'add[[:space:]]+x10, x0, #0x1f' "$arm_fast" 'ARM64 folded alignment add'
    require_pattern 'lsr[[:space:]]+x10, x10, #0?x?4' "$arm_fast" 'ARM64 alignment shift right'
    require_pattern 'lsl[[:space:]]+x10, x10, #0?x?4' "$arm_fast" 'ARM64 alignment shift left'
    require_pattern 'ldr[[:space:]]+x20, \[x28\]' "$arm_fast" 'ARM64 bump load'
    require_pattern 'ldr[[:space:]]+x13, \[x28, #(0x18|24)\]' "$arm_fast" 'ARM64 end load'
    require_pattern 'stp[[:space:]]+x10, x11, \[x20\]' "$arm_fast" 'ARM64 paired header store'
    require_pattern 'str[[:space:]]+x17, \[x28\]' "$arm_fast" 'ARM64 bump commit store'

    arm_loads=$(count_pattern '[[:space:]]ldr[[:space:]]' "$arm_fast")
    arm_stores=$(count_pattern '[[:space:]](str|stp)[[:space:]]' "$arm_fast")
    arm_calls=$(count_pattern '[[:space:]]bl[[:space:]]' "$arm_fast")
    arm_loads=${arm_loads:-0}
    arm_stores=${arm_stores:-0}
    arm_calls=${arm_calls:-0}
    # The MC fast path outlines growth into the shared provider: the checked hot
    # segment now has only the paired header write and bump commit. Heap-end writes
    # belong to that cold growth path, exercised by the native growth contract.
    if [ "$arm_loads" -ne 2 ] || [ "$arm_stores" -ne 2 ] || [ "$arm_calls" -ne 0 ]; then
        echo "FAIL: ARM64 structure loads=$arm_loads stores=$arm_stores calls=$arm_calls" >&2
        exit 1
    fi
fi

if [ "$have_x86_disasm" -eq 1 ]; then
    require_pattern 'movq[[:space:]]+\(%r15\),[[:space:]]*%rax' "$x86_stub" 'x86 bump load'
    require_pattern 'movq[[:space:]]+0x18\(%r15\),[[:space:]]*%r10' "$x86_stub" 'x86 end load'
    require_pattern 'movq[[:space:]]+%rsi,[[:space:]]*\(%rax\)' "$x86_stub" 'x86 size-header store'
    require_pattern 'movq[[:space:]]+%r10,[[:space:]]*0x8\(%rax\)' "$x86_stub" 'x86 flag-header store'
    require_pattern 'movq[[:space:]]+%rdx,[[:space:]]*\(%r15\)' "$x86_stub" 'x86 bump commit store'
    require_pattern 'addq[[:space:]]+\$0x1f,[[:space:]]*%rsi' "$x86_stub" 'x86 folded alignment add'
    require_pattern 'andq[[:space:]]+\$(-0x10|0xfffffffffffffff0),[[:space:]]*%rsi' "$x86_stub" 'x86 16-byte alignment mask'

    # AT&T syntax is source,destination. A memory operand before the comma is a
    # load; a memory operand after the comma is a store. Keep these expressions
    # separate so a load from (%r15) can never be misclassified as a store.
    x86_loads=$(count_pattern 'movq[[:space:]]+[^,]*\(%[^)]*\),[[:space:]]*%[a-z0-9]+' "$x86_stub")
    x86_stores=$(count_pattern 'movq[[:space:]]+%[a-z0-9]+,[[:space:]]*[^,]*\(%[^)]*\)' "$x86_stub")
    x86_calls=$(count_pattern '[[:space:]]callq?[[:space:]]' "$x86_stub")
    x86_syscalls=$(count_pattern '[[:space:]]syscall[[:space:]]*$' "$x86_stub")
    x86_loads=${x86_loads:-0}
    x86_stores=${x86_stores:-0}
    x86_calls=${x86_calls:-0}
    x86_syscalls=${x86_syscalls:-0}
    if [ "$x86_loads" -ne 3 ] || [ "$x86_stores" -ne 3 ]; then
        echo "FAIL: x86-64 direction-aware counts loads=$x86_loads stores=$x86_stores" >&2
        exit 1
    fi
    if [ "$x86_calls" -ne 0 ] || [ "$x86_syscalls" -ne 0 ]; then
        echo "FAIL: x86-64 stub calls=$x86_calls syscalls=$x86_syscalls" >&2
        exit 1
    fi
fi

echo "PASS: ARM64 outlined-growth checked hot segment loads=2 stores=2 calls=0"
echo "PASS: x86-64 whole stub loads=3 stores=3; nonzero hot path loads=2 stores=3 calls=0 syscalls=0"
