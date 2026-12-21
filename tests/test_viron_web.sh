#!/usr/bin/env bash
# VIRON-ISS-0004: native CLI, real local HTTP/OAuth, no mocked CLI successes.
set -euo pipefail
cd "$(dirname "$0")/.."
compiler="${VIRC:-./bin/virc}"
command -v node >/dev/null || { echo 'Viron web tests require Node 18+ (test-only)' >&2; exit 1; }
command -v curl >/dev/null || { echo 'Viron web tests require curl' >&2; exit 1; }
command -v openssl >/dev/null || { echo 'Viron web tests require openssl' >&2; exit 1; }
work=$(mktemp -d "${TMPDIR:-/tmp}/viron-web-build.XXXXXX")
trap 'rm -rf "$work"' EXIT
exe_ext=""
case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) exe_ext=".exe" ;; esac
for optimization in ${VIRON_TEST_OPT_LEVELS:--O0 -O3}; do
    case "$optimization" in -O0|-O1|-O2|-O3) ;; *) echo 'Invalid Viron test optimization' >&2; exit 2 ;; esac
    echo "Building native Viron $optimization"
    rm -f "$work/viron$exe_ext" "$work/platform$exe_ext" "$work/process-runner$exe_ext"
    if ! "$compiler" tools/viron/src/main.vri "$optimization" -o "$work/viron$exe_ext" >"$work/build.log" 2>&1; then
        cat "$work/build.log" >&2
        exit 1
    fi
    [ -s "$work/viron$exe_ext" ] && [ -x "$work/viron$exe_ext" ] || { echo 'Compiler produced no fresh Viron executable' >&2; exit 1; }
    if [ "$(uname -s)" = Darwin ]; then codesign -s - -f "$work/viron$exe_ext" >/dev/null 2>&1; fi
    if [ -n "$exe_ext" ]; then
        # VIRON-ISS-0004 web platform layer (tools/viron/src/web/platform.vri) uses POSIX fork/execv/lstat/mkdtemp/getentropy.
        # On Windows hosts, verify clean PE32+ compilation of Viron & contract binaries across opt tiers.
        if ! "$compiler" tests/viron_web/platformContract.vri "$optimization" -o "$work/platform$exe_ext" >"$work/platform-build.log" 2>&1; then
            cat "$work/platform-build.log" >&2
            exit 1
        fi
        [ -s "$work/platform$exe_ext" ] || { echo 'Compiler produced no fresh platform executable' >&2; exit 1; }
        if ! "$compiler" tests/viron_web/processRunnerContract.vri "$optimization" -o "$work/process-runner$exe_ext" >"$work/process-runner-build.log" 2>&1; then
            cat "$work/process-runner-build.log" >&2
            exit 1
        fi
        [ -s "$work/process-runner$exe_ext" ] || { echo 'Compiler produced no fresh process runner executable' >&2; exit 1; }
        echo "Viron Windows PE32+ build contract PASS ($optimization)"
        continue
    fi
    node tests/viron_web/integration.cjs "$work/viron$exe_ext"
    node tests/viron_web/packageArchiveContract.cjs "$work/viron$exe_ext"
    node tests/viron_web/localLifecycleContract.cjs "$work/viron$exe_ext"
    if ! "$compiler" tests/viron_web/platformContract.vri "$optimization" -o "$work/platform$exe_ext" >"$work/platform-build.log" 2>&1; then
        cat "$work/platform-build.log" >&2
        exit 1
    fi
    [ -s "$work/platform$exe_ext" ] && [ -x "$work/platform$exe_ext" ] || { echo 'Compiler produced no fresh platform executable' >&2; exit 1; }
    if [ "$(uname -s)" = Darwin ]; then codesign -s - -f "$work/platform$exe_ext" >/dev/null 2>&1; fi
    rm -f "$work/child-output"
    platform_output=$("$work/platform$exe_ext" "$work")
    [ "$platform_output" = 'Viron POSIX child contract PASS' ] || { echo 'Unexpected platform contract output' >&2; exit 1; }
    echo "$platform_output"
    if ! "$compiler" tests/viron_web/processRunnerContract.vri "$optimization" -o "$work/process-runner$exe_ext" >"$work/process-runner-build.log" 2>&1; then
        cat "$work/process-runner-build.log" >&2
        exit 1
    fi
    [ -s "$work/process-runner$exe_ext" ] && [ -x "$work/process-runner$exe_ext" ] || { echo 'Compiler produced no fresh process runner executable' >&2; exit 1; }
    if [ "$(uname -s)" = Darwin ]; then codesign -s - -f "$work/process-runner$exe_ext" >/dev/null 2>&1; fi
    node tests/viron_web/processRunnerContract.cjs "$work/process-runner$exe_ext"
done
