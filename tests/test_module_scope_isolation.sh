#!/bin/bash
# VIRC-ISS-0065: Uniform module scope isolation, zero duplicate-swallow bypass,
# zero transitive dependency leakage, include/import order permutation, and
# runtime symbol-binding verification across -O0 and -O2.
set -u
VIRC="${VIRC:-./bin/virc}"
TMPDIR_ISO="$(mktemp -d -t mod_scope_iso.XXXXXX)"
trap 'rm -rf "$TMPDIR_ISO"' EXIT

fail=0

expected_out="$(printf '100\n103\n201\n302\n999\n200\n1\n0\n1\n0\nok_env')"

# 1. Positive execution + exact runtime symbol-binding assertions across include/import orders & -O0/-O2
for opt in -O0 -O2; do
    for src in \
        tests/modules/scope_isolation/order_inc_before_imp.vri \
        tests/modules/scope_isolation/order_imp_before_inc.vri; do
        base="$(basename "$src" .vri)"
        bin="$TMPDIR_ISO/${base}_${opt#-}"
        compile_out="$("$VIRC" "$opt" "$src" -o "$bin" 2>&1)"
        rc=$?
        if [ $rc -ne 0 ]; then
            echo "FAIL: $src ($opt) failed to compile (rc=$rc)"
            echo "$compile_out" | tail -n 25
            fail=1
            continue
        fi
        if [ "$(uname -s)" = "Darwin" ]; then
            codesign -s - -f "$bin" >/dev/null 2>&1 || true
        fi
        actual_out="$("$bin" 2>&1)"
        run_rc=$?
        if [ $run_rc -ne 0 ]; then
            echo "FAIL: $src ($opt) exited with $run_rc"
            fail=1
            continue
        fi
        if [ "$actual_out" != "$expected_out" ]; then
            echo "FAIL: $src ($opt) runtime symbol binding mismatch"
            echo "  expected: $(printf '%s' "$expected_out" | tr '\n' ',')"
            echo "  actual:   $(printf '%s' "$actual_out" | tr '\n' ',')"
            fail=1
        fi
    done
done

# 2. Negative: transitive dependency & private vir.* symbol leakage rejected (E2002) in both orders
for src in \
    tests/modules/scope_isolation/neg_transitive_leak_inc_first.vri \
    tests/modules/scope_isolation/neg_transitive_leak_imp_first.vri \
    tests/modules/scope_isolation/neg_private_vir_leak.vri; do
    out="$("$VIRC" "$src" -o "$TMPDIR_ISO/neg_leak" 2>&1)"
    rc=$?
    if [ $rc -eq 0 ]; then
        echo "FAIL: $src unexpectedly compiled (transitive/private symbol leaked)"
        fail=1
    elif ! grep -Fq "[E2002]" <<<"$out"; then
        echo "FAIL: $src missing [E2002] diagnostic"
        echo "$out" | tail -n 20
        fail=1
    fi
done

# 3. Negative: duplicate declaration inside `module vir.*` rejected (E2004) in both include orders & self-dup
for src in \
    tests/modules/scope_isolation/neg_vir_dup_ab.vri \
    tests/modules/scope_isolation/neg_vir_dup_ba.vri \
    tests/modules/scope_isolation/neg_vir_self_dup.vri; do
    out="$("$VIRC" "$src" -o "$TMPDIR_ISO/neg_dup" 2>&1)"
    rc=$?
    if [ $rc -eq 0 ]; then
        echo "FAIL: $src unexpectedly compiled (duplicate vir.* declaration silently swallowed)"
        fail=1
    elif ! grep -Fq "[E2004]" <<<"$out"; then
        echo "FAIL: $src missing [E2004] diagnostic"
        echo "$out" | tail -n 20
        fail=1
    fi
done

if [ $fail -ne 0 ]; then
    exit 1
fi
echo "PASS: uniform module scope isolation, order permutation, runtime symbol binding, and vir.* duplicate rejection (10/10 checks)"
