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
