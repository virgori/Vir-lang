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

