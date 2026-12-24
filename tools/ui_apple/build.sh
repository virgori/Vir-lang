#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
SRC="$ROOT_DIR/tools/ui_apple/vir_ui_apple.m"
OUT="$ROOT_DIR/bin/libvir_ui_apple.dylib"

mkdir -p "$ROOT_DIR/bin"

clang -O2 -Wall -Wextra -Werror -fPIC -shared \
    "$SRC" \
    -framework Cocoa \
    -framework QuartzCore \
    -o "$OUT"

echo "Built $OUT"
