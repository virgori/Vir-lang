run_group_34() {
    echo "──────────────────────────────────────────────────────────────────────────"
    echo "► Nhóm 34: vir.ui Custom-Drawn Desktop UI & Cross-Target Portability"
    echo "──────────────────────────────────────────────────────────────────────────"
    if [ "$(uname -s)" = "Darwin" ] && [ ! -f "bin/libvir_ui_apple.dylib" ] && [ -x "tools/ui_apple/build.sh" ]; then
        bash tools/ui_apple/build.sh >/dev/null 2>&1 || true
    fi
    run_test_in_group 34 "tests/ui/testUiLayoutContract.vri"
    run_test_in_group 34 "tests/ui/testUiMotionContract.vri"
    run_test_in_group 34 "tests/ui/testUiRenderAndEventContract.vri"
    run_test_in_group 34 "tests/ui/testUiPortableCrossTarget.vri"
    local tmp_ref="/tmp/vir_chat_shell_ref_$$"
    rm -f "$tmp_ref"
    if "$VIRC" "examples/ui/vir_chat_shell.vri" -o "$tmp_ref" >/dev/null 2>&1 && [ -f "$tmp_ref" ]; then
        echo "  [PASS-MC] vir.ui reference desktop app build (examples/ui/vir_chat_shell.vri)"
        GP_PASS[34]=$((${GP_PASS[34]} + 1))
        TOTAL_PASS=$((TOTAL_PASS + 1))
    else
        echo "  [FAIL-MC] vir.ui reference desktop app build (examples/ui/vir_chat_shell.vri)"
        GP_FAIL[34]=$((${GP_FAIL[34]} + 1))
        TOTAL_FAIL=$((TOTAL_FAIL + 1))
    fi
    rm -f "$tmp_ref"
    local cross_target
    for cross_target in linux-x86_64 linux-arm64 windows-x86_64; do
        local tmp_cross="/tmp/vir_ui_cross_${cross_target}_$$"
        rm -f "$tmp_cross"
        if "$VIRC" "tests/ui/testUiPortableCrossTarget.vri" --target "$cross_target" -o "$tmp_cross" >/dev/null 2>&1 && [ -f "$tmp_cross" ]; then
            if strings "$tmp_cross" | grep -qi "libvir_ui_apple\|Cocoa.framework\|objc_msgSend"; then
                echo "  [FAIL-MC] vir.ui portable cross-compile ($cross_target leaked macOS symbols)"
                GP_FAIL[34]=$((${GP_FAIL[34]} + 1))
                TOTAL_FAIL=$((TOTAL_FAIL + 1))
            else
                echo "  [PASS-MC] vir.ui portable cross-compile ($cross_target, 0 macOS leaks)"
                GP_PASS[34]=$((${GP_PASS[34]} + 1))
                TOTAL_PASS=$((TOTAL_PASS + 1))
            fi
        else
            echo "  [FAIL-MC] vir.ui portable cross-compile ($cross_target)"
            GP_FAIL[34]=$((${GP_FAIL[34]} + 1))
            TOTAL_FAIL=$((TOTAL_FAIL + 1))
        fi
        rm -f "$tmp_cross"
    done
    local pass_cnt=${GP_PASS[34]}
    local fail_cnt=${GP_FAIL[34]}
    local total_cnt=$((pass_cnt + fail_cnt))
    echo "  ↳ Kết quả Nhóm 34: $pass_cnt/$total_cnt PASS"
    echo ""
}
