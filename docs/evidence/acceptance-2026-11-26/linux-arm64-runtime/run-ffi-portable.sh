#!/bin/bash
# Runtime/ELF assertions adapted from the maintained test_elf_dynamic_ffi.sh.
# Inputs are precompiled by the unchanged macOS compiler, not a Linux compiler.
set -eu
cd "$(dirname "$0")"
mkdir -p runtime-logs provider
gcc -shared -fPIC -Wl,-soname,libvirffi0084.so ffi-provider.c -o provider/libvirffi0084.so > runtime-logs/provider-build.log 2>&1
check_dynamic() {
    local elf=$1 library=$2
    shift 2
    objdump -p "$elf" > "$elf.headers"
    objdump -h "$elf" > "$elf.sections"
    objdump -T "$elf" > "$elf.symbols"
    objdump -R "$elf" > "$elf.relocations"
    grep -Eq '^  INTERP |^ INTERP ' "$elf.headers" || return 1
    grep -Eq '^ DYNAMIC |^  DYNAMIC ' "$elf.headers" || return 1
    awk -v expected="$library" '$1 == "NEEDED" && $2 == expected && NF == 2 {found=1} END {exit !found}' "$elf.headers" || return 1
    grep -Eq '[[:space:]]\.plt[[:space:]]' "$elf.sections" || return 1
    grep -Eq '[[:space:]]\.got[[:space:]]' "$elf.sections" || return 1
    for symbol in "$@"; do
        grep -Eq "[[:space:]]$symbol\$" "$elf.symbols" || return 1
        grep -Eq "R_AARCH64_GLOB_DAT[[:space:]]+$symbol\$" "$elf.relocations" || return 1
    done
}
run_elf() { env -u LD_PRELOAD LD_LIBRARY_PATH="$PWD/provider" timeout 30 "$@"; }
for name in bind_c explicit_libm multi_provider stack_args float_stack_args mixed_stack_args; do
    for optimization in -O0 -O1 -O2 -O3; do
        elf="./bin/ffi-$name$optimization.elf"
        case "$name" in
            bind_c) check_dynamic "$elf" libc.so.6 abs getpid write ;;
            explicit_libm) check_dynamic "$elf" libm.so.6 fabs ldexp ;;
            multi_provider) check_dynamic "$elf" libc.so.6 getpid; check_dynamic "$elf" libm.so.6 fabs ;;
            stack_args) check_dynamic "$elf" libvirffi0084.so vir_ffi_sum9 ;;
            float_stack_args) check_dynamic "$elf" libvirffi0084.so vir_ffi_sum9_f64 ;;
            mixed_stack_args) check_dynamic "$elf" libvirffi0084.so vir_ffi_mixed_banks ;;
        esac
        run_elf "$elf" > "runtime-logs/ffi-$name$optimization.stdout" 2> "runtime-logs/ffi-$name$optimization.stderr"
        diff -u "expected/ffi-$name.txt" "runtime-logs/ffi-$name$optimization.stdout"
        printf 'PASS: FFI %s %s direct ELF structure and runtime\n' "$name" "$optimization"
    done
done
objdump -p bin/ffi-static.elf > runtime-logs/static.headers
if grep -Eq 'INTERP|DYNAMIC|NEEDED' runtime-logs/static.headers; then echo 'FAIL: pure Vir ELF is dynamic'; exit 1; fi
objdump -p bin/ffi-unreachable.elf > runtime-logs/unreachable.headers
if grep -Eq 'INTERP|DYNAMIC|NEEDED' runtime-logs/unreachable.headers; then echo 'FAIL: unreachable import retained'; exit 1; fi
run_elf ./bin/ffi-unreachable.elf > runtime-logs/unreachable.stdout 2> runtime-logs/unreachable.stderr
grep -Fxq LINUX_OK runtime-logs/unreachable.stdout
echo 'PASS: pure Vir ELF remains static and incompatible unreachable import is pruned'
for missing in symbol provider; do
    if run_elf "./bin/ffi-missing_$missing.elf" > "runtime-logs/missing_$missing.stdout" 2> "runtime-logs/missing_$missing.stderr"; then
        echo "FAIL: missing $missing silently executed"; exit 1
    fi
    if [ "$missing" = symbol ]; then expected=vir_missing_ffi_symbol_0084; else expected=libvir_missing_ffi_0084.so; fi
    grep -Fq "$expected" "runtime-logs/missing_$missing.stderr"
    printf 'PASS: missing %s fails in loader\n' "$missing"
done
cp bin/ffi-bind_c-O0.elf bin/ffi-mutant.elf
perl -0777 -i -pe 's/\x00write\x00/\x00wr0te\x00/g' bin/ffi-mutant.elf
if cmp -s bin/ffi-bind_c-O0.elf bin/ffi-mutant.elf; then echo 'FAIL: mutation did not change ELF'; exit 1; fi
if check_dynamic bin/ffi-mutant.elf libc.so.6 abs getpid write; then echo 'FAIL: structure accepted wrong symbol'; exit 1; fi
if run_elf ./bin/ffi-mutant.elf > runtime-logs/mutant.stdout 2> runtime-logs/mutant.stderr; then echo 'FAIL: loader accepted wrong symbol'; exit 1; fi
grep -Fq wr0te runtime-logs/mutant.stderr
echo 'PASS: wrong-symbol mutation rejected structurally and by loader'
echo 'Linux ARM64 FFI: 24/24 positive executions; static/pruning/missing-symbol/missing-provider/mutation controls PASS'
