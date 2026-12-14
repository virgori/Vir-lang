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

"$virc" "$probe" -O2 -o "$arm_bin" >/dev/null
"$virc" "$probe" --target linux-x86_64 -O2 -o "$x86_bin" >/dev/null

otool -tvV "$arm_bin" >"$arm_disasm"
objdump -d "$x86_bin" >"$x86_disasm"

# Capture the direct ARM64 checked allocation from its zero-size guard through
# the final branch after committing the bump pointer.
awk '
    /cmp[[:space:]]+x0, #0x0/ { capture = 1 }
    capture { print }
    capture && /add[[:space:]]+x20, x20, #0x10/ { saw_result = 1 }
    saw_result && /b[[:space:]]+0x/ { exit }
' "$arm_disasm" >"$arm_fast"

# Capture the complete x86-64 rt_alloc stub. The first retq is the zero-size
# return; the second retq ends the checked non-zero allocation route.
awk '
    /cmpq[[:space:]]+\$0x0, %rdi/ { capture = 1 }
    capture { print }
    capture && /retq/ {
        returns = returns + 1
        if (returns == 2) exit
    }
' "$x86_disasm" >"$x86_stub"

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

require_pattern 'add[[:space:]]+x10, x0, #0x1f' "$arm_fast" 'ARM64 folded alignment add'
require_pattern 'lsr[[:space:]]+x10, x10, #4' "$arm_fast" 'ARM64 alignment shift right'
require_pattern 'lsl[[:space:]]+x10, x10, #4' "$arm_fast" 'ARM64 alignment shift left'
require_pattern 'ldr[[:space:]]+x20, \[x28\]' "$arm_fast" 'ARM64 bump load'
require_pattern 'ldr[[:space:]]+x13, \[x28, #0x18\]' "$arm_fast" 'ARM64 end load'
require_pattern 'stp[[:space:]]+x10, x11, \[x20\]' "$arm_fast" 'ARM64 paired header store'
require_pattern 'str[[:space:]]+x17, \[x28\]' "$arm_fast" 'ARM64 bump commit store'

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

arm_loads=$(count_pattern '^[^[:space:]].*[[:space:]]ldr[[:space:]]' "$arm_fast")
arm_stores=$(count_pattern '^[^[:space:]].*[[:space:]](str|stp)[[:space:]]' "$arm_fast")
arm_calls=$(count_pattern '^[^[:space:]].*[[:space:]]bl[[:space:]]' "$arm_fast")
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

require_pattern 'movq[[:space:]]+\(%r15\), %rax' "$x86_stub" 'x86 bump load'
require_pattern 'movq[[:space:]]+0x18\(%r15\), %r10' "$x86_stub" 'x86 end load'
require_pattern 'movq[[:space:]]+%rsi, \(%rax\)' "$x86_stub" 'x86 size-header store'
require_pattern 'movq[[:space:]]+%r10, 0x8\(%rax\)' "$x86_stub" 'x86 flag-header store'
require_pattern 'movq[[:space:]]+%rdx, \(%r15\)' "$x86_stub" 'x86 bump commit store'
require_pattern 'addq[[:space:]]+\$0x1f, %rsi' "$x86_stub" 'x86 folded alignment add'
require_pattern 'andq[[:space:]]+\$-0x10, %rsi' "$x86_stub" 'x86 16-byte alignment mask'

# AT&T syntax is source,destination. A memory operand before the comma is a
# load; a memory operand after the comma is a store. Keep these expressions
# separate so a load from (%r15) can never be misclassified as a store.
x86_loads=$(count_pattern 'movq[[:space:]]+[^,]*\(%[^)]*\),[[:space:]]+%[a-z0-9]+' "$x86_stub")
x86_stores=$(count_pattern 'movq[[:space:]]+%[a-z0-9]+,[[:space:]]+[^,]*\(%[^)]*\)' "$x86_stub")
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

echo "PASS: ARM64 outlined-growth checked hot segment loads=2 stores=2 calls=0"
echo "PASS: x86-64 whole stub loads=3 stores=3; nonzero hot path loads=2 stores=3 calls=0 syscalls=0"
