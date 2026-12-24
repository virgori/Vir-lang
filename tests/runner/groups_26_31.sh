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

