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

