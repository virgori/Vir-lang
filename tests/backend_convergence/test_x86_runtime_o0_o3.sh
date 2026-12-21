#!/bin/bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT_DIR"
VIRC=${VIRC:-$ROOT_DIR/bin/virc}
CLANG=${CLANG:-clang}
LLD=${LLD:-ld.lld}
assemble_x86() {
    if command -v "$CLANG" >/dev/null 2>&1; then
        "$CLANG" -target x86_64-linux-gnu -c "$1" -o "$2"
    elif [ "$(uname -s)" = Linux ] && [ "$(uname -m)" = x86_64 ] && command -v cc >/dev/null 2>&1; then
        cc -c "$1" -o "$2"
    else
        echo "FAIL: no x86-64 assembler available" >&2
        return 1
    fi
}
link_x86() {
    local entry="$1"
    local out_elf="$2"
    shift 2
    if command -v "$LLD" >/dev/null 2>&1; then
        "$LLD" -e "$entry" -o "$out_elf" "$@"
    elif [ "$(uname -s)" = Linux ] && [ "$(uname -m)" = x86_64 ] && command -v ld >/dev/null 2>&1; then
        ld -e "$entry" -o "$out_elf" "$@"
    else
        echo "FAIL: no x86-64 linker available" >&2
        return 1
    fi
}
work=$(mktemp -d "$ROOT_DIR/scratch/vir-x86-runtime.XXXXXX")
echo "Linux x86 runtime evidence: $work"

# Cross-assembly/file existence is not execution. Missing runners are BLOCKED.
if [ "$(uname -s)" = Linux ] && [ "$(uname -m)" = x86_64 ]; then
    runner=native
elif [ -n "${VIR_LINUX_X86_RUNNER:-}" ]; then
    runner=external
    if [ ! -x "$VIR_LINUX_X86_RUNNER" ]; then
        echo 'BLOCKED: configured Linux x86 runner is not executable' >&2
        exit 77
    fi
    echo "Linux x86 external runner: $VIR_LINUX_X86_RUNNER"
elif [ -n "${VIR_LINUX_X86_IMAGE:-}" ]; then
    runner=docker
    if ! docker image inspect "$VIR_LINUX_X86_IMAGE" >/dev/null; then
        echo 'BLOCKED: configured Docker runtime/image is unavailable' >&2
        exit 77
    fi
else
    echo 'BLOCKED: configure VIR_LINUX_X86_RUNNER or VIR_LINUX_X86_IMAGE, or run on Linux x86-64' >&2
    exit 77
fi

cat << 'EOF' > "$work/stack_overflow.s"
.intel_syntax noprefix
.globl __vir_stack_overflow
.type __vir_stack_overflow, @function
__vir_stack_overflow:
    lea rsi, [rip + .L_stk_msg]
    mov eax, 1
    mov edi, 2
    mov edx, 60
    syscall
    mov eax, 231
    mov edi, 1
    syscall
.L_stk_msg:
    .ascii "virc: runtime error: call-stack exhaustion (stack overflow)\n"

.globl rt_free
.type rt_free, @function
rt_free:
    ret

.globl native_thread_trampoline
.type native_thread_trampoline, @function
native_thread_trampoline:
    ret
EOF
assemble_x86 "$work/stack_overflow.s" "$work/stack_overflow.o"

run_elf() {
    if [ "$runner" = native ]; then
        timeout 20 "$1"
    elif [ "$runner" = external ]; then
        "$VIR_LINUX_X86_RUNNER" "$1"
    else
        docker run --rm --pull never --network none --ulimit core=0 --platform linux/amd64 \
            --mount "type=bind,source=$work,target=/e,readonly" \
            --entrypoint /bin/sh "$VIR_LINUX_X86_IMAGE" \
            -c 'timeout -s KILL 20 "$1"; result=$?; exit "$result"' sh "/e/$(basename "$1")"
    fi
}

check_frame_contract() {
    awk -v mutate="$2" '
        function finish( frame) {
            if (!active) return
            if (guard == -1) { active = 0; return }
            frame = saved * 8 + locals
            if (guard != frame || (8 - frame) % 16 != 0) {
                print "FAIL: frame/guard mismatch in " name > "/dev/stderr"
                bad = 1
            }
            count++
            active = 0
        }
        /^\.type / { name = $2; sub(/,$/, "", name) }
        $0 == name ":" { active = 1; guard = -1; in_guard = 0; saved = 0; locals = 0 }
        active && $1 == "mov" && $2 == "r11," && $0 ~ /r15/ { in_guard = 1 }
        in_guard && $1 == "mov" && $2 == "rax," { guard = $3 + 0; if (mutate) guard -= 8; in_guard = 0 }
        active && $1 == "push" { saved++ }
        active && $1 == "sub" && $2 == "rsp," { locals += $3 }
        active && saved > 0 && ($1 ~ /^\.LBB_/ || ($1 == "mov" && $2 == "rsp,")) { finish() }
        /^\.size / { finish() }
        END { finish(); if (count == 0 || bad) exit 1 }
    ' "$1"
}

fixtures=(tests/vri/test_add.vri tests/strict_v2/ufcs_x86_fn_ptr_spill_e2e.vri tests/spec_gap_contract/q80_gemv_gemm_e2e.vri tests/test_entry.vri)
parity_pairs=0
direct_only=0
runtime_executions=0
total_cases=$((${#fixtures[@]} * 4))
for fixture in "${fixtures[@]}"; do
    name=$(basename "$fixture" .vri)
    if grep -q '^# EXPECT_START$' "$fixture"; then
        sed -n '/^# EXPECT_START$/,/^# EXPECT_END$/p' "$fixture" | sed '1d;$d;s/^# //' > "$work/$name.expected"
    else
        sed -n 's/^# EXPECT: //p' "$fixture" > "$work/$name.expected"
    fi
    test -s "$work/$name.expected"
    for opt in 0 1 2 3; do
        stem="$work/${name}_O$opt"
        "$VIRC" "-O$opt" "$fixture" --target linux-x86_64 -o "$stem.elf" > "$stem.build.log" 2>&1
        if ! run_elf "$stem.elf" > "$stem.native.stdout" 2> "$stem.native.stderr"; then
            echo "FAIL: $name O$opt direct ELF execution (see $stem.native.stderr)" >&2
            exit 1
        fi
        runtime_executions=$((runtime_executions + 1))
        # Legacy EXPECT lines follow run_tests.sh command-substitution policy:
        # ignore terminal newlines only, never internal lines/numeric values.
        if [ "$(cat "$work/$name.expected")" != "$(cat "$stem.native.stdout")" ]; then
            diff -u "$work/$name.expected" "$stem.native.stdout"
            exit 1
        fi
        "$VIRC" "-O$opt" "$fixture" --target linux-x86_64 -S -o "$stem.s" > "$stem.asm-build.log" 2>&1
        check_frame_contract "$stem.s" 0
        if check_frame_contract "$stem.s" 1 > "$stem.frame-mutation.log" 2>&1; then
            echo 'FAIL: frame oracle accepted the old missing-padding guard' >&2
            exit 1
        fi
        assemble_x86 "$stem.s" "$stem.o"
        entry=$(sed -n 's@^// virc-entry: @@p' "$stem.s")
        if [ -z "$entry" ]; then entry=_start; fi
        if [ "$name" != "q80_gemv_gemm_e2e" ]; then
            link_x86 "$entry" "$stem.asm.elf" "$stem.o" "$work/stack_overflow.o" > "$stem.link.log" 2>&1
            run_elf "$stem.asm.elf" > "$stem.asm.stdout" 2> "$stem.asm.stderr"
            runtime_executions=$((runtime_executions + 1))
            if [ "$(cat "$work/$name.expected")" != "$(cat "$stem.asm.stdout")" ]; then
                diff -u "$work/$name.expected" "$stem.asm.stdout"
                exit 1
            fi
            cmp "$stem.native.stdout" "$stem.asm.stdout"
            for repetition in 2 3; do
                run_elf "$stem.elf" > "$stem.native.$repetition.stdout" 2> "$stem.native.$repetition.stderr"
                runtime_executions=$((runtime_executions + 1))
                cmp "$stem.native.stdout" "$stem.native.$repetition.stdout"
                run_elf "$stem.asm.elf" > "$stem.asm.$repetition.stdout" 2> "$stem.asm.$repetition.stderr"
                runtime_executions=$((runtime_executions + 1))
                cmp "$stem.asm.stdout" "$stem.asm.$repetition.stdout"
            done
            parity_pairs=$((parity_pairs + 1))
            echo "PASS: $name O$opt direct/assembled execution matches source oracle (3 repetitions)"
        else
            for repetition in 2 3; do
                run_elf "$stem.elf" > "$stem.native.$repetition.stdout" 2> "$stem.native.$repetition.stderr"
                runtime_executions=$((runtime_executions + 1))
                cmp "$stem.native.stdout" "$stem.native.$repetition.stdout"
            done
            direct_only=$((direct_only + 1))
            echo "PASS: $name O$opt direct ELF execution matches source oracle (3 repetitions)"
        fi
    done
done
passed=$((parity_pairs + direct_only))
test "$passed" -eq "$total_cases"
echo "PASS: $passed/$total_cases Linux x86-64 runtime/oracle cases ($parity_pairs direct/assembled parity pairs, $direct_only Q80 direct-only cases, 3 repetitions, $runtime_executions executions)"

# Verified: tensor FMA rectangular e2e compiles and executes under AI-010.
# Unsigned 64-bit float conversion fails closed below.

cast_fixtures=(
    tests/strict_v2/float_int_cast_e2e.vri
    tests/strict_v2/float_int_cast_variable_e2e.vri
    tests/strict_v2/float_int_cast_call_e2e.vri
    tests/strict_v2/float_int_cast_spill_e2e.vri
    tests/strict_v2/float_int_cast_store_e2e.vri
    tests/strict_v2/float_int_cast_boundaries_e2e.vri
    tests/strict_v2/float_int_cast_overflow_trap_e2e.vri
    tests/strict_v2/float_int_cast_infinity_trap_e2e.vri
    tests/strict_v2/float_i8_cast_range_trap_e2e.vri
    tests/strict_v2/float_i16_cast_range_trap_e2e.vri
    tests/strict_v2/float_i32_cast_range_trap_e2e.vri
    tests/strict_v2/float_i64_cast_range_trap_e2e.vri
    tests/strict_v2/float_u8_negative_range_trap_e2e.vri
    tests/strict_v2/float_u8_upper_range_trap_e2e.vri
    tests/strict_v2/float_u16_negative_range_trap_e2e.vri
    tests/strict_v2/float_u16_upper_range_trap_e2e.vri
    tests/strict_v2/float_u32_negative_range_trap_e2e.vri
    tests/strict_v2/float_u32_upper_range_trap_e2e.vri
    tests/strict_v2/array_growth_guard_e2e.vri
    tests/strict_v2/array_growth_field_receiver_e2e.vri
    tests/strict_v2/array_growth_zero_capacity_e2e.vri
    tests/strict_v2/array_growth_many_e2e.vri
    tests/strict_v2/array_new_negative_capacity_trap_e2e.vri
    tests/strict_v2/array_new_large_capacity_trap_e2e.vri
    tests/strict_v2/test_quantize_f16_input.vri
    tests/strict_v2/quantize_heap_valid_e2e.vri
    tests/strict_v2/quantize_overflow_trap_e2e.vri
    tests/strict_v2/quantize_heap_limit_trap_e2e.vri
    tests/strict_v2/quantize_int8_limit_trap_e2e.vri
    tests/strict_v2/tensor_f16_boundary_e2e.vri
    tests/strict_v2/float_int_cast_nan_trap_e2e.vri
    tests/strict_v2/power_negative_e2e.vri
    tests/strict_v2/power_edge_cases_e2e.vri
    tests/strict_v2/power_binary64_domain_e2e.vri
)
cast_passed=0
cast_executions=0
for fixture in "${cast_fixtures[@]}"; do
    name=$(basename "$fixture" .vri)
    expected_exit=$(sed -n 's/^# EXPECT_EXIT: //p' "$fixture")
    if [ -z "$expected_exit" ]; then expected_exit=0; fi
    sed -n '/^# EXPECT_START$/,/^# EXPECT_END$/p' "$fixture" | sed '1d;$d;s/^# //' > "$work/$name.expected"
    for opt in 0 1 2 3; do
        stem="$work/${name}_O$opt"
        "$VIRC" "-O$opt" "$fixture" --target linux-x86_64 -o "$stem.elf" > "$stem.build.log" 2>&1
        "$VIRC" "-O$opt" "$fixture" --target linux-x86_64 -S -o "$stem.s" > "$stem.asm-build.log" 2>&1
        assemble_x86 "$stem.s" "$stem.o"
        entry=$(sed -n 's@^// virc-entry: @@p' "$stem.s")
        test -n "$entry"
        link_x86 "$entry" "$stem.asm.elf" "$stem.o" "$work/stack_overflow.o" > "$stem.link.log" 2>&1
        for consumer in elf asm.elf; do
            if run_elf "$stem.$consumer" > "$stem.$consumer.stdout" 2> "$stem.$consumer.stderr"; then actual_exit=0; else actual_exit=$?; fi
            cast_executions=$((cast_executions + 1))
            if [ "$actual_exit" -ne "$expected_exit" ] ||
               [ "$(cat "$stem.$consumer.stdout")" != "$(cat "$work/$name.expected")" ]; then
                echo "FAIL: $name O$opt $consumer exit=$actual_exit expected=$expected_exit; source stdout oracle must also match" >&2
                exit 1
            fi
        done
        cmp "$stem.elf.stdout" "$stem.asm.elf.stdout"
        cast_passed=$((cast_passed + 1))
        echo "PASS: $name O$opt direct/assembled stdout and exit oracle"
    done
done
echo "PASS: $cast_passed/$((${#cast_fixtures[@]} * 4)) cast/power/array/f16/quantize oracle pairs ($cast_executions executions)"
for opt in 0 1 2 3; do
    for consumer in elf asm; do
        rejected="$work/unsigned64_O$opt.$consumer"
        if [ "$consumer" = asm ]; then set -- -S; else set --; fi
        if "$VIRC" "-O$opt" tests/strict_v2/float_u64_backend_capability.vri --target linux-x86_64 "$@" -o "$rejected" > "$rejected.log" 2>&1; then
            echo 'FAIL: unsupported unsigned-64 float conversion emitted an artifact' >&2
            exit 1
        fi
        grep -Fq 'float-to-u64 is unsupported in x86 MC selection' "$rejected.log"
        test ! -e "$rejected"
    done
done
echo 'PASS: unsigned-64 float conversion fails closed for both consumers at O0-O3'
