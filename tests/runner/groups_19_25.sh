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

