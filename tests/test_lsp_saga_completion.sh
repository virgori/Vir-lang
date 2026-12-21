#!/bin/bash
set -euo pipefail
repo_root=$(cd "$(dirname "$0")/.." && pwd)
cd "$repo_root"
compiler=${BOOTSTRAP_VIRC:-${VIRC:-./bin/virc}}
exe_ext=""
case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) exe_ext=".exe" ;; esac
server=${LSP_BIN:-./bin/vir-lsp$exe_ext}
work=$(mktemp -d "$repo_root/scratch/lsp-saga.XXXXXX")
trap 'rm -rf "$work"' EXIT
work_native="$work"
root_native="$repo_root"
if [ -n "$exe_ext" ] && command -v cygpath >/dev/null 2>&1; then
    work_native=$(cygpath -m "$work")
    root_native=$(cygpath -m "$repo_root")
fi

if [ -z "${LSP_BIN:-}" ]; then
    if [ ! -x "$server" ] || [ tools/vir-lsp/src/main.vri -nt "$server" ] || [ compiler/generated/virc.vri -nt "$server" ]; then
        # This maintained packaging workflow has no native build equivalent.
        python3 tools/build_vir_lsp.py --compiler "$compiler" --output "$work_native/server$exe_ext"
        server="$work_native/server$exe_ext"
    fi
fi
version=$(awk -F '"' '/"public_version"/ {print $4; exit}' tools/vir-lsp/version.json)
test -n "$version"
if command -v rg >/dev/null 2>&1; then
    "$server" --version | rg -F "$version"
else
    "$server" --version | grep -F "$version"
fi
"$compiler" tools/vir-lsp-test/src/main.vri -O1 -o "$work_native/client$exe_ext" > "$work/build.log" 2>&1 || {
    cat "$work/build.log"
    exit 1
}
"$work/client$exe_ext" --lsp "$server" --root "$root_native" --sysroot "$root_native" --suite handshake --expected-version "$version"
"$work/client$exe_ext" --lsp "$server" --root "$root_native" --sysroot "$root_native" --suite completion_contract
