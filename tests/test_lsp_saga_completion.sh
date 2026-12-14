#!/bin/bash
set -euo pipefail
repo_root=$(cd "$(dirname "$0")/.." && pwd)
cd "$repo_root"
compiler=${BOOTSTRAP_VIRC:-${VIRC:-./bin/virc}}
server=${LSP_BIN:-./bin/vir-lsp}
work=$(mktemp -d "$repo_root/scratch/lsp-saga.XXXXXX")
trap 'rm -rf "$work"' EXIT

if [ -z "${LSP_BIN:-}" ]; then
    if [ ! -x "$server" ] || [ tools/vir-lsp/src/main.vri -nt "$server" ] || [ compiler/generated/virc.vri -nt "$server" ]; then
        # This maintained packaging workflow has no native build equivalent.
        python3 tools/build_vir_lsp.py --compiler "$compiler" --output "$work/server"
        server="$work/server"
    fi
fi
version=$(awk -F '"' '/"public_version"/ {print $4; exit}' tools/vir-lsp/version.json)
test -n "$version"
if command -v rg >/dev/null 2>&1; then
    "$server" --version | rg -F "$version"
else
    "$server" --version | grep -F "$version"
fi
"$compiler" tools/vir-lsp-test/src/main.vri -O1 -o "$work/client" > "$work/build.log" 2>&1 || {
    cat "$work/build.log"
    exit 1
}
"$work/client" --lsp "$server" --root "$repo_root" --sysroot "$repo_root" --suite handshake --expected-version "$version"
"$work/client" --lsp "$server" --root "$repo_root" --sysroot "$repo_root" --suite completion_contract
