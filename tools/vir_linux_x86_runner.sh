#!/bin/bash
set -euo pipefail

TARGET_BIN="$1"
shift || true

STAGE_DIR=$(mktemp -d "/tmp/vir_linux_stage.XXXXXX")
cleanup() {
    rm -rf "$STAGE_DIR"
}
trap cleanup EXIT

cp "$TARGET_BIN" "$STAGE_DIR/entrypoint"
chmod +x "$STAGE_DIR/entrypoint"

if [ -n "${LD_LIBRARY_PATH:-}" ]; then
    IFS=':' read -ra DIRS <<< "$LD_LIBRARY_PATH"
    for d in "${DIRS[@]}"; do
        if [ -d "$d" ]; then
            for f in "$d"/*.so*; do
                if [ -f "$f" ]; then
                    cp "$f" "$STAGE_DIR/"
                fi
            done
        fi
    done
fi

if [ "$#" -gt 0 ]; then
    printf "%s\n" "$@" > "$STAGE_DIR/args.txt"
fi

tar -C "$STAGE_DIR" -cf - . | ssh -o LogLevel=ERROR vir-windows "wsl /usr/local/bin/vir-linux-runner"
