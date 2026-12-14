#!/bin/bash
# ==============================================================================
# tests/test_stdlib_modules.sh — Registry-Derived Standard Library Verification
# ==============================================================================
# Uses native verifier bin/vir-stdlib-check (tools/vir-stdlib-check/) to:
#   1. Join-validate stdlib/stdlib.vri, stdlib/conformance/{modules,aliases,unmapped}.tsv,
#      and stdlib/registry/*.md (including security-tier promotion gates).
#   2. Verify the compiler baseline separately before running per-module checks.
#   3. Exercise every compile-eligible active module derived from the registry
#      with explicit PASS / FAIL / BLOCKED / NOT_EXERCISED accounting.
#   4. Verify the executable imported Result consumer end-to-end.
# ==============================================================================

set -euo pipefail
cd "$(dirname "$0")/.."

VIRC="${VIRC:-./bin/virc}"
CHECKER="./bin/vir-stdlib-check"

if [ ! -x "$VIRC" ]; then
    echo "Error: Compiler executable not found at $VIRC" >&2
    exit 1
fi

need_build=0
if [ ! -x "$CHECKER" ]; then
    need_build=1
else
    for src in "$VIRC" tools/vir-stdlib-check/module.list tools/vir-stdlib-check/src/*.vri; do
        if [ -f "$src" ] && [ "$src" -nt "$CHECKER" ]; then
            need_build=1
            break
        fi
    done
fi

if [ "$need_build" -eq 1 ]; then
    mkdir -p bin
    tmp_bin="bin/.vir-stdlib-check.tmp.$$"
    rm -f "$tmp_bin"
    "$VIRC" -q tools/vir-stdlib-check/src/main.vri -o "$tmp_bin"
    if [ "$(uname -s)" = "Darwin" ]; then
        codesign -s - -f "$tmp_bin" >/dev/null 2>&1 || true
    fi
    chmod +x "$tmp_bin"
    mv -f "$tmp_bin" "$CHECKER"
fi

"$CHECKER" --validate-inventory --smoke --virc "$VIRC"

echo ""
echo "=== Verifying Executable Imported Result Consumer ==="
tmp_res="/tmp/test_result_exec_$$"
trap 'rm -f "$tmp_res"' EXIT
set +e
exec_out=$("$VIRC" tests/strict_v2/result_import_lowering_platform_enum_repro.vri -o "$tmp_res" 2>&1)
exec_rc=$?
set -e
if [ "$exec_rc" -ne 0 ]; then
    echo "FAIL [Executable Result]: tests/strict_v2/result_import_lowering_platform_enum_repro.vri" >&2
    echo "$exec_out" | head -n 25 >&2
    exit 1
fi
if [ "$(uname -s)" = "Darwin" ]; then
    codesign -s - -f "$tmp_res" >/dev/null 2>&1 || true
fi
if ! "$tmp_res"; then
    echo "FAIL [Execution error]: $tmp_res exited non-zero" >&2
    exit 1
fi
echo "PASS: Executable imported Result consumer"
exit 0
