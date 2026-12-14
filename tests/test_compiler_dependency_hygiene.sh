#!/bin/bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT_DIR"
PASS_CHECK=${PASS_CHECK:-./bin/vir-pass-check}
work=$(mktemp -d "$ROOT_DIR/compiler/src/.dependency-hygiene.XXXXXX")
cleanup() {
    if [ "$?" -ne 0 ]; then
        echo "Evidence retained at $work"
        return
    fi
    rm -f "$work/probe.vri" "$work/check.log"
    rmdir "$work"
}
trap cleanup EXIT

# These are generated scanner inputs, not modules compiled into the project.
expect_rejected() {
    if "$PASS_CHECK" > "$work/check.log" 2>&1; then
        echo "FAIL: dependency hygiene accepted $1"
        exit 1
    fi
    grep -Fq "${work#"$ROOT_DIR/"}/probe.vri" "$work/check.log"
    grep -Fq 'Redundant dependency' "$work/check.log"
}

printf 'include context\nimport CompilerContext from compiler.context\n' > "$work/probe.vri"
expect_rejected 'compiler namespace alias'
printf 'include opt_trace\nimport optTraceAppendJson from virc.backend.opt_trace\n' > "$work/probe.vri"
expect_rejected 'directory namespace alias'
printf 'include diagnostic_context\nimport CompilerContext from context\n' > "$work/probe.vri"
expect_rejected 'two registry keys for one file'
{
    for ((index=0; index<140; index++)); do
        printf 'include scanner_padding_%s\n' "$index"
    done
    printf 'include context\nimport CompilerContext from compiler.context\n'
} > "$work/probe.vri"
expect_rejected 'dependency beyond old 128-entry capacity'

printf '##\ninclude context\nimport CompilerContext from compiler.context\n##\ninclude context\n' > "$work/probe.vri"
"$PASS_CHECK" > "$work/check.log" 2>&1
echo 'PASS: dependency aliases, growth beyond 128, and comment control'
