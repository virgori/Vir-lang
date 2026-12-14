#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
SRC="$ROOT_DIR/tools/media_apple/vir_media_apple.c"
OUT="$ROOT_DIR/bin/libvir_media_apple.dylib"

mkdir -p "$ROOT_DIR/bin"

clang -O2 -Wall -Wextra -Werror -fPIC -shared \
    "$SRC" \
    -framework CoreFoundation \
    -framework CoreMedia \
    -framework CoreVideo \
    -framework VideoToolbox \
    -framework AudioToolbox \
    -o "$OUT"

echo "Built $OUT"
