#!/bin/bash
set -u
set -o pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
VIRC=${VIRC:-./bin/virc}
RUNNER=${VIR_TEST:-./bin/vir-test}
work=$(mktemp -d "$ROOT/scratch/boundary-runner-integrity.XXXXXX")
cleanup() {
    if [ "$failures" -eq 0 ]; then
        rm -rf "$work"
    else
        echo "Evidence retained at $work"
    fi
}
failures=0
trap cleanup EXIT
HOST_TARGET="macos-arm64"
case "$(uname -s):$(uname -m)" in
    Linux:aarch64|Linux:arm64) HOST_TARGET="linux-arm64" ;;
    Linux:x86_64|Linux:amd64) HOST_TARGET="linux-x86_64" ;;
    MINGW*:x86_64|MSYS*:x86_64|CYGWIN*:x86_64) HOST_TARGET="windows-x86_64" ;;
esac
args=(--fixtures tests/boundary_contract --virc "$VIRC" --target "$HOST_TARGET")
if ! "$RUNNER" --manifest tests/boundary_contract/runner_control.tsv "${args[@]}" > "$work/control.log" 2>&1; then
    echo "FAIL: positive runner control did not pass"
    cat "$work/control.log"
    failures=1
    exit 1
fi
echo "PASS: positive runner control"
expect_rejected() {
    local label="$1"
    local message="$2"
    shift 2
    local result=0
    "$@" > "$work/$label.log" 2>&1 || result=$?
    if { [ "$result" -eq 1 ] || [ "$result" -eq 2 ]; } && grep -Fq "$message" "$work/$label.log"; then
        echo "PASS: runner rejected $label"
    else
        echo "FAIL: $label did not produce controlled rejection (exit $result)"
        failures=$((failures + 1))
    fi
}
expect_passed() {
    local label="$1"
    shift
    if "$@" > "$work/$label.log" 2>&1 && grep -Eq '^[[:space:]]*PASS[[:space:]]*:[[:space:]]*1[[:space:]]*$' "$work/$label.log"; then
        echo "PASS: $label"
    else
        echo "FAIL: $label positive control failed"
        failures=$((failures + 1))
    fi
}
expect_passed empty_stdout_control "$RUNNER" --manifest tests/boundary_contract/runner_empty_control.tsv "${args[@]}"
expect_passed absent_stdout_oracle "$RUNNER" --manifest tests/boundary_contract/runner_absent_stdout.tsv "${args[@]}"
expect_rejected empty_stdout 'Stdout mismatch' "$RUNNER" --manifest tests/boundary_contract/runner_empty_stdout.tsv "${args[@]}"
expect_rejected whitespace_stdout 'Stdout mismatch' "$RUNNER" --manifest tests/boundary_contract/runner_whitespace.tsv "${args[@]}"
expect_rejected empty_selection 'no tests selected' "$RUNNER" --manifest tests/boundary_contract/runner_control.tsv "${args[@]}" --filter NO_SUCH_BOUNDARY_CASE
# A broken compiler must never count as successful semantic rejection, even
# when its last diagnostic happens to contain the expected code.
cat > "$work/crashing-compiler.sh" <<'EOF'
#!/bin/sh
printf '[E3003] Line: 8 seeded diagnostic before simulated compiler crash\n' >&2
exit 139
EOF
chmod +x "$work/crashing-compiler.sh"
expect_rejected compiler_crash 'normal diagnostic exit status 1' "$RUNNER" --manifest tests/boundary_contract/runner_crash.tsv --fixtures tests/boundary_contract --virc "$work/crashing-compiler.sh" --target macos-arm64
cat > "$work/rejecting-compiler.sh" <<'EOF'
#!/bin/sh
printf '[E3003] Line: 8 normal semantic rejection\n' >&2
exit 1
EOF
cat > "$work/signal-compiler.sh" <<'EOF'
#!/bin/sh
ulimit -c 0
printf '[E3003] Line: 8 diagnostic before signal\n' >&2
kill -TERM $$
EOF
cat > "$work/timeout-compiler.sh" <<'EOF'
#!/bin/sh
printf '[E3003] Line: 8 diagnostic before compilation stalls\n' >&2
exec perl -e 'sleep 3; exit 1'
EOF
chmod +x "$work/rejecting-compiler.sh" "$work/signal-compiler.sh" "$work/timeout-compiler.sh"
expect_passed normal_compile_rejection "$RUNNER" --manifest tests/boundary_contract/runner_crash.tsv --fixtures tests/boundary_contract --virc "$work/rejecting-compiler.sh" --target macos-arm64
expect_rejected compiler_signal 'normal diagnostic exit status 1' "$RUNNER" --manifest tests/boundary_contract/runner_crash.tsv --fixtures tests/boundary_contract --virc "$work/signal-compiler.sh" --target macos-arm64
expect_rejected compiler_timeout 'Compilation TIMEOUT' "$RUNNER" --manifest tests/boundary_contract/runner_crash.tsv --fixtures tests/boundary_contract --virc "$work/timeout-compiler.sh" --target macos-arm64 --compile-timeout 1
# Matching a FAIL baseline is not permission to return success.
printf '# id\tkind\tstatus\nINTEGRITY-001\trun\tFAIL\n' > "$work/failing-baseline.tsv"
expect_rejected failing_baseline 'Stdout mismatch' "$RUNNER" --manifest tests/boundary_contract/runner_empty_stdout.tsv "${args[@]}" --check-baseline "$work/failing-baseline.tsv"
if ! grep -Fq 'Baseline check: PASS' "$work/failing_baseline.log"; then
    echo "FAIL: failing-baseline control did not actually match its baseline"
    failures=$((failures + 1))
fi
expect_passed baseline_control "$RUNNER" --manifest tests/boundary_contract/runner_control.tsv "${args[@]}" --save-baseline "$work/passing-baseline.tsv"
expect_passed baseline_roundtrip "$RUNNER" --manifest tests/boundary_contract/runner_control.tsv "${args[@]}" --check-baseline "$work/passing-baseline.tsv"
# Exercise the actual shell rejection functions without invoking other groups.
sed -n '/^run_compiler_for_rejection() {/,/^}/p' run_tests.sh > "$work/shell-functions.sh"
sed -n '/^run_test_in_group() {/,/^}/p' run_tests.sh >> "$work/shell-functions.sh"
sed -n '/^run_compile_reject_in_group() {/,/^}/p' run_tests.sh >> "$work/shell-functions.sh"
source "$work/shell-functions.sh"
savedVirc=$VIRC
A_OUT="$work/shell-artifact"
TOTAL_PASS=0
TOTAL_FAIL=0
declare -a GP_PASS GP_FAIL
for compiler in rejecting crashing signal timeout; do
    GP_PASS[31]=0
    GP_FAIL[31]=0
    VIRC="$work/$compiler-compiler.sh"
    VIR_TEST_COMPILE_TIMEOUT=1
    run_test_in_group 31 tests/strict_v2/decl_group_let_mid_reassign_rejected.vri > "$work/shell-$compiler.log" 2>&1
    run_compile_reject_in_group 31 seeded-rejection E3003 tests/boundary_contract/declTerminal.vri >> "$work/shell-$compiler.log" 2>&1
    expectedPass=0
    expectedFail=2
    if [ "$compiler" = rejecting ]; then expectedPass=2; expectedFail=0; fi
    if [ "${GP_PASS[31]}" -eq "$expectedPass" ] && [ "${GP_FAIL[31]}" -eq "$expectedFail" ]; then
        echo "PASS: shell rejection handles $compiler compiler"
    else
        echo "FAIL: shell rejection misclassified $compiler compiler"
        failures=$((failures + 1))
    fi
done
VIRC=$savedVirc
expect_passed long_fixture_output "$RUNNER" --manifest tests/boundary_contract/runner_long_expected.tsv "${args[@]}"
# A selected case beyond the old allocation capacity must still execute.
for ((index=1; index<=513; index++)); do
    printf 'GROWTH-%03d\trun\trunnerSentinel.vri\tstdout=UNEXPECTED-STDOUT\tcompiler/tests\t%s\tO0-O3\n' "$index" "$HOST_TARGET"
done > "$work/growth.tsv"
if "$RUNNER" --manifest "$work/growth.tsv" "${args[@]}" --filter '| GROWTH $- 513 |' > "$work/manifest_growth.log" 2>&1 &&
   grep -Eq '^[[:space:]]*PASS[[:space:]]*:[[:space:]]*1[[:space:]]*$' "$work/manifest_growth.log" &&
   grep -Eq '^[[:space:]]*TOTAL[[:space:]]*:[[:space:]]*1[[:space:]]*$' "$work/manifest_growth.log"; then
    echo "PASS: manifest row 513 executed"
else
    echo "FAIL: manifest row 513 was lost or failed"
    failures=$((failures + 1))
fi
# The baseline writer/parser must also grow beyond their former 64 KiB and
# 4096-record allocations. Blocked rows avoid thousands of compiler launches;
# they must still return failure even when their saved baseline matches.
for ((index=1; index<=4101; index++)); do
    printf 'BASELINE-%05d\tblocked_contract\t-\tseeded block\tcompiler/tests\tmacos-arm64\tO0-O3\n' "$index"
done > "$work/baseline-growth.tsv"
savedStatus=0
"$RUNNER" --manifest "$work/baseline-growth.tsv" "${args[@]}" --save-baseline "$work/large-baseline.tsv" > "$work/baseline-growth-save.log" 2>&1 || savedStatus=$?
checkedStatus=0
"$RUNNER" --manifest "$work/baseline-growth.tsv" "${args[@]}" --check-baseline "$work/large-baseline.tsv" > "$work/baseline-growth-check.log" 2>&1 || checkedStatus=$?
if [ "$savedStatus" -eq 1 ] && [ "$checkedStatus" -eq 1 ] &&
   [ "$(wc -l < "$work/large-baseline.tsv")" -eq 4102 ] &&
   [ "$(wc -c < "$work/large-baseline.tsv")" -gt 65536 ] &&
   grep -Fq 'Baseline check: PASS' "$work/baseline-growth-check.log" &&
   grep -Eq '^[[:space:]]*BLOCKED[[:space:]]*:[[:space:]]*4101[[:space:]]*$' "$work/baseline-growth-check.log" &&
   grep -Eq '^[[:space:]]*FAIL[[:space:]]*:[[:space:]]*0[[:space:]]*$' "$work/baseline-growth-check.log" &&
   grep -Eq '^[[:space:]]*TOTAL[[:space:]]*:[[:space:]]*4101[[:space:]]*$' "$work/baseline-growth-check.log"; then
    echo "PASS: 4101-record baseline roundtrip exceeds 64 KiB and remains blocked"
else
    echo "FAIL: baseline growth or blocked exit status was lost"
    failures=$((failures + 1))
fi
# A nonzero exit caused solely by BLOCKED rows must not create a synthetic
# extra failed case in the shell summary adapter.
sed -n '/^run_contract_suite_in_group() {/,/^}/p' run_tests.sh > "$work/suite-function.sh"
source "$work/suite-function.sh"
BOOTSTRAP_VIRC=$VIRC
GP_PASS[31]=0
GP_FAIL[31]=0
cat << 'EOF' > "$work/blocked-manifest.tsv"
# ID	Kind	Fixture	Oracle	Owner	Targets	Opt levels
SYNBLK-001	blocked_contract	-	Synthetic blocked contract 1	compiler/tests	macos-arm64	O0-O3
SYNBLK-002	blocked_contract	-	Synthetic blocked contract 2	compiler/tests	macos-arm64	O0-O3
EOF
run_contract_suite_in_group 31 blocked-accounting "$work/blocked-manifest.tsv" "$work" macos-arm64 '| SYNBLK $- @0!3 |' > "$work/blocked-accounting.log" 2>&1
if [ "${GP_PASS[31]}" -eq 0 ] && [ "${GP_FAIL[31]}" -eq 2 ]; then
    echo "PASS: shell adapter counts two BLOCKED rows exactly once"
else
    echo "FAIL: shell adapter miscounts BLOCKED rows"
    failures=$((failures + 1))
fi
if [ "$failures" -ne 0 ]; then
    echo "FAIL: $failures runner integrity control(s) produced false PASS"
    exit 1
fi
echo "PASS: runner integrity controls"
