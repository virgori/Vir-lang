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

