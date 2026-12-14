#!/usr/bin/env bash
# VIRC-ISS-0122 / VIRC-PLN-0104: Static audit gate prohibiting raw-offset
# native_read_i64(...) and native_write_i64(...) calls across compiler-core
# modules outside the documented low-level boundary (compiler/src/bootstrap/
# and compiler/src/rt/). Pure POSIX bash + awk (zero Python).

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SCAN_DIR="$ROOT_DIR/compiler/src"
# Test-only injection point for the scanner's own positive/negative controls.
if [ "$#" -ne 0 ]; then
    if [ "$#" -ne 2 ] || [ "$1" != "--scan-dir" ]; then
        echo "Usage: $0 [--scan-dir fixture-directory]" >&2
        exit 2
    fi
    SCAN_DIR="$2"
fi

if [ ! -d "$SCAN_DIR" ]; then
    echo "[FAIL] Missing compiler source directory: $SCAN_DIR"
    exit 1
fi

violations=0
checked_files=0

while IFS= read -r file; do
    rel="${file#"$ROOT_DIR"/}"
    case "$rel" in
        compiler/src/bootstrap/*|compiler/src/rt/*)
            continue
            ;;
    esac
    checked_files=$((checked_files + 1))

    hits="$(awk '
    BEGIN {
        in_block_hash = 0
        in_block_star = 0
    }
    {
        line = $0
        out = ""
        n = length(line)
        i = 1
        in_str = 0
        while (i <= n) {
            c = substr(line, i, 1)
            c2 = (i + 1 <= n) ? substr(line, i, 2) : ""
            c3 = (i + 2 <= n) ? substr(line, i, 3) : ""

            if (in_block_star) {
                if (c3 == "#*#") {
                    in_block_star = 0
                    i += 3
                } else {
                    i += 1
                }
                continue
            }
            if (in_block_hash) {
                if (c2 == "##") {
                    in_block_hash = 0
                    i += 2
                } else {
                    i += 1
                }
                continue
            }
            if (in_str) {
                if (c == "\\" && i + 1 <= n) {
                    i += 2
                    continue
                }
                if (c == "\"") {
                    in_str = 0
                }
                i += 1
                continue
            }
            if (c == "\"") {
                in_str = 1
                out = out " "
                i += 1
                continue
            }
            if (c3 == "#*#") {
                in_block_star = 1
                i += 3
                continue
            }
            if (c2 == "##") {
                in_block_hash = 1
                i += 2
                continue
            }
            if (c == "#") {
                break
            }
            out = out c
            i += 1
        }
        if (out ~ /(^|[^A-Za-z0-9_])native_(read|write)_i64[[:space:]]*\(/) {
            printf "%s:%d: %s\n", FILENAME, FNR, $0
        }
    }
    ' "$file")"

    if [ -n "$hits" ]; then
        printf '%s\n' "$hits"
        violations=$((violations + 1))
    fi
done < <(find "$SCAN_DIR" -type f -name '*.vri' | sort)

if [ "$checked_files" -eq 0 ]; then
    echo "[FAIL] No compiler source files scanned under $SCAN_DIR"
    exit 1
fi

if [ "$violations" -gt 0 ]; then
    echo "[FAIL] Raw native_read_i64/native_write_i64 calls found outside allowlisted boundary (compiler/src/bootstrap/, compiler/src/rt/)"
    exit 1
fi

echo "[PASS] test_no_raw_struct_offsets: 0 unallowlisted native_read_i64/native_write_i64 calls across $checked_files compiler source files"
