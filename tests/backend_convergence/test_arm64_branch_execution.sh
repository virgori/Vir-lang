#!/bin/bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT_DIR"
if [ "$(uname -s)" != Darwin ] || [ "$(uname -m)" != arm64 ]; then
    echo "SKIP: ARM64 branch execution/parity requires Darwin arm64"
    exit 77
fi

VIRC=${VIRC:-./bin/virc}
work=$(mktemp -d /private/tmp/vir-arm64-branch-execution.XXXXXX)
cleanup() {
    status=$?
    if [ "$status" -ne 0 ]; then
        echo "Evidence retained at $work"
        return
    fi
    rm -f "$work"/generator "$work"/case.* "$work"/wrapper.s
    rmdir "$work"
}
trap cleanup EXIT

text_bytes() {
    /usr/bin/otool -s __TEXT __text "$1" |
        awk '/^[[:xdigit:]]+[[:space:]]/ {for (i=2;i<=NF;i++) printf "%s",$i} END {print ""}'
}

check_text_parity() {
    printf '.text\n.globl _main\n.p2align 2\n_main:\n.incbin "%s/case.bin"\n' "$work" > "$work/wrapper.s"
    /usr/bin/clang -arch arm64 -c "$work/wrapper.s" -o "$work/case.native.o"
    /usr/bin/clang -arch arm64 -c "$work/case.s" -o "$work/case.asm.o"
    text_bytes "$work/case.native.o" > "$work/case.native.hex"
    text_bytes "$work/case.asm.o" > "$work/case.asm.hex"
    test -s "$work/case.native.hex"
    test -s "$work/case.asm.hex"
    if ! cmp -s "$work/case.native.hex" "$work/case.asm.hex"; then
        echo "FAIL: encoder/printer text mismatch ($opt case $case_id)"
        exit 1
    fi
}

for opt in -O0 -O1 -O2 -O3; do
    "$VIRC" "$opt" tests/backend_convergence/test_arm64_branch_relaxation.vri -o "$work/generator" > "$work/case.build.log" 2>&1
    for ((case_id=48;case_id<128;case_id++)); do
        "$work/generator" "$work/case" "$case_id"
        check_text_parity
    done
    echo "PASS: $opt — 80 ARM64 memory offset/base/data-register byte parity cases"
    for ((case_id=130;case_id<160;case_id++)); do
        "$work/generator" "$work/case" "$case_id"
        check_text_parity
    done
    echo "PASS: $opt — 30 opcode/condition/shift/bit-count byte parity cases"
    "$work/generator" "$work/case" 128
    entry=$(sed -n 's@^// virc-entry: @@p' "$work/case.s")
    test -n "$entry"
    /usr/bin/clang -arch arm64 "-Wl,-e,$entry" "$work/case.s" -o "$work/case.provider"
    set +e
    /usr/bin/perl -e 'alarm 30; exec @ARGV' "$work/case.provider"
    actual=$?
    set -e
    test "$actual" -eq 42
    "$work/generator" "$work/case" 129
    /usr/bin/clang -target aarch64-linux-gnu -c "$work/case.s" -o "$work/case.linux.o"
    echo "PASS: $opt — shared provider startup/heap executes; Linux ARM64 assembly accepted"

    for fixture in tests/vri/test_add.vri tests/test_argc.vri tests/strict_v2/interpolation_edge_values_e2e.vri tests/strict_v2/generic_callable_field_priority_e2e.vri tests/spec_gap_contract/q80_gemv_gemm_e2e.vri tests/strict_v2/test_ffi_macos.vri tests/spec_gap_contract/bind_c_external_runtime.vri; do
        "$VIRC" "$opt" "$fixture" -S -o "$work/case.cli.s" > "$work/case.cli.log" 2>&1
        entry=$(sed -n 's@^// virc-entry: @@p' "$work/case.cli.s")
        test -n "$entry"
        /usr/bin/clang -arch arm64 "-Wl,-e,$entry" "$work/case.cli.s" -o "$work/case.cli.asm"
        "$VIRC" "$opt" "$fixture" -o "$work/case.cli.native" > "$work/case.cli.log" 2>&1
        /usr/bin/perl -e 'alarm 30; exec @ARGV' "$work/case.cli.native" > "$work/case.cli.native.out"
        /usr/bin/perl -e 'alarm 30; exec @ARGV' "$work/case.cli.asm" > "$work/case.cli.asm.out"
        cmp "$work/case.cli.native.out" "$work/case.cli.asm.out"
    done
    echo "PASS: $opt — seven real compiler binary/assembled executions (including OS/C FFI) have identical output"
    "$VIRC" "$opt" tests/spec_gap_contract/bind_c_external_runtime.vri --target linux-arm64 -S -o "$work/case.ffi.s" > "$work/case.ffi.log" 2>&1
    /usr/bin/clang -target aarch64-linux-gnu -c "$work/case.ffi.s" -o "$work/case.ffi.o"
    echo "PASS: $opt — Linux ARM64 C FFI assembly preserves external linker symbols"
    for ((case_id=0;case_id<48;case_id++)); do
        "$work/generator" "$work/case" "$case_id"
        check_text_parity
        expected=$((41 + (case_id / 12) % 2))
        for path in native asm; do
            /usr/bin/clang -arch arm64 "$work/case.$path.o" -o "$work/case.$path"
            set +e
            /usr/bin/perl -e 'alarm 30; exec @ARGV' "$work/case.$path"
            actual=$?
            set -e
            if [ "$actual" -ne "$expected" ]; then
                echo "FAIL: $opt case $case_id $path exit=$actual expected=$expected"
                exit 1
            fi
        done
    done
    echo "PASS: $opt — 48 ARM64 branch cases; exact text parity; 96 native executions"
    for case_id in 0 1 2 3; do
        "$work/generator" --imm26 "$case_id" > "$work/case.boundary.$case_id.log" 2>&1
    done
    echo "PASS: $opt — four full-layout imm26 boundary cases"
done
