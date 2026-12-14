#!/bin/bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT_DIR"
if [ "$(uname -s)" != Darwin ] || [ "$(uname -m)" != arm64 ]; then
    echo 'SKIP: native ARM64 array growth requires Darwin arm64'
    exit 77
fi

VIRC=${VIRC:-$ROOT_DIR/bin/virc}
work=$(mktemp -d "$ROOT_DIR/scratch/vir-arm64-array.XXXXXX")
cleanup() {
    result=$?
    if [ "$result" -eq 0 ]; then
        rm -f "$work"/*
        rmdir "$work"
    else
        echo "ARM64 array evidence retained at $work" >&2
    fi
}
trap cleanup EXIT

fixtures=(
    tests/strict_v2/array_growth_guard_e2e.vri
    tests/strict_v2/array_growth_field_receiver_e2e.vri
    tests/strict_v2/array_growth_zero_capacity_e2e.vri
    tests/strict_v2/array_growth_many_e2e.vri
    tests/strict_v2/array_new_negative_capacity_trap_e2e.vri
    tests/strict_v2/array_new_large_capacity_trap_e2e.vri
)
passed=0
for fixture in "${fixtures[@]}"; do
    name=$(basename "$fixture" .vri)
    expected_exit=$(sed -n 's/^# EXPECT_EXIT: //p' "$fixture")
    if [ -z "$expected_exit" ]; then expected_exit=0; fi
    sed -n '/^# EXPECT_START$/,/^# EXPECT_END$/p' "$fixture" | sed '1d;$d;s/^# //' > "$work/$name.expected"
    for opt in 0 1 2 3; do
        stem="$work/${name}_O$opt"
        "$VIRC" "-O$opt" "$fixture" -o "$stem.native" > "$stem.native-build.log" 2>&1
        codesign -s - -f "$stem.native" >/dev/null 2>&1
        "$VIRC" "-O$opt" "$fixture" -S -o "$stem.s" > "$stem.asm-build.log" 2>&1
        entry=$(sed -n 's@^// virc-entry: @@p' "$stem.s")
        test -n "$entry"
        /usr/bin/clang -arch arm64 "-Wl,-e,$entry" "$stem.s" -o "$stem.asm" > "$stem.link.log" 2>&1
        codesign -s - -f "$stem.asm" >/dev/null 2>&1
        for consumer in native asm; do
            if "$stem.$consumer" > "$stem.$consumer.stdout" 2> "$stem.$consumer.stderr"; then
                actual_exit=0
            else
                actual_exit=$?
            fi
            if [ "$actual_exit" -ne "$expected_exit" ] ||
               ! cmp -s "$work/$name.expected" "$stem.$consumer.stdout"; then
                echo "FAIL: $name O$opt $consumer exit=$actual_exit expected=$expected_exit" >&2
                exit 1
            fi
        done
        cmp "$stem.native.stdout" "$stem.asm.stdout"
        passed=$((passed + 1))
        echo "PASS: $name O$opt native/assembly array oracle"
    done
done
test "$passed" -eq 24
echo 'PASS: 24/24 ARM64 array oracle pairs (48 native executions)'
