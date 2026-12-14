#!/usr/bin/env bash
# Closure audit: retain required behavior as the oracle, including current failures.
set -euo pipefail
cd "$(dirname "$0")/../.."
virc="${VIRC:-./bin/virc}"
logs="${AUDIT_LOG_DIR:-$(mktemp -d "${TMPDIR:-/tmp}/vir-closure-audit.XXXXXX")}"
mkdir -p "$logs"
printf 'case\topt\tresult\tcompile_exit\trun_exit\n' >"$logs/results.tsv"
passed=0
failed=0
for level in ${AUDIT_OPT_LEVELS:-0 1 2 3}; do
    for source in \
        tests/strict_v2/pass8_callee_disambiguation_e2e.vri \
        tests/strict_v2/fixed_array_struct_stride_e2e.vri \
        tests/closure_audit_20261028/module_callee.vri \
        tests/closure_audit_20261028/fixed_array.vri \
        tests/closure_audit_20261028/index_side_effect.vri \
        tests/closure_audit_20261028/index_control.vri \
        tests/closure_audit_20261028/thread_entry.vri \
        tests/strict_v2/entity_method_body_borrow_rejected.vri \
        tests/closure_audit_20261028/module_owned_direct.vri \
        tests/closure_audit_20261028/module_owned.vri \
        tests/closure_audit_20261028/indirect_move.vri \
        tests/closure_audit_20261028/assignment.vri \
        tests/closure_audit_20261028/callable.vri \
        tests/closure_audit_20261028/join_failure.vri \
        tests/closure_audit_20261028/float_compound.vri \
        tests/closure_audit_20261028/callable_collision.vri \
        tests/closure_audit_20261028/direct_shadow.vri \
        tests/closure_audit_20261028/direct_ref_positive.vri \
        tests/closure_audit_20261028/oom_abort.vri; do
        name="$(basename "$source" .vri)-O$level"
        compile_exit=0
        run_exit='-'
        result=FAIL
        reject="$(awk '/^# REJECT:/ {print $3;exit}' "$source")"
        if [ -n "$reject" ]; then
            perl -e 'alarm 30; exec @ARGV; die "exec failed: $!"' "$virc" "-O$level" "$source" --check >"$logs/$name.compile.log" 2>&1 || compile_exit=$?
            if [ "$compile_exit" -ne 0 ] && grep -q "$reject" "$logs/$name.compile.log"; then result=PASS; fi
        else
            perl -e 'alarm 30; exec @ARGV; die "exec failed: $!"' "$virc" "-O$level" "$source" -o "$logs/$name" >"$logs/$name.compile.log" 2>&1 || compile_exit=$?
            if [ "$compile_exit" -eq 0 ] && [ -x "$logs/$name" ]; then
                if [ "$(uname -s)" = Darwin ]; then codesign -f -s - "$logs/$name" >/dev/null 2>&1; fi
                run_exit=0
                perl -e 'alarm 10; exec @ARGV; die "exec failed: $!"' "$logs/$name" >"$logs/$name.run.log" 2>&1 || run_exit=$?
                expected_exit="$(awk '/^# EXPECT_EXIT:/ {print $3;exit}' "$source")"
                expected_exit="${expected_exit:-0}"
                awk '/^# EXPECT_START/{capture=1;next}/^# EXPECT_END/{capture=0}capture{sub(/^# ?/,"");print}' "$source" >"$logs/$name.expected"
                if [ "$run_exit" -eq "$expected_exit" ] && diff -u "$logs/$name.expected" "$logs/$name.run.log" >"$logs/$name.diff"; then result=PASS; fi
            fi
        fi
        printf '%s\tO%s\t%s\t%s\t%s\n' "$source" "$level" "$result" "$compile_exit" "$run_exit" >>"$logs/results.tsv"
        if [ "$result" = PASS ]; then passed=$((passed+1)); else failed=$((failed+1)); fi
        echo "$result $name compile=$compile_exit run=$run_exit"
    done
done
echo "Audit: PASS=$passed FAIL=$failed logs=$logs"
[ "$failed" -eq 0 ]
