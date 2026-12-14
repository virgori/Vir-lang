#!/bin/bash
set -euo pipefail

repo_root=$(cd "$(dirname "$0")/.." && pwd)
spec_root=${LANGUAGE_SPEC_ROOT:-"$repo_root/papers/VIR/specs"}
english="$spec_root/VIR-SPC-0017_language_specification_english.md"
vietnamese="$spec_root/VIR-SPC-0018_language_specification_vietnamese.md"
concurrency="$spec_root/VIR-SPC-0028_extensible_concurrency_executor_and_port_policy_contract.md"

version_of() {
    awk '/^version: / {gsub(/"/, "", $2); print $2; exit}' "$1"
}

matrix_forms() {
    awk -F '|' '
        /^\| Forms \|/ {active=1; next}
        active && /^\|---/ {next}
        active && /^\|/ {gsub(/^[ \t]+|[ \t]+$/, "", $2); print $2; next}
        active {exit}
    ' "$1"
}

search_fixed() {
    if command -v rg >/dev/null 2>&1; then
        rg -Fq "$1" "$2"
    else
        grep -Fq -- "$1" "$2"
    fi
}

search_exact() {
    if command -v rg >/dev/null 2>&1; then
        rg -Fxq "$1" "$2"
    else
        grep -Fxq -- "$1" "$2"
    fi
}

search_regex() {
    if command -v rg >/dev/null 2>&1; then
        rg -n "$1" "$2"
    else
        grep -nE -- "$1" "$2"
    fi
}

english_version=$(version_of "$english")
test -n "$english_version"
test "$english_version" = "$(version_of "$vietnamese")"
test "$(matrix_forms "$english")" = "$(matrix_forms "$vietnamese")"
test "$(matrix_forms "$english" | wc -l | tr -d ' ')" = 9
for document in "$english" "$vietnamese"; do
    search_fixed 'Native Type Guarantee' "$document"
    search_fixed 'Library Utility Principle' "$document"
    search_fixed 'ECMAScript capability parity' "$document"
    search_fixed 'VIR-SPC-0028_extensible_concurrency_executor_and_port_policy_contract.md' "$document"
    if search_regex 'sender continues immediately|send` never blocks|bên gửi tiếp tục ngay|send` không bao giờ chặn|Người dùng chọn bằng `include`|Users select via `include`' "$document"; then
        echo "FAIL: obsolete implicit-provider or bounded-send contract" >&2
        exit 1
    fi
done
search_exact 'status: "ACTIVE"' "$concurrency"
search_fixed 'trySend' "$concurrency"
search_fixed 'VIR-SPC-0017/0018 v3.9.0' "$concurrency"

if [ "${1:-}" != "--check-only" ]; then
    work=$(mktemp -d "${TMPDIR:-/tmp}/vir-boundary-contract.XXXXXX")
    trap 'rm -rf "$work"' EXIT
    cp "$english" "$vietnamese" "$concurrency" "$work/"
    mutated="$work/$(basename "$vietnamese")"
    sed '/^| `port`, `send`, `recv` |/d' "$vietnamese" > "$mutated"
    if LANGUAGE_SPEC_ROOT="$work" bash "$0" --check-only > "$work/output" 2>&1; then
        echo "FAIL: missing translated port boundary was accepted" >&2
        exit 1
    fi
    cp "$vietnamese" "$mutated"
    sed 's/^status: "ACTIVE"/status: "REVIEW"/' "$concurrency" > "$work/$(basename "$concurrency")"
    if LANGUAGE_SPEC_ROOT="$work" bash "$0" --check-only > "$work/output" 2>&1; then
        echo "FAIL: inactive concurrency contract was accepted" >&2
        exit 1
    fi
fi
echo "PASS: bilingual ownership matrix and active concurrency contract agree"
