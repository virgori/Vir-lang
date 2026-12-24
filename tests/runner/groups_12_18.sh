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

