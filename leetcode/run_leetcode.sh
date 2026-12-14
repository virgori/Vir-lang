#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LEETCODE_DIR="$ROOT_DIR/leetcode"
VIRC="${VIRC:-$ROOT_DIR/bin/virc}"

if [[ ! -x "$VIRC" ]]; then
    echo "ERROR: virc compiler not found or not executable at $VIRC" >&2
    exit 1
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

PASS=0
FAIL=0
TOTAL=0

while IFS= read -r vri_file; do
    TOTAL=$((TOTAL + 1))
    rel="${vri_file#$ROOT_DIR/}"
    base="$(basename "$vri_file" .vri)"
    exp_file="${vri_file%.vri}.expect"
    bin_file="$TMP_DIR/$base"
    out_file="$TMP_DIR/$base.out"
    err_file="$TMP_DIR/$base.err"

    if [[ ! -f "$exp_file" ]]; then
        echo "FAIL [NO EXPECT]: $rel"
        FAIL=$((FAIL + 1))
        continue
    fi

    if ! "$VIRC" "$vri_file" -o "$bin_file" >"$err_file" 2>&1; then
        echo "FAIL [COMPILE]: $rel"
        grep -E '\[E[0-9]+\]|error' "$err_file" || cat "$err_file"
        FAIL=$((FAIL + 1))
        continue
    fi

    if ! "$bin_file" >"$out_file" 2>&1; then
        echo "FAIL [RUNTIME]: $rel"
        cat "$out_file"
        FAIL=$((FAIL + 1))
        continue
    fi

    if diff -u "$exp_file" "$out_file" >"$TMP_DIR/$base.diff"; then
        echo "PASS: $rel"
        PASS=$((PASS + 1))
    else
        echo "FAIL [DIFF]: $rel"
        cat "$TMP_DIR/$base.diff"
        FAIL=$((FAIL + 1))
    fi
done < <(find "$LEETCODE_DIR" -mindepth 2 -maxdepth 2 -name '*.vri' | sort)

echo "----------------------------------------"
echo "Vir LeetCode Suite: $PASS/$TOTAL PASS ($FAIL failed)"

if [[ "$FAIL" -ne 0 || "$TOTAL" -ne 50 ]]; then
    exit 1
fi
