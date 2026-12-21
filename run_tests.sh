#!/bin/bash
# ==========================================================================
# Vir Compiler Self-Hosting Test Suite — Categorized by Spec v2.0 (§1 - §31)
# ==========================================================================
# Cách sử dụng:
#   ./run_tests.sh min     # Bộ test cốt lõi nhanh (31 nhóm)
#   ./run_tests.sh full    # Toàn bộ test suite (> 400 bài không trùng lặp)
#   ./run_tests.sh <1..31> # Chạy riêng 1 nhóm cụ thể (ví dụ: ./run_tests.sh 26)
# Mặc định: min
# ==========================================================================

cd "$(dirname "$0")"
VIRC="${VIRC:-./bin/virc}"
BOOTSTRAP_VIRC="${BOOTSTRAP_VIRC:-$VIRC}"
export VIRC_UI=classic
detect_host_target() {
    local os_name arch_name
    os_name="$(uname -s 2>/dev/null || echo Darwin)"
    arch_name="$(uname -m 2>/dev/null || echo arm64)"
    case "$os_name" in
        Darwin)
            echo "macos-arm64"
            ;;
        Linux)
            case "$arch_name" in
                aarch64|arm64) echo "linux-arm64" ;;
                x86_64|amd64)  echo "linux-x86_64" ;;
                riscv64)       echo "linux-riscv64" ;;
                *)             echo "linux-arm64" ;;
            esac
            ;;
        MINGW*|MSYS*|CYGWIN*)
            case "$arch_name" in
                aarch64|arm64) echo "windows-arm64" ;;
                *)             echo "windows-x86_64" ;;
            esac
            ;;
        *)
            echo "macos-arm64"
            ;;
    esac
}
HOST_TARGET="${VIR_HOST_TARGET:-$(detect_host_target)}"
if [ ! -x "$VIRC" ]; then
    echo "Lỗi: Compiler không tồn tại hoặc không executable: $VIRC" >&2
    exit 1
fi
A_OUT="./scratch/a_test.$$.out"
COMPILER_INGEST_OUT="./scratch/virc_project_ingestion.$$.out"
mkdir -p scratch
trap 'rm -f "$A_OUT" "$COMPILER_INGEST_OUT"' EXIT

MODE="${1:-min}"
TARGET_GROUP=""

# Retrospective ISSUE closure verification: fail-closed strengthened oracles.
if [ "$MODE" = "closure-audit" ]; then
    shift
    exec bash tests/test_recent_closure_audit.sh "$@"
fi

# Native Viron registry/OAuth integration has a focused mode as well as its
# group-3 registration; a missing dependency or failed case exits nonzero.
if [ "$MODE" = "viron-web" ]; then
    exec bash tests/test_viron_web.sh
fi
if [ "$MODE" = "lsp-completion" ]; then
    exec bash tests/test_lsp_saga_completion.sh
fi
if [ "$MODE" = "language-boundary" ]; then
    exec bash tests/test_language_library_boundary.sh
fi
if [ "$MODE" = "saga-migration" ]; then
    exec bash tests/test_saga_migration.sh
fi
if [ "$MODE" = "generic-migration" ]; then
    exec bash tests/test_generic_migration.sh
fi
if [ "$MODE" = "ffi-oracle" ]; then
    exec bash tests/test_ffi_oracle.sh
fi
if [ "$MODE" = "semantic-identity" ]; then
    exec bash tests/test_semantic_identity.sh
fi
if [ "$MODE" = "perf-hotspots" ]; then
    exec bash tests/perf_contract/test_hotspots.sh
fi

# Contract/release-gate spelling: `all` is an alias for the exhaustive suite.
if [ "$MODE" = "all" ]; then
    MODE="full"
fi

if [[ "$MODE" =~ ^[0-9]+$ ]]; then
    TARGET_GROUP="$MODE"
    if [ "$TARGET_GROUP" -lt 1 ] || [ "$TARGET_GROUP" -gt 33 ]; then
        echo "Lỗi: Nhóm phải từ 1 đến 33."
        exit 1
    fi
    MODE="single"
elif [ "$MODE" != "min" ] && [ "$MODE" != "full" ]; then
    echo "Chế độ không hợp lệ: $MODE"
    echo "Cách dùng: $0 [min|full|all|<1..33>]"
    exit 1
fi

TOTAL_PASS=0
TOTAL_FAIL=0
declare -a GP_PASS
declare -a GP_FAIL
for i in $(seq 1 33); do GP_PASS[$i]=0; GP_FAIL[$i]=0; done

run_compiler_for_rejection() {
    case "$(uname -s)" in
        MINGW*|MSYS*|CYGWIN*)
            if command -v timeout >/dev/null 2>&1; then
                timeout "${VIR_TEST_COMPILE_TIMEOUT:-60}" "$VIRC" "$@"
                return $?
            fi
            ;;
    esac
    perl -e 'alarm shift @ARGV; exec @ARGV' "${VIR_TEST_COMPILE_TIMEOUT:-60}" "$VIRC" "$@"
}

run_test_in_group() {
    local g="$1"
    local test="$2"
    rm -f "$A_OUT"
    
    # Bóc tách expected value tự động qua Regex từ comment header
    local expected
    expected=$(perl -0777 -ne '
        if (/#\s*EXPECT_START\n((?:#[^\n]*\n)+?)#\s*EXPECT_END/m) {
            my $b = $1; $b =~ s/^#[ \t]?//mg; chomp $b; print $b;
        } elsif (/#\s*EXPECT:\s*\n((?:#[^\n]*\n)+)/m) {
            my $b = $1; $b =~ s/^#[ \t]?//mg; chomp $b; print $b;
        } elsif (/#\s*EXPECT:\s*([^\n]+)/m) {
            my $v = $1; $v =~ s/\\n/\n/g; chomp $v; print $v;
        }
    ' "$test")
    if [ "$HOST_TARGET" != "macos-arm64" ]; then
        local expected_non_macos
        expected_non_macos=$(sed -n 's/^#[[:space:]]*EXPECT_NON_MACOS:[[:space:]]*//p' "$test" | head -1)
        if [ -n "$expected_non_macos" ]; then
            expected="$expected_non_macos"
        fi
    fi

    local expected_diag
    expected_diag=$(sed -n 's/^#[[:space:]]*EXPECT_DIAGNOSTIC:[[:space:]]*//p' "$test" | head -1)
    local expected_line
    expected_line=$(sed -n 's/^#[[:space:]]*EXPECT_DIAGNOSTIC_LINE:[[:space:]]*//p' "$test" | head -1)
    local expected_col
    expected_col=$(sed -n 's/^#[[:space:]]*EXPECT_DIAGNOSTIC_COL\(UMN\)\{0,1\}:[[:space:]]*//p' "$test" | head -1)
    local expected_exit
    expected_exit=$(sed -n 's/^#[[:space:]]*EXPECT_EXIT:[[:space:]]*//p' "$test" | head -1)
    local expected_member
    expected_member=$(sed -n 's/^#[[:space:]]*EXPECT_DIAGNOSTIC_MEMBER:[[:space:]]*//p' "$test" | head -1)
    local expected_receiver
    expected_receiver=$(sed -n 's/^#[[:space:]]*EXPECT_DIAGNOSTIC_RECEIVER:[[:space:]]*//p' "$test" | head -1)
    local expected_cause
    expected_cause=$(sed -n 's/^#[[:space:]]*EXPECT_CAUSE:[[:space:]]*//p' "$test" | head -1)
    local expected_action
    expected_action=$(sed -n 's/^#[[:space:]]*EXPECT_ACTION:[[:space:]]*//p' "$test" | head -1)
    local expected_compile_fail
    expected_compile_fail=$(sed -n 's/^#[[:space:]]*EXPECT_COMPILE_FAIL:[[:space:]]*//p' "$test" | head -1)
    local expected_related_file
    expected_related_file=$(sed -n 's/^#[[:space:]]*EXPECT_RELATED_FILE:[[:space:]]*//p' "$test" | head -1)
    local expected_related_line
    expected_related_line=$(sed -n 's/^#[[:space:]]*EXPECT_RELATED_LINE:[[:space:]]*//p' "$test" | head -1)
    local expected_stdin
    expected_stdin=$(perl -0777 -ne '
        if (/#\s*STDIN_START\n((?:#[^\n]*\n)+?)#\s*STDIN_END/m) {
            my $b = $1; $b =~ s/^#[ \t]?//mg; print $b;
        } elsif (/#\s*STDIN:\s*([^\n]+)/m) {
            my $v = $1; $v =~ s/\\n/\n/g; $v =~ s/\\r/\r/g; print $v;
        }
    ' "$test")

    # Negative test (compile rejection expected)
    if [[ "$test" == *_rejected.vri ]] || [[ "$test" == *_rejected_*.vri ]] || [[ "$test" == *_negative.vri ]]; then
        local reject_out
        reject_out=$(run_compiler_for_rejection "$test" -o "$A_OUT" 2>&1)
        local reject_rc=$?
        local related_out=""
        if [ -n "$expected_related_file" ] || [ -n "$expected_related_line" ]; then
            related_out=$(printf "%s\n" "$reject_out" | sed -n '/Related Location/,+8p')
        fi
        if [ $reject_rc -ne 0 ]; then
            local fail_reason=""
            if [ "$reject_rc" -ne 1 ]; then
                fail_reason="compiler không kết thúc bằng diagnostic exit 1 (exit: $reject_rc)"
            elif [ -e "$A_OUT" ]; then
                fail_reason="compiler vẫn sinh artifact cho negative test"
            elif [ -n "$expected_diag" ] && ! grep -Fq "[$expected_diag]" <<<"$reject_out"; then
                fail_reason="kỳ vọng diagnostic code: $expected_diag"
            elif [ -n "$expected_line" ] && ! grep -E -i -q "([Ll]ine[[:space:]]*:[[:space:]]*$expected_line\b|[Ll]ine[[:space:]]+$expected_line\b|:$expected_line:[0-9]+\])" <<<"$reject_out"; then
                fail_reason="kỳ vọng diagnostic line: $expected_line"
            elif [ -n "$expected_col" ] && ! grep -E -i -q "([Cc]olumn[[:space:]]*:[[:space:]]*$expected_col\b|[Cc]olumn[[:space:]]+$expected_col\b|:[0-9]+:$expected_col:)" <<<"$reject_out"; then
                fail_reason="kỳ vọng diagnostic column: $expected_col"
            elif [ -n "$expected_member" ] && ! grep -Fq "$expected_member" <<<"$reject_out"; then
                fail_reason="kỳ vọng diagnostic member: $expected_member"
            elif [ -n "$expected_receiver" ] && ! grep -Fq "$expected_receiver" <<<"$reject_out"; then
                fail_reason="kỳ vọng diagnostic receiver: $expected_receiver"
            elif [ -n "$expected_cause" ] && ! grep -Fq "$expected_cause" <<<"$reject_out"; then
                fail_reason="kỳ vọng diagnostic cause: $expected_cause"
            elif [ -n "$expected_action" ] && ! grep -Fq "$expected_action" <<<"$reject_out"; then
                fail_reason="kỳ vọng diagnostic action: $expected_action"
            elif [ -n "$expected_related_file" ] && ! grep -Fq "$expected_related_file" <<<"$related_out"; then
                fail_reason="kỳ vọng related file: $expected_related_file"
            elif [ -n "$expected_related_line" ] && ! grep -E -i -q "[Ll]ine[[:space:]]*:[[:space:]]*$expected_related_line\b" <<<"$related_out"; then
                fail_reason="kỳ vọng related line: $expected_related_line"
            elif [ -n "$expected_compile_fail" ]; then
                IFS=' ' read -r -a words <<< "$expected_compile_fail"
                for word in "${words[@]}"; do
                    if [ "$word" != "and" ] && ! grep -q -i -F "$word" <<< "$reject_out"; then
                        fail_reason="kỳ vọng nội dung lỗi chứa: $word"
                        break
                    fi
                done
            fi

            if [ -n "$fail_reason" ]; then
                echo "  [FAIL-WRONG-DIAGNOSTIC] $test"
                echo "    kỳ vọng diagnostic: $expected_diag"
                echo "    $fail_reason"
                echo "    thực tế: $(echo "$reject_out" | grep -m1 -E 'Code[[:space:]]*:' || true)"
                GP_FAIL[$g]=$((GP_FAIL[$g]+1))
                TOTAL_FAIL=$((TOTAL_FAIL+1))
            else
                echo "  [PASS-REJECT] $test"
                GP_PASS[$g]=$((GP_PASS[$g]+1))
                TOTAL_PASS=$((TOTAL_PASS+1))
            fi
        else
            echo "  [FAIL-EXPECT-REJECT] $test"
            GP_FAIL[$g]=$((GP_FAIL[$g]+1))
            TOTAL_FAIL=$((TOTAL_FAIL+1))
        fi
        return
    fi

    # Biên dịch với native virc
    # Positive test: compile
    local compile_out
    if ! compile_out=$($VIRC "$test" -o "$A_OUT" 2>&1); then
        echo "  [FAIL-COMPILE] $test"
        echo "    $compile_out"
        echo "$compile_out" | sed 's/^/    /' | head -20
        GP_FAIL[$g]=$((GP_FAIL[$g]+1))
        TOTAL_FAIL=$((TOTAL_FAIL+1))
        return
    fi

    # Ký mã ad-hoc (Apple Silicon arm64 bắt buộc codesign)
    codesign -s - -f "$A_OUT" >/dev/null 2>&1
    # Codesign on macOS Mach-O
    if [ "$(uname -s)" = "Darwin" ]; then
        codesign -s - -f "$A_OUT" >/dev/null 2>&1 || true
    fi

    # Thực thi với timeout 5 giây
    # Positive test: run
    local actual
    if [ -n "$expected_stdin" ]; then
        actual=$(printf "%s" "$expected_stdin" | perl -e 'alarm 5; exec @ARGV' -- "$A_OUT" 2>&1)
    else
        actual=$(perl -e 'alarm 5; exec @ARGV' -- "$A_OUT" 2>&1)
    fi
    local rc=$?

    # Chuẩn hoá whitespace
    actual=$(echo "$actual" | tr -d '\r' | sed -e :a -e '/^\n*$/{$d;N;};/\n$/ba')
    if [ -n "$expected_exit" ] && [ "$rc" -ne "$expected_exit" ]; then
        echo "  [FAIL-RUNTIME] $test (exit code: $rc, expected: $expected_exit)"
        echo "    Output: $actual"
        GP_FAIL[$g]=$((GP_FAIL[$g]+1))
        TOTAL_FAIL=$((TOTAL_FAIL+1))
        return
    fi
    if [ -z "$expected_exit" ] && [ $rc -ne 0 ]; then
        echo "  [FAIL-RUNTIME] $test (exit code: $rc)"
        echo "    Output: $actual"
        GP_FAIL[$g]=$((GP_FAIL[$g]+1))
        TOTAL_FAIL=$((TOTAL_FAIL+1))
        return
    fi

    if [ -n "$expected" ]; then
        if [ "$actual" = "$expected" ]; then
            echo "  [PASS] $test"
            GP_PASS[$g]=$((GP_PASS[$g]+1))
            TOTAL_PASS=$((TOTAL_PASS+1))
        else
            echo "  [FAIL-OUTPUT] $test"
            echo "    Kỳ vọng: '$expected'"
            echo "    Thực tế: '$actual'"
            GP_FAIL[$g]=$((GP_FAIL[$g]+1))
            TOTAL_FAIL=$((TOTAL_FAIL+1))
        fi
    else
        echo "  [PASS] $test"
        GP_PASS[$g]=$((GP_PASS[$g]+1))
        TOTAL_PASS=$((TOTAL_PASS+1))
    fi
}

run_compile_reject_in_group() {
    local g="$1"
    local label="$2"
    local expected="$3"
    shift 3
    rm -f "$A_OUT"

    local reject_out
    reject_out=$(run_compiler_for_rejection "$@" -o "$A_OUT" 2>&1)
    local reject_rc=$?
    if [ "$reject_rc" -eq 1 ] && [ ! -e "$A_OUT" ] && grep -Fq "$expected" <<<"$reject_out"; then
        echo "  [PASS-REJECT] $label"
        GP_PASS[$g]=$((GP_PASS[$g]+1))
        TOTAL_PASS=$((TOTAL_PASS+1))
        return
    fi

    echo "  [FAIL-EXPECT-REJECT] $label"
    echo "    kỳ vọng: '$expected'"
    echo "    exit code: $reject_rc; artifact: $([ -e "$A_OUT" ] && echo yes || echo no)"
    if [ -n "$reject_out" ]; then echo "$reject_out" | sed 's/^/    /' | head -20; fi
    GP_FAIL[$g]=$((GP_FAIL[$g]+1))
    TOTAL_FAIL=$((TOTAL_FAIL+1))
}

run_entry_asm_target() {
    local g=18
    local target="$1"
    local call_pattern="$2"
    local asm_path="./scratch/entry_${target}.s"
    local compile_out
    local dispatch_ok=0
    rm -f "$asm_path"
    if compile_out=$("$VIRC" tests/test_entry.vri --target "$target" -S -q -o "$asm_path" 2>&1); then
        if grep -Fq "$call_pattern" "$asm_path"; then
            dispatch_ok=1
        fi
    fi
    if [ "$dispatch_ok" -eq 1 ] && ! grep -Eq '^[[:space:]]*(bl|call|jal ra,)[[:space:]]+main$' "$asm_path"; then
        echo "  [PASS-MC] @entry $target assembly dispatch"
        GP_PASS[$g]=$((GP_PASS[$g]+1))
        TOTAL_PASS=$((TOTAL_PASS+1))
        return
    fi

    echo "  [FAIL-MC] @entry $target assembly dispatch"
    if [ -n "$compile_out" ]; then echo "$compile_out" | sed 's/^/    /' | head -20; fi
    GP_FAIL[$g]=$((GP_FAIL[$g]+1))
    TOTAL_FAIL=$((TOTAL_FAIL+1))
}

run_contract_suite_in_group() {
    local g="$1"
    local label="$2"
    local manifest="$3"
    local fixtures="$4"
    local target="${5:-$HOST_TARGET}"
    local filter="${6:-}"
    local opt_level="${7:-}"
    local require_metadata="${8:-0}"
    local suite_out
    local suite_rc
    local pass_cnt
    local fail_cnt
    local blocked_cnt

    local runner_bin="./bin/vir-test"
    local need_build=0
    if [ ! -x "$runner_bin" ]; then
        need_build=1
    else
        for src in "$BOOTSTRAP_VIRC" tools/vir-test/src/*.vri tools/vir-test/src/*/*.vri tools/vir-test/module.list stdlib/stdlib.vri stdlib/vir/virgex/*.vri stdlib/vir/core/vec.vri stdlib/vir/pattern/*.vri stdlib/vir/core/*.vri; do
            if [ -f "$src" ] && [ "$src" -nt "$runner_bin" ]; then
                need_build=1
                break
            fi
        done
    fi

    if [ "$need_build" -eq 1 ]; then
        if [ ! -x "$BOOTSTRAP_VIRC" ]; then
            echo "Lỗi: Bootstrap compiler không tồn tại hoặc không executable: $BOOTSTRAP_VIRC" >&2
            GP_FAIL[$g]=$((GP_FAIL[$g] + 1))
            TOTAL_FAIL=$((TOTAL_FAIL + 1))
            return 1
        fi
        if [ -f "tools/vir-test/src/main.vri" ]; then
            mkdir -p bin
            local tmp_runner="bin/.vir-test.tmp.$$"
            rm -f "$tmp_runner"
            if ! "$BOOTSTRAP_VIRC" tools/vir-test/src/main.vri -o "$tmp_runner" >/dev/null 2>&1 || [ ! -f "$tmp_runner" ]; then
                rm -f "$tmp_runner"
                echo "Lỗi: Biên dịch native contract runner thất bại với bootstrap compiler ($BOOTSTRAP_VIRC)" >&2
                GP_FAIL[$g]=$((GP_FAIL[$g] + 1))
                TOTAL_FAIL=$((TOTAL_FAIL + 1))
                return 1
            fi
            if [ "$(uname -s)" = "Darwin" ]; then
                codesign -s - -f "$tmp_runner" >/dev/null 2>&1 || true
            fi
            if ! chmod +x "$tmp_runner" || ! mv -f "$tmp_runner" "$runner_bin"; then
                rm -f "$tmp_runner"
                echo "Lỗi: Không thể phân quyền hoặc cập nhật native contract runner ($runner_bin)" >&2
                GP_FAIL[$g]=$((GP_FAIL[$g] + 1))
                TOTAL_FAIL=$((TOTAL_FAIL + 1))
                return 1
            fi
        fi
    fi

    if [ ! -x "$runner_bin" ]; then
        echo "Lỗi: Không thể biên dịch hoặc khởi thi hành native contract runner: $runner_bin" >&2
        GP_FAIL[$g]=$((GP_FAIL[$g] + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
        return 1
    fi

    local runner_args=(
        --manifest "$manifest"
        --fixtures "$fixtures"
        --virc "$VIRC"
        --target "$target"
    )
    if [ -n "$filter" ]; then
        runner_args+=(--filter "$filter")
    fi
    if [ -n "$opt_level" ]; then
        runner_args+=(--opt-level "$opt_level")
    fi
    if [ "$require_metadata" -eq 1 ]; then
        runner_args+=(--require-metadata)
    fi
    suite_out=$("$runner_bin" "${runner_args[@]}" 2>&1)
    suite_rc=$?

    echo "$suite_out" | sed 's/^/  /'
    pass_cnt=$(echo "$suite_out" | sed -n 's/^[[:space:]]*PASS[[:space:]]*:[[:space:]]*\([0-9][0-9]*\)[[:space:]]*$/\1/p' | tail -1)
    fail_cnt=$(echo "$suite_out" | sed -n 's/^[[:space:]]*FAIL[[:space:]]*:[[:space:]]*\([0-9][0-9]*\)[[:space:]]*$/\1/p' | tail -1)
    blocked_cnt=$(echo "$suite_out" | sed -n 's/^[[:space:]]*BLOCKED[[:space:]]*:[[:space:]]*\([0-9][0-9]*\)[[:space:]]*$/\1/p' | tail -1)

    if [ -z "$pass_cnt" ] || [ -z "$fail_cnt" ] || [ -z "$blocked_cnt" ]; then
        echo "  [FAIL-CONTRACT] $label (không đọc được summary của runner)"
        fail_cnt=1
        pass_cnt=0
        blocked_cnt=0
    elif [ "$suite_rc" -ne 0 ] && [ "$fail_cnt" -eq 0 ] && [ "$blocked_cnt" -eq 0 ]; then
        echo "  [FAIL-CONTRACT] $label (runner exit code: $suite_rc)"
        fail_cnt=1
    elif [ $((pass_cnt + fail_cnt + blocked_cnt)) -eq 0 ]; then
        echo "  [FAIL-CONTRACT] $label (runner không thực thi test nào)"
        fail_cnt=1
    fi

    GP_PASS[$g]=$((GP_PASS[$g] + pass_cnt))
    GP_FAIL[$g]=$((GP_FAIL[$g] + fail_cnt + blocked_cnt))
    TOTAL_PASS=$((TOTAL_PASS + pass_cnt))
    TOTAL_FAIL=$((TOTAL_FAIL + fail_cnt + blocked_cnt))
}

run_ufcs_mc_target() {
    local g=11
    local target="$1"
    local asm_path="./scratch/ufcs_${target}.s"
    local compile_out
    if compile_out=$($VIRC "tests/strict_v2/ufcs_cross_type_chain_e2e.vri" --target "$target" -S -o "$asm_path" -q 2>&1) \
        && grep -Fq "Box.score" "$asm_path" \
        && grep -Fq "Wrapper.to_box" "$asm_path"; then
        if [ "$target" != "linux-riscv64" ] || { grep -Eq '^[[:space:]]*la[[:space:]].*make_box' "$asm_path" && grep -Eq '^[[:space:]]*jalr[[:space:]]' "$asm_path"; }; then
            if [ "$target" = "linux-x86_64" ]; then
                local spill_bin="./scratch/ufcs_x86_spill.bin"
                local spill_out
                local x86_disasm=""
                if command -v llvm-objdump >/dev/null 2>&1; then
                    x86_disasm="llvm-objdump -d"
                elif command -v x86_64-linux-gnu-objdump >/dev/null 2>&1; then
                    x86_disasm="x86_64-linux-gnu-objdump -d"
                elif command -v objdump >/dev/null 2>&1; then
                    x86_disasm="objdump -d"
                fi
                local spill_ok=1
                if ! spill_out=$($VIRC "tests/strict_v2/ufcs_x86_fn_ptr_spill_e2e.vri" --target linux-x86_64 -o "$spill_bin" -q 2>&1) \
                    || [ ! -s "$spill_bin" ]; then
                    spill_ok=0
                elif [ -n "$x86_disasm" ]; then
                    local dis_out
                    dis_out=$($x86_disasm "$spill_bin" 2>/dev/null || true)
                    if echo "$dis_out" | grep -Eq '(%rip|%rbp)'; then
                        if ! echo "$dis_out" | grep -Eq 'leaq?[[:space:]]+-?0x[1-9a-f][0-9a-f]*\(%rip\),[[:space:]]*%(r10|rbx|rax|rcx|rdx|rsi|rdi|r8|r9|r11|r12|r13|r14|r15)' \
                            || ! echo "$dis_out" | grep -Eq 'movq?[[:space:]]+%(r10|rbx|rax|rcx|rdx|rsi|rdi|r8|r9|r11|r12|r13|r14|r15),[[:space:]]*-0x[0-9a-f]+\(%rbp\)'; then
                            spill_ok=0
                        fi
                    else
                        # Host objdump lacks x86-64 disassembly; verify via -S assembly instead.
                        local spill_asm="./scratch/ufcs_x86_spill.s"
                        if ! $VIRC "tests/strict_v2/ufcs_x86_fn_ptr_spill_e2e.vri" --target linux-x86_64 -S -o "$spill_asm" -q >/dev/null 2>&1 \
                            || ! grep -Eq 'leaq?[[:space:]].*\(%rip\)' "$spill_asm" \
                            || ! grep -Eq 'movq?[[:space:]].*-?[0-9]+\(%rbp\)' "$spill_asm"; then
                            spill_ok=0
                        fi
                    fi
                fi
                if [ "$spill_ok" -eq 0 ]; then
                    echo "  [FAIL-MC] UFCS linux-x86_64 fn ptr spill"
                    if [ -n "$spill_out" ]; then echo "    $spill_out"; fi
                    GP_FAIL[$g]=$((GP_FAIL[$g]+1))
                    TOTAL_FAIL=$((TOTAL_FAIL+1))
                    return
                fi
            fi

            # Structural negative check: backend fail-closed on unresolved direct call and address-of
            local mut_fixture="tests/strict_v2/ufcs_cross_type_chain_e2e.vri"
            if [ "$target" = "linux-riscv64" ]; then
                mut_fixture="tests/strict_v2/ufcs_riscv_unresolved_e2e.vri"
            fi

            local fc_bin="./scratch/fc_call_${target}.out"
            rm -f "$fc_bin"
            local fc_call_out
            fc_call_out=$($VIRC "$mut_fixture" --target "$target" --mutate-mir=unresolved_direct_call -o "$fc_bin" 2>&1)
            local fc_call_rc=$?
            if [ $fc_call_rc -eq 0 ] || [ -e "$fc_bin" ] || ! echo "$fc_call_out" | grep -Fq "unresolved direct function call"; then
                echo "  [FAIL-MC] UFCS $target fail-closed unresolved direct call (rc=$fc_call_rc)"
                if [ -n "$fc_call_out" ]; then echo "    $fc_call_out"; fi
                GP_FAIL[$g]=$((GP_FAIL[$g]+1))
                TOTAL_FAIL=$((TOTAL_FAIL+1))
                return
            fi

            # Check -S emission fails closed and emits no assembly artifact
            local fc_s="./scratch/fc_call_${target}.s"
            rm -f "$fc_s"
            local fc_s_out
            fc_s_out=$($VIRC "$mut_fixture" --target "$target" --mutate-mir=unresolved_direct_call -S -o "$fc_s" 2>&1)
            local fc_s_rc=$?
            if [ $fc_s_rc -eq 0 ] || [ -e "$fc_s" ]; then
                echo "  [FAIL-MC] UFCS $target -S emitted artifact on unresolved direct call (rc=$fc_s_rc)"
                if [ -n "$fc_s_out" ]; then echo "    $fc_s_out"; fi
                GP_FAIL[$g]=$((GP_FAIL[$g]+1))
                TOTAL_FAIL=$((TOTAL_FAIL+1))
                return
            fi

            # Structural negative check: backend fail-closed on unresolved address-of
            local fc_addr_bin="./scratch/fc_addr_${target}.out"
            rm -f "$fc_addr_bin"
            local fc_addr_out
            fc_addr_out=$($VIRC "$mut_fixture" --target "$target" --mutate-mir=unresolved_addr_of -o "$fc_addr_bin" 2>&1)
            local fc_addr_rc=$?
            if [ $fc_addr_rc -eq 0 ] || [ -e "$fc_addr_bin" ] || ! echo "$fc_addr_out" | grep -Fq "unresolved function address"; then
                echo "  [FAIL-MC] UFCS $target fail-closed unresolved address-of (rc=$fc_addr_rc)"
                if [ -n "$fc_addr_out" ]; then echo "    $fc_addr_out"; fi
                GP_FAIL[$g]=$((GP_FAIL[$g]+1))
                TOTAL_FAIL=$((TOTAL_FAIL+1))
                return
            fi

            echo "  [PASS-MC] UFCS $target assembly & backend fail-closed"
            GP_PASS[$g]=$((GP_PASS[$g]+1))
            TOTAL_PASS=$((TOTAL_PASS+1))
            return
        fi
    fi
    echo "  [FAIL-MC] UFCS $target assembly"
    if [ -n "$compile_out" ]; then echo "    $compile_out"; fi
    GP_FAIL[$g]=$((GP_FAIL[$g]+1))
    TOTAL_FAIL=$((TOTAL_FAIL+1))
}

run_ufcs_mc_wasm() {
    local g=11
    local wasm_fixture="tests/strict_v2/ufcs_riscv_unresolved_e2e.vri"
    local fc_wasm_call="./scratch/fc_call_wasm.wasm"
    rm -f "$fc_wasm_call"
    local fc_wcall_out
    fc_wcall_out=$($VIRC "$wasm_fixture" --target wasm32 --mutate-mir=unresolved_direct_call -o "$fc_wasm_call" 2>&1)
    local fc_wcall_rc=$?
    if [ $fc_wcall_rc -eq 0 ] || [ -e "$fc_wasm_call" ] || ! echo "$fc_wcall_out" | grep -Fq "unresolved direct function call"; then
        echo "  [FAIL-MC] UFCS wasm32 fail-closed unresolved direct call (rc=$fc_wcall_rc)"
        if [ -n "$fc_wcall_out" ]; then echo "    $fc_wcall_out"; fi
        GP_FAIL[$g]=$((GP_FAIL[$g]+1))
        TOTAL_FAIL=$((TOTAL_FAIL+1))
        return
    fi

    local fc_wasm_addr="./scratch/fc_addr_wasm.wasm"
    rm -f "$fc_wasm_addr"
    local fc_waddr_out
    fc_waddr_out=$($VIRC "$wasm_fixture" --target wasm32 --mutate-mir=unresolved_addr_of -o "$fc_wasm_addr" 2>&1)
    local fc_waddr_rc=$?
    if [ $fc_waddr_rc -eq 0 ] || [ -e "$fc_wasm_addr" ] || ! echo "$fc_waddr_out" | grep -Fq "unresolved function address"; then
        echo "  [FAIL-MC] UFCS wasm32 fail-closed unresolved address-of (rc=$fc_waddr_rc)"
        if [ -n "$fc_waddr_out" ]; then echo "    $fc_waddr_out"; fi
        GP_FAIL[$g]=$((GP_FAIL[$g]+1))
        TOTAL_FAIL=$((TOTAL_FAIL+1))
        return
    fi

    echo "  [PASS-MC] UFCS wasm32 backend fail-closed"
    GP_PASS[$g]=$((GP_PASS[$g]+1))
    TOTAL_PASS=$((TOTAL_PASS+1))
}

run_ufcs_opt_matrix() {
    local g=11
    local opt
    for opt in -O0 -O1 -O2 -O3; do
        local fc_opt_bin="./scratch/fc_opt_${opt}.out"
        rm -f "$fc_opt_bin"
        local fc_opt_out
        fc_opt_out=$($VIRC "tests/strict_v2/ufcs_cross_type_chain_e2e.vri" "$opt" --mutate-mir=unresolved_direct_call -o "$fc_opt_bin" 2>&1)
        local fc_opt_rc=$?
        if [ $fc_opt_rc -eq 0 ] || [ -e "$fc_opt_bin" ] || ! echo "$fc_opt_out" | grep -Fq "unresolved direct function call"; then
            echo "  [FAIL-MC] UFCS $opt fail-closed unresolved direct call (rc=$fc_opt_rc)"
            if [ -n "$fc_opt_out" ]; then echo "    $fc_opt_out"; fi
            GP_FAIL[$g]=$((GP_FAIL[$g]+1))
            TOTAL_FAIL=$((TOTAL_FAIL+1))
            return
        fi

        local fc_opt_s="./scratch/fc_opt_${opt}.s"
        rm -f "$fc_opt_s"
        local fc_opt_s_out
        fc_opt_s_out=$($VIRC "tests/strict_v2/ufcs_cross_type_chain_e2e.vri" "$opt" --mutate-mir=unresolved_direct_call -S -o "$fc_opt_s" 2>&1)
        local fc_opt_s_rc=$?
        if [ $fc_opt_s_rc -eq 0 ] || [ -e "$fc_opt_s" ]; then
            echo "  [FAIL-MC] UFCS $opt -S emitted artifact on unresolved direct call (rc=$fc_opt_s_rc)"
            if [ -n "$fc_opt_s_out" ]; then echo "    $fc_opt_s_out"; fi
            GP_FAIL[$g]=$((GP_FAIL[$g]+1))
            TOTAL_FAIL=$((TOTAL_FAIL+1))
            return
        fi
    done
    echo "  [PASS-MC] UFCS optimization matrix (-O0..-O3) fail-closed"
    GP_PASS[$g]=$((GP_PASS[$g]+1))
    TOTAL_PASS=$((TOTAL_PASS+1))
}

run_enum_mc_target() {
    local g=8
    local target="$1"
    local asm_path="./scratch/enum_${target}.s"
    local compile_out
    if compile_out=$($VIRC "tests/strict_v2/test_enum_tagged_union_e2e.vri" --target "$target" -S -o "$asm_path" -q 2>&1) \
        && [ -s "$asm_path" ]; then
        echo "  [PASS-MC] Enum $target assembly"
        GP_PASS[$g]=$((GP_PASS[$g]+1))
        TOTAL_PASS=$((TOTAL_PASS+1))
        return
    fi
    echo "  [FAIL-MC] Enum $target assembly"
    if [ -n "$compile_out" ]; then echo "$compile_out" | sed 's/^/    /' | head -20; fi
    GP_FAIL[$g]=$((GP_FAIL[$g]+1))
    TOTAL_FAIL=$((TOTAL_FAIL+1))
}

run_case_mc_target() {
    local g=21
    local target="$1"
    local asm_path="./scratch/case_${target}.s"
    local compile_out
    if compile_out=$($VIRC "tests/strict_v2/test_case_grammar_e2e.vri" --target "$target" -S -o "$asm_path" -q 2>&1) \
        && [ -s "$asm_path" ] \
        && grep -Fq "rt_str_eq" "$asm_path"; then
        echo "  [PASS-MC] Case $target assembly"
        GP_PASS[$g]=$((GP_PASS[$g]+1))
        TOTAL_PASS=$((TOTAL_PASS+1))
        return
    fi
    echo "  [FAIL-MC] Case $target assembly"
    if [ -n "$compile_out" ]; then echo "$compile_out" | sed 's/^/    /' | head -20; fi
    GP_FAIL[$g]=$((GP_FAIL[$g]+1))
    TOTAL_FAIL=$((TOTAL_FAIL+1))
}

run_interp_wasm_target() {
    local g=31
    local test="$1"
    local expected="$2"
    local label="$3"
    local wasm_path="./scratch/interp_${label}.wasm"
    local compile_out
    local actual
    local rc
    if ! command -v node >/dev/null 2>&1; then
        echo "  [FAIL-WASM] $label (node runtime unavailable)"
        GP_FAIL[$g]=$((GP_FAIL[$g]+1)); TOTAL_FAIL=$((TOTAL_FAIL+1))
        return
    fi
    if ! compile_out=$($VIRC "$test" --target wasm32 -q -o "$wasm_path" 2>&1); then
        echo "  [FAIL-WASM-COMPILE] $label"
        echo "$compile_out" | sed 's/^/    /' | head -20
        GP_FAIL[$g]=$((GP_FAIL[$g]+1)); TOTAL_FAIL=$((TOTAL_FAIL+1))
        return
    fi
    actual=$(node --no-warnings --experimental-wasi-unstable-preview1 -e '
        const fs = require("fs");
        const { WASI } = require("wasi");
        const wasi = new WASI({ version: "preview1", args: [], env: {} });
        WebAssembly.instantiate(fs.readFileSync(process.argv[1]), {
            wasi_snapshot_preview1: wasi.wasiImport
        }).then(({ instance }) => wasi.start(instance));
    ' "$wasm_path" 2>&1)
    rc=$?
    if [ $rc -eq 0 ] && [ "$actual" = "$expected" ]; then
        echo "  [PASS-WASM] $label"
        GP_PASS[$g]=$((GP_PASS[$g]+1)); TOTAL_PASS=$((TOTAL_PASS+1))
    else
        echo "  [FAIL-WASM-RUNTIME] $label (exit code: $rc)"
        echo "    Kỳ vọng: '$expected'"
        echo "    Thực tế: '$actual'"
        GP_FAIL[$g]=$((GP_FAIL[$g]+1)); TOTAL_FAIL=$((TOTAL_FAIL+1))
    fi
}

run_interp_mc_target() {
    local g=31
    local target="$1"
    local asm_path="./scratch/interp_${target}.s"
    local symbol="rt_bool_to_str"
    local compile_out
    if [ "$target" = "macos-arm64" ]; then symbol="_rt_bool_to_str"; fi
    if compile_out=$($VIRC "tests/strict_v2/interpolation_dynamic_primitives.vri" --target "$target" -S -o "$asm_path" -q 2>&1) \
        && [ "$(grep -Fc "$symbol" "$asm_path")" -ge 2 ]; then
        echo "  [PASS-MC] interpolation $target assembly"
        GP_PASS[$g]=$((GP_PASS[$g]+1)); TOTAL_PASS=$((TOTAL_PASS+1))
        return
    fi
    echo "  [FAIL-MC] interpolation $target assembly"
    if [ -n "$compile_out" ]; then echo "$compile_out" | sed 's/^/    /' | head -20; fi
    GP_FAIL[$g]=$((GP_FAIL[$g]+1)); TOTAL_FAIL=$((TOTAL_FAIL+1))
}

run_packed_opt_and_target_matrix() {
    local g=7
    local opt
    local fixtures=(
        "tests/strict_v2/packed_layout_mixed_width_e2e.vri"
        "tests/strict_v2/packed_signed_load_e2e.vri"
        "tests/strict_v2/packed_unaligned_mutation_e2e.vri"
        "tests/strict_v2/packed_nested_layout_e2e.vri"
    )

    for test in "${fixtures[@]}"; do
        local test_base
        test_base=$(basename "$test" .vri)
        local expected
        expected=$(perl -0777 -ne '
            if (/#\s*EXPECT_START\n((?:#[^\n]*\n)+?)#\s*EXPECT_END/m) {
                my $b = $1; $b =~ s/^#[ \t]?//mg; chomp $b; print $b;
            }
        ' "$test")

        # 1. Host optimization matrix execution (-O0..-O3)
        for opt in -O0 -O1 -O2 -O3; do
            local bin_path="./scratch/packed_${test_base}_opt_${opt}.out"
            rm -f "$bin_path"
            local compile_out
            if ! compile_out=$($VIRC "$test" "$opt" -o "$bin_path" -q 2>&1); then
                echo "  [FAIL-MC] Packed $test_base $opt host compile"
                if [ -n "$compile_out" ]; then echo "$compile_out" | sed 's/^/    /' | head -20; fi
                GP_FAIL[$g]=$((GP_FAIL[$g]+1)); TOTAL_FAIL=$((TOTAL_FAIL+1))
                return
            fi
            if [ "$(uname -s)" = "Darwin" ]; then codesign -s - -f "$bin_path" >/dev/null 2>&1 || true; fi
            local actual
            actual=$("$bin_path" 2>&1 | sed -e :a -e '/^\n*$/{$d;N;};/\n$/ba')
            if [ "$actual" != "$expected" ]; then
                echo "  [FAIL-MC] Packed $test_base $opt host output mismatch"
                GP_FAIL[$g]=$((GP_FAIL[$g]+1)); TOTAL_FAIL=$((TOTAL_FAIL+1))
                return
            fi
        done

        # 2. Cross-target assembly inspection across (-O0..-O3)
        for opt in -O0 -O1 -O2 -O3; do
            # ARM64: must emit narrow store/load instructions
            local arm64_s="./scratch/packed_${test_base}_arm64_${opt}.s"
            rm -f "$arm64_s"
            if ! $VIRC "$test" --target linux-arm64 "$opt" -S -o "$arm64_s" -q >/dev/null 2>&1 \
                || [ ! -s "$arm64_s" ] \
                || ! grep -E -q "\b(strb|strh|ldrsb|ldrsh|ldrsw)\b|str\s+w" "$arm64_s"; then
                echo "  [FAIL-MC] Packed ARM64 $test_base $opt assembly verification"
                GP_FAIL[$g]=$((GP_FAIL[$g]+1)); TOTAL_FAIL=$((TOTAL_FAIL+1))
                return
            fi

            # x86-64: must emit mov byte ptr, mov word ptr, mov dword ptr, movsx, movsxd
            local x86_s="./scratch/packed_${test_base}_x86_${opt}.s"
            rm -f "$x86_s"
            if ! $VIRC "$test" --target linux-x86_64 "$opt" -S -o "$x86_s" -q >/dev/null 2>&1 \
                || [ ! -s "$x86_s" ] \
                || ! grep -E -q "byte ptr|word ptr|dword ptr|movsx|movsxd" "$x86_s"; then
                echo "  [FAIL-MC] Packed x86-64 $test_base $opt assembly verification"
                GP_FAIL[$g]=$((GP_FAIL[$g]+1)); TOTAL_FAIL=$((TOTAL_FAIL+1))
                return
            fi

            # RISC-V 64: must emit sb, lbu, and main: must NOT contain unaligned sh/sw/lh/lw
            local riscv_s="./scratch/packed_${test_base}_riscv_${opt}.s"
            rm -f "$riscv_s"
            if ! $VIRC "$test" --target linux-riscv64 "$opt" -S -o "$riscv_s" -q >/dev/null 2>&1 \
                || [ ! -s "$riscv_s" ] \
                || ! grep -E -q "\bsb\b" "$riscv_s" \
                || ! grep -E -q "\blbu\b" "$riscv_s"; then
                echo "  [FAIL-MC] Packed RISC-V $test_base $opt assembly verification"
                GP_FAIL[$g]=$((GP_FAIL[$g]+1)); TOTAL_FAIL=$((TOTAL_FAIL+1))
                return
            fi
            if ! perl -ne 'if (/main:/.../(?:\.size|\Z)/) { exit 1 if /\b(sh|sw|lh|lw)\b/; }' "$riscv_s"; then
                echo "  [FAIL-MC] Packed RISC-V $test_base $opt unaligned memory op in main"
                GP_FAIL[$g]=$((GP_FAIL[$g]+1)); TOTAL_FAIL=$((TOTAL_FAIL+1))
                return
            fi

            # Wasm32: must emit valid wasm module and contain explicit narrow store/load opcodes
            local wasm_out="./scratch/packed_${test_base}_wasm_${opt}.wasm"
            rm -f "$wasm_out"
            if ! $VIRC "$test" --target wasm32 "$opt" -o "$wasm_out" -q >/dev/null 2>&1 \
                || [ ! -s "$wasm_out" ]; then
                echo "  [FAIL-MC] Packed Wasm32 $test_base $opt build"
                GP_FAIL[$g]=$((GP_FAIL[$g]+1)); TOTAL_FAIL=$((TOTAL_FAIL+1))
                return
            fi
            if ! perl -e '
                undef $/;
                open my $f, "<:raw", $ARGV[0] or exit 1;
                my $b = <$f>;
                my $has_store = ($b =~ /[\x3c\x3d\x3e]/);
                my $has_load  = ($b =~ /[\x30-\x35]/);
                exit( ($has_store && $has_load) ? 0 : 1 );
            ' "$wasm_out"; then
                echo "  [FAIL-MC] Packed Wasm32 $test_base $opt bytecode verification (missing narrow store/load opcodes)"
                GP_FAIL[$g]=$((GP_FAIL[$g]+1)); TOTAL_FAIL=$((TOTAL_FAIL+1))
                return
            fi
        done
    done
    echo "  [PASS-MC] Packed host optimization matrix (-O0..-O3 across 4 fixtures)"
    GP_PASS[$g]=$((GP_PASS[$g]+1)); TOTAL_PASS=$((TOTAL_PASS+1))
    echo "  [PASS-MC] Packed cross-target matrix (-O0..-O3: ARM64, x86-64, RISC-V, Wasm across 4 fixtures)"
    GP_PASS[$g]=$((GP_PASS[$g]+1)); TOTAL_PASS=$((TOTAL_PASS+1))
}

run_register_opt_and_target_matrix() {
    local g=16
    local opt
    local fixtures=(
        "tests/strict_v2/volatile_widths_e2e.vri"
        "tests/strict_v2/register_scoped_collision_e2e.vri"
        "tests/strict_v2/register_entity_isolation_e2e.vri"
        "tests/strict_v2/register_x86_e2e.vri"
        "tests/test_register.vri"
        "tests/test_volatile.vri"
    )

    # 1. Host optimization matrix execution (-O0..-O3 across fixtures)
    for test in "${fixtures[@]}"; do
        local test_base
        test_base=$(basename "$test" .vri)
        local expected
        expected=$(perl -0777 -ne '
            if (/#\s*EXPECT_START\n((?:#[^\n]*\n)+?)#\s*EXPECT_END/m) {
                my $b = $1; $b =~ s/^#[ \t]?//mg; chomp $b; print $b;
            } elsif (/#\s*EXPECT:\s*([^\n]+)/) {
                print $1;
            }
        ' "$test")

        for opt in -O0 -O1 -O2 -O3; do
            local bin_path="./scratch/reg_${test_base}_opt_${opt}.out"
            rm -f "$bin_path"
            local compile_out
            if ! compile_out=$($VIRC "$test" "$opt" -o "$bin_path" -q 2>&1); then
                echo "  [FAIL-MC] Register/Volatile $test_base $opt host compile"
                if [ -n "$compile_out" ]; then echo "$compile_out" | sed 's/^/    /' | head -20; fi
                GP_FAIL[$g]=$((GP_FAIL[$g]+1)); TOTAL_FAIL=$((TOTAL_FAIL+1))
                return
            fi
            if [ "$(uname -s)" = "Darwin" ]; then codesign -s - -f "$bin_path" >/dev/null 2>&1 || true; fi
            local actual
            actual=$("$bin_path" 2>&1 | sed -e :a -e '/^\n*$/{$d;N;};/\n$/ba')
            if [ "$actual" != "$expected" ]; then
                echo "  [FAIL-MC] Register/Volatile $test_base $opt host output mismatch"
                echo "    Kỳ vọng: '$expected'"
                echo "    Thực tế: '$actual'"
                GP_FAIL[$g]=$((GP_FAIL[$g]+1)); TOTAL_FAIL=$((TOTAL_FAIL+1))
                return
            fi
        done
    done
    echo "  [PASS-MC] Register & volatile optimization matrix (-O0..-O3 host execution across 6 fixtures)"
    GP_PASS[$g]=$((GP_PASS[$g]+1)); TOTAL_PASS=$((TOTAL_PASS+1))

    # 2. Multi-target backend verification: ARM64 and x86-64 textual assembly (-S) and binary
    local arm64_s="./scratch/reg_collision_arm64.s"
    rm -f "$arm64_s"
    if ! $VIRC "tests/strict_v2/register_scoped_collision_e2e.vri" --target linux-arm64 -S -o "$arm64_s" -q >/dev/null 2>&1 \
        || [ ! -s "$arm64_s" ] \
        || ! grep -q "\bubfx\b" "$arm64_s" \
        || ! grep -q "\bbfi\b" "$arm64_s"; then
        echo "  [FAIL-MC] Register ARM64 assembly verification (missing ubfx or bfi)"
        GP_FAIL[$g]=$((GP_FAIL[$g]+1)); TOTAL_FAIL=$((TOTAL_FAIL+1))
        return
    fi

    local arm64_vol_s="./scratch/reg_vol_arm64.s"
    rm -f "$arm64_vol_s"
    if ! $VIRC "tests/strict_v2/volatile_widths_e2e.vri" --target linux-arm64 -S -o "$arm64_vol_s" -q >/dev/null 2>&1 \
        || [ ! -s "$arm64_vol_s" ] \
        || ! grep -q "\bdmb\b" "$arm64_vol_s" \
        || ! grep -q "\bldrh\b" "$arm64_vol_s" \
        || ! grep -q "\bstrh\b" "$arm64_vol_s"; then
        echo "  [FAIL-MC] Volatile ARM64 assembly verification (missing dmb, ldrh, or strh)"
        GP_FAIL[$g]=$((GP_FAIL[$g]+1)); TOTAL_FAIL=$((TOTAL_FAIL+1))
        return
    fi

    local arm64_vol_bin="./scratch/reg_vol_arm64.bin"
    rm -f "$arm64_vol_bin"
    local arm64_vol_ok=0
    if $VIRC "tests/strict_v2/volatile_widths_e2e.vri" --target linux-arm64 -o "$arm64_vol_bin" -q >/dev/null 2>&1 && [ -s "$arm64_vol_bin" ]; then
        if objdump -d "$arm64_vol_bin" 2>/dev/null | grep -E -q "\b(ldrh|strh|dmb)\b"; then
            arm64_vol_ok=1
        elif command -v llvm-objdump >/dev/null 2>&1 && llvm-objdump -d "$arm64_vol_bin" 2>/dev/null | grep -E -q "\b(ldrh|strh|dmb)\b"; then
            arm64_vol_ok=1
        elif command -v aarch64-linux-gnu-objdump >/dev/null 2>&1 && aarch64-linux-gnu-objdump -d "$arm64_vol_bin" 2>/dev/null | grep -E -q "\b(ldrh|strh|dmb)\b"; then
            arm64_vol_ok=1
        elif python3 -c 'import sys; b=open(sys.argv[1],"rb").read(); sys.exit(0 if b[:4]==b"\x7fELF" and (b"\xbf\x39\x03\xd5" in b or b"\xbf\x3b\x03\xd5" in b or b"\xbf\x3f\x03\xd5" in b) else 1)' "$arm64_vol_bin" 2>/dev/null; then
            arm64_vol_ok=1
        fi
    fi
    if [ "$arm64_vol_ok" -ne 1 ]; then
        echo "  [FAIL-MC] Volatile ARM64 binary/barrier verification"
        GP_FAIL[$g]=$((GP_FAIL[$g]+1)); TOTAL_FAIL=$((TOTAL_FAIL+1))
        return
    fi

    local x86_s="./scratch/reg_collision_x86.s"
    rm -f "$x86_s"
    if ! $VIRC "tests/strict_v2/register_scoped_collision_e2e.vri" --target linux-x86_64 -S -o "$x86_s" -q >/dev/null 2>&1 \
        || [ ! -s "$x86_s" ] \
        || ! grep -q -E "\bshr\b" "$x86_s" \
        || ! grep -q -E "\bshl\b" "$x86_s" \
        || ! grep -q -E "\band\b" "$x86_s" \
        || ! grep -q -E "\bor\b" "$x86_s"; then
        echo "  [FAIL-MC] Register x86-64 assembly verification (missing shr, shl, and, or)"
        GP_FAIL[$g]=$((GP_FAIL[$g]+1)); TOTAL_FAIL=$((TOTAL_FAIL+1))
        return
    fi

    local x86_vol_s="./scratch/reg_vol_x86.s"
    rm -f "$x86_vol_s"
    if ! $VIRC "tests/strict_v2/volatile_widths_e2e.vri" --target linux-x86_64 -S -o "$x86_vol_s" -q >/dev/null 2>&1 \
        || [ ! -s "$x86_vol_s" ] \
        || ! grep -q "\bmfence\b" "$x86_vol_s" \
        || ! grep -q "\bmovzx\b" "$x86_vol_s"; then
        echo "  [FAIL-MC] Volatile x86-64 assembly verification (missing mfence or movzx)"
        GP_FAIL[$g]=$((GP_FAIL[$g]+1)); TOTAL_FAIL=$((TOTAL_FAIL+1))
        return
    fi

    local x86_bin="./scratch/reg_x86.bin"
    rm -f "$x86_bin"
    if ! $VIRC "tests/strict_v2/register_x86_e2e.vri" --target linux-x86_64 -o "$x86_bin" -q >/dev/null 2>&1 \
        || [ ! -s "$x86_bin" ]; then
        echo "  [FAIL-MC] Register x86-64 binary lowering"
        GP_FAIL[$g]=$((GP_FAIL[$g]+1)); TOTAL_FAIL=$((TOTAL_FAIL+1))
        return
    fi

    local x86_vol_bin="./scratch/reg_vol_x86.bin"
    rm -f "$x86_vol_bin"
    local x86_vol_ok=0
    if $VIRC "tests/strict_v2/volatile_widths_e2e.vri" --target linux-x86_64 -o "$x86_vol_bin" -q >/dev/null 2>&1 && [ -s "$x86_vol_bin" ]; then
        if objdump -d "$x86_vol_bin" 2>/dev/null | grep -Fq "mfence"; then
            x86_vol_ok=1
        elif command -v llvm-objdump >/dev/null 2>&1 && llvm-objdump -d "$x86_vol_bin" 2>/dev/null | grep -Fq "mfence"; then
            x86_vol_ok=1
        elif command -v x86_64-linux-gnu-objdump >/dev/null 2>&1 && x86_64-linux-gnu-objdump -d "$x86_vol_bin" 2>/dev/null | grep -Fq "mfence"; then
            x86_vol_ok=1
        elif python3 -c 'import sys; b=open(sys.argv[1],"rb").read(); sys.exit(0 if b[:4]==b"\x7fELF" and b"\x0f\xae\xf0" in b else 1)' "$x86_vol_bin" 2>/dev/null; then
            x86_vol_ok=1
        fi
    fi
    if [ "$x86_vol_ok" -ne 1 ]; then
        echo "  [FAIL-MC] Volatile x86-64 mfence barrier binary verification"
        GP_FAIL[$g]=$((GP_FAIL[$g]+1)); TOTAL_FAIL=$((TOTAL_FAIL+1))
        return
    fi
    echo "  [PASS-MC] Register & volatile ARM64 and x86-64 backend parity (direct binary and -S assembly)"
    GP_PASS[$g]=$((GP_PASS[$g]+1)); TOTAL_PASS=$((TOTAL_PASS+1))

    # 3. Fail-closed target rejection: RISC-V and Wasm (both binary and -S)
    local riscv_out
    riscv_out=$($VIRC "tests/strict_v2/register_x86_e2e.vri" --target linux-riscv64 -q 2>&1)
    local riscv_rc=$?
    if [ $riscv_rc -eq 0 ] || ! echo "$riscv_out" | grep -Fq "E-RISCV-UNSUPPORTED"; then
        echo "  [FAIL-MC] Register RISC-V fail-closed binary verification"
        GP_FAIL[$g]=$((GP_FAIL[$g]+1)); TOTAL_FAIL=$((TOTAL_FAIL+1))
        return
    fi

    local riscv_s_out
    riscv_s_out=$($VIRC "tests/strict_v2/register_x86_e2e.vri" --target linux-riscv64 -S -q 2>&1)
    local riscv_s_rc=$?
    if [ $riscv_s_rc -eq 0 ] || ! echo "$riscv_s_out" | grep -Fq "E-RISCV-UNSUPPORTED"; then
        echo "  [FAIL-MC] Register RISC-V fail-closed -S verification"
        GP_FAIL[$g]=$((GP_FAIL[$g]+1)); TOTAL_FAIL=$((TOTAL_FAIL+1))
        return
    fi

    local wasm_out
    wasm_out=$($VIRC "tests/strict_v2/register_x86_e2e.vri" --target wasm32 -q 2>&1)
    local wasm_rc=$?
    if [ $wasm_rc -eq 0 ] || ! echo "$wasm_out" | grep -Fq "E-WASM-UNSUPPORTED"; then
        echo "  [FAIL-MC] Register Wasm fail-closed verification"
        GP_FAIL[$g]=$((GP_FAIL[$g]+1)); TOTAL_FAIL=$((TOTAL_FAIL+1))
        return
    fi
    echo "  [PASS-MC] Register RISC-V & Wasm compile-time fail-closed verification (binary & -S)"
    GP_PASS[$g]=$((GP_PASS[$g]+1)); TOTAL_PASS=$((TOTAL_PASS+1))
}

echo "=========================================================================="
if [ "$MODE" = "single" ]; then
    echo "  VIR COMPILER TEST SUITE — NHÓM $TARGET_GROUP"
else
    MODE_UPPER=$(echo "$MODE" | tr '[:lower:]' '[:upper:]')
    echo "  VIR COMPILER TEST SUITE — CHẾ ĐỘ [$MODE_UPPER]"
fi
echo "=========================================================================="
echo ""

run_group_1() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm  1: Tổng quan (§1.0 Separator, §1.1 Mở khối, §1.2 Pipeline IR)"
    echo "──────────────────────────────────────────────────────────────────────────"
    local pre_runner="./bin/pre-loop-test"
    local pre_src="tests/opt/pre_loop_test.vri"
    if [ ! -x "$pre_runner" ] || [ "$pre_src" -nt "$pre_runner" ]; then
        rm -f "$pre_runner"
        mkdir -p bin
        local tmp_pre="bin/.pre-loop-test.tmp.$$"
        rm -f "$tmp_pre"
        if "$BOOTSTRAP_VIRC" "$pre_src" -o "$tmp_pre" >/dev/null 2>&1 && [ -f "$tmp_pre" ]; then
            if [ "$(uname -s)" = "Darwin" ]; then codesign -s - -f "$tmp_pre" >/dev/null 2>&1 || true; fi
            if ! chmod +x "$tmp_pre" || ! mv -f "$tmp_pre" "$pre_runner"; then
                rm -f "$tmp_pre"
            fi
        else
            rm -f "$tmp_pre"
        fi
    fi
    if [ -x "$pre_runner" ] && "$pre_runner" --virc "$VIRC" >/dev/null 2>&1; then
        echo "  [PASS-CONTRACT] MIR PRE and loop transformations structural contract"
        GP_PASS[1]=$((${GP_PASS[1]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] MIR PRE or loop transformations structural contract"
        GP_FAIL[1]=$((${GP_FAIL[1]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    local irc_runner="./tests/test_irc_contract.sh"
    if [ -x "$irc_runner" ] && VIRC="$VIRC" "$irc_runner" >/dev/null 2>&1; then
        echo "  [PASS-CONTRACT] LIR George–Appel iterated register coalescing contract"
        GP_PASS[1]=$((${GP_PASS[1]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] LIR George–Appel iterated register coalescing contract"
        GP_FAIL[1]=$((${GP_FAIL[1]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    local o0_scale_runner="./tests/perf_contract/test_o0_regalloc_scalability.sh"
    if [ -x "$o0_scale_runner" ] && VIRC="$VIRC" "$o0_scale_runner" >/dev/null 2>&1; then
        echo "  [PASS-CONTRACT] LIR -O0 large-function linear-scan scalability and -O0..-O3 parity"
        GP_PASS[1]=$((${GP_PASS[1]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] LIR -O0 large-function linear-scan scalability and -O0..-O3 parity"
        GP_FAIL[1]=$((${GP_FAIL[1]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    local arena_cg_runner="./tests/perf_contract/test_arena_and_codegen_perf.sh"
    if [ -x "$arena_cg_runner" ] && VIRC="$VIRC" "$arena_cg_runner" >/dev/null 2>&1; then
        echo "  [PASS-CONTRACT] Arena block runtime/promotion algorithms & codegen latency budget"
        GP_PASS[1]=$((${GP_PASS[1]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] Arena block runtime/promotion algorithms & codegen latency budget"
        GP_FAIL[1]=$((${GP_FAIL[1]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    local typed_hir_runner="./tests/typed_hir_contract/verify_typed_hir_contract.sh"
    if [ -x "$typed_hir_runner" ] && "$typed_hir_runner" "$VIRC" >/dev/null 2>&1; then
        echo "  [PASS-CONTRACT] VIRC-ISS-0121 canonical Typed HIR, collision regressions (-O0..-O3), fail-closed mutations & streaming"
        GP_PASS[1]=$((${GP_PASS[1]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] VIRC-ISS-0121 canonical Typed HIR, collision regressions (-O0..-O3), fail-closed mutations & streaming"
        GP_FAIL[1]=$((${GP_FAIL[1]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    if [ "$MODE" = "min" ]; then
        run_test_in_group 1 "tests/vri/test_48.vri"
        run_test_in_group 1 "tests/vri/test_add.vri"
        run_test_in_group 1 "tests/vri/test_add_rt.vri"
        run_test_in_group 1 "tests/vri/test_div_pow2_signed.vri"
        run_test_in_group 1 "tests/opt_structural/pre_positive.vri"
        run_test_in_group 1 "tests/opt_structural/loop_fusion_positive.vri"
        run_test_in_group 1 "tests/opt_structural/loop_interchange_positive.vri"
        run_test_in_group 1 "tests/opt_structural/irc_briggs_positive.vri"
        run_test_in_group 1 "tests/opt_structural/irc_briggs_high_degree.vri"
        run_test_in_group 1 "tests/opt_structural/irc_george_positive.vri"
        run_test_in_group 1 "tests/opt_structural/irc_george_unshared.vri"
        run_test_in_group 1 "tests/opt_structural/irc_constrained_interference.vri"
        run_test_in_group 1 "tests/opt_structural/irc_spill_rewrite_positive.vri"
        run_test_in_group 1 "tests/strict_v2/test_spec1_separator_e2e.vri"
        run_test_in_group 1 "tests/strict_v2/test_spec1_pipeline_opt_tiers_e2e.vri"
        run_test_in_group 1 "tests/strict_v2/spec1_decl_comma_rejected.vri"
        run_test_in_group 1 "tests/strict_v2/spec1_when_colon_rejected.vri"
        run_test_in_group 1 "tests/strict_v2/spec1_when_do_rejected.vri"
        run_test_in_group 1 "tests/strict_v2/spec1_else_colon_rejected.vri"
    else
        run_test_in_group 1 "tests/vri/test_48.vri"
        run_test_in_group 1 "tests/vri/test_add.vri"
        run_test_in_group 1 "tests/vri/test_add_rt.vri"
        run_test_in_group 1 "tests/vri/test_add_rt2.vri"
        run_test_in_group 1 "tests/vri/test_adv_003_divzero.vri"
        run_test_in_group 1 "tests/vri/test_div_pow2_signed.vri"
        run_test_in_group 1 "tests/vri/test_adv_008_neg_not.vri"
        run_test_in_group 1 "tests/vri/test_adv_011_mem_offsets.vri"
        run_test_in_group 1 "tests/vri/test_adv_012_byte_rw.vri"
        run_test_in_group 1 "tests/vri/test_adv_015_large_alloc.vri"
        run_test_in_group 1 "tests/vri/test_adv_016_memset.vri"
        run_test_in_group 1 "tests/vri/test_adv_019_heap_frag.vri"
        run_test_in_group 1 "tests/vri/test_adv_020_memcopy.vri"
        run_test_in_group 1 "tests/vri/test_adv_021_nested5.vri"
        run_test_in_group 1 "tests/vri/test_adv_027_dead_code.vri"
        run_test_in_group 1 "tests/vri/test_adv_031_raw_write.vri"
        run_test_in_group 1 "tests/vri/test_adv_032_bubblesort.vri"
        run_test_in_group 1 "tests/vri/test_adv_038_hex.vri"
        run_test_in_group 1 "tests/vri/test_adv_048_linked_list.vri"
        run_test_in_group 1 "tests/vri/test_adv_050_aliasing.vri"
        run_test_in_group 1 "tests/vri/test_adv_051_bsearch.vri"
        run_test_in_group 1 "tests/vri/test_adv_052_gcd.vri"
        run_test_in_group 1 "tests/vri/test_adv_054_sieve.vri"
        run_test_in_group 1 "tests/vri/test_adv_060_spill30.vri"
        run_test_in_group 1 "tests/vri/test_adv_061_dead_store.vri"
        run_test_in_group 1 "tests/vri/test_adv_062_inline.vri"
        run_test_in_group 1 "tests/vri/test_adv_064_unused_arg.vri"
        run_test_in_group 1 "tests/vri/test_adv_065_redundant_load.vri"
        run_test_in_group 1 "tests/vri/test_adv_066_unroll.vri"
        run_test_in_group 1 "tests/vri/test_adv_067_bce.vri"
        run_test_in_group 1 "tests/vri/test_adv_074_minimal.vri"
        run_test_in_group 1 "tests/vri/test_adv_088_hanoi.vri"
        run_test_in_group 1 "tests/vri/test_adv_089_minmax.vri"
        run_test_in_group 1 "tests/vri/test_adv_091_tree.vri"
        run_test_in_group 1 "tests/vri/test_adv_092_compose.vri"
        run_test_in_group 1 "tests/vri/test_adv_094_reduce.vri"
        run_test_in_group 1 "tests/vri/test_adv_095_mutual_deep.vri"
        run_test_in_group 1 "tests/vri/test_adv_096_digit_sum.vri"
        run_test_in_group 1 "tests/vri/test_adv_098_large_arr.vri"
        run_test_in_group 1 "tests/vri/test_dot_simple.vri"
        run_test_in_group 1 "tests/vri/test_hello.vri"
        run_test_in_group 1 "tests/vri/test_nested_if.vri"
        run_test_in_group 1 "tests/vri/test_reassign.vri"
        run_test_in_group 1 "tests/vri/test_spill.vri"
        run_test_in_group 1 "tests/vri/test_this.vri"
        run_test_in_group 1 "tests/opt_structural/pre_positive.vri"
        run_test_in_group 1 "tests/opt_structural/loop_fusion_positive.vri"
        run_test_in_group 1 "tests/opt_structural/loop_interchange_positive.vri"
        run_test_in_group 1 "tests/opt_structural/irc_briggs_positive.vri"
        run_test_in_group 1 "tests/opt_structural/irc_briggs_high_degree.vri"
        run_test_in_group 1 "tests/opt_structural/irc_george_positive.vri"
        run_test_in_group 1 "tests/opt_structural/irc_george_unshared.vri"
        run_test_in_group 1 "tests/opt_structural/irc_constrained_interference.vri"
        run_test_in_group 1 "tests/opt_structural/irc_spill_rewrite_positive.vri"
        run_test_in_group 1 "tests/strict_v2/test_spec1_separator_e2e.vri"
        run_test_in_group 1 "tests/strict_v2/test_spec1_pipeline_opt_tiers_e2e.vri"
        run_test_in_group 1 "tests/strict_v2/spec1_decl_comma_rejected.vri"
        run_test_in_group 1 "tests/strict_v2/spec1_when_colon_rejected.vri"
        run_test_in_group 1 "tests/strict_v2/spec1_when_do_rejected.vri"
        run_test_in_group 1 "tests/strict_v2/spec1_else_colon_rejected.vri"
    fi
    local pass_cnt=${GP_PASS[1]}
    local fail_cnt=${GP_FAIL[1]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 1: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_2() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm  2: Chú thích (Comments)"
    echo "──────────────────────────────────────────────────────────────────────────"
    if [ "$MODE" = "min" ]; then
        run_test_in_group 2 "tests/bootstrap_codegen/cg_comment.vri"
        run_test_in_group 2 "tests/bootstrap_codegen/cg_edge_comment_eof.vri"
        run_test_in_group 2 "tests/bootstrap_codegen/utf8_comment_and_string.vri"
        run_test_in_group 2 "tests/bootstrap_codegen/utf8_identifier_comment.vri"
        run_test_in_group 2 "tests/strict_v2/test_spec2_comments_comprehensive_e2e.vri"
    else
        run_test_in_group 2 "tests/bootstrap_codegen/cg_comment.vri"
        run_test_in_group 2 "tests/bootstrap_codegen/cg_edge_comment_eof.vri"
        run_test_in_group 2 "tests/bootstrap_codegen/utf8_comment_and_string.vri"
        run_test_in_group 2 "tests/bootstrap_codegen/utf8_identifier_comment.vri"
        run_test_in_group 2 "tests/strict_v2/test_spec2_comments_comprehensive_e2e.vri"
    fi
    local pass_cnt=${GP_PASS[2]}
    local fail_cnt=${GP_FAIL[2]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 2: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_3() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm  3: Hệ thống Module (include, import, export)"
    echo "──────────────────────────────────────────────────────────────────────────"
    if bash tests/test_viron_web.sh; then
        echo "  [PASS-CONTRACT] VIRON-ISS-0004 registry and dual OAuth flows"
        GP_PASS[3]=$((${GP_PASS[3]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] VIRON-ISS-0004 registry and dual OAuth flows"
        GP_FAIL[3]=$((${GP_FAIL[3]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    local mod_runner="./bin/module-resolver-test"
    local mod_src="tests/module/resolver_test.vri"
    if [ ! -x "$mod_runner" ] || [ "$mod_src" -nt "$mod_runner" ]; then
        rm -f "$mod_runner"
        mkdir -p bin
        local tmp_mod="bin/.module-resolver-test.tmp.$$"
        rm -f "$tmp_mod"
        if "$BOOTSTRAP_VIRC" "$mod_src" -o "$tmp_mod" >/dev/null 2>&1 && [ -f "$tmp_mod" ]; then
            if [ "$(uname -s)" = "Darwin" ]; then codesign -s - -f "$tmp_mod" >/dev/null 2>&1 || true; fi
            if ! chmod +x "$tmp_mod" || ! mv -f "$tmp_mod" "$mod_runner"; then
                rm -f "$tmp_mod"
            fi
        else
            rm -f "$tmp_mod"
        fi
    fi
    if [ -x "$mod_runner" ] && "$mod_runner" >/dev/null 2>&1; then
        echo "  [PASS-CONTRACT] module registry, diagnostics, and compiler dependency closure"
        GP_PASS[3]=$((${GP_PASS[3]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] module registry, diagnostics, or compiler dependency closure"
        GP_FAIL[3]=$((${GP_FAIL[3]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    local pass_chk="./bin/vir-pass-check"
    local pass_chk_src="tools/vir-pass-check/src/main.vri"
    if [ ! -x "$pass_chk" ] || [ "$pass_chk_src" -nt "$pass_chk" ]; then
        rm -f "$pass_chk"
        mkdir -p bin
        local tmp_chk="bin/.vir-pass-check.tmp.$$"
        rm -f "$tmp_chk"
        if "$BOOTSTRAP_VIRC" "$pass_chk_src" -o "$tmp_chk" >/dev/null 2>&1 && [ -f "$tmp_chk" ]; then
            if [ "$(uname -s)" = "Darwin" ]; then codesign -s - -f "$tmp_chk" >/dev/null 2>&1 || true; fi
            if ! chmod +x "$tmp_chk" || ! mv -f "$tmp_chk" "$pass_chk"; then
                rm -f "$tmp_chk"
            fi
        else
            rm -f "$tmp_chk"
        fi
    fi
    if [ -x "$pass_chk" ] && "$pass_chk" >/dev/null 2>&1 &&
       PASS_CHECK="$pass_chk" bash tests/test_compiler_dependency_hygiene.sh >/dev/null 2>&1; then
        echo "  [PASS-CONTRACT] pass architecture orchestrators, stdlib boundary, and module dependency hygiene"
        GP_PASS[3]=$((${GP_PASS[3]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] pass architecture orchestrators, stdlib boundary, or module dependency hygiene"
        GP_FAIL[3]=$((${GP_FAIL[3]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    if tests/backend_convergence/test_backend_convergence_gates.sh >/dev/null 2>&1; then
        echo "  [PASS-CONTRACT] backend ownership manifest schema and convergence gate invariants"
        GP_PASS[3]=$((${GP_PASS[3]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] backend ownership manifest schema or convergence gate invariants"
        GP_FAIL[3]=$((${GP_FAIL[3]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    rm -f "$COMPILER_INGEST_OUT"
    local compiler_ingest_ok=0
    if "$VIRC" compiler/src/entry.vri -o "$COMPILER_INGEST_OUT" >/dev/null 2>&1; then
        if [ "$(uname -s)" = "Darwin" ]; then
            codesign -s - -i virc -f "$COMPILER_INGEST_OUT" >/dev/null 2>&1 || compiler_ingest_ok=1
        fi
        if [ "$compiler_ingest_ok" -eq 0 ] && ! "$COMPILER_INGEST_OUT" --version >/dev/null 2>&1; then
            compiler_ingest_ok=1
        fi
    else
        compiler_ingest_ok=1
    fi
    if [ "$compiler_ingest_ok" -eq 0 ]; then
        echo "  [PASS] native compiler project ingestion"
        GP_PASS[3]=$((${GP_PASS[3]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL] native compiler project ingestion"
        GP_FAIL[3]=$((${GP_FAIL[3]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    rm -f "$COMPILER_INGEST_OUT"
    local stdlib_modules_out
    if stdlib_modules_out=$(VIRC="$VIRC" tests/test_stdlib_modules.sh 2>&1); then
        echo "  [PASS-CONTRACT] standalone standard-library module frontend verification"
        GP_PASS[3]=$((${GP_PASS[3]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] standalone standard-library module frontend verification"
        echo "$stdlib_modules_out" | sed 's/^/    /' | tail -35
        GP_FAIL[3]=$((${GP_FAIL[3]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    local stdlib_conf_neg_out
    if stdlib_conf_neg_out=$(VIR_STDLIB_CHECK=./bin/vir-stdlib-check bash tests/stdlib_contract/test_conformance_negative.sh 2>&1); then
        echo "  [PASS-CONTRACT] stdlib conformance negative and security-tier promotion gates"
        GP_PASS[3]=$((${GP_PASS[3]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] stdlib conformance negative and security-tier promotion gates"
        echo "$stdlib_conf_neg_out" | sed 's/^/    /' | tail -25
        GP_FAIL[3]=$((${GP_FAIL[3]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    local stdlib_tls_sec_out
    if stdlib_tls_sec_out=$(VIRC="$VIRC" bash tests/stdlib_contract/test_security_tls_backend_contract.sh 2>&1); then
        echo "  [PASS-CONTRACT] TLS native backend fail-closed and missing-backend security gates"
        GP_PASS[3]=$((${GP_PASS[3]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] TLS native backend fail-closed and missing-backend security gates"
        echo "$stdlib_tls_sec_out" | sed 's/^/    /' | tail -25
        GP_FAIL[3]=$((${GP_FAIL[3]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    run_contract_suite_in_group 3 "stdlib security and fail-closed contracts" "tests/stdlib_contract/manifest.tsv" "tests/stdlib_contract" "$HOST_TARGET" "" "" 1
    local single_form_out
    local language_boundary_out
    if language_boundary_out=$(bash tests/test_language_library_boundary.sh 2>&1); then
        echo "  [PASS-CONTRACT] VIR-ISS-0012 bilingual language/library boundary"
        GP_PASS[3]=$((${GP_PASS[3]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] VIR-ISS-0012 bilingual language/library boundary"
        echo "$language_boundary_out" | sed 's/^/    /' | tail -20
        GP_FAIL[3]=$((${GP_FAIL[3]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    if single_form_out=$(VIRC="$VIRC" tests/test_module_single_form_dependency.sh 2>&1); then
        echo "  [PASS-CONTRACT] single dependency form enforcement (E2115 early failure)"
        GP_PASS[3]=$((${GP_PASS[3]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] single dependency form enforcement (E2115 early failure)"
        echo "$single_form_out" | sed 's/^/    /' | tail -35
        GP_FAIL[3]=$((${GP_FAIL[3]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    local scope_iso_out
    if scope_iso_out=$(VIRC="$VIRC" tests/test_module_scope_isolation.sh 2>&1); then
        echo "  [PASS-CONTRACT] uniform module scope isolation, order permutation, and runtime symbol binding"
        GP_PASS[3]=$((${GP_PASS[3]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] uniform module scope isolation, order permutation, or runtime symbol binding"
        echo "$scope_iso_out" | sed 's/^/    /' | tail -35
        GP_FAIL[3]=$((${GP_FAIL[3]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    local lowering_diagnostic_out
    if lowering_diagnostic_out=$(VIRC="$VIRC" tests/test_lowering_enum_diagnostic.sh 2>&1); then
        echo "  [PASS-CONTRACT] lowering enum diagnostic provenance and fail-closed output"
        GP_PASS[3]=$((${GP_PASS[3]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] lowering enum diagnostic provenance or fail-closed output"
        echo "$lowering_diagnostic_out" | sed 's/^/    /' | tail -25
        GP_FAIL[3]=$((${GP_FAIL[3]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    local registry_naming_out
    if registry_naming_out=$(python3 tools/check_registry_naming.py 2>&1); then
        echo "  [PASS-CONTRACT] stdlib registry naming conformance and negative gate"
        GP_PASS[3]=$((${GP_PASS[3]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] stdlib registry naming conformance and negative gate"
        echo "$registry_naming_out" | sed 's/^/    /' | tail -35
        GP_FAIL[3]=$((${GP_FAIL[3]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    if [ "$MODE" = "min" ]; then
        run_test_in_group 3 "tests/bootstrap_codegen/cg_include_basic.vri"
        run_test_in_group 3 "tests/bootstrap_codegen/cg_include_nested.vri"
        run_test_in_group 3 "tests/test_expose.vri"
        run_test_in_group 3 "tests/strict_v2/module_double_colon_rejected.vri"
        run_test_in_group 3 "tests/strict_v2/include_double_colon_rejected.vri"
        run_test_in_group 3 "tests/strict_v2/import_double_colon_rejected.vri"
        run_test_in_group 3 "tests/strict_v2/double_colon_in_data_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/package_toposort_cycle_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/collections_vec_consumer_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/canonical_vec_facade_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/canonical_option_namespace_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/canonical_result_direct_compat_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/canonical_string_namespace_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/string_legacy_compat_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/string_legacy_public_import_rejected.vri"
        run_test_in_group 3 "tests/strict_v2/vec_json_push_vec_first_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/vec_json_push_json_first_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/rand_canonical_consumer_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/crypto_rng_canonical_consumer_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/crypto_hash_sha256_known_answers_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/crypto_hash_sha512_known_answers_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/net_socket_address_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/env_platform_ffi_target_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/env_legacy_module_removed_rejected.vri"
        run_test_in_group 3 "tests/strict_v2/time_linux_sysclock_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/time_clock_wall_sleep_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/sys_clock_gettime_target_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/ffi_wrong_target_branch_repro.vri"
        run_test_in_group 3 "tests/strict_v2/ffi_wrong_target_local_or_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/json_canonical_consumer_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/json_compat_consumer_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/json_raw_helpers_rejected.vri"
        run_test_in_group 3 "tests/modules/test_flat_include.vri"
        run_test_in_group 3 "tests/modules/test_include_only.vri"
        run_test_in_group 3 "tests/modules/test_multi_include_positive.vri"
        run_test_in_group 3 "tests/modules/test_multi_include_alias_compat_rejected.vri"
        run_test_in_group 3 "tests/modules/test_multi_include_missing_rejected.vri"
        run_test_in_group 3 "tests/modules/test_multi_include_over_64_missing_rejected.vri"
        run_test_in_group 3 "tests/modules/test_import_only.vri"
        run_test_in_group 3 "tests/modules/test_import_no_export_rejected.vri"
        run_test_in_group 3 "tests/modules/test_import_unexported_symbol_rejected.vri"
        run_test_in_group 3 "tests/modules/test_import_preceding_include_rejected.vri"
        run_test_in_group 3 "tests/modules/test_import_export_kinds_positive.vri"
        run_test_in_group 3 "tests/modules/import_entity_methods/registered.vri"
        run_test_in_group 3 "tests/modules/import_entity_methods/direct_path.vri"
        run_test_in_group 3 "tests/modules/import_entity_methods/include_control.vri"
        run_test_in_group 3 "tests/modules/import_entity_methods/unexported_rejected.vri"
        run_test_in_group 3 "tests/modules/enum_constructor_import/main.vri"
        run_test_in_group 3 "tests/modules/enum_constructor_import/ambiguous_method_rejected.vri"
        run_test_in_group 3 "tests/strict_v2/entity_method_dotted_end_rejected.vri"
        run_test_in_group 3 "tests/strict_v2/top_level_method_rejected.vri"
        run_test_in_group 3 "tests/modules/test_import_alias_positive.vri"
        run_test_in_group 3 "tests/modules/test_import_repeated_alias_positive.vri"
        run_test_in_group 3 "tests/modules/test_import_missing_symbol_rejected.vri"
        run_test_in_group 3 "tests/modules/test_import_direct_path_private_rejected.vri"
        run_test_in_group 3 "tests/modules/test_import_repeated_private_rejected.vri"
        run_test_in_group 3 "tests/modules/test_import_nested_dependency_positive.vri"
        run_test_in_group 3 "tests/modules/test_import_nested_private_rejected.vri"
        run_test_in_group 3 "tests/modules/test_import_nested_include_private_rejected.vri"
        run_test_in_group 3 "tests/modules/test_diamond_dedup.vri"
        run_test_in_group 3 "tests/modules/test_flat_diamond.vri"
        run_test_in_group 3 "tests/modules/nested_registry_positive/entry.vri"
        run_test_in_group 3 "tests/modules/registry_duplicate/duplicate_rejected.vri"
        run_test_in_group 3 "tests/modules/registry_malformed/malformed_rejected.vri"
        run_test_in_group 3 "tests/modules/registry_missing/missing_rejected.vri"
        run_test_in_group 3 "tests/modules/registry_prefix_collision/prefix_collision_rejected.vri"
        run_test_in_group 3 "tests/modules/registry_cross_file_duplicate/cross_file_duplicate_rejected.vri"
        run_test_in_group 3 "tests/modules/registry_stdlib_collision/stdlib_collision_rejected.vri"
        run_test_in_group 3 "tests/modules/test_whole_module_import_positive.vri"
        run_test_in_group 3 "tests/modules/test_whole_module_import_alias_positive.vri"
        run_test_in_group 3 "tests/modules/test_whole_module_import_collision_positive.vri"
        run_test_in_group 3 "tests/modules/test_whole_module_import_unqualified_rejected.vri"
        run_test_in_group 3 "tests/modules/test_whole_module_import_private_rejected.vri"
        run_test_in_group 3 "tests/modules/test_whole_module_export_kinds_positive.vri"
        run_test_in_group 3 "tests/modules/test_whole_module_private_const_rejected.vri"
        run_test_in_group 3 "tests/modules/test_whole_module_private_enum_rejected.vri"
        run_test_in_group 3 "tests/modules/test_whole_module_private_entity_rejected.vri"
        run_test_in_group 3 "tests/modules/test_whole_module_shadowing_e2e.vri"
        run_test_in_group 3 "tests/modules/test_mixed_include_import_rejected.vri"
        run_test_in_group 3 "tests/modules/test_include_selective_import_rejected.vri"
        run_test_in_group 3 "tests/modules/test_selective_import_preceding_include_rejected.vri"
        run_test_in_group 3 "tests/modules/test_selective_import_alias_include_rejected.vri"
        run_test_in_group 3 "tests/modules/test_selective_import_spelling_convergence_rejected.vri"
        run_test_in_group 3 "tests/modules/test_transitive_mixed_include_selective_import_rejected.vri"
        run_test_in_group 3 "tests/modules/test_selective_import_valid_closure_positive.vri"
        run_test_in_group 3 "tests/modules/test_include_duplicate_decl_rejected.vri"
        run_test_in_group 3 "tests/modules/test_imported_closure_selective_positive.vri"
        run_test_in_group 3 "tests/modules/test_imported_closure_whole_positive.vri"
        run_test_in_group 3 "tests/modules/test_imported_closure_alias_positive.vri"
        run_test_in_group 3 "tests/modules/test_imported_closure_private_rejected.vri"
        run_test_in_group 3 "tests/modules/test_imported_closure_whole_private_rejected.vri"
    else
        run_test_in_group 3 "tests/bootstrap_codegen/cg_include_basic.vri"
        run_test_in_group 3 "tests/bootstrap_codegen/cg_include_nested.vri"
        run_test_in_group 3 "tests/test_expose.vri"
        run_test_in_group 3 "tests/strict_v2/module_double_colon_rejected.vri"
        run_test_in_group 3 "tests/strict_v2/include_double_colon_rejected.vri"
        run_test_in_group 3 "tests/strict_v2/import_double_colon_rejected.vri"
        run_test_in_group 3 "tests/strict_v2/double_colon_in_data_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/package_toposort_cycle_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/collections_vec_consumer_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/canonical_vec_facade_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/canonical_option_namespace_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/canonical_result_direct_compat_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/canonical_string_namespace_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/string_legacy_compat_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/string_legacy_public_import_rejected.vri"
        run_test_in_group 3 "tests/strict_v2/vec_json_push_vec_first_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/vec_json_push_json_first_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/rand_canonical_consumer_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/crypto_rng_canonical_consumer_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/crypto_hash_sha256_known_answers_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/crypto_hash_sha512_known_answers_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/net_socket_address_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/env_platform_ffi_target_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/env_legacy_module_removed_rejected.vri"
        run_test_in_group 3 "tests/strict_v2/time_linux_sysclock_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/time_clock_wall_sleep_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/sys_clock_gettime_target_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/ffi_wrong_target_branch_repro.vri"
        run_test_in_group 3 "tests/strict_v2/ffi_wrong_target_local_or_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/json_canonical_consumer_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/json_compat_consumer_e2e.vri"
        run_test_in_group 3 "tests/strict_v2/json_raw_helpers_rejected.vri"
        run_test_in_group 3 "tests/test_module_system.vri"
        run_test_in_group 3 "tests/test_vir_pkg_native.vri"
        run_test_in_group 3 "tests/vri/test_expose.vri"
        run_test_in_group 3 "tests/modules/test_flat_include.vri"
        run_test_in_group 3 "tests/modules/test_include_only.vri"
        run_test_in_group 3 "tests/modules/test_multi_include_positive.vri"
        run_test_in_group 3 "tests/modules/test_multi_include_alias_compat_rejected.vri"
        run_test_in_group 3 "tests/modules/test_multi_include_missing_rejected.vri"
        run_test_in_group 3 "tests/modules/test_multi_include_over_64_missing_rejected.vri"
        run_test_in_group 3 "tests/modules/test_import_only.vri"
        run_test_in_group 3 "tests/modules/test_import_no_export_rejected.vri"
        run_test_in_group 3 "tests/modules/test_import_unexported_symbol_rejected.vri"
        run_test_in_group 3 "tests/modules/test_import_preceding_include_rejected.vri"
        run_test_in_group 3 "tests/modules/test_import_export_kinds_positive.vri"
        run_test_in_group 3 "tests/modules/import_entity_methods/registered.vri"
        run_test_in_group 3 "tests/modules/import_entity_methods/direct_path.vri"
        run_test_in_group 3 "tests/modules/import_entity_methods/include_control.vri"
        run_test_in_group 3 "tests/modules/import_entity_methods/unexported_rejected.vri"
        run_test_in_group 3 "tests/modules/enum_constructor_import/main.vri"
        run_test_in_group 3 "tests/modules/enum_constructor_import/ambiguous_method_rejected.vri"
        run_test_in_group 3 "tests/strict_v2/entity_method_dotted_end_rejected.vri"
        run_test_in_group 3 "tests/strict_v2/top_level_method_rejected.vri"
        run_test_in_group 3 "tests/modules/test_import_alias_positive.vri"
        run_test_in_group 3 "tests/modules/test_import_repeated_alias_positive.vri"
        run_test_in_group 3 "tests/modules/test_import_missing_symbol_rejected.vri"
        run_test_in_group 3 "tests/modules/test_import_direct_path_private_rejected.vri"
        run_test_in_group 3 "tests/modules/test_import_repeated_private_rejected.vri"
        run_test_in_group 3 "tests/modules/test_import_nested_dependency_positive.vri"
        run_test_in_group 3 "tests/modules/test_import_nested_private_rejected.vri"
        run_test_in_group 3 "tests/modules/test_import_nested_include_private_rejected.vri"
        run_test_in_group 3 "tests/modules/test_diamond_dedup.vri"
        run_test_in_group 3 "tests/modules/test_flat_diamond.vri"
        run_test_in_group 3 "tests/modules/nested_registry_positive/entry.vri"
        run_test_in_group 3 "tests/modules/registry_duplicate/duplicate_rejected.vri"
        run_test_in_group 3 "tests/modules/registry_malformed/malformed_rejected.vri"
        run_test_in_group 3 "tests/modules/registry_missing/missing_rejected.vri"
        run_test_in_group 3 "tests/modules/registry_prefix_collision/prefix_collision_rejected.vri"
        run_test_in_group 3 "tests/modules/registry_cross_file_duplicate/cross_file_duplicate_rejected.vri"
        run_test_in_group 3 "tests/modules/registry_stdlib_collision/stdlib_collision_rejected.vri"
        run_test_in_group 3 "tests/modules/test_whole_module_import_positive.vri"
        run_test_in_group 3 "tests/modules/test_whole_module_import_alias_positive.vri"
        run_test_in_group 3 "tests/modules/test_whole_module_import_collision_positive.vri"
        run_test_in_group 3 "tests/modules/test_whole_module_import_unqualified_rejected.vri"
        run_test_in_group 3 "tests/modules/test_whole_module_import_private_rejected.vri"
        run_test_in_group 3 "tests/modules/test_whole_module_export_kinds_positive.vri"
        run_test_in_group 3 "tests/modules/test_whole_module_private_const_rejected.vri"
        run_test_in_group 3 "tests/modules/test_whole_module_private_enum_rejected.vri"
        run_test_in_group 3 "tests/modules/test_whole_module_private_entity_rejected.vri"
        run_test_in_group 3 "tests/modules/test_whole_module_shadowing_e2e.vri"
        run_test_in_group 3 "tests/modules/test_mixed_include_import_rejected.vri"
        run_test_in_group 3 "tests/modules/test_include_selective_import_rejected.vri"
        run_test_in_group 3 "tests/modules/test_selective_import_preceding_include_rejected.vri"
        run_test_in_group 3 "tests/modules/test_selective_import_alias_include_rejected.vri"
        run_test_in_group 3 "tests/modules/test_selective_import_spelling_convergence_rejected.vri"
        run_test_in_group 3 "tests/modules/test_transitive_mixed_include_selective_import_rejected.vri"
        run_test_in_group 3 "tests/modules/test_selective_import_valid_closure_positive.vri"
        run_test_in_group 3 "tests/modules/test_include_duplicate_decl_rejected.vri"
        run_test_in_group 3 "tests/modules/test_imported_closure_selective_positive.vri"
        run_test_in_group 3 "tests/modules/test_imported_closure_whole_positive.vri"
        run_test_in_group 3 "tests/modules/test_imported_closure_alias_positive.vri"
        run_test_in_group 3 "tests/modules/test_imported_closure_private_rejected.vri"
        run_test_in_group 3 "tests/modules/test_imported_closure_whole_private_rejected.vri"
    fi
    if bash tests/test_no_raw_struct_offsets.sh; then
        GP_PASS[3]=$((${GP_PASS[3]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        GP_FAIL[3]=$((${GP_FAIL[3]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    local pass_cnt=${GP_PASS[3]}
    local fail_cnt=${GP_FAIL[3]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 3: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_4() {
    if BOOTSTRAP_VIRC="$BOOTSTRAP_VIRC" bash tests/test_semantic_identity.sh; then
        GP_PASS[4]=$((${GP_PASS[4]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        GP_FAIL[4]=$((${GP_FAIL[4]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    if VIRC="$VIRC" BOOTSTRAP_VIRC="$BOOTSTRAP_VIRC" bash tests/test_generic_migration.sh; then
        GP_PASS[4]=$((${GP_PASS[4]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        GP_FAIL[4]=$((${GP_FAIL[4]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    local generic_opt
    for generic_opt in -O0 -O1 -O2 -O3; do
        run_contract_suite_in_group 4 "VIR-ISS-0001 canonical generic rejection $generic_opt" \
            "tests/language_closure/generics.tsv" "tests/language_closure" \
            "${LANGUAGE_CLOSURE_TARGET:-$HOST_TARGET}" "" "$generic_opt"
        run_contract_suite_in_group 4 "VIR-ISS-0002 type identity $generic_opt" \
            "tests/language_closure/typeIdentity.tsv" "tests/language_closure" \
            "${LANGUAGE_CLOSURE_TARGET:-$HOST_TARGET}" "" "$generic_opt"
    done
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm  4: Kiểu dữ liệu (Primitives, Casts, Nil-safety)"
    echo "──────────────────────────────────────────────────────────────────────────"
    local float_runner="./bin/f32-f64-test"
    local float_src="tests/codegen/f32_f64_test.vri"
    if [ ! -x "$float_runner" ] || [ "$float_src" -nt "$float_runner" ]; then
        rm -f "$float_runner"
        mkdir -p bin
        local tmp_float="bin/.f32-f64-test.tmp.$$"
        rm -f "$tmp_float"
        if "$BOOTSTRAP_VIRC" "$float_src" -o "$tmp_float" >/dev/null 2>&1 && [ -f "$tmp_float" ]; then
            if [ "$(uname -s)" = "Darwin" ]; then codesign -s - -f "$tmp_float" >/dev/null 2>&1 || true; fi
            if ! chmod +x "$tmp_float" || ! mv -f "$tmp_float" "$float_runner"; then
                rm -f "$tmp_float"
            fi
        else
            rm -f "$tmp_float"
        fi
    fi
    if [ -x "$float_runner" ] && "$float_runner" --virc "$VIRC" >/dev/null 2>&1; then
        echo "  [PASS-CONTRACT] Floating-point printing and cast verification"
        GP_PASS[4]=$((${GP_PASS[4]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] Floating-point printing and cast verification"
        GP_FAIL[4]=$((${GP_FAIL[4]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    if [ "$MODE" = "min" ]; then
        run_test_in_group 4 "tests/test_adv_001_i64_max.vri"
        run_test_in_group 4 "tests/test_adv_009_bool_chain.vri"
        run_test_in_group 4 "tests/test_cast_probe.vri"
        run_test_in_group 4 "tests/strict_v2/float_int_cast_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_int_cast_boundaries_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_int_cast_nan_trap_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_int_cast_variable_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_int_cast_call_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_int_cast_spill_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_int_cast_store_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_int_cast_overflow_trap_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_int_cast_infinity_trap_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_i8_cast_range_trap_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_i16_cast_range_trap_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_i32_cast_range_trap_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_i64_cast_range_trap_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_negative_comparison_e2e.vri"
        # Generic Monomorphization & Type System (GENERIC-001 -> GENERIC-012)
        run_test_in_group 4 "tests/spec_gap_contract/generic_identity.vri"
        run_test_in_group 4 "tests/spec_gap_contract/generic_mismatch_negative.vri"
        run_test_in_group 4 "tests/spec_gap_contract/generic_two_type_entity.vri"
        run_test_in_group 4 "tests/spec_gap_contract/generic_specialization_isolation.vri"
        run_test_in_group 4 "tests/spec_gap_contract/generic_wrong_arity_negative.vri"
        run_test_in_group 4 "tests/spec_gap_contract/generic_unresolved_type_negative.vri"
        run_test_in_group 4 "tests/spec_gap_contract/generic_slice_type.vri"
        run_test_in_group 4 "tests/spec_gap_contract/generic_ref_type.vri"
        run_test_in_group 4 "tests/spec_gap_contract/generic_func_type.vri"
        run_test_in_group 4 "tests/spec_gap_contract/generic_nested_bracket_split.vri"
        run_test_in_group 4 "tests/spec_gap_contract/generic_collision_disambiguation.vri"
        run_test_in_group 4 "tests/spec_gap_contract/generic_multi_unresolved_negative.vri"
        run_test_in_group 4 "tests/test_void_value_lowering.vri"
        run_test_in_group 4 "tests/strict_v2/scalar_fp_regalloc_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/loop_bce_and_indexed_e2e.vri"
    else
        run_test_in_group 4 "tests/test_adv_001_i64_max.vri"
        run_test_in_group 4 "tests/test_adv_009_bool_chain.vri"
        run_test_in_group 4 "tests/test_cast_probe.vri"
        run_test_in_group 4 "tests/strict_v2/float_int_cast_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_int_cast_boundaries_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_int_cast_nan_trap_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_int_cast_variable_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_int_cast_call_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_int_cast_spill_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_int_cast_store_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_int_cast_overflow_trap_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_int_cast_infinity_trap_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_i8_cast_range_trap_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_i16_cast_range_trap_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_i32_cast_range_trap_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_i64_cast_range_trap_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/float_negative_comparison_e2e.vri"
        run_test_in_group 4 "tests/test_float.vri"
        run_test_in_group 4 "tests/test_float2.vri"
        run_test_in_group 4 "tests/test_float3.vri"
        run_test_in_group 4 "tests/test_float4.vri"
        run_test_in_group 4 "tests/test_float_check.vri"
        run_test_in_group 4 "tests/test_float_literal_boundaries.vri"
        run_test_in_group 4 "tests/test_float_literal_e2e.vri"
        run_test_in_group 4 "tests/test_float_rw.vri"
        run_test_in_group 4 "tests/vri/test_adv_001_i64_max.vri"
        run_test_in_group 4 "tests/vri/test_adv_009_bool_chain.vri"
        # Generic Monomorphization & Type System (GENERIC-001 -> GENERIC-012)
        run_test_in_group 4 "tests/spec_gap_contract/generic_identity.vri"
        run_test_in_group 4 "tests/spec_gap_contract/generic_mismatch_negative.vri"
        run_test_in_group 4 "tests/spec_gap_contract/generic_two_type_entity.vri"
        run_test_in_group 4 "tests/spec_gap_contract/generic_specialization_isolation.vri"
        run_test_in_group 4 "tests/spec_gap_contract/generic_wrong_arity_negative.vri"
        run_test_in_group 4 "tests/spec_gap_contract/generic_unresolved_type_negative.vri"
        run_test_in_group 4 "tests/spec_gap_contract/generic_slice_type.vri"
        run_test_in_group 4 "tests/spec_gap_contract/generic_ref_type.vri"
        run_test_in_group 4 "tests/spec_gap_contract/generic_func_type.vri"
        run_test_in_group 4 "tests/spec_gap_contract/generic_nested_bracket_split.vri"
        run_test_in_group 4 "tests/spec_gap_contract/generic_collision_disambiguation.vri"
        run_test_in_group 4 "tests/spec_gap_contract/generic_multi_unresolved_negative.vri"
        run_test_in_group 4 "tests/test_void_value_lowering.vri"
        run_test_in_group 4 "tests/strict_v2/scalar_fp_regalloc_e2e.vri"
        run_test_in_group 4 "tests/strict_v2/loop_bce_and_indexed_e2e.vri"
    fi
    run_contract_suite_in_group 4 \
        "Full type-system soundness contract" \
        "tests/type_safety_contract/manifest.tsv" \
        "tests/type_safety_contract" \
        "${TYPE_SAFETY_CONTRACT_TARGET:-$HOST_TARGET}"
    local pass_cnt=${GP_PASS[4]}
    local fail_cnt=${GP_FAIL[4]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 4: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_5() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm  5: Biến & Hằng số (var, let, const, Scoping)"
    echo "──────────────────────────────────────────────────────────────────────────"
    run_contract_suite_in_group 5 "Declaration boundary contracts" "tests/boundary_contract/manifest.tsv" "tests/boundary_contract" "$HOST_TARGET" "DECLEDGE"
    run_test_in_group 5 "tests/bootstrap_codegen/cg_function_type_scope_isolation.vri"
    if [ "$MODE" = "min" ]; then
        run_test_in_group 5 "tests/test_10vars.vri"
        run_test_in_group 5 "tests/test_1p_novar.vri"
        run_test_in_group 5 "tests/test_adv_018_global_local.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_positive_e2e.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_comma_rejected.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_let_mid_reassign_rejected.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_type_mismatch_first_rejected.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_structural_oracle_e2e.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_semicolon_call_e2e.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_semicolon_destruct_long_e2e.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_unindented_e2e.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_unindented_const_reassign_rejected.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_unindented_let_reassign_rejected.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_later_global_source_order_rejected.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_same_line_later_global_source_order_rejected.vri"
    else
        run_test_in_group 5 "tests/test_10vars.vri"
        run_test_in_group 5 "tests/test_1p_novar.vri"
        run_test_in_group 5 "tests/test_adv_018_global_local.vri"
        run_test_in_group 5 "tests/test_adv_059_shadowing.vri"
        run_test_in_group 5 "tests/test_adv_063_const_prop.vri"
        run_test_in_group 5 "tests/test_adv_086_global_counter.vri"
        run_test_in_group 5 "tests/test_global.vri"
        run_test_in_group 5 "tests/test_global2.vri"
        run_test_in_group 5 "tests/test_global_do.vri"
        run_test_in_group 5 "tests/test_ident.vri"
        run_test_in_group 5 "tests/test_let.vri"
        run_test_in_group 5 "tests/test_pass_ident.vri"
        run_test_in_group 5 "tests/vri/test_1p_novar.vri"
        run_test_in_group 5 "tests/vri/test_adv_018_global_local.vri"
        run_test_in_group 5 "tests/vri/test_adv_059_shadowing.vri"
        run_test_in_group 5 "tests/vri/test_adv_063_const_prop.vri"
        run_test_in_group 5 "tests/vri/test_adv_086_global_counter.vri"
        run_test_in_group 5 "tests/vri/test_global.vri"
        run_test_in_group 5 "tests/vri/test_global2.vri"
        run_test_in_group 5 "tests/vri/test_global_do.vri"
        run_test_in_group 5 "tests/vri/test_let.vri"
        run_test_in_group 5 "tests/vri/test_var_expr.vri"
        run_test_in_group 5 "tests/vri/test_var_ident.vri"
        run_test_in_group 5 "tests/vri/test_var_literal.vri"
        run_test_in_group 5 "tests/vri/test_var_one.vri"
        run_test_in_group 5 "tests/test_grouped_var.vri"
        run_test_in_group 5 "tests/vri/test_var_block.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_positive_e2e.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_comma_rejected.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_let_comma_rejected.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_const_comma_rejected.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_let_first_reassign_rejected.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_let_mid_reassign_rejected.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_let_last_reassign_rejected.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_const_reassign_rejected.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_let_semicolon_reassign_rejected.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_duplicate_name_rejected.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_type_mismatch_first_rejected.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_type_mismatch_later_rejected.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_malformed_rejected.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_shadow_duplicate_rejected.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_use_before_decl_rejected.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_structural_oracle_e2e.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_semicolon_call_e2e.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_semicolon_destruct_long_e2e.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_unindented_e2e.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_unindented_const_reassign_rejected.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_unindented_let_reassign_rejected.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_later_global_source_order_rejected.vri"
        run_test_in_group 5 "tests/strict_v2/decl_group_same_line_later_global_source_order_rejected.vri"
    fi
    # VIRC-ISS-0126: parameter & local names must not shadow global namespaces across functions/modules.
    run_test_in_group 5 "tests/strict_v2/param_no_shadow_global_namespace_e2e.vri"
    run_test_in_group 5 "tests/strict_v2/param_shadow_inside_own_func_rejected.vri"
    local pass_cnt=${GP_PASS[5]}
    local fail_cnt=${GP_FAIL[5]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 5: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_6() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm  6: Hàm (Functions, out, Recursion, TCO)"
    echo "──────────────────────────────────────────────────────────────────────────"
    run_contract_suite_in_group 6 "Parameter group boundary contracts" "tests/boundary_contract/manifest.tsv" "tests/boundary_contract" "$HOST_TARGET" "PARAMEDGE"
    local tco_runner="./bin/tail-call-test"
    local tco_src="tests/opt/tail_call_test.vri"
    if [ ! -x "$tco_runner" ] || [ "$tco_src" -nt "$tco_runner" ]; then
        rm -f "$tco_runner"
        mkdir -p bin
        local tmp_tco="bin/.tail-call-test.tmp.$$"
        rm -f "$tmp_tco"
        if "$BOOTSTRAP_VIRC" "$tco_src" -o "$tmp_tco" >/dev/null 2>&1 && [ -f "$tmp_tco" ]; then
            if [ "$(uname -s)" = "Darwin" ]; then codesign -s - -f "$tmp_tco" >/dev/null 2>&1 || true; fi
            if ! chmod +x "$tmp_tco" || ! mv -f "$tmp_tco" "$tco_runner"; then
                rm -f "$tmp_tco"
            fi
        else
            rm -f "$tmp_tco"
        fi
    fi
    if [ -x "$tco_runner" ] && "$tco_runner" --virc "$VIRC" >/dev/null 2>&1; then
        echo "  [PASS-CONTRACT] LIR Tail-Call Optimization contract and stack boundaries"
        GP_PASS[6]=$((${GP_PASS[6]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] LIR Tail-Call Optimization contract or stack boundaries"
        GP_FAIL[6]=$((${GP_FAIL[6]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    if [ "$MODE" = "min" ]; then
        run_test_in_group 6 "tests/boot_in_form2_call.vri"
        run_test_in_group 6 "tests/test_2var_loop_call.vri"
        run_test_in_group 6 "tests/test_adv_013_deep_recursion.vri"
        run_test_in_group 6 "tests/strict_v2/tail_call_mutual_and_tre_e2e.vri"
        run_test_in_group 6 "tests/strict_v2/fib_tre_shrinkwrap_nothrow_e2e.vri"
        run_test_in_group 6 "tests/strict_v2/arm64_ror_uxtw_and_cfg_merge_e2e.vri"
        run_test_in_group 6 "tests/strict_v2/arm64_fp_phi_scvtf_indexed_mem_e2e.vri"
        run_test_in_group 6 "tests/strict_v2/mir_inline_multiblock_and_f64_leaf_e2e.vri"
        run_test_in_group 6 "tests/strict_v2/arm64_bottom_loop_shortcircuit_tst_csinc_e2e.vri"
        run_test_in_group 6 "tests/strict_v2/arm64_entity_sroa_bump_fold_imm_addr_e2e.vri"
        run_test_in_group 6 "tests/strict_v2/arm64_f64_stencil_neon_vec_e2e.vri"
        run_test_in_group 6 "tests/strict_v2/tco_void_call_explicit_ret_e2e.vri"
    else
        run_test_in_group 6 "tests/boot_in_form2_call.vri"
        run_test_in_group 6 "tests/test_2var_loop_call.vri"
        run_test_in_group 6 "tests/test_adv_013_deep_recursion.vri"
        run_test_in_group 6 "tests/strict_v2/tail_call_mutual_and_tre_e2e.vri"
        run_test_in_group 6 "tests/strict_v2/fib_tre_shrinkwrap_nothrow_e2e.vri"
        run_test_in_group 6 "tests/strict_v2/arm64_ror_uxtw_and_cfg_merge_e2e.vri"
        run_test_in_group 6 "tests/strict_v2/arm64_fp_phi_scvtf_indexed_mem_e2e.vri"
        run_test_in_group 6 "tests/strict_v2/mir_inline_multiblock_and_f64_leaf_e2e.vri"
        run_test_in_group 6 "tests/strict_v2/arm64_bottom_loop_shortcircuit_tst_csinc_e2e.vri"
        run_test_in_group 6 "tests/strict_v2/arm64_entity_sroa_bump_fold_imm_addr_e2e.vri"
        run_test_in_group 6 "tests/strict_v2/arm64_f64_stencil_neon_vec_e2e.vri"
        run_test_in_group 6 "tests/strict_v2/tco_void_call_explicit_ret_e2e.vri"
        run_test_in_group 6 "tests/test_adv_023_tailcall.vri"
        run_test_in_group 6 "tests/test_adv_056_callee_save.vri"
        run_test_in_group 6 "tests/test_adv_057_func_ptr_arr.vri"
        run_test_in_group 6 "tests/test_adv_068_accum_func.vri"
        run_test_in_group 6 "tests/test_adv_076_fib_iter.vri"
        run_test_in_group 6 "tests/vri/test_2var_loop_call.vri"
        run_test_in_group 6 "tests/vri/test_adv_013_deep_recursion.vri"
        run_test_in_group 6 "tests/vri/test_adv_023_tailcall.vri"
        run_test_in_group 6 "tests/vri/test_adv_056_callee_save.vri"
        run_test_in_group 6 "tests/vri/test_adv_057_func_ptr_arr.vri"
        run_test_in_group 6 "tests/vri/test_adv_068_accum_func.vri"
        run_test_in_group 6 "tests/vri/test_adv_076_fib_iter.vri"
        run_test_in_group 6 "tests/vri/test_adv_085_nested_call.vri"
        run_test_in_group 6 "tests/vri/test_adv_090_deep_call.vri"
        run_test_in_group 6 "tests/vri/test_call.vri"
        run_test_in_group 6 "tests/vri/test_call2.vri"
        run_test_in_group 6 "tests/vri/test_eif_func.vri"
        run_test_in_group 6 "tests/vri/test_fib.vri"
        run_test_in_group 6 "tests/vri/test_fib5.vri"
        run_test_in_group 6 "tests/vri/test_func.vri"
        run_test_in_group 6 "tests/vri/test_func_call.vri"
        run_test_in_group 6 "tests/vri/test_func_simple.vri"
        run_test_in_group 6 "tests/vri/test_hof.vri"
        run_test_in_group 6 "tests/vri/test_if_func.vri"
        run_test_in_group 6 "tests/vri/test_loop_call.vri"
        run_test_in_group 6 "tests/vri/test_multi_func.vri"
        run_test_in_group 6 "tests/vri/test_mutual_recursion.vri"
        run_test_in_group 6 "tests/vri/test_prime.vri"
        run_test_in_group 6 "tests/vri/test_prime2.vri"
        run_test_in_group 6 "tests/vri/test_prime3.vri"
        run_test_in_group 6 "tests/vri/test_prime_simple.vri"
        run_test_in_group 6 "tests/vri/test_recursion.vri"
    fi
    local pass_cnt=${GP_PASS[6]}
    local fail_cnt=${GP_FAIL[6]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 6: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_7() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm  7: Entity & Packed Entity (Structs, Fields, Methods)"
    echo "──────────────────────────────────────────────────────────────────────────"
    run_contract_suite_in_group 7 "Packed layout and reference boundary contracts" "tests/boundary_contract/manifest.tsv" "tests/boundary_contract" "$HOST_TARGET" "PACKEDGE"
    if [ "$MODE" = "min" ]; then
        run_test_in_group 7 "tests/vri/test_3vars.vri"
        run_test_in_group 7 "tests/vri/test_6vars.vri"
        run_test_in_group 7 "tests/vri/test_adv_017_struct_fields.vri"
        run_test_in_group 7 "tests/strict_v2/packed_layout_mixed_width_e2e.vri"
        run_test_in_group 7 "tests/strict_v2/packed_missing_field_type_rejected.vri"
        run_test_in_group 7 "tests/strict_v2/entity_field_access_valid.vri"
        run_test_in_group 7 "tests/strict_v2/entity_brace_instantiation_rejected.vri"
    else
        run_test_in_group 7 "tests/vri/test_3vars.vri"
        run_test_in_group 7 "tests/vri/test_6vars.vri"
        run_test_in_group 7 "tests/vri/test_adv_017_struct_fields.vri"
        run_test_in_group 7 "tests/vri/test_adv_029_algebra.vri"
        run_test_in_group 7 "tests/vri/test_adv_041_nested_entity.vri"
        run_test_in_group 7 "tests/vri/test_adv_042_arr_entity.vri"
        run_test_in_group 7 "tests/vri/test_adv_043_entity_return.vri"
        run_test_in_group 7 "tests/vri/test_adv_044_entity_param.vri"
        run_test_in_group 7 "tests/vri/test_adv_045_big_entity.vri"
        run_test_in_group 7 "tests/vri/test_adv_046_entity_mutate.vri"
        run_test_in_group 7 "tests/vri/test_adv_058_multi_return.vri"
        run_test_in_group 7 "tests/vri/test_adv_099_distance.vri"
        run_test_in_group 7 "tests/vri/test_adv_100_stress.vri"
        run_test_in_group 7 "tests/vri/test_aggregate_return_large_entity.vri"
        run_test_in_group 7 "tests/vri/test_aggregate_return_string_field_preserved.vri"
        run_test_in_group 7 "tests/vri/test_aggregate_return_string_int_combos.vri"
        run_test_in_group 7 "tests/vri/test_comma.vri"
        run_test_in_group 7 "tests/vri/test_comma_nl.vri"
        run_test_in_group 7 "tests/vri/test_complex.vri"
        run_test_in_group 7 "tests/vri/test_complex2.vri"
        run_test_in_group 7 "tests/vri/test_dot_entity.vri"
        run_test_in_group 7 "tests/vri/test_dot_entity2.vri"
        run_test_in_group 7 "tests/vri/test_eif_entity.vri"
        run_test_in_group 7 "tests/vri/test_entity.vri"
        run_test_in_group 7 "tests/vri/test_entity_advanced.vri"
        run_test_in_group 7 "tests/vri/test_entity_astnode5.vri"
        run_test_in_group 7 "tests/vri/test_entity_basic.vri"
        run_test_in_group 7 "tests/vri/test_entity_bug.vri"
        run_test_in_group 7 "tests/vri/test_entity_bug11_nl.vri"
        run_test_in_group 7 "tests/vri/test_entity_bug2.vri"
        run_test_in_group 7 "tests/vri/test_entity_bug3.vri"
        run_test_in_group 7 "tests/vri/test_entity_full.vri"
        run_test_in_group 7 "tests/vri/test_entity_multi.vri"
        run_test_in_group 7 "tests/vri/test_entity_paren.vri"
        run_test_in_group 7 "tests/vri/test_entity_rect.vri"
        run_test_in_group 7 "tests/vri/test_if_dot.vri"
        run_test_in_group 7 "tests/vri/test_method.vri"
        run_test_in_group 7 "tests/vri/test_packed.vri"
        run_test_in_group 7 "tests/strict_v2/packed_layout_mixed_width_e2e.vri"
        run_test_in_group 7 "tests/strict_v2/packed_named_initializer_order_e2e.vri"
        run_test_in_group 7 "tests/strict_v2/packed_unaligned_mutation_e2e.vri"
        run_test_in_group 7 "tests/strict_v2/packed_signed_load_e2e.vri"
        run_test_in_group 7 "tests/strict_v2/packed_nested_layout_e2e.vri"
        run_test_in_group 7 "tests/strict_v2/packed_method_layout_e2e.vri"
        run_test_in_group 7 "tests/strict_v2/packed_sizeof_e2e.vri"
        run_test_in_group 7 "tests/strict_v2/packed_missing_field_type_rejected.vri"
        run_test_in_group 7 "tests/strict_v2/packed_dynamic_field_rejected.vri"
        run_test_in_group 7 "tests/strict_v2/packed_nonpacked_nested_rejected.vri"
        run_test_in_group 7 "tests/strict_v2/packed_recursive_layout_rejected.vri"
        run_test_in_group 7 "tests/strict_v2/packed_shorthand_rejected.vri"
        run_test_in_group 7 "tests/strict_v2/packed_constructor_missing_field_rejected.vri"
        run_test_in_group 7 "tests/strict_v2/packed_constructor_duplicate_field_rejected.vri"
        run_test_in_group 7 "tests/strict_v2/packed_constructor_unknown_field_rejected.vri"
        run_test_in_group 7 "tests/strict_v2/packed_u8_overflow_rejected.vri"
        run_test_in_group 7 "tests/strict_v2/packed_u8_underflow_rejected.vri"
        run_test_in_group 7 "tests/strict_v2/entity_field_access_valid.vri"
        run_test_in_group 7 "tests/strict_v2/entity_brace_instantiation_rejected.vri"
        run_packed_opt_and_target_matrix
    fi
    local pass_cnt=${GP_PASS[7]}
    local fail_cnt=${GP_FAIL[7]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 7: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_8() {
    local selector_opt
    for selector_opt in -O0 -O1 -O2 -O3; do
        run_contract_suite_in_group 8 "VIR-ISS-0016 contextual selectors $selector_opt" \
            "tests/language_closure/selectors.tsv" "tests/language_closure" \
            "${LANGUAGE_CLOSURE_TARGET:-$HOST_TARGET}" "" "$selector_opt"
    done
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm  8: Enum (Tagged unions, Variants)"
    echo "──────────────────────────────────────────────────────────────────────────"
    if [ "$MODE" = "min" ]; then
        run_test_in_group 8 "tests/test_adv_047_enum_control.vri"
        run_test_in_group 8 "tests/test_adv_081_multi_enum.vri"
        run_test_in_group 8 "tests/test_entity_enum_array.vri"
        run_test_in_group 8 "tests/strict_v2/test_enum_tagged_union_e2e.vri"
        run_test_in_group 8 "tests/strict_v2/test_option_result_enum_e2e.vri"
        run_test_in_group 8 "tests/strict_v2/enum_double_colon_constructor_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_double_colon_pattern_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/test_enum_qualified_collision.vri"
        run_test_in_group 8 "tests/strict_v2/test_enum_complex_payload_e2e.vri"
        run_test_in_group 8 "tests/strict_v2/test_explicit_tags.vri"
        run_test_in_group 8 "tests/strict_v2/test_no_tags.vri"
        run_test_in_group 8 "tests/strict_v2/enum_constructor_arity_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_wrong_binder_count_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_unknown_variant_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_wrong_enum_qualifier_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_duplicate_arm_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_unreachable_arm_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_non_exhaustive_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_duplicate_binder_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_duplicate_tag_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_invalid_tag_range_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_generic_type_mismatch_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_payload_equality_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_ambiguous_unqualified_rejected.vri"
    else
        run_test_in_group 8 "tests/test_adv_047_enum_control.vri"
        run_test_in_group 8 "tests/test_adv_081_multi_enum.vri"
        run_test_in_group 8 "tests/test_entity_enum_array.vri"
        run_test_in_group 8 "tests/test_enum_paren.vri"
        run_test_in_group 8 "tests/strict_v2/test_enum_tagged_union_e2e.vri"
        run_test_in_group 8 "tests/strict_v2/test_option_result_enum_e2e.vri"
        run_test_in_group 8 "tests/strict_v2/enum_double_colon_constructor_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_double_colon_pattern_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/test_enum_qualified_collision.vri"
        run_test_in_group 8 "tests/strict_v2/test_enum_complex_payload_e2e.vri"
        run_test_in_group 8 "tests/strict_v2/test_explicit_tags.vri"
        run_test_in_group 8 "tests/strict_v2/test_no_tags.vri"
        run_test_in_group 8 "tests/strict_v2/enum_constructor_arity_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_wrong_binder_count_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_unknown_variant_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_wrong_enum_qualifier_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_duplicate_arm_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_unreachable_arm_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_non_exhaustive_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_duplicate_binder_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_duplicate_tag_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_invalid_tag_range_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_generic_type_mismatch_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_payload_equality_rejected.vri"
        run_test_in_group 8 "tests/strict_v2/enum_ambiguous_unqualified_rejected.vri"
        run_test_in_group 8 "tests/vri/test_adv_047_enum_control.vri"
        run_test_in_group 8 "tests/vri/test_adv_081_multi_enum.vri"
        run_test_in_group 8 "tests/vri/test_entity_enum_array.vri"
        run_test_in_group 8 "tests/vri/test_enum_paren.vri"
    fi
    run_enum_mc_target "macos-arm64"
    run_enum_mc_target "linux-x86_64"
    run_enum_mc_target "linux-riscv64"
    local pass_cnt=${GP_PASS[8]}
    local fail_cnt=${GP_FAIL[8]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 8: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_9() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm  9: Luồng điều khiển (if, eif, else, when, for, skip, break)"
    echo "──────────────────────────────────────────────────────────────────────────"
    if [ "$MODE" = "min" ]; then
        run_test_in_group 9 "tests/test_2var_loop.vri"
        run_test_in_group 9 "tests/test_adv_025_nested_break.vri"
        run_test_in_group 9 "tests/test_adv_075_perf_loop.vri"
    else
        run_test_in_group 9 "tests/test_2var_loop.vri"
        run_test_in_group 9 "tests/test_adv_025_nested_break.vri"
        run_test_in_group 9 "tests/test_adv_075_perf_loop.vri"
        run_test_in_group 9 "tests/vri/test_2var_loop.vri"
        run_test_in_group 9 "tests/vri/test_adv_025_nested_break.vri"
        run_test_in_group 9 "tests/vri/test_adv_075_perf_loop.vri"
        run_test_in_group 9 "tests/vri/test_adv_077_collatz.vri"
        run_test_in_group 9 "tests/vri/test_adv_082_eif_classify.vri"
        run_test_in_group 9 "tests/vri/test_adv_083_for_break.vri"
        run_test_in_group 9 "tests/vri/test_adv_084_for_skip.vri"
        run_test_in_group 9 "tests/vri/test_break.vri"
        run_test_in_group 9 "tests/vri/test_control.vri"
        run_test_in_group 9 "tests/vri/test_eif.vri"
        run_test_in_group 9 "tests/vri/test_eif2.vri"
        run_test_in_group 9 "tests/vri/test_eif_global.vri"
        run_test_in_group 9 "tests/vri/test_for_accum.vri"
        run_test_in_group 9 "tests/vri/test_for_range.vri"
        run_test_in_group 9 "tests/vri/test_if_assign.vri"
        run_test_in_group 9 "tests/vri/test_if_else.vri"
        run_test_in_group 9 "tests/vri/test_if_exit.vri"
        run_test_in_group 9 "tests/vri/test_if_exit2.vri"
        run_test_in_group 9 "tests/vri/test_if_false.vri"
        run_test_in_group 9 "tests/vri/test_if_in_loop.vri"
        run_test_in_group 9 "tests/vri/test_if_in_loop2.vri"
        run_test_in_group 9 "tests/vri/test_if_noelse.vri"
        run_test_in_group 9 "tests/vri/test_if_simple.vri"
        run_test_in_group 9 "tests/vri/test_if_sub.vri"
        run_test_in_group 9 "tests/vri/test_if_var.vri"
        run_test_in_group 9 "tests/vri/test_if_var2.vri"
        run_test_in_group 9 "tests/vri/test_loop_n.vri"
        run_test_in_group 9 "tests/vri/test_nested_while.vri"
        run_test_in_group 9 "tests/vri/test_skip.vri"
        run_test_in_group 9 "tests/vri/test_var_loop.vri"
        run_test_in_group 9 "tests/vri/test_while.vri"
        run_test_in_group 9 "tests/vri/test_while_simple.vri"
    fi
    local edge_opt
    for edge_opt in -O0 -O3; do
        run_contract_suite_in_group 9 \
            "Control-flow edge cases $edge_opt" \
            "tests/control_precedence/control.tsv" \
            "tests/control_precedence" \
            "${CONTROL_PRECEDENCE_TARGET:-$HOST_TARGET}" "" "$edge_opt" 1
    done
    local pass_cnt=${GP_PASS[9]}
    local fail_cnt=${GP_FAIL[9]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 9: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_10() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 10: Toán tử (Arithmetic, Bitwise, Logic, mod)"
    echo "──────────────────────────────────────────────────────────────────────────"
    if VIRC="$VIRC" tests/test_noncanonical_syntax_contract.sh >/dev/null 2>&1; then
        echo "  [PASS-CONTRACT] Noncanonical syntax diagnostics and repository source guard"
        GP_PASS[10]=$((${GP_PASS[10]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] Noncanonical syntax diagnostics or repository source guard"
        GP_FAIL[10]=$((${GP_FAIL[10]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    if [ "$MODE" = "min" ]; then
        run_test_in_group 10 "tests/test_adv_002_overflow.vri"
        run_test_in_group 10 "tests/test_adv_004_bitwise.vri"
        run_test_in_group 10 "tests/test_adv_005_shift.vri"
        run_test_in_group 10 "tests/strict_v2/percent_operator_e2e.vri"
        run_test_in_group 10 "tests/strict_v2/test_percent_combination_e2e.vri"
        run_test_in_group 10 "tests/strict_v2/percent_codegen_smoke_e2e.vri"
        run_test_in_group 10 "tests/strict_v2/percent_binary_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/percent_prefix_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/percent_string_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/percent_bool_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/power_no_space_e2e.vri"
        run_test_in_group 10 "tests/strict_v2/power_negative_e2e.vri"
        run_test_in_group 10 "tests/strict_v2/power_edge_cases_e2e.vri"
        run_test_in_group 10 "tests/strict_v2/power_missing_exponent_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/power_missing_base_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/power_double_operator_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/power_unary_minus_missing_operand_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/power_negative_const_e2e.vri"
        run_test_in_group 10 "tests/strict_v2/noncanonical_return_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/noncanonical_while_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/noncanonical_logical_and_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/noncanonical_bit_or_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/noncanonical_prefix_tilde_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/noncanonical_shift_left_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/noncanonical_shift_left_assign_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/noncanonical_shift_right_assign_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/canonical_operator_spellings_e2e.vri"
        run_test_in_group 10 "tests/strict_v2/canonical_swizzle_e2e.vri"
    else
        run_test_in_group 10 "tests/test_adv_002_overflow.vri"
        run_test_in_group 10 "tests/test_adv_004_bitwise.vri"
        run_test_in_group 10 "tests/test_adv_005_shift.vri"
        run_test_in_group 10 "tests/test_adv_007_bitops_edge.vri"
        run_test_in_group 10 "tests/test_adv_053_power.vri"
        run_test_in_group 10 "tests/test_adv_069_shift_chain.vri"
        run_test_in_group 10 "tests/test_adv_070_bit_arith.vri"
        run_test_in_group 10 "tests/test_adv_097_bit_manip.vri"
        run_test_in_group 10 "tests/test_arithmetic.vri"
        run_test_in_group 10 "tests/test_bit_min.vri"
        run_test_in_group 10 "tests/test_bit_min2.vri"
        run_test_in_group 10 "tests/strict_v2/percent_operator_e2e.vri"
        run_test_in_group 10 "tests/strict_v2/test_percent_combination_e2e.vri"
        run_test_in_group 10 "tests/strict_v2/percent_codegen_smoke_e2e.vri"
        run_test_in_group 10 "tests/strict_v2/percent_binary_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/percent_prefix_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/percent_string_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/percent_bool_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/power_no_space_e2e.vri"
        run_test_in_group 10 "tests/strict_v2/power_negative_e2e.vri"
        run_test_in_group 10 "tests/strict_v2/power_edge_cases_e2e.vri"
        run_test_in_group 10 "tests/strict_v2/power_missing_exponent_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/power_missing_base_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/power_double_operator_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/power_unary_minus_missing_operand_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/power_negative_const_e2e.vri"
        run_test_in_group 10 "tests/strict_v2/noncanonical_return_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/noncanonical_while_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/noncanonical_logical_and_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/noncanonical_bit_or_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/noncanonical_prefix_tilde_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/noncanonical_shift_left_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/noncanonical_shift_left_assign_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/noncanonical_shift_right_assign_rejected.vri"
        run_test_in_group 10 "tests/strict_v2/canonical_operator_spellings_e2e.vri"
        run_test_in_group 10 "tests/strict_v2/canonical_swizzle_e2e.vri"
        run_test_in_group 10 "tests/vri/test_adv_002_overflow.vri"
        run_test_in_group 10 "tests/vri/test_adv_004_bitwise.vri"
        run_test_in_group 10 "tests/vri/test_adv_005_shift.vri"
        run_test_in_group 10 "tests/vri/test_adv_007_bitops_edge.vri"
        run_test_in_group 10 "tests/vri/test_adv_053_power.vri"
        run_test_in_group 10 "tests/vri/test_adv_069_shift_chain.vri"
        run_test_in_group 10 "tests/vri/test_adv_070_bit_arith.vri"
        run_test_in_group 10 "tests/vri/test_adv_097_bit_manip.vri"
        run_test_in_group 10 "tests/vri/test_arithmetic.vri"
        run_test_in_group 10 "tests/vri/test_bit_min.vri"
        run_test_in_group 10 "tests/vri/test_bit_tmp.vri"
        run_test_in_group 10 "tests/vri/test_int64_overflow_wrapping.vri"
        run_test_in_group 10 "tests/vri/test_int64_min_formatting.vri"
        run_test_in_group 10 "tests/vri/test_mod_rt.vri"
        run_test_in_group 10 "tests/vri/test_modulo_kw.vri"
        run_test_in_group 10 "tests/vri/test_modulo_op.vri"
        run_test_in_group 10 "tests/vri/test_popcnt_min.vri"
        run_test_in_group 10 "tests/vri/test_rshift_only.vri"
        run_test_in_group 10 "tests/vri/test_shift3.vri"
        run_test_in_group 10 "tests/vri/test_shift5.vri"
        run_test_in_group 10 "tests/vri/test_shift6.vri"
        run_test_in_group 10 "tests/vri/test_shift_all_left.vri"
        run_test_in_group 10 "tests/vri/test_shift_debug.vri"
        run_test_in_group 10 "tests/vri/test_adv_006_mod_neg.vri"
    fi
    # VIRC-ISS-0125: logical `&` must short-circuit while bitwise `and`/`or` stay eager.
    run_test_in_group 10 "tests/strict_v2/logical_and_short_circuit_e2e.vri"
    run_test_in_group 10 "tests/strict_v2/logical_and_invalid_operand_rejected.vri"
    local pass_cnt=${GP_PASS[10]}
    local fail_cnt=${GP_FAIL[10]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 10: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_11() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 11: UFCS (Uniform Function Call Syntax)"
    echo "──────────────────────────────────────────────────────────────────────────"
    if [ "$MODE" = "min" ]; then
        run_test_in_group 11 "tests/strict_v2/ufcs_callable_field_wrong_arity_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_callable_field_wrong_type_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_method_shadow_wrong_arity_no_fallback_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_method_shadow_wrong_type_no_fallback_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_callable_field_shadow_wrong_arity_no_fallback_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_callable_field_shadow_wrong_type_no_fallback_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_noncallable_field_free_fallback_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_direct_free_call_bypasses_method_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_free_arg_wrong_type_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_unresolved_receiver_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_entity_receiver_type_mismatch_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_free_arg_type_mismatch_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_url_parse_positive_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/enum_constructor_for_case_out_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_x86_fn_ptr_spill_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_receiver_forms_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_eval_order_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_cross_type_chain_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_declaration_order_e2e.vri"
        run_test_in_group 11 "tests/bootstrap_codegen/cg_ufcs_strict_resolution.vri"
        run_test_in_group 11 "tests/strict_v2/backend_unresolved_structural_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_riscv_unresolved_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_module_root_collision_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_module_order_ab_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_module_order_ba_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_method_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_multi_param_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/generic_free_ufcs_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/generic_free_ufcs_multi_arg_infer_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/generic_callable_field_priority_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_declaration_order_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_ownership_move_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_nested_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_vec_model_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_method_chain_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_type_mismatch_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_failed_infer_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_no_candidate_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_private_module_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/type_receiver_instance_method_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/type_receiver_generic_missing_args_rejected.vri"
    else
        run_test_in_group 11 "tests/strict_v2/ufcs_callable_field_wrong_arity_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_callable_field_wrong_type_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_method_shadow_wrong_arity_no_fallback_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_method_shadow_wrong_type_no_fallback_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_callable_field_shadow_wrong_arity_no_fallback_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_callable_field_shadow_wrong_type_no_fallback_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_noncallable_field_free_fallback_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_direct_free_call_bypasses_method_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_free_arg_wrong_type_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_unresolved_receiver_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_entity_receiver_type_mismatch_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_free_arg_type_mismatch_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_url_parse_positive_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/enum_constructor_for_case_out_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_x86_fn_ptr_spill_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_free_entity_receiver_wrong_type_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_free_receiver_wrong_type_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_missing_member_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_non_callable_field_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_opaque_pointer_member_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_other_entity_method_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_pointer_field_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_port_missing_member_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_port_wrong_arity_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_port_wrong_type_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_too_many_args_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_wrong_arity_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_wrong_type_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_receiver_forms_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_eval_order_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_cross_type_chain_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_declaration_order_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_method_callable_field_priority_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/entity_field_method_same_name_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/entity_generic_field_method_same_name_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/entity_duplicate_field_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/entity_duplicate_method_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_private_module_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_receiver_mutation_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_nested_reg_pressure_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_optional_chaining_rejected.vri"
        run_test_in_group 11 "tests/bootstrap_codegen/cg_ufcs_strict_resolution.vri"
        run_test_in_group 11 "tests/strict_v2/backend_unresolved_structural_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_riscv_unresolved_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_module_root_collision_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_module_order_ab_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/ufcs_module_order_ba_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_method_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_method_param_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_multi_param_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/generic_free_ufcs_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/generic_free_ufcs_multi_arg_infer_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/generic_callable_field_priority_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_declaration_order_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_ownership_move_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_nested_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_vec_model_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_method_chain_e2e.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_type_mismatch_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_failed_infer_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_no_candidate_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_private_module_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_specialization_failure_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_ambiguous_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/generic_receiver_use_after_move_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/type_receiver_instance_method_rejected.vri"
        run_test_in_group 11 "tests/strict_v2/type_receiver_generic_missing_args_rejected.vri"
        run_test_in_group 11 "tests/vri/test_ufcs.vri"
    fi
    run_test_in_group 11 "tests/strict_v2/payload_enum_free_direct_control_e2e.vri"
    run_test_in_group 11 "tests/strict_v2/payload_enum_free_ufcs_repro.vri"
    run_test_in_group 11 "tests/strict_v2/ufcs_payload_enum_receiver_type_mismatch_rejected.vri"
    run_test_in_group 11 "tests/strict_v2/canonical_result_receiver_ufcs_e2e.vri"
    local span_runner="./bin/source-map-test"
    local span_src="tests/debug/source_map_test.vri"
    if [ ! -x "$span_runner" ] || [ "$span_src" -nt "$span_runner" ]; then
        rm -f "$span_runner"
        mkdir -p bin
        local tmp_span="bin/.source-map-test.tmp.$$"
        rm -f "$tmp_span"
        if "$BOOTSTRAP_VIRC" "$span_src" -o "$tmp_span" >/dev/null 2>&1 && [ -f "$tmp_span" ]; then
            if [ "$(uname -s)" = "Darwin" ]; then codesign -s - -f "$tmp_span" >/dev/null 2>&1 || true; fi
            if ! chmod +x "$tmp_span" || ! mv -f "$tmp_span" "$span_runner"; then
                rm -f "$tmp_span"
            fi
        else
            rm -f "$tmp_span"
        fi
    fi
    if [ -x "$span_runner" ] && "$span_runner" --virc "$VIRC" >/dev/null 2>&1; then
        echo "  [PASS-CONTRACT] UFCS/include/import source spans and one-line mutation oracle"
        GP_PASS[11]=$((${GP_PASS[11]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] UFCS/include/import source spans or mutation oracle"
        GP_FAIL[11]=$((${GP_FAIL[11]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    run_ufcs_mc_target "linux-arm64"
    run_ufcs_mc_target "linux-x86_64"
    run_ufcs_mc_target "linux-riscv64"
    run_ufcs_mc_wasm
    run_ufcs_opt_matrix
    local pass_cnt=${GP_PASS[11]}
    local fail_cnt=${GP_FAIL[11]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 11: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_12() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 12: Nội suy chuỗi & Thao tác chuỗi"
    echo "──────────────────────────────────────────────────────────────────────────"
    run_contract_suite_in_group 12 "Interpolation lexical boundary contracts" "tests/boundary_contract/manifest.tsv" "tests/boundary_contract" "$HOST_TARGET" "INTERPEDGE"
    run_test_in_group 12 "tests/strict_v2/sql_value_e2e.vri"
    run_test_in_group 12 "tests/strict_v2/sql_parser_e2e.vri"
    run_test_in_group 12 "tests/strict_v2/sql_builder_e2e.vri"
    run_test_in_group 12 "tests/strict_v2/sql_security_e2e.vri"
    run_test_in_group 12 "tests/strict_v2/sql_growth_e2e.vri"
    run_test_in_group 12 "tests/strict_v2/sql_import_e2e.vri"
    run_test_in_group 12 "tests/strict_v2/sql_include_e2e.vri"
    run_test_in_group 12 "tests/strict_v2/sql_namespace_e2e.vri"
    run_test_in_group 12 "tests/sqlite/sqlite_varint_e2e.vri"
    run_test_in_group 12 "tests/sqlite/sqlite_codec_e2e.vri"
    run_test_in_group 12 "tests/sqlite/sqlite_engine_e2e.vri"
    run_test_in_group 12 "tests/sqlite/edges.vri"
    run_test_in_group 12 "tests/sqlite/include_smoke.vri"
    run_test_in_group 12 "tests/strict_v2/html_processing_e2e.vri"
    run_test_in_group 12 "tests/strict_v2/html_dom_api_e2e.vri"
    run_test_in_group 12 "tests/strict_v2/html_growth_e2e.vri"
    run_test_in_group 12 "tests/strict_v2/html_large_file_e2e.vri"
    run_test_in_group 12 "tests/strict_v2/html_entities_corpus_e2e.vri"
    run_test_in_group 12 "tests/strict_v2/html_node_bounds_trap_e2e.vri"
    run_test_in_group 12 "tests/strict_v2/html_selector_syntax_trap_e2e.vri"
    run_test_in_group 12 "tests/strict_v2/string_utf8_contract_e2e.vri"
    run_test_in_group 12 "tests/strict_v2/string_utf8_boundary_trap_e2e.vri"
    run_test_in_group 12 "tests/strict_v2/unicode_invalid_scalar_trap_e2e.vri"
    run_test_in_group 12 "tests/strict_v2/unicode_buffer_growth_e2e.vri"
    run_test_in_group 12 "tests/strict_v2/unicode_algorithms_consumer_e2e.vri"
    run_test_in_group 12 "tests/strict_v2/error_text_dependency_e2e.vri"
    run_test_in_group 12 "tests/strict_v2/string_equality_content_e2e.vri"
    run_test_in_group 12 "tests/strict_v2/string_embedded_nul_e2e.vri"
    run_test_in_group 12 "tests/strict_v2/fs_string_bridge_e2e.vri"
    if [ "$MODE" = "min" ]; then
        run_test_in_group 12 "tests/test_adv_024_branch_stress.vri"
        run_test_in_group 12 "tests/test_adv_028_strength_reduce.vri"
        run_test_in_group 12 "tests/test_adv_034_strcat_chain.vri"
    else
        run_test_in_group 12 "tests/test_adv_024_branch_stress.vri"
        run_test_in_group 12 "tests/test_adv_028_strength_reduce.vri"
        run_test_in_group 12 "tests/test_adv_034_strcat_chain.vri"
        run_test_in_group 12 "tests/test_adv_036_strlen.vri"
        run_test_in_group 12 "tests/test_adv_037_itoa.vri"
        run_test_in_group 12 "tests/test_adv_039_streq.vri"
        run_test_in_group 12 "tests/test_adv_040_str_get.vri"
        run_test_in_group 12 "tests/test_debug_str.vri"
        run_test_in_group 12 "tests/test_interp.vri"
        run_test_in_group 12 "tests/test_itoa.vri"
        run_test_in_group 12 "tests/test_rt_strcmp_out_in_loop.vri"
        run_test_in_group 12 "tests/vri/test_adv_024_branch_stress.vri"
        run_test_in_group 12 "tests/vri/test_adv_028_strength_reduce.vri"
        run_test_in_group 12 "tests/vri/test_adv_034_strcat_chain.vri"
        run_test_in_group 12 "tests/vri/test_adv_036_strlen.vri"
        run_test_in_group 12 "tests/vri/test_adv_037_itoa.vri"
        run_test_in_group 12 "tests/vri/test_adv_039_streq.vri"
        run_test_in_group 12 "tests/vri/test_adv_040_str_get.vri"
        run_test_in_group 12 "tests/vri/test_interp.vri"
        run_test_in_group 12 "tests/vri/test_str_concat.vri"
        run_test_in_group 12 "tests/vri/test_str_func.vri"
        run_test_in_group 12 "tests/vri/test_str_loop.vri"
        run_test_in_group 12 "tests/vri/test_str_multi.vri"
        run_test_in_group 12 "tests/vri/test_str_var.vri"
    fi
    # STLB-ISS-0068: read-only Slice & String namespace methods borrow without moving (E5001 preserved on free).
    run_test_in_group 12 "tests/strict_v2/slice_string_readonly_borrow_e2e.vri"
    run_test_in_group 12 "tests/strict_v2/string_free_use_after_move_rejected.vri"
    local pass_cnt=${GP_PASS[12]}
    local fail_cnt=${GP_FAIL[12]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 12: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_13() {
    local saga_migration_out
    if saga_migration_out=$(bash tests/test_saga_migration.sh 2>&1); then
        echo "  [PASS-CONTRACT] VIR-ISS-0003 native token-aware Saga migration"
        GP_PASS[13]=$((${GP_PASS[13]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] VIR-ISS-0003 native token-aware Saga migration"
        echo "$saga_migration_out" | sed 's/^/    /' | tail -20
        GP_FAIL[13]=$((${GP_FAIL[13]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    local saga_diagnostic_out
    if saga_diagnostic_out=$(bash tests/test_saga_diagnostics.sh 2>&1); then
        echo "  [PASS-CONTRACT] VIR-ISS-0003 source-located legacy Saga warnings"
        GP_PASS[13]=$((${GP_PASS[13]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] VIR-ISS-0003 source-located legacy Saga warnings"
        echo "$saga_diagnostic_out" | sed 's/^/    /' | tail -20
        GP_FAIL[13]=$((${GP_FAIL[13]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    local saga_lsp_out
    if saga_lsp_out=$(bash tests/test_lsp_saga_completion.sh 2>&1); then
        echo "  [PASS-CONTRACT] VLSP-ISS-0003 canonical Saga completion and version"
        GP_PASS[13]=$((${GP_PASS[13]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] VLSP-ISS-0003 canonical Saga completion or version"
        echo "$saga_lsp_out" | sed 's/^/    /' | tail -25
        GP_FAIL[13]=$((${GP_FAIL[13]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    local saga_opt
    for saga_opt in -O0 -O1 -O2 -O3; do
        run_contract_suite_in_group 13 "VIR-ISS-0003 canonical Saga transfers $saga_opt" \
            "tests/language_closure/saga.tsv" "tests/language_closure" \
            "${LANGUAGE_CLOSURE_TARGET:-$HOST_TARGET}" "" "$saga_opt"
    done
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 13: Xử lý lỗi (throw, try, ensure, revert)"
    echo "──────────────────────────────────────────────────────────────────────────"
    if [ "$MODE" = "min" ]; then
        run_test_in_group 13 "tests/test_ensure.vri"
        run_test_in_group 13 "tests/test_nll_release.vri"
        run_test_in_group 13 "tests/test_throw.vri"
    else
        run_test_in_group 13 "tests/test_ensure.vri"
        run_test_in_group 13 "tests/test_nll_release.vri"
        run_test_in_group 13 "tests/test_throw.vri"
        run_test_in_group 13 "tests/test_try_isolate_retry.vri"
        run_test_in_group 13 "tests/test_try_revert.vri"
        run_test_in_group 13 "tests/test_try_timeout.vri"
        run_test_in_group 13 "tests/test_erx.vri"
        run_test_in_group 13 "tests/strict_v2/error_function_cleanup_e2e.vri"
        run_test_in_group 13 "tests/strict_v2/error_ensure_early_return_e2e.vri"
        run_test_in_group 13 "tests/strict_v2/error_resume_revert_saga_e2e.vri"
        run_test_in_group 13 "tests/strict_v2/error_timeout_zero_e2e.vri"
        run_test_in_group 13 "tests/strict_v2/error_callee_throw_caught_e2e.vri"
        run_test_in_group 13 "tests/strict_v2/error_throw_non_int_rejected.vri"
        run_test_in_group 13 "tests/strict_v2/error_erx_outside_cleanup_rejected.vri"
        run_test_in_group 13 "tests/strict_v2/error_resume_outside_revert_rejected.vri"
        run_test_in_group 13 "tests/strict_v2/error_try_without_revert_rejected.vri"
        run_test_in_group 13 "tests/strict_v2/error_cleanup_colon_rejected.vri"
        run_test_in_group 13 "tests/strict_v2/error_try_end_dot_rejected.vri"
        run_test_in_group 13 "tests/strict_v2/error_isolate_atomic_rejected.vri"
        run_test_in_group 13 "tests/strict_v2/error_duplicate_ensure_rejected.vri"
        run_test_in_group 13 "tests/strict_v2/error_duplicate_try_option_rejected.vri"
        run_test_in_group 13 "tests/strict_v2/error_isolate_undeclared_rejected.vri"
        run_test_in_group 13 "tests/strict_v2/error_emit_untyped_rejected.vri"
        run_test_in_group 13 "tests/vri/test_ensure.vri"
        run_test_in_group 13 "tests/vri/test_nll_release.vri"
        run_test_in_group 13 "tests/vri/test_throw.vri"
        run_test_in_group 13 "tests/vri/test_try_isolate_retry.vri"
        run_test_in_group 13 "tests/vri/test_try_timeout.vri"
    fi
    # VIRC-ISS-0079: ordinary callable `error` and retired-register diagnostics.
    # Keep these regressions in min, full, and standalone Group 13 alike.
    run_test_in_group 13 "tests/strict_v2/legacy_error_keyword_function_call_repro.vri"
    run_test_in_group 13 "tests/strict_v2/legacy_error_keyword_unbound_call_rejected.vri"
    run_test_in_group 13 "tests/strict_v2/legacy_error_keyword_unbound_ident_rejected.vri"
    local pass_cnt=${GP_PASS[13]}
    local fail_cnt=${GP_FAIL[13]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 13: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_14() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 14: Tham số (in, ref, out)"
    echo "──────────────────────────────────────────────────────────────────────────"
    local default_opt
    for default_opt in -O0 -O1 -O2 -O3; do
        run_contract_suite_in_group 14 "VIR-ISS-0015 declaration defaults $default_opt" \
            "tests/language_closure/defaults.tsv" "tests/language_closure" \
            "${LANGUAGE_CLOSURE_TARGET:-$HOST_TARGET}" "" "$default_opt"
    done
    if [ "$MODE" = "min" ]; then
        run_test_in_group 14 "tests/strict_v2/param_in_value_isolation_e2e.vri"
        run_test_in_group 14 "tests/strict_v2/param_ref_parenthesized_e2e.vri"
        run_test_in_group 14 "tests/strict_v2/param_groups_in_ref_out_e2e.vri"
        run_test_in_group 14 "tests/strict_v2/param_in_parentheses_rejected.vri"
        run_test_in_group 14 "tests/strict_v2/param_ref_temporary_rejected.vri"
        run_test_in_group 14 "tests/strict_v2/param_out_read_before_write_rejected.vri"
        run_test_in_group 14 "tests/strict_v2/param_out_not_assigned_rejected.vri"
        run_test_in_group 14 "tests/test_4param_global.vri"
        run_test_in_group 14 "tests/test_4param_rec.vri"
        run_test_in_group 14 "tests/test_adv_014_many_params.vri"
    else
        run_test_in_group 14 "tests/strict_v2/param_in_value_isolation_e2e.vri"
        run_test_in_group 14 "tests/strict_v2/param_ref_parenthesized_e2e.vri"
        run_test_in_group 14 "tests/strict_v2/param_groups_in_ref_out_e2e.vri"
        run_test_in_group 14 "tests/strict_v2/param_group_semicolon_e2e.vri"
        run_test_in_group 14 "tests/strict_v2/param_out_all_paths_e2e.vri"
        run_test_in_group 14 "tests/strict_v2/param_ref_field_index_e2e.vri"
        run_test_in_group 14 "tests/strict_v2/param_ref_many_args_e2e.vri"
        run_test_in_group 14 "tests/strict_v2/param_in_parentheses_rejected.vri"
        run_test_in_group 14 "tests/strict_v2/param_out_parentheses_rejected.vri"
        run_test_in_group 14 "tests/strict_v2/param_empty_group_rejected.vri"
        run_test_in_group 14 "tests/strict_v2/param_orphan_rejected.vri"
        run_test_in_group 14 "tests/strict_v2/param_legacy_group_syntax_rejected.vri"
        run_test_in_group 14 "tests/strict_v2/param_ref_temporary_rejected.vri"
        run_test_in_group 14 "tests/strict_v2/param_out_temporary_rejected.vri"
        run_test_in_group 14 "tests/strict_v2/param_ref_immutable_rejected.vri"
        run_test_in_group 14 "tests/strict_v2/param_ref_uninitialized_rejected.vri"
        run_test_in_group 14 "tests/strict_v2/param_out_read_before_write_rejected.vri"
        run_test_in_group 14 "tests/strict_v2/param_out_not_assigned_rejected.vri"
        run_test_in_group 14 "tests/strict_v2/param_overlapping_mutable_args_rejected.vri"
        run_test_in_group 14 "tests/strict_v2/param_duplicate_name_rejected.vri"
        run_test_in_group 14 "tests/strict_v2/param_ref_type_mismatch_rejected.vri"
        run_test_in_group 14 "tests/strict_v2/param_in_type_mismatch_rejected.vri"
        run_test_in_group 14 "tests/strict_v2/param_group_comma_rejected.vri"
        run_test_in_group 14 "tests/strict_v2/param_out_early_return_rejected.vri"
        run_test_in_group 14 "tests/strict_v2/param_out_throw_path_e2e.vri"
        run_test_in_group 14 "tests/strict_v2/param_out_then_ref_e2e.vri"
        run_test_in_group 14 "tests/strict_v2/param_out_forwarding_e2e.vri"
        run_test_in_group 14 "tests/strict_v2/param_ref_immutable_field_rejected.vri"
        run_test_in_group 14 "tests/strict_v2/param_overlapping_field_args_rejected.vri"
        run_test_in_group 14 "tests/strict_v2/param_distinct_fields_e2e.vri"
        run_test_in_group 14 "tests/strict_v2/param_method_ref_e2e.vri"
        run_test_in_group 14 "tests/strict_v2/param_method_out_e2e.vri"
        run_test_in_group 14 "tests/strict_v2/param_method_ref_temporary_rejected.vri"
        run_test_in_group 14 "tests/strict_v2/param_ufcs_ref_e2e.vri"
        run_test_in_group 14 "tests/test_4param_global.vri"
        run_test_in_group 14 "tests/test_4param_rec.vri"
        run_test_in_group 14 "tests/test_adv_014_many_params.vri"
        run_test_in_group 14 "tests/test_param_n.vri"
        run_test_in_group 14 "tests/test_params_nl.vri"
        run_test_in_group 14 "tests/test_ref.vri"
        run_test_in_group 14 "tests/vri/test_4param_global.vri"
        run_test_in_group 14 "tests/vri/test_4param_rec.vri"
        run_test_in_group 14 "tests/vri/test_adv_014_many_params.vri"
        run_test_in_group 14 "tests/vri/test_param_n.vri"
        run_test_in_group 14 "tests/vri/test_ref.vri"
        run_test_in_group 14 "tests/vri/test_var_2param.vri"
    fi
    # VIRC-ISS-0127: passing global Vec/entity/scalar variables by ref/out must load & write back the global slot.
    run_test_in_group 14 "tests/strict_v2/global_entity_vec_ref_e2e.vri"
    run_test_in_group 14 "tests/strict_v2/global_immutable_ref_rejected.vri"
    local pass_cnt=${GP_PASS[14]}
    local fail_cnt=${GP_FAIL[14]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 14: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_15() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 15: FFI & Tương tác Hệ điều hành (@bind, syscall, OS)"
    echo "──────────────────────────────────────────────────────────────────────────"
    if BOOTSTRAP_VIRC="$BOOTSTRAP_VIRC" bash tests/test_ffi_oracle.sh; then
        GP_PASS[15]=$((${GP_PASS[15]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        GP_FAIL[15]=$((${GP_FAIL[15]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    run_contract_suite_in_group 15 "FFI attribute and signed ABI boundary contracts" "tests/boundary_contract/manifest.tsv" "tests/boundary_contract" "$HOST_TARGET" "FFIEDGE"
    if [ "$MODE" = "min" ]; then
        run_test_in_group 15 "tests/strict_v2/test_ffi_macos.vri"
        run_test_in_group 15 "tests/strict_v2/test_ffi_multi.vri"
        run_test_in_group 15 "tests/test_extern_from_os.vri"
    else
        run_test_in_group 15 "tests/strict_v2/test_ffi_macos.vri"
        run_test_in_group 15 "tests/strict_v2/test_ffi_multi.vri"
        run_test_in_group 15 "tests/test_extern_from_os.vri"
        run_test_in_group 15 "tests/test_syscall.vri"
        run_test_in_group 15 "tests/vri/test_bind.vri"
        run_test_in_group 15 "tests/vri/test_syscall.vri"
        run_test_in_group 15 "tests/test_bind.vri"
    fi
    run_contract_suite_in_group 15 \
        "FFI semantic, native ABI, asm no-opt, and Wasm import contracts" \
        "tests/spec_gap_contract/manifest.tsv" \
        "tests/spec_gap_contract" \
        "$HOST_TARGET" \
        '| FFI $- @0!3 |'
    local pass_cnt=${GP_PASS[15]}
    local fail_cnt=${GP_FAIL[15]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 15: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_16() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 16: Register & Mold (Bit structures, pack)"
    echo "──────────────────────────────────────────────────────────────────────────"
    run_contract_suite_in_group 16 "Register and mold boundary contracts" "tests/boundary_contract/manifest.tsv" "tests/boundary_contract" "$HOST_TARGET" "REGEDGE"
    local narrow_runner="./bin/narrow-cast-test"
    local narrow_src="tests/types/narrow_cast_test.vri"
    if [ ! -x "$narrow_runner" ] || [ "$narrow_src" -nt "$narrow_runner" ]; then
        rm -f "$narrow_runner"
        mkdir -p bin
        local tmp_narrow="bin/.narrow-cast-test.tmp.$$"
        rm -f "$tmp_narrow"
        if "$BOOTSTRAP_VIRC" "$narrow_src" -o "$tmp_narrow" >/dev/null 2>&1 && [ -f "$tmp_narrow" ]; then
            if [ "$(uname -s)" = "Darwin" ]; then codesign -s - -f "$tmp_narrow" >/dev/null 2>&1 || true; fi
            if ! chmod +x "$tmp_narrow" || ! mv -f "$tmp_narrow" "$narrow_runner"; then
                rm -f "$tmp_narrow"
            fi
        else
            rm -f "$tmp_narrow"
        fi
    fi
    if [ -x "$narrow_runner" ] && "$narrow_runner" --virc "$VIRC" >/dev/null 2>&1; then
        echo "  [PASS-CONTRACT] Mold narrow cast contract across -O0..-O3 and multi-target"
        GP_PASS[16]=$((${GP_PASS[16]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] Mold narrow cast contract across -O0..-O3 or multi-target"
        GP_FAIL[16]=$((${GP_FAIL[16]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    if [ "$MODE" = "min" ]; then
        run_test_in_group 16 "tests/test_register.vri"
        run_test_in_group 16 "tests/strict_v2/volatile_widths_e2e.vri"
        run_test_in_group 16 "tests/strict_v2/register_scoped_collision_e2e.vri"
        run_test_in_group 16 "tests/strict_v2/register_entity_isolation_e2e.vri"
        run_test_in_group 16 "tests/strict_v2/register_x86_e2e.vri"
        run_test_in_group 16 "tests/strict_v2/mold_packed_e2e.vri"
        run_test_in_group 16 "tests/strict_v2/mold_zero_width_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/mold_width_overflow_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/mold_negative_width_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/mold_missing_base_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/mold_invalid_base_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/mold_missing_width_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/mold_missing_separator_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/mold_missing_end_dot_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/mold_missing_end_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/register_invalid_range_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/register_range_overflow_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/register_negative_bit_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/register_value_too_large_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/register_negative_value_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/register_value_edges_e2e.vri"
        run_test_in_group 16 "tests/vri/test_register.vri"
        run_test_in_group 16 "tests/test_mold_u16_cast.vri"
        run_test_in_group 16 "tests/test_narrow_casts.vri"
        run_test_in_group 16 "tests/test_narrow_cast_flow.vri"
    else
        run_test_in_group 16 "tests/test_register.vri"
        run_test_in_group 16 "tests/strict_v2/volatile_widths_e2e.vri"
        run_test_in_group 16 "tests/strict_v2/register_scoped_collision_e2e.vri"
        run_test_in_group 16 "tests/strict_v2/register_entity_isolation_e2e.vri"
        run_test_in_group 16 "tests/strict_v2/register_x86_e2e.vri"
        run_test_in_group 16 "tests/strict_v2/mold_packed_e2e.vri"
        run_test_in_group 16 "tests/strict_v2/mold_zero_width_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/mold_width_overflow_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/mold_negative_width_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/mold_missing_base_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/mold_invalid_base_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/mold_missing_width_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/mold_missing_separator_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/mold_missing_end_dot_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/mold_missing_end_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/register_invalid_range_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/register_range_overflow_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/register_negative_bit_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/register_value_too_large_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/register_negative_value_rejected.vri"
        run_test_in_group 16 "tests/strict_v2/register_value_edges_e2e.vri"
        run_test_in_group 16 "tests/vri/test_register.vri"
        run_test_in_group 16 "tests/test_mold_u16_cast.vri"
        run_test_in_group 16 "tests/test_narrow_casts.vri"
        run_test_in_group 16 "tests/test_narrow_cast_flow.vri"
    fi
    run_register_opt_and_target_matrix
    local pass_cnt=${GP_PASS[16]}
    local fail_cnt=${GP_FAIL[16]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 16: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_17() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 17: Thực thi lúc biên dịch (precomp, const fold)"
    echo "──────────────────────────────────────────────────────────────────────────"
    if [ "$MODE" = "min" ]; then
        run_test_in_group 17 "tests/test_adv_026_const_fold.vri"
        run_test_in_group 17 "tests/test_str_len_fold.vri"
        run_test_in_group 17 "tests/vri/test_adv_026_const_fold.vri"
        run_test_in_group 17 "tests/test_precomp.vri"
        # Precomp Compile-Time Failure (PRECOMP-007)
        run_test_in_group 17 "tests/spec_gap_contract/precomp_throw_negative.vri"
    else
        run_test_in_group 17 "tests/test_adv_026_const_fold.vri"
        run_test_in_group 17 "tests/test_str_len_fold.vri"
        run_test_in_group 17 "tests/vri/test_adv_026_const_fold.vri"
        run_test_in_group 17 "tests/test_precomp.vri"
        # Precomp Compile-Time Failure (PRECOMP-007)
        run_test_in_group 17 "tests/spec_gap_contract/precomp_throw_negative.vri"
    fi
    local pass_cnt=${GP_PASS[17]}
    local fail_cnt=${GP_FAIL[17]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 17: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_18() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 18: Điểm nhập (@entry, main, CLI args)"
    echo "──────────────────────────────────────────────────────────────────────────"
    local cli_runner="./bin/cli-contract-test"
    local cli_src="tests/cli_contract/cli_contract_test.vri"
    if [ ! -x "$cli_runner" ] || [ "$cli_src" -nt "$cli_runner" ]; then
        rm -f "$cli_runner"
        mkdir -p bin
        local tmp_cli="bin/.cli-contract-test.tmp.$$"
        rm -f "$tmp_cli"
        if "$BOOTSTRAP_VIRC" "$cli_src" -o "$tmp_cli" >/dev/null 2>&1 && [ -f "$tmp_cli" ]; then
            if [ "$(uname -s)" = "Darwin" ]; then codesign -s - -f "$tmp_cli" >/dev/null 2>&1 || true; fi
            if ! chmod +x "$tmp_cli" || ! mv -f "$tmp_cli" "$cli_runner"; then
                rm -f "$tmp_cli"
            fi
        else
            rm -f "$tmp_cli"
        fi
    fi
    if [ -x "$cli_runner" ] && "$cli_runner" --virc "$VIRC" >/dev/null 2>&1; then
        echo "  [PASS-CONTRACT] CLI args, flags, machine json, and compiler driver contract"
        GP_PASS[18]=$((${GP_PASS[18]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] CLI args, flags, machine json, or compiler driver contract"
        GP_FAIL[18]=$((${GP_FAIL[18]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    if [ "$MODE" = "min" ]; then
        run_test_in_group 18 "tests/bootstrap_codegen/cg_getarg.vri"
        run_test_in_group 18 "tests/test_adv_071_exit_code.vri"
        run_test_in_group 18 "tests/test_arg_count.vri"
        run_test_in_group 18 "tests/strict_v2/stdio_cli_e2e.vri"
        run_test_in_group 18 "tests/strict_v2/stdio_full_api_e2e.vri"
        run_test_in_group 18 "tests/strict_v2/stdin_string_bridge_e2e.vri"
        run_test_in_group 18 "tests/test_entry.vri"
        run_test_in_group 18 "tests/vri/test_entry.vri"
        run_test_in_group 18 "tests/test_entry_user_repro.vri"
        run_test_in_group 18 "tests/test_entry_coexistence.vri"
        run_test_in_group 18 "tests/test_entry_non_func_negative.vri"
        run_test_in_group 18 "tests/test_entry_duplicate_negative.vri"
        run_test_in_group 18 "tests/test_entry_params_negative.vri"
    else
        run_test_in_group 18 "tests/bootstrap_codegen/cg_getarg.vri"
        run_test_in_group 18 "tests/test_adv_071_exit_code.vri"
        run_test_in_group 18 "tests/test_arg_count.vri"
        run_test_in_group 18 "tests/strict_v2/stdio_cli_e2e.vri"
        run_test_in_group 18 "tests/strict_v2/stdio_full_api_e2e.vri"
        run_test_in_group 18 "tests/strict_v2/stdin_string_bridge_e2e.vri"
        run_test_in_group 18 "tests/test_helper_argc.vri"
        run_test_in_group 18 "tests/vri/test_adv_071_exit_code.vri"
        run_test_in_group 18 "tests/test_argc.vri"
        run_test_in_group 18 "tests/test_entry.vri"
        run_test_in_group 18 "tests/vri/test_entry.vri"
        run_test_in_group 18 "tests/test_entry_user_repro.vri"
        run_test_in_group 18 "tests/test_entry_coexistence.vri"
        run_test_in_group 18 "tests/test_entry_non_func_negative.vri"
        run_test_in_group 18 "tests/test_entry_duplicate_negative.vri"
        run_test_in_group 18 "tests/test_entry_params_negative.vri"
    fi
    run_compile_reject_in_group 18 "missing default entry diagnostic" \
        "executable has no main function in LIR" \
        tests/test_entry_missing_negative.vri -q
    run_compile_reject_in_group 18 "@entry unsupported on macos-x86_64" \
        "target runtime is not supported: macos-x86_64" \
        tests/test_entry_unsupported_target_negative.vri --target macos-x86_64 -q
    run_compile_reject_in_group 18 "@entry unsupported on darwin-x86_64" \
        "target runtime is not supported: darwin-x86_64" \
        tests/test_entry_unsupported_target_negative.vri --target darwin-x86_64 -q
    run_entry_asm_target "linux-arm64" "bl app_start"
    run_entry_asm_target "linux-x86_64" "call app_start"
    run_entry_asm_target "linux-riscv64" "jal ra, app_start"
    local pass_cnt=${GP_PASS[18]}
    local fail_cnt=${GP_FAIL[18]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 18: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_19() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 19: Mảng (Arrays, Indexing, Slices)"
    echo "──────────────────────────────────────────────────────────────────────────"
    if [ "$MODE" = "min" ]; then
        run_test_in_group 19 "tests/bootstrap_codegen/cg_array_indexing.vri"
        run_test_in_group 19 "tests/bootstrap_codegen/cg_array_len.vri"
        run_test_in_group 19 "tests/bootstrap_codegen/cg_array_literal.vri"
    else
        run_test_in_group 19 "tests/bootstrap_codegen/cg_array_indexing.vri"
        run_test_in_group 19 "tests/bootstrap_codegen/cg_array_len.vri"
        run_test_in_group 19 "tests/bootstrap_codegen/cg_array_literal.vri"
        run_test_in_group 19 "tests/test_adv_049_arr_init.vri"
        run_test_in_group 19 "tests/test_adv_078_reverse.vri"
        run_test_in_group 19 "tests/test_adv_087_isort.vri"
        run_test_in_group 19 "tests/test_arr_after_var.vri"
        run_test_in_group 19 "tests/test_arr_min.vri"
        run_test_in_group 19 "tests/test_arr_reorder.vri"
        run_test_in_group 19 "tests/test_array_basic.vri"
        run_test_in_group 19 "tests/test_array_literal.vri"
        run_test_in_group 19 "tests/test_array_loop.vri"
        run_test_in_group 19 "tests/test_array_set.vri"
        run_test_in_group 19 "tests/test_array_simple.vri"
        run_test_in_group 19 "tests/test_vec_loop.vri"
        run_test_in_group 19 "tests/vri/test_adv_049_arr_init.vri"
        run_test_in_group 19 "tests/vri/test_adv_078_reverse.vri"
        run_test_in_group 19 "tests/vri/test_adv_079_stack_calc.vri"
        run_test_in_group 19 "tests/vri/test_adv_087_isort.vri"
        run_test_in_group 19 "tests/vri/test_array_literal.vri"
        run_test_in_group 19 "tests/vri/test_array_loop.vri"
        run_test_in_group 19 "tests/vri/test_array_set.vri"
        run_test_in_group 19 "tests/test_adv_079_stack_calc.vri"
        run_test_in_group 19 "tests/vri/test_arr_after_var.vri"
        run_test_in_group 19 "tests/vri/test_array_basic.vri"
    fi
    run_test_in_group 19 "tests/strict_v2/array_growth_guard_e2e.vri"
    run_test_in_group 19 "tests/strict_v2/array_growth_field_receiver_e2e.vri"
    run_test_in_group 19 "tests/strict_v2/array_growth_zero_capacity_e2e.vri"
    run_test_in_group 19 "tests/strict_v2/array_growth_many_e2e.vri"
    run_test_in_group 19 "tests/strict_v2/array_new_negative_capacity_trap_e2e.vri"
    run_test_in_group 19 "tests/strict_v2/array_new_large_capacity_trap_e2e.vri"
    local pass_cnt=${GP_PASS[19]}
    local fail_cnt=${GP_FAIL[19]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 19: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_20() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 20: Dict & Map (Key-value collections)"
    echo "──────────────────────────────────────────────────────────────────────────"
    if [ "$MODE" = "min" ]; then
        run_test_in_group 20 "tests/strict_v2/dict_int_update_e2e.vri"
        run_test_in_group 20 "tests/strict_v2/test_dict_canonical_contract.vri"
        run_test_in_group 20 "tests/strict_v2/test_map_canonical_contract.vri"
        run_test_in_group 20 "tests/strict_v2/dict_entity_key_contract_e2e.vri"
        run_test_in_group 20 "tests/strict_v2/test_map_statement_in_body_e2e.vri"
        run_test_in_group 20 "tests/bootstrap_codegen/cg_dict_duplicate_keys.vri"
        run_test_in_group 20 "tests/bootstrap_codegen/cg_dict_key_edges.vri"
        run_test_in_group 20 "tests/bootstrap_codegen/cg_dict_string_value_equality.vri"
        run_test_in_group 20 "tests/bootstrap_codegen/cg_dict_growth_edge.vri"
        run_test_in_group 20 "tests/bootstrap_codegen/cg_map_filter.vri"
        run_test_in_group 20 "tests/bootstrap_codegen/cg_map_filter_edges.vri"
        run_test_in_group 20 "tests/bootstrap_codegen/dict_import/main.vri"
        run_test_in_group 20 "tests/test_adv_072_mmap.vri"
        run_test_in_group 20 "tests/test_adv_080_hash.vri"
        run_test_in_group 20 "tests/test_adv_093_map.vri"
        run_test_in_group 20 "tests/type_safety_contract/dict_unhashable_key_negative.vri"
        run_test_in_group 20 "tests/type_safety_contract/dict_heterogeneous_val_negative.vri"
        run_test_in_group 20 "tests/type_safety_contract/dict_entity_bad_hash_negative.vri"
        run_test_in_group 20 "tests/type_safety_contract/dict_entity_bad_equals_negative.vri"
        run_test_in_group 20 "tests/type_safety_contract/map_unsupported_body_negative.vri"
    else
        run_test_in_group 20 "tests/strict_v2/dict_int_update_e2e.vri"
        run_test_in_group 20 "tests/strict_v2/test_dict_canonical_contract.vri"
        run_test_in_group 20 "tests/strict_v2/test_map_canonical_contract.vri"
        run_test_in_group 20 "tests/strict_v2/dict_entity_key_contract_e2e.vri"
        run_test_in_group 20 "tests/strict_v2/test_map_statement_in_body_e2e.vri"
        run_test_in_group 20 "tests/bootstrap_codegen/cg_dict_duplicate_keys.vri"
        run_test_in_group 20 "tests/bootstrap_codegen/cg_dict_key_edges.vri"
        run_test_in_group 20 "tests/bootstrap_codegen/cg_dict_string_value_equality.vri"
        run_test_in_group 20 "tests/bootstrap_codegen/cg_dict_growth_edge.vri"
        run_test_in_group 20 "tests/bootstrap_codegen/cg_map_filter.vri"
        run_test_in_group 20 "tests/bootstrap_codegen/cg_map_filter_edges.vri"
        run_test_in_group 20 "tests/bootstrap_codegen/dict_import/main.vri"
        run_test_in_group 20 "tests/test_adv_072_mmap.vri"
        run_test_in_group 20 "tests/test_adv_080_hash.vri"
        run_test_in_group 20 "tests/test_adv_093_map.vri"
        run_test_in_group 20 "tests/test_dict_int.vri"
        run_test_in_group 20 "tests/vri/test_adv_072_mmap.vri"
        run_test_in_group 20 "tests/vri/test_adv_080_hash.vri"
        run_test_in_group 20 "tests/vri/test_adv_093_map.vri"
        run_test_in_group 20 "tests/vri/test_dict_int.vri"
        run_test_in_group 20 "tests/type_safety_contract/dict_unhashable_key_negative.vri"
        run_test_in_group 20 "tests/type_safety_contract/dict_heterogeneous_val_negative.vri"
        run_test_in_group 20 "tests/type_safety_contract/dict_entity_bad_hash_negative.vri"
        run_test_in_group 20 "tests/type_safety_contract/dict_entity_bad_equals_negative.vri"
        run_test_in_group 20 "tests/type_safety_contract/map_unsupported_body_negative.vri"
    fi
    local pass_cnt=${GP_PASS[20]}
    local fail_cnt=${GP_FAIL[20]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 20: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_21() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 21: Biểu thức Case & Pattern Matching"
    echo "──────────────────────────────────────────────────────────────────────────"
    if [ "$MODE" = "min" ]; then
        run_test_in_group 21 "tests/bootstrap_codegen/cg_mem_loop_pattern.vri"
        run_test_in_group 21 "tests/test_adv_022_switch_case.vri"
        run_test_in_group 21 "tests/test_case_real.vri"
        run_test_in_group 21 "tests/strict_v2/test_case_grammar_e2e.vri"
        run_test_in_group 21 "tests/strict_v2/test_case_control_flow_e2e.vri"
        run_test_in_group 21 "tests/strict_v2/case_else_colon_rejected.vri"
        run_test_in_group 21 "tests/strict_v2/case_empty_arm_rejected.vri"
        run_test_in_group 21 "tests/strict_v2/case_binder_scope_rejected.vri"
        run_test_in_group 21 "tests/strict_v2/case_literal_type_mismatch_rejected.vri"
    else
        run_test_in_group 21 "tests/bootstrap_codegen/cg_mem_loop_pattern.vri"
        run_test_in_group 21 "tests/test_adv_022_switch_case.vri"
        run_test_in_group 21 "tests/test_case_real.vri"
        run_test_in_group 21 "tests/test_case_spec.vri"
        run_test_in_group 21 "tests/test_virc_patterns.vri"
        run_test_in_group 21 "tests/vri/test_adv_022_switch_case.vri"
        run_test_in_group 21 "tests/vri/test_case_real.vri"
        run_test_in_group 21 "tests/vri/test_case_spec.vri"
        run_test_in_group 21 "tests/vri/test_virc_patterns.vri"
        run_test_in_group 21 "tests/strict_v2/test_case_grammar_e2e.vri"
        run_test_in_group 21 "tests/strict_v2/test_case_control_flow_e2e.vri"
        run_test_in_group 21 "tests/strict_v2/case_else_colon_rejected.vri"
        run_test_in_group 21 "tests/strict_v2/case_missing_arm_colon_rejected.vri"
        run_test_in_group 21 "tests/strict_v2/case_empty_arm_rejected.vri"
        run_test_in_group 21 "tests/strict_v2/case_repeated_keyword_rejected.vri"
        run_test_in_group 21 "tests/strict_v2/case_no_pattern_arm_rejected.vri"
        run_test_in_group 21 "tests/strict_v2/case_empty_else_rejected.vri"
        run_test_in_group 21 "tests/strict_v2/case_header_colon_rejected.vri"
        run_test_in_group 21 "tests/strict_v2/case_binder_scope_rejected.vri"
        run_test_in_group 21 "tests/strict_v2/case_literal_type_mismatch_rejected.vri"
        run_test_in_group 21 "tests/strict_v2/case_bool_type_mismatch_rejected.vri"
        run_test_in_group 21 "tests/strict_v2/case_arbitrary_expr_pattern_rejected.vri"
        run_test_in_group 21 "tests/strict_v2/case_duplicate_else_rejected.vri"
        run_test_in_group 21 "tests/strict_v2/case_arm_after_else_rejected.vri"
        run_test_in_group 21 "tests/strict_v2/case_end_dot_rejected.vri"
        run_test_in_group 21 "tests/strict_v2/case_missing_end_rejected.vri"
    fi
    run_case_mc_target "linux-arm64"
    run_case_mc_target "linux-x86_64"
    run_case_mc_target "linux-riscv64"
    local pass_cnt=${GP_PASS[21]}
    local fail_cnt=${GP_FAIL[21]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 21: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_async_semantic_in_group() {
    local g="$1"
    local category="$2"
    local output result pass_count fail_count
    output=$(VIRC="$VIRC" bash tests/async_contract/testSemanticRejections.sh "$category" -O0 2>&1)
    result=$?
    echo "$output" | sed 's/^/  /'
    pass_count=$(printf '%s\n' "$output" | sed -n 's/^Semantic rejection summary: PASS=\([0-9][0-9]*\) FAIL=[0-9][0-9]*$/\1/p')
    fail_count=$(printf '%s\n' "$output" | sed -n 's/^Semantic rejection summary: PASS=[0-9][0-9]* FAIL=\([0-9][0-9]*\)$/\1/p')
    if [ -z "$pass_count" ] || [ -z "$fail_count" ] ||
       [ $((pass_count + fail_count)) -eq 0 ] ||
       { [ "$result" -ne 0 ] && [ "$fail_count" -eq 0 ]; }; then
        echo "  [FAIL-CONTRACT] async semantic rejection summary/exit status"
        pass_count=0
        fail_count=1
    fi
    GP_PASS[$g]=$((GP_PASS[$g] + pass_count))
    GP_FAIL[$g]=$((GP_FAIL[$g] + fail_count))
    TOTAL_PASS=$((TOTAL_PASS + pass_count))
    TOTAL_FAIL=$((TOTAL_FAIL + fail_count))
}

run_group_22() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 22: Async & Task (Concurrency)"
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "  Compile checks do not certify coroutine execution; worker cases use the native pool."
    run_contract_suite_in_group 22 "Async static contracts, multi-executor and native workers" \
        "tests/async_contract/manifest.tsv" "tests/async_contract" "$HOST_TARGET" \
        '| :( ASYNCCHECK | ASYNCNEG | ASYNCEXEC | WORKER :) $- @0!3 |' "-O0" 1
    run_async_semantic_in_group 22 ASYNCNEG
    run_contract_suite_in_group 22 "Executable serial executor and quiet lifecycle contracts (VIRC-ISS-0105)" \
        "tests/spec_gap_contract/manifest.tsv" "tests/spec_gap_contract" "$HOST_TARGET" \
        '| ASYNC $- @0!3 |' "-O0" 1
    if VIRC="$VIRC" bash tests/async_contract/testZeroCostAndTargets.sh; then
        GP_PASS[22]=$((GP_PASS[22] + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        GP_FAIL[22]=$((GP_FAIL[22] + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    if bash tests/async_contract/testOracleControls.sh; then
        GP_PASS[22]=$((GP_PASS[22] + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        GP_FAIL[22]=$((GP_FAIL[22] + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    local pass_cnt=${GP_PASS[22]}
    local fail_cnt=${GP_FAIL[22]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 22: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_23() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 23: Port & Worker Channels (send, recv)"
    echo "──────────────────────────────────────────────────────────────────────────"
    run_contract_suite_in_group 23 "Typed port, suspension and integer-queue compatibility contracts" \
        "tests/async_contract/manifest.tsv" "tests/async_contract" "$HOST_TARGET" \
        '| :( PORTCHECK | PORTNEG | PORTCOMPAT | PORTGAP :) $- @0!3 |' "-O0" 1
    run_async_semantic_in_group 23 PORTNEG
    local pass_cnt=${GP_PASS[23]}
    local fail_cnt=${GP_FAIL[23]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 23: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_24() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 24: GPU, SIMD & Atomic Primitives"
    echo "──────────────────────────────────────────────────────────────────────────"
    if [ "$MODE" = "min" ]; then
        run_test_in_group 24 "tests/test_atomic_isolate.vri"
        run_test_in_group 24 "tests/test_atomic_var.vri"
        run_test_in_group 24 "tests/gpu/test_gpu_vulkan_fail_closed.vri"
        run_test_in_group 24 "tests/strict_v2/simd_loop_post_iv_e2e.vri"
    else
        run_test_in_group 24 "tests/test_atomic_isolate.vri"
        run_test_in_group 24 "tests/test_atomic_var.vri"
        run_test_in_group 24 "tests/gpu/test_gpu_vulkan_fail_closed.vri"
        run_test_in_group 24 "tests/strict_v2/simd_loop_post_iv_e2e.vri"
        run_test_in_group 24 "tests/strict_v2/canonical_swizzle_e2e.vri"
    fi
    run_contract_suite_in_group 24 \
        "SIMD semantic rejection contracts" \
        "tests/spec_gap_contract/manifest.tsv" \
        "tests/spec_gap_contract" \
        "$HOST_TARGET" \
        "SIMD"
    local pass_cnt=${GP_PASS[24]}
    local fail_cnt=${GP_FAIL[24]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 24: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_25() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 25: UI & Reactive Primitives"
    echo "──────────────────────────────────────────────────────────────────────────"
    if [ "$MODE" = "min" ]; then
        run_test_in_group 25 "tests/bootstrap_codegen/cg_str_builtins.vri"
        run_test_in_group 25 "tests/test_adv_035_quicksort.vri"
        run_test_in_group 25 "tests/test_reactive.vri"
    else
        run_test_in_group 25 "tests/bootstrap_codegen/cg_str_builtins.vri"
        run_test_in_group 25 "tests/test_adv_035_quicksort.vri"
        run_test_in_group 25 "tests/test_reactive.vri"
        run_test_in_group 25 "tests/vri/test_adv_035_quicksort.vri"
        run_test_in_group 25 "tests/vri/test_adv_055_str_build.vri"
        run_test_in_group 25 "tests/test_adv_055_str_build.vri"
    fi
    local pass_cnt=${GP_PASS[25]}
    local fail_cnt=${GP_FAIL[25]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 25: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_26() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 26: AI & Học máy (Tensor, MatMul **, FMA, Infer, Train, Quantize)"
    echo "──────────────────────────────────────────────────────────────────────────"
    if [ "$MODE" = "min" ]; then
        run_test_in_group 26 "tests/strict_v2/test_spec26_ai_huge_proof.vri"
        run_test_in_group 26 "tests/strict_v2/fma_tensor_e2e.vri"
        run_test_in_group 26 "tests/strict_v2/fma_float_rectangular_e2e.vri"
        run_test_in_group 26 "tests/strict_v2/fma_f64_cancellation_e2e.vri"
        run_test_in_group 26 "tests/strict_v2/tensor_f64_matmul_tiled_e2e.vri"
        run_test_in_group 26 "tests/strict_v2/dynamic_f64_autovec_e2e.vri"
        run_test_in_group 26 "tests/strict_v2/test_float_matmul_e2e.vri"
        run_test_in_group 26 "tests/test_adv_030_fma.vri"
        run_test_in_group 26 "tests/test_adv_033_matmul.vri"
    else
        run_test_in_group 26 "tests/strict_v2/test_spec26_ai_huge_proof.vri"
        run_test_in_group 26 "tests/strict_v2/fma_tensor_e2e.vri"
        run_test_in_group 26 "tests/strict_v2/fma_float_rectangular_e2e.vri"
        run_test_in_group 26 "tests/strict_v2/fma_f64_cancellation_e2e.vri"
        run_test_in_group 26 "tests/strict_v2/tensor_f64_matmul_tiled_e2e.vri"
        run_test_in_group 26 "tests/strict_v2/dynamic_f64_autovec_e2e.vri"
        run_test_in_group 26 "tests/strict_v2/test_autodiff_e2e.vri"
        run_test_in_group 26 "tests/strict_v2/test_autodiff_aot_graph.vri"
        run_test_in_group 26 "tests/strict_v2/autodiff_dynamic_control_negative.vri"
        run_test_in_group 26 "tests/strict_v2/autodiff_grad_before_backward_negative.vri"
        run_test_in_group 26 "tests/strict_v2/autodiff_unsupported_dtype_negative.vri"
        run_test_in_group 26 "tests/strict_v2/test_quantize_e2e.vri"
        run_test_in_group 26 "tests/strict_v2/test_quantize_f16_input.vri"
        run_test_in_group 26 "tests/strict_v2/test_quantize_f16_infer.vri"
        run_test_in_group 26 "tests/strict_v2/test_quantize_all_widths_infer.vri"
        run_test_in_group 26 "tests/strict_v2/test_quantize_edge_policy.vri"
        run_test_in_group 26 "tests/strict_v2/quantize_nan_integer_trap_e2e.vri"
        run_test_in_group 26 "tests/strict_v2/quantize_infinity_integer_trap_e2e.vri"
        run_test_in_group 26 "tests/strict_v2/quantize_frontend_positive.vri"
        run_test_in_group 26 "tests/strict_v2/test_float_matmul_e2e.vri"
        run_test_in_group 26 "tests/strict_v2/backward_outside_train_negative.vri"
        run_test_in_group 26 "tests/strict_v2/fma_element_negative.vri"
        run_test_in_group 26 "tests/strict_v2/fma_scalar_negative.vri"
        run_test_in_group 26 "tests/strict_v2/fma_shape_negative.vri"
        run_test_in_group 26 "tests/strict_v2/infer_backward_negative.vri"
        run_test_in_group 26 "tests/strict_v2/infer_train_nested_negative.vri"
        run_test_in_group 26 "tests/strict_v2/quantize_bits_negative.vri"
        run_test_in_group 26 "tests/strict_v2/quantize_dynamic_bits_negative.vri"
        run_test_in_group 26 "tests/strict_v2/quantize_input_negative.vri"
        run_test_in_group 26 "tests/strict_v2/quantize_integer_tensor_negative.vri"
        run_test_in_group 26 "tests/strict_v2/tensor_empty_shape_negative.vri"
        run_test_in_group 26 "tests/strict_v2/tensor_zero_dimension_negative.vri"
        run_test_in_group 26 "tests/strict_v2/tensor_of_syntax_rejected.vri"
        run_test_in_group 26 "tests/strict_v2/tensor_paren_syntax_rejected.vri"
        run_test_in_group 26 "tests/strict_v2/train_backward_external_negative.vri"
        run_test_in_group 26 "tests/strict_v2/train_backward_integer_negative.vri"
        run_test_in_group 26 "tests/test_adv_030_fma.vri"
        run_test_in_group 26 "tests/test_adv_033_matmul.vri"
        run_test_in_group 26 "tests/test_arena_api.vri"
        run_test_in_group 26 "tests/test_first_class_matmul_rect.vri"
        run_test_in_group 26 "tests/test_neon_matmul_4x4.vri"
        run_test_in_group 26 "tests/test_print_c.vri"
        run_test_in_group 26 "tests/test_probe_01.vri"
        run_test_in_group 26 "tests/vri/test_adv_030_fma.vri"
        run_test_in_group 26 "tests/vri/test_adv_033_matmul.vri"
        run_test_in_group 26 "tests/vri/test_spec20_compiler_features.vri"
        run_test_in_group 26 "tests/vri/test_tensor_matmul.vri"
        run_test_in_group 26 "tests/vri/test_tensor_ml_ops.vri"
        run_test_in_group 26 "tests/vri/test_infer_zero_tape.vri"
        run_test_in_group 26 "tests/test_first_class_tensor.vri"
    fi
    local ai_opt
    for ai_opt in -O0 -O1 -O2 -O3; do
        run_contract_suite_in_group 26 \
            "Executable AI tensor and quantization contracts ($ai_opt)" \
            "tests/spec_gap_contract/manifest.tsv" \
            "tests/spec_gap_contract" \
            "$HOST_TARGET" \
            "AI" \
            "$ai_opt" \
            1
    done

    if VIRC="$VIRC" tests/test_tensor_negative.sh >/dev/null 2>&1; then
        echo "  [PASS-CONTRACT] tensor parser, index rank/type, and matmul rejection contracts"
        GP_PASS[26]=$((${GP_PASS[26]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] tensor parser, index rank/type, or matmul rejection contracts"
        GP_FAIL[26]=$((${GP_FAIL[26]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi

    if VIRC="$VIRC" tests/test_vir_test_machine_outcomes.sh >/dev/null 2>&1; then
        echo "  [PASS-CONTRACT] vir-test machine outcomes, metadata, and oracle mutations"
        GP_PASS[26]=$((${GP_PASS[26]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] vir-test machine outcomes, metadata, or oracle mutations"
        GP_FAIL[26]=$((${GP_FAIL[26]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi

    local q80_opt
    for q80_opt in -O0 -O1 -O2 -O3; do
        run_contract_suite_in_group 26 \
            "Q8_0 external-view and kernel contracts ($q80_opt)" \
            "tests/spec_gap_contract/manifest.tsv" \
            "tests/spec_gap_contract" \
            "$HOST_TARGET" \
            "Q80" \
            "$q80_opt" \
            1
    done

    if VIRC="$VIRC" tests/test_q80_codegen_contract.sh --asm-only >/dev/null 2>&1; then
        echo "  [PASS-CONTRACT] Q8_0 target-independent assembly dispatch & divergence gate O0-O3"
        GP_PASS[26]=$((${GP_PASS[26]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] Q8_0 target-independent assembly dispatch & divergence gate O0-O3"
        GP_FAIL[26]=$((${GP_FAIL[26]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi

    if [ "$MODE" != "min" ]; then
        if [ "$(uname -s)" = "Darwin" ] && [ "$(uname -m)" = "arm64" ]; then
            if VIRC="$VIRC" tests/test_q80_codegen_contract.sh >/dev/null 2>&1; then
                echo "  [PASS-CONTRACT] Q8_0 scoped dispatch/opcode and --no-simd O0-O3"
                GP_PASS[26]=$((${GP_PASS[26]} + 1))
                TOTAL_PASS=$((TOTAL_PASS + 1))
            else
                echo "  [FAIL-CONTRACT] Q8_0 scoped dispatch/opcode or --no-simd O0-O3"
                GP_FAIL[26]=$((${GP_FAIL[26]} + 1))
                TOTAL_FAIL=$((TOTAL_FAIL + 1))
            fi
        else
            echo "  [SKIP-CONTRACT] Q8_0 scoped ARM64 opcode gate requires macOS arm64"
        fi
    fi

    if [ "$MODE" != "min" ]; then
        local can_run_x86_quant=0
        if [ "$(uname -s)" = "Linux" ] && [ "$(uname -m)" = "x86_64" ]; then
            can_run_x86_quant=1
        elif command -v docker >/dev/null 2>&1 && \
             docker image inspect alpine:latest >/dev/null 2>&1; then
            can_run_x86_quant=1
        fi

        if [ "$can_run_x86_quant" -eq 1 ]; then
            if VIRC="$VIRC" tests/test_x86_quantization_contract.sh >/dev/null 2>&1; then
                echo "  [PASS-CONTRACT] linux-x86_64 quantization and Q8_0 O0-O3"
                GP_PASS[26]=$((${GP_PASS[26]} + 1))
                TOTAL_PASS=$((TOTAL_PASS + 1))
            else
                echo "  [FAIL-CONTRACT] linux-x86_64 quantization and Q8_0 O0-O3"
                GP_FAIL[26]=$((${GP_FAIL[26]} + 1))
                TOTAL_FAIL=$((TOTAL_FAIL + 1))
            fi
        else
            echo "  [SKIP-CONTRACT] linux-x86_64 quantization/Q8_0 (requires x86_64 Linux or local alpine:latest Docker image)"
        fi
    fi
    local pass_cnt=${GP_PASS[26]}
    local fail_cnt=${GP_FAIL[26]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 26: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_27() {
    local lifetime_opt
    for lifetime_opt in -O0 -O1 -O2 -O3; do
        run_contract_suite_in_group 27 "VIR-ISS-0022 lexical lifetime $lifetime_opt" \
            "tests/language_closure/memory.tsv" "tests/language_closure" \
            "${MEMORY_CONTRACT_TARGET:-$HOST_TARGET}" "" "$lifetime_opt"
    done
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 27: Intrinsics hệ thống (Memory read/write, low-level)"
    echo "──────────────────────────────────────────────────────────────────────────"
    if [ "$MODE" = "min" ]; then
        run_test_in_group 27 "tests/test_intrinsics.vri"
        run_test_in_group 27 "tests/test_native_read_u8.vri"
        run_test_in_group 27 "tests/test_rw64.vri"
        run_test_in_group 27 "tests/strict_v2/alloc_spill_pressure_e2e.vri"
        run_test_in_group 27 "tests/strict_v2/allocator_realloc_growth_e2e.vri"
        run_test_in_group 27 "tests/strict_v2/entity_field_name_collision_e2e.vri"
        run_test_in_group 27 "tests/strict_v2/pass8_callee_disambiguation_e2e.vri"
    else
        run_test_in_group 27 "tests/test_intrinsics.vri"
        run_test_in_group 27 "tests/test_native_read_u8.vri"
        run_test_in_group 27 "tests/test_rw64.vri"
        run_test_in_group 27 "tests/strict_v2/alloc_spill_pressure_e2e.vri"
        run_test_in_group 27 "tests/strict_v2/allocator_realloc_growth_e2e.vri"
        run_test_in_group 27 "tests/strict_v2/entity_field_name_collision_e2e.vri"
        run_test_in_group 27 "tests/strict_v2/pass8_callee_disambiguation_e2e.vri"
        run_test_in_group 27 "tests/test_volatile.vri"
        run_test_in_group 27 "tests/vri/test_intrinsics.vri"
    fi
    run_contract_suite_in_group 27 \
        "Memory ownership contract" \
        "tests/memory_contract/manifest.tsv" \
        "tests/memory_contract" \
        "${MEMORY_CONTRACT_TARGET:-$HOST_TARGET}"

    local perf_runner="./bin/perf-scaling-test"
    local perf_src="tests/perf_contract/scaling_test.vri"
    if [ ! -x "$perf_runner" ] || [ "$perf_src" -nt "$perf_runner" ]; then
        rm -f "$perf_runner"
        mkdir -p bin
        local tmp_perf="bin/.perf-scaling-test.tmp.$$"
        rm -f "$tmp_perf"
        if "$BOOTSTRAP_VIRC" "$perf_src" -o "$tmp_perf" >/dev/null 2>&1 && [ -f "$tmp_perf" ]; then
            if [ "$(uname -s)" = "Darwin" ]; then codesign -s - -f "$tmp_perf" >/dev/null 2>&1 || true; fi
            if ! chmod +x "$tmp_perf" || ! mv -f "$tmp_perf" "$perf_runner"; then
                rm -f "$tmp_perf"
            fi
        else
            rm -f "$tmp_perf"
        fi
    fi
    local arena_codegen_runner="tests/perf_contract/arena_codegen_structure_test.sh"
    if [ -x "$perf_runner" ] && \
       "$perf_runner" --virc "$VIRC" >/dev/null 2>&1 && \
       [ -x "$arena_codegen_runner" ] && \
       "$arena_codegen_runner" "$VIRC" >/dev/null 2>&1; then
        echo "  [PASS-CONTRACT] Performance scaling, arena throughput & native allocation structure"
        GP_PASS[27]=$((${GP_PASS[27]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] Performance scaling, arena throughput & native allocation structure"
        GP_FAIL[27]=$((${GP_FAIL[27]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    local pass_cnt=${GP_PASS[27]}
    local fail_cnt=${GP_FAIL[27]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 27: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_28() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 28: Hỗ trợ đa ngôn ngữ (UTF-8, String encoding)"
    echo "──────────────────────────────────────────────────────────────────────────"
    if [ "$MODE" = "min" ]; then
        run_test_in_group 28 "tests/virgex_date.vri"
        run_test_in_group 28 "tests/virgex_email.vri"
        run_test_in_group 28 "tests/virgex_phone.vri"
        run_test_in_group 28 "tests/strict_v2/test_pattern_virgex_regex_equiv.vri"
        run_test_in_group 28 "tests/strict_v2/test_virgex_lexer_parser.vri"
        run_test_in_group 28 "tests/strict_v2/test_virgex_e2e_compiler.vri"
        run_test_in_group 28 "tests/strict_v2/test_virgex_multilingual_integration.vri"
    else
        run_test_in_group 28 "tests/virgex_date.vri"
        run_test_in_group 28 "tests/virgex_email.vri"
        run_test_in_group 28 "tests/virgex_phone.vri"
        run_test_in_group 28 "tests/strict_v2/test_pattern_virgex_regex_equiv.vri"
        run_test_in_group 28 "tests/strict_v2/test_virgex_lexer_parser.vri"
        run_test_in_group 28 "tests/strict_v2/test_virgex_e2e_compiler.vri"
        run_test_in_group 28 "tests/strict_v2/test_virgex_multilingual_integration.vri"
    fi
    local unicode_level
    for unicode_level in 0 1 2 3; do
        run_contract_suite_in_group 28 \
            "VPS canonical Unicode bytes (-O$unicode_level)" \
            "tests/virgex_unicode/manifest.tsv" \
            "tests/virgex_unicode" \
            "$HOST_TARGET" "" "-O$unicode_level"
    done
    if VIRC="$VIRC" bash tests/virgex_unicode/testExport.sh >/dev/null 2>&1; then
        echo "  [PASS-CONTRACT] pinned Unicode regex export across O0-O3"
        GP_PASS[28]=$((${GP_PASS[28]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] pinned Unicode regex export across O0-O3"
        GP_FAIL[28]=$((${GP_FAIL[28]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    if tests/test_vps_parser_full_consumption.sh >/dev/null 2>&1; then
        echo "  [PASS-CONTRACT] VPS full-token consumption and valid-form preservation"
        GP_PASS[28]=$((${GP_PASS[28]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] VPS full-token consumption and valid-form preservation"
        GP_FAIL[28]=$((${GP_FAIL[28]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    if VIRC="$VIRC" tests/test_vir_test_filter_regression.sh >/dev/null 2>&1; then
        echo "  [PASS-CONTRACT] native vir-test Virgex filter selection and fail-closed diagnostics"
        GP_PASS[28]=$((${GP_PASS[28]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-CONTRACT] native vir-test Virgex filter selection or fail-closed diagnostics"
        GP_FAIL[28]=$((${GP_FAIL[28]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    local pass_cnt=${GP_PASS[28]}
    local fail_cnt=${GP_FAIL[28]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 28: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_29() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 29: Từ khoá tham chiếu & Diagnostic Tests"
    echo "──────────────────────────────────────────────────────────────────────────"
    if [ "$MODE" = "min" ]; then
        run_test_in_group 29 "tests/test_kw_valid.vri"
        # Diagnostic guidance cause & action regression tests
        run_test_in_group 29 "tests/strict_v2/diag_guidance_e3001_rejected.vri"
        run_test_in_group 29 "tests/strict_v2/diag_guidance_e3002_rejected.vri"
        run_test_in_group 29 "tests/strict_v2/diag_guidance_e3004_rejected.vri"
        run_test_in_group 29 "tests/strict_v2/diag_guidance_e5002_rejected.vri"
        run_test_in_group 29 "tests/strict_v2/diag_guidance_e5003_rejected.vri"
        run_test_in_group 29 "tests/strict_v2/diag_guidance_e5004_rejected.vri"
        run_test_in_group 29 "tests/strict_v2/diag_guidance_e5006_rejected.vri"
        run_test_in_group 29 "tests/strict_v2/diag_guidance_e3008_rejected.vri"
    else
        run_test_in_group 29 "tests/test_kw_valid.vri"
        # Diagnostic guidance cause & action regression tests
        run_test_in_group 29 "tests/strict_v2/diag_guidance_e3001_rejected.vri"
        run_test_in_group 29 "tests/strict_v2/diag_guidance_e3002_rejected.vri"
        run_test_in_group 29 "tests/strict_v2/diag_guidance_e3004_rejected.vri"
        run_test_in_group 29 "tests/strict_v2/diag_guidance_e5002_rejected.vri"
        run_test_in_group 29 "tests/strict_v2/diag_guidance_e5003_rejected.vri"
        run_test_in_group 29 "tests/strict_v2/diag_guidance_e5004_rejected.vri"
        run_test_in_group 29 "tests/strict_v2/diag_guidance_e5006_rejected.vri"
        run_test_in_group 29 "tests/strict_v2/diag_guidance_e3008_rejected.vri"
    fi
    local pass_cnt=${GP_PASS[29]}
    local fail_cnt=${GP_FAIL[29]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 29: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_30() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 30: Bảng ưu tiên toán tử (Operator Precedence)"
    echo "──────────────────────────────────────────────────────────────────────────"
    if [ "$MODE" = "min" ]; then
        run_test_in_group 30 "tests/test_adv_073_deep_expr.vri"
        run_test_in_group 30 "tests/vri/test_adv_010_precedence.vri"
        run_test_in_group 30 "tests/vri/test_adv_073_deep_expr.vri"
        run_test_in_group 30 "tests/strict_v2/test_percent_combination_e2e.vri"
    else
        run_test_in_group 30 "tests/test_adv_073_deep_expr.vri"
        run_test_in_group 30 "tests/vri/test_adv_010_precedence.vri"
        run_test_in_group 30 "tests/vri/test_adv_073_deep_expr.vri"
        run_test_in_group 30 "tests/strict_v2/test_percent_combination_e2e.vri"
    fi
    local edge_opt
    for edge_opt in -O0 -O3; do
        run_contract_suite_in_group 30 \
            "Operator-precedence edge cases $edge_opt" \
            "tests/control_precedence/precedence.tsv" \
            "tests/control_precedence" \
            "${CONTROL_PRECEDENCE_TARGET:-$HOST_TARGET}" "" "$edge_opt" 1
    done
    local pass_cnt=${GP_PASS[30]}
    local fail_cnt=${GP_FAIL[30]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 30: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_31() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 31: Thay đổi so với v1.2 (Strict v2.0 Conformance)"
    echo "──────────────────────────────────────────────────────────────────────────"
    run_contract_suite_in_group 31 "Runner integrity positive control" "tests/boundary_contract/runner_control.tsv" "tests/boundary_contract" "$HOST_TARGET"
    if VIRC="$VIRC" bash tests/boundary_contract/test_runner_integrity.sh; then
        GP_PASS[31]=$((GP_PASS[31] + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        GP_FAIL[31]=$((GP_FAIL[31] + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    if [ "$MODE" = "min" ]; then
        run_test_in_group 31 "tests/strict_v2/e2e_interp_matrix.vri"
        run_test_in_group 31 "tests/strict_v2/e2e_string_interpolation.vri"
        run_test_in_group 31 "tests/strict_v2/interpolation_dynamic_primitives.vri"
        run_test_in_group 31 "tests/strict_v2/interpolation_edge_values_e2e.vri"
        run_test_in_group 31 "tests/strict_v2/interpolation_negative_integer_e2e.vri"
        run_test_in_group 31 "tests/strict_v2/interpolation_float_rejected.vri"
        run_test_in_group 31 "tests/strict_v2/interpolation_array_shorthand_rejected.vri"
        run_test_in_group 31 "tests/strict_v2/interpolation_malformed_rejected.vri"
    else
        run_test_in_group 31 "tests/strict_v2/e2e_interp_matrix.vri"
        run_test_in_group 31 "tests/strict_v2/e2e_string_interpolation.vri"
        run_test_in_group 31 "tests/strict_v2/interpolation_dynamic_primitives.vri"
        run_test_in_group 31 "tests/strict_v2/interpolation_edge_values_e2e.vri"
        run_test_in_group 31 "tests/strict_v2/interpolation_negative_integer_e2e.vri"
        run_test_in_group 31 "tests/strict_v2/interpolation_float_rejected.vri"
        run_test_in_group 31 "tests/strict_v2/interpolation_array_shorthand_rejected.vri"
        run_test_in_group 31 "tests/strict_v2/interpolation_malformed_rejected.vri"
        run_test_in_group 31 "tests/test_interp_v2.vri"
    fi
    run_interp_wasm_target "tests/strict_v2/interpolation_dynamic_primitives.vri" "n=42; ok=true; nope=false; nothing=none; sum=43" "dynamic_primitives"
    run_interp_wasm_target "tests/strict_v2/interpolation_negative_integer_e2e.vri" "negative=-42" "negative_integer"
    run_interp_mc_target "macos-arm64"
    run_interp_mc_target "linux-x86_64"
    run_interp_mc_target "linux-riscv64"
    local pass_cnt=${GP_PASS[31]}
    local fail_cnt=${GP_FAIL[31]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 31: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_32() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 32: Audio, Resona, Muxera & Flexion (Stdlib DSP & Media)"
    echo "──────────────────────────────────────────────────────────────────────────"
    run_test_in_group 32 "tests/audio/testAudioFoundation.vri"
    run_test_in_group 32 "tests/audio/testResonaParity.vri"
    run_test_in_group 32 "tests/audio/testResonaAdvanced.vri"
    run_test_in_group 32 "tests/audio/testResonaPhase3.vri"
    run_test_in_group 32 "tests/audio/testResonaPhase4.vri"
    run_test_in_group 32 "tests/audio/testMuxeraPipeline.vri"
    run_test_in_group 32 "tests/audio/testMuxeraAdvanced.vri"
    run_test_in_group 32 "tests/audio/testMuxeraPhase3.vri"
    run_test_in_group 32 "tests/audio/testMuxeraPhase4.vri"
    run_test_in_group 32 "tests/audio/testFlexionR3.vri"
    run_test_in_group 32 "tests/audio/testFlexionAdvanced.vri"
    run_test_in_group 32 "tests/audio/testFlexionPhase3.vri"
    run_test_in_group 32 "tests/audio/testFlexionPhase4.vri"
    run_test_in_group 32 "tests/audio/testAudioArenaStress.vri"
    run_test_in_group 32 "tests/audio/testCompilerNeonInline.vri"
    run_test_in_group 32 "tests/audio/testResonaEffectsAndEdgeCases.vri"
    run_test_in_group 32 "tests/audio/testMuxeraFullContract.vri"
    run_test_in_group 32 "tests/audio/testFlexionFullContract.vri"
    run_test_in_group 32 "tests/audio/testAudioParallelContract.vri"
    run_test_in_group 32 "tests/audio/testAudioGpuContract.vri"
    rm -f /tmp/muxera_test_roundtrip.wav /tmp/muxera_test_roundtrip.flac /tmp/muxera_p3_compressed.flac /tmp/muxera_p4_test.oga
    local pass_cnt=${GP_PASS[32]}
    local fail_cnt=${GP_FAIL[32]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 32: $pass_cnt/$total_cnt PASS"
    echo ""
}

run_group_33() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 33: Pictura, Glyphora, Scaena, Cinera & Muxera MP4 (Multimedia)"
    echo "──────────────────────────────────────────────────────────────────────────"
    if [ "$(uname -s)" = "Darwin" ] && [ ! -f "bin/libvir_media_apple.dylib" ] && [ -x "tools/media_apple/build.sh" ]; then
        bash tools/media_apple/build.sh >/dev/null 2>&1 || true
    fi
    run_test_in_group 33 "tests/multimedia/testPicturaContract.vri"
    run_test_in_group 33 "tests/multimedia/testPicturaTensorContract.vri"
    run_test_in_group 33 "tests/multimedia/testGlyphoraContract.vri"
    run_test_in_group 33 "tests/multimedia/testCineraMuxeraMp4Contract.vri"
    run_test_in_group 33 "tests/multimedia/testScaenaContract.vri"
    run_test_in_group 33 "tests/multimedia/testMultimediaPortableCrossTarget.vri"
    run_test_in_group 33 "tests/multimedia/testMultimedia1080pEndToEnd.vri"
    local cross_target
    for cross_target in linux-x86_64 linux-arm64 windows-x86_64; do
        local tmp_cross="/tmp/vir_multimedia_cross_${cross_target}_$$"
        rm -f "$tmp_cross"
        if "$VIRC" "tests/multimedia/testMultimediaPortableCrossTarget.vri" --target "$cross_target" -o "$tmp_cross" >/dev/null 2>&1 && [ -f "$tmp_cross" ]; then
            if strings "$tmp_cross" | grep -qi "libvir_media_apple\|Metal.framework\|objc_msgSend"; then
                echo "  [FAIL-MC] Multimedia portable cross-compile ($cross_target leaked macOS symbols)"
                GP_FAIL[33]=$((${GP_FAIL[33]} + 1))
                TOTAL_FAIL=$((TOTAL_FAIL + 1))
            else
                echo "  [PASS-MC] Multimedia portable cross-compile ($cross_target, 0 macOS leaks)"
                GP_PASS[33]=$((${GP_PASS[33]} + 1))
                TOTAL_PASS=$((TOTAL_PASS + 1))
            fi
        else
            echo "  [FAIL-MC] Multimedia portable cross-compile ($cross_target)"
            GP_FAIL[33]=$((${GP_FAIL[33]} + 1))
            TOTAL_FAIL=$((TOTAL_FAIL + 1))
        fi
        rm -f "$tmp_cross"
    done
    rm -f /tmp/vir_pictura_test.png /tmp/vir_zero_ffmpeg_h264.mp4 /tmp/vir_zero_ffmpeg_hevc.mp4 /tmp/vir_1080p_lyric_demo.mp4 /tmp/vir_scaena_iosurface_test.mp4
    local pass_cnt=${GP_PASS[33]}
    local fail_cnt=${GP_FAIL[33]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 33: $pass_cnt/$total_cnt PASS"
    echo ""
}

if [ "$MODE" = "single" ]; then
    "run_group_$TARGET_GROUP"
else
    run_group_1
    run_group_2
    run_group_3
    run_group_4
    run_group_5
    run_group_6
    run_group_7
    run_group_8
    run_group_9
    run_group_10
    run_group_11
    run_group_12
    run_group_13
    run_group_14
    run_group_15
    run_group_16
    run_group_17
    run_group_18
    run_group_19
    run_group_20
    run_group_21
    run_group_22
    run_group_23
    run_group_24
    run_group_25
    run_group_26
    run_group_27
    run_group_28
    run_group_29
    run_group_30
    run_group_31
    run_group_32
    run_group_33
fi

echo "=========================================================================="
echo "                    BẢNG TỔNG KẾT KẾT QUẢ TEST THEO NHÓM                 "
echo "=========================================================================="
printf "%-4s | %-52s | %-5s | %-5s | %-5s\n" "Mục" "Tên Nhóm Phân Loại Spec v2.0" "PASS" "FAIL" "TỔNG"
echo "-----+------------------------------------------------------+-------+-------+------"
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "1" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 1 "Tổng quan (§1.0 Separator, §1.1 Mở khối, §1.2 Pip..." ${GP_PASS[1]} ${GP_FAIL[1]} $((GP_PASS[1] + GP_FAIL[1]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "2" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 2 "Chú thích (Comments)" ${GP_PASS[2]} ${GP_FAIL[2]} $((GP_PASS[2] + GP_FAIL[2]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "3" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 3 "Hệ thống Module (include, import, export)" ${GP_PASS[3]} ${GP_FAIL[3]} $((GP_PASS[3] + GP_FAIL[3]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "4" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 4 "Kiểu dữ liệu (Primitives, Casts, Nil-safety)" ${GP_PASS[4]} ${GP_FAIL[4]} $((GP_PASS[4] + GP_FAIL[4]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "5" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 5 "Biến & Hằng số (var, let, const, Scoping)" ${GP_PASS[5]} ${GP_FAIL[5]} $((GP_PASS[5] + GP_FAIL[5]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "6" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 6 "Hàm (Functions, out, Recursion, TCO)" ${GP_PASS[6]} ${GP_FAIL[6]} $((GP_PASS[6] + GP_FAIL[6]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "7" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 7 "Entity & Packed Entity (Structs, Fields, Methods)" ${GP_PASS[7]} ${GP_FAIL[7]} $((GP_PASS[7] + GP_FAIL[7]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "8" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 8 "Enum (Tagged unions, Variants)" ${GP_PASS[8]} ${GP_FAIL[8]} $((GP_PASS[8] + GP_FAIL[8]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "9" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 9 "Luồng điều khiển (if, eif, else, when, for, skip,..." ${GP_PASS[9]} ${GP_FAIL[9]} $((GP_PASS[9] + GP_FAIL[9]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "10" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 10 "Toán tử (Arithmetic, Bitwise, Logic, mod)" ${GP_PASS[10]} ${GP_FAIL[10]} $((GP_PASS[10] + GP_FAIL[10]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "11" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 11 "UFCS (Uniform Function Call Syntax)" ${GP_PASS[11]} ${GP_FAIL[11]} $((GP_PASS[11] + GP_FAIL[11]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "12" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 12 "Nội suy chuỗi & Thao tác chuỗi" ${GP_PASS[12]} ${GP_FAIL[12]} $((GP_PASS[12] + GP_FAIL[12]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "13" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 13 "Xử lý lỗi (throw, try, ensure, revert)" ${GP_PASS[13]} ${GP_FAIL[13]} $((GP_PASS[13] + GP_FAIL[13]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "14" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 14 "Tham số (in, ref, out)" ${GP_PASS[14]} ${GP_FAIL[14]} $((GP_PASS[14] + GP_FAIL[14]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "15" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 15 "FFI & Tương tác Hệ điều hành (@bind, syscall, OS)" ${GP_PASS[15]} ${GP_FAIL[15]} $((GP_PASS[15] + GP_FAIL[15]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "16" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 16 "Register & Mold (Bit structures, pack)" ${GP_PASS[16]} ${GP_FAIL[16]} $((GP_PASS[16] + GP_FAIL[16]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "17" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 17 "Thực thi lúc biên dịch (precomp, const fold)" ${GP_PASS[17]} ${GP_FAIL[17]} $((GP_PASS[17] + GP_FAIL[17]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "18" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 18 "Điểm nhập (@entry, main, CLI args)" ${GP_PASS[18]} ${GP_FAIL[18]} $((GP_PASS[18] + GP_FAIL[18]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "19" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 19 "Mảng (Arrays, Indexing, Slices)" ${GP_PASS[19]} ${GP_FAIL[19]} $((GP_PASS[19] + GP_FAIL[19]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "20" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 20 "Dict & Map (Key-value collections)" ${GP_PASS[20]} ${GP_FAIL[20]} $((GP_PASS[20] + GP_FAIL[20]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "21" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 21 "Biểu thức Case & Pattern Matching" ${GP_PASS[21]} ${GP_FAIL[21]} $((GP_PASS[21] + GP_FAIL[21]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "22" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 22 "Async & Task (Concurrency)" ${GP_PASS[22]} ${GP_FAIL[22]} $((GP_PASS[22] + GP_FAIL[22]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "23" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 23 "Port & Worker Channels (send, recv)" ${GP_PASS[23]} ${GP_FAIL[23]} $((GP_PASS[23] + GP_FAIL[23]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "24" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 24 "GPU, SIMD & Atomic Primitives" ${GP_PASS[24]} ${GP_FAIL[24]} $((GP_PASS[24] + GP_FAIL[24]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "25" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 25 "UI & Reactive Primitives" ${GP_PASS[25]} ${GP_FAIL[25]} $((GP_PASS[25] + GP_FAIL[25]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "26" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 26 "AI & Học máy (Tensor, MatMul **, FMA, Infer, Trai..." ${GP_PASS[26]} ${GP_FAIL[26]} $((GP_PASS[26] + GP_FAIL[26]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "27" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 27 "Intrinsics hệ thống (Memory read/write, low-level)" ${GP_PASS[27]} ${GP_FAIL[27]} $((GP_PASS[27] + GP_FAIL[27]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "28" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 28 "Hỗ trợ đa ngôn ngữ (UTF-8, String encoding)" ${GP_PASS[28]} ${GP_FAIL[28]} $((GP_PASS[28] + GP_FAIL[28]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "29" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 29 "Từ khoá tham chiếu & Diagnostic Tests" ${GP_PASS[29]} ${GP_FAIL[29]} $((GP_PASS[29] + GP_FAIL[29]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "30" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 30 "Bảng ưu tiên toán tử (Operator Precedence)" ${GP_PASS[30]} ${GP_FAIL[30]} $((GP_PASS[30] + GP_FAIL[30]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "31" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 31 "Thay đổi so với v1.2 (Strict v2.0 Conformance)" ${GP_PASS[31]} ${GP_FAIL[31]} $((GP_PASS[31] + GP_FAIL[31]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "32" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 32 "Audio, Resona, Muxera & Flexion (Stdlib DSP & Media)" ${GP_PASS[32]} ${GP_FAIL[32]} $((GP_PASS[32] + GP_FAIL[32]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "33" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 33 "Pictura, Glyphora, Cinera & Muxera MP4 (Multimedia)" ${GP_PASS[33]} ${GP_FAIL[33]} $((GP_PASS[33] + GP_FAIL[33]))
fi
echo "-----+------------------------------------------------------+-------+-------+------"
printf "TỔNG | %-52s | %-5d | %-5d | %-5d\n" "Tất cả các nhóm kiểm thử" "$TOTAL_PASS" "$TOTAL_FAIL" "$((TOTAL_PASS + TOTAL_FAIL))"
echo "=========================================================================="

if [ "$TOTAL_FAIL" -gt 0 ]; then
    echo "KẾT QUẢ: THẤT BẠI ($TOTAL_FAIL lỗi phát hiện)"
    exit 1
else
    echo "KẾT QUẢ: THÀNH CÔNG (100% PASS)"
    exit 0
fi
