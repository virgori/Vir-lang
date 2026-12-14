#!/bin/bash
# Cross-compiled ELF replay: this does not claim native Linux compiler ingestion.
# vir-test has no mode for executing precompiled fixtures through SSH. The
# original manifest's stdout oracles are retained; no compiler stub is used.
set -u
cd "$(dirname "$0")"
mkdir -p runtime-logs
printf 'case\toptimization\tstatus\texit\n' > runtime-results.tsv
failed=0
passed=0
while IFS=$'\t' read -r id kind fixture oracle owner targets levels; do
    case "$id" in ''|'#'*) continue ;; esac
    [ "$kind" = run ] || continue
    for optimization in -O0 -O1 -O2 -O3; do
        timeout 30 "./bin/$id$optimization.elf" > "runtime-logs/$id$optimization.stdout" 2> "runtime-logs/$id$optimization.stderr"
        result=$?
        status=FAIL
        if [ "$result" -eq 0 ] && diff -u "expected/$id.txt" "runtime-logs/$id$optimization.stdout" > "runtime-logs/$id$optimization.diff"; then status=PASS; fi
        printf '%s\t%s\t%s\t%s\n' "$id" "$optimization" "$status" "$result" >> runtime-results.tsv
        printf '%s %s %s (exit %s)\n' "$status" "$id" "$optimization" "$result"
        if [ "$status" = PASS ]; then passed=$((passed + 1)); else failed=$((failed + 1)); fi
    done
done < source-manifest.tsv
for optimization in -O0 -O3; do
    timeout 300 node ./viron-integration.cjs "./bin/viron$optimization.elf" > "runtime-logs/viron$optimization.log" 2>&1
    result=$?
    status=FAIL
    if [ "$result" -eq 0 ] && grep -Fxq 'Viron web: 56/56 PASS' "runtime-logs/viron$optimization.log"; then status=PASS; fi
    printf 'viron-web\t%s\t%s\t%s\n' "$optimization" "$status" "$result" >> runtime-results.tsv
    printf '%s Viron web %s (exit %s)\n' "$status" "$optimization" "$result"
    if [ "$status" = PASS ]; then passed=$((passed + 1)); else failed=$((failed + 1)); fi
    platform_work=$(mktemp -d "$PWD/platform.XXXXXX")
    timeout 30 "./bin/platform$optimization.elf" "$platform_work" > "runtime-logs/platform$optimization.stdout" 2> "runtime-logs/platform$optimization.stderr"
    result=$?
    status=FAIL
    if [ "$result" -eq 0 ] && grep -Fxq 'Viron POSIX child contract PASS' "runtime-logs/platform$optimization.stdout"; then status=PASS; fi
    printf 'platform\t%s\t%s\t%s\n' "$optimization" "$status" "$result" >> runtime-results.tsv
    printf '%s POSIX platform %s (exit %s)\n' "$status" "$optimization" "$result"
    if [ "$status" = PASS ]; then passed=$((passed + 1)); else failed=$((failed + 1)); fi
done
printf 'Linux ARM64 runtime summary: PASS=%s FAIL=%s TOTAL=%s\n' "$passed" "$failed" "$((passed + failed))"
test "$failed" -eq 0
