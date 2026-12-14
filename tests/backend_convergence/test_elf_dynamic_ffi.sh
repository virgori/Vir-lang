#!/bin/bash
# VIRC-ISS-0084: direct ELF foreign calls must execute through dynamic imports.
set -euo pipefail

check_needed_library() {
    local headers=$1 library=$2
    awk -v expected="$library" '$1 == "NEEDED" && $2 == expected && NF == 2 {found=1} END {exit !found}' "$headers"
}

if [ "${1:-}" = "--check-needed-file" ]; then
    check_needed_library "$2" "$3"
    exit $?
fi

ROOT_DIR=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT_DIR"
VIRC=${VIRC:-$ROOT_DIR/bin/virc}
target=${VIR_ELF_FFI_TARGET:-linux-x86_64}
work=$(mktemp -d "$ROOT_DIR/scratch/vir-elf-ffi.XXXXXX")
echo "Linux ELF FFI $target evidence: $work"

case "$target" in
    linux-x86_64)
        docker_platform=linux/amd64
        native_machine=x86_64
        reloc_type=R_X86_64_GLOB_DAT
        image=${VIR_LINUX_X86_IMAGE:-}
        runner_path=${VIR_LINUX_X86_RUNNER:-}
        provider_so=${VIR_ELF_FFI_PROVIDER_SO_X86_64:-${VIR_ELF_FFI_PROVIDER_SO:-}}
        ;;
    linux-arm64)
        docker_platform=linux/arm64
        native_machine=aarch64
        reloc_type=R_AARCH64_GLOB_DAT
        image=${VIR_LINUX_ARM64_IMAGE:-}
        runner_path=${VIR_LINUX_ARM64_RUNNER:-}
        provider_so=${VIR_ELF_FFI_PROVIDER_SO_ARM64:-${VIR_ELF_FFI_PROVIDER_SO:-}}
        ;;
    *) echo "BLOCKED: unsupported ELF FFI gate target $target" >&2; exit 77 ;;
esac

if [ "$(uname -s)" = Linux ] && [ "$(uname -m)" = "$native_machine" ]; then
    runner=native
elif [ -n "$runner_path" ]; then
    runner=external
    test -x "$runner_path" || { echo 'BLOCKED: Linux runner not executable' >&2; exit 77; }
elif [ -n "$image" ]; then
    runner=docker
    docker image inspect "$image" >/dev/null || { echo 'BLOCKED: Docker image unavailable' >&2; exit 77; }
else
    echo "BLOCKED: configure Linux runner or image for $target" >&2
    exit 77
fi

command -v objdump >/dev/null || { echo 'BLOCKED: objdump required for independent ELF oracle' >&2; exit 77; }

run_elf() {
    if [ "$runner" = native ]; then
        LD_LIBRARY_PATH="$work${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" timeout 20 "$1"
    elif [ "$runner" = external ]; then
        LD_LIBRARY_PATH="$work${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" "$runner_path" "$1"
    else
        docker run --rm --pull never --network none --ulimit core=0 --platform "$docker_platform" \
            --env LD_LIBRARY_PATH=/e \
            --mount "type=bind,source=$work,target=/e,readonly" \
            --entrypoint /bin/sh "$image" \
            -c 'timeout -s KILL 20 "$1"' sh "/e/$(basename "$1")"
    fi
}

check_dynamic() {
    local elf=$1 library=$2
    shift 2
    objdump -p "$elf" > "$elf.headers"
    objdump -h "$elf" > "$elf.sections"
    objdump -T "$elf" > "$elf.symbols"
    objdump -R "$elf" > "$elf.relocations"
    grep -Eq '^  INTERP |^ INTERP ' "$elf.headers"
    grep -Eq '^ DYNAMIC |^  DYNAMIC ' "$elf.headers"
    check_needed_library "$elf.headers" "$library"
    grep -Eq '[[:space:]]\.plt[[:space:]]' "$elf.sections"
    grep -Eq '[[:space:]]\.got[[:space:]]' "$elf.sections"
    for symbol in "$@"; do
        grep -Eq "[[:space:]]$symbol\$" "$elf.symbols"
        grep -Eq "$reloc_type[[:space:]]+$symbol\$" "$elf.relocations"
    done
}

for opt in 0 1 2 3; do
    for name in bind_c explicit_libm multi_provider; do
        fixture="tests/strict_v2/ffi_elf_dynamic_${name}_e2e.vri"
        elf="$work/${name}_O${opt}.elf"
        sed -n '/^# EXPECT_START$/,/^# EXPECT_END$/p' "$fixture" | sed '1d;$d;s/^# //' > "$elf.expected"
        "$VIRC" --sysroot "$ROOT_DIR" "-O$opt" "$fixture" --target "$target" -q -o "$elf" > "$elf.build.log" 2>&1
        if [ "$name" = bind_c ]; then
            check_dynamic "$elf" libc.so.6 abs getpid write
        elif [ "$name" = explicit_libm ]; then
            check_dynamic "$elf" libm.so.6 fabs ldexp
        else
            check_dynamic "$elf" libc.so.6 getpid
            check_dynamic "$elf" libm.so.6 fabs
        fi
        run_elf "$elf" > "$elf.stdout" 2> "$elf.stderr"
        diff -u "$elf.expected" "$elf.stdout"
        echo "PASS: $name O$opt direct ELF import and runtime"
    done
done

if [ -n "${provider_so:-}" ]; then
    test -f "$provider_so"
    cp "$provider_so" "$work/libvirffi0084.so"
    for opt in 0 1 2 3; do
        elf="$work/stack_args_O${opt}.elf"
        "$VIRC" --sysroot "$ROOT_DIR" "-O$opt" tests/strict_v2/ffi_elf_dynamic_stack_args_e2e.vri \
            --target "$target" -q -o "$elf" > "$elf.build.log" 2>&1
        check_dynamic "$elf" libvirffi0084.so vir_ffi_sum9
        run_elf "$elf" > "$elf.stdout" 2> "$elf.stderr"
        grep -Fxq 45 "$elf.stdout"
        echo "PASS: nine-argument FFI O$opt crosses stack ABI boundary"

        float_elf="$work/float_stack_args_O${opt}.elf"
        "$VIRC" --sysroot "$ROOT_DIR" "-O$opt" tests/strict_v2/ffi_elf_dynamic_float_stack_args_e2e.vri \
            --target "$target" -q -o "$float_elf" > "$float_elf.build.log" 2>&1
        check_dynamic "$float_elf" libvirffi0084.so vir_ffi_sum9_f64
        run_elf "$float_elf" > "$float_elf.stdout" 2> "$float_elf.stderr"
        grep -Fxq 1 "$float_elf.stdout"
        echo "PASS: nine-F64 FFI O$opt crosses floating/stack ABI boundary"

        mixed_elf="$work/mixed_stack_args_O${opt}.elf"
        "$VIRC" --sysroot "$ROOT_DIR" "-O$opt" tests/strict_v2/ffi_elf_dynamic_mixed_stack_args_e2e.vri \
            --target "$target" -q -o "$mixed_elf" > "$mixed_elf.build.log" 2>&1
        check_dynamic "$mixed_elf" libvirffi0084.so vir_ffi_mixed_banks
        run_elf "$mixed_elf" > "$mixed_elf.stdout" 2> "$mixed_elf.stderr"
        grep -Fxq 1 "$mixed_elf.stdout"
        echo "PASS: mixed GPR/F64 FFI O$opt keeps independent ABI banks"
    done
else
    echo 'BLOCKED: custom-provider stack ABI test needs VIR_ELF_FFI_PROVIDER_SO' >&2
    exit 77
fi

mutant="$work/wrong_symbol.elf"
cp "$work/bind_c_O0.elf" "$mutant"
perl -0777 -i -pe 's/\x00write\x00/\x00wr0te\x00/g' "$mutant"
if cmp -s "$work/bind_c_O0.elf" "$mutant"; then
    echo 'FAIL: symbol mutation did not alter the ELF' >&2
    exit 1
fi
if check_dynamic "$mutant" libc.so.6 abs getpid write; then
    echo 'FAIL: structural oracle accepted wrong dynamic symbol' >&2
    exit 1
fi
if run_elf "$mutant" > "$mutant.stdout" 2> "$mutant.stderr"; then
    echo 'FAIL: wrong dynamic symbol silently executed' >&2
    exit 1
fi
grep -Fq wr0te "$mutant.stderr"
echo 'PASS: wrong-symbol mutation rejected structurally and by loader'

static="$work/static.elf"
"$VIRC" --sysroot "$ROOT_DIR" -O0 tests/vri/test_add.vri --target "$target" -q -o "$static" > "$static.build.log" 2>&1
objdump -p "$static" > "$static.headers"
if grep -Eq 'INTERP|DYNAMIC|NEEDED' "$static.headers"; then
    echo 'FAIL: pure Vir ELF gained a dynamic dependency' >&2
    exit 1
fi
echo 'PASS: pure Vir ELF remains static'

unreachable="$work/unreachable.elf"
"$VIRC" --sysroot "$ROOT_DIR" -O0 tests/strict_v2/ffi_wrong_target_branch_repro.vri --target "$target" -q -o "$unreachable" > "$unreachable.build.log" 2>&1
objdump -p "$unreachable" > "$unreachable.headers"
if grep -Eq 'INTERP|DYNAMIC|NEEDED' "$unreachable.headers"; then
    echo 'FAIL: unreachable platform import was retained' >&2
    exit 1
fi
run_elf "$unreachable" > "$unreachable.stdout" 2> "$unreachable.stderr"
grep -Fxq LINUX_OK "$unreachable.stdout"
echo 'PASS: incompatible unreachable import remains pruned'

for missing in symbol provider; do
    fixture="tests/strict_v2/ffi_elf_dynamic_missing_${missing}.vri"
    elf="$work/missing_${missing}.elf"
    "$VIRC" --sysroot "$ROOT_DIR" -O0 "$fixture" --target "$target" -q -o "$elf" > "$elf.build.log" 2>&1
    if run_elf "$elf" > "$elf.stdout" 2> "$elf.stderr"; then
        echo "FAIL: missing $missing silently executed" >&2
        exit 1
    fi
    if [ "$missing" = symbol ]; then
        grep -Fq vir_missing_ffi_symbol_0084 "$elf.stderr"
    else
        grep -Fq libvir_missing_ffi_0084.so "$elf.stderr"
    fi
    echo "PASS: missing $missing fails in loader"
done

invalid="$work/empty_provider.elf"
if "$VIRC" --sysroot "$ROOT_DIR" -O0 tests/strict_v2/ffi_elf_dynamic_empty_provider_negative.vri \
    --target "$target" -q -o "$invalid" > "$invalid.build.log" 2>&1; then
    echo 'FAIL: empty FFI provider compiled' >&2
    exit 1
fi
grep -Fq 'empty ELF FFI provider' "$invalid.build.log"
test ! -e "$invalid"
echo 'PASS: empty provider rejected without artifact'

unsupported="$work/riscv64_unsupported.elf"
if "$VIRC" --sysroot "$ROOT_DIR" -O0 tests/strict_v2/ffi_elf_dynamic_riscv_integer_smoke.vri \
    --target linux-riscv64 -q -o "$unsupported" > "$unsupported.build.log" 2>&1; then
    echo 'FAIL: unqualified RISC-V ELF FFI compiled' >&2
    exit 1
fi
grep -Fq '[E-FFI-ELF-UNSUPPORTED]' "$unsupported.build.log"
test ! -e "$unsupported"
echo 'PASS: unqualified RISC-V target rejected without artifact'
