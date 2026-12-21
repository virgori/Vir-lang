#!/usr/bin/env bash
set -euo pipefail

VIRC="${1:-./bin/virc}"
TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

echo "=== 1. Typed HIR Name-Collision & Generic Structural Substitution (-O0..-O3) ==="
for lvl in -O0 -O1 -O2 -O3; do
    ./bin/vir-test --virc "$VIRC" --manifest tests/typed_hir_contract/manifest.tsv \
        --fixtures tests/typed_hir_contract --opt-level "$lvl"
done

echo "=== 2. Fail-Closed Typed HIR Mutation Gates ([E6101]/[E6102]/[E6103]) ==="
check_mutation() {
    local mode="$1"
    local expected_code="$2"
    local out_bin="$TMPDIR/mut_${mode}"
    local log_file="$TMPDIR/mut_${mode}.log"
    rm -f "$out_bin"
    set +e
    "$VIRC" --mutate-hir="$mode" tests/typed_hir_contract/name_collision_entity_field.vri -o "$out_bin" >"$log_file" 2>&1
    local rc=$?
    set -e
    if [ "$rc" -eq 0 ]; then
        echo "FAIL: --mutate-hir=$mode exited 0 (expected fail-closed non-zero)"
        cat "$log_file"
        exit 1
    fi
    if [ -f "$out_bin" ]; then
        echo "FAIL: --mutate-hir=$mode emitted output artifact $out_bin"
        exit 1
    fi
    if ! grep -q "$expected_code" "$log_file"; then
        echo "FAIL: --mutate-hir=$mode missing expected diagnostic $expected_code"
        cat "$log_file"
        exit 1
    fi
    echo "PASS: --mutate-hir=$mode -> $expected_code (exit=$rc, no artifact)"
}

check_mutation missing_type E6101
check_mutation poison_type E6102
check_mutation stale_provenance E6101
check_mutation missing_op_mode E6103

echo "=== 3. Streaming Typed HIR Stats Verification (--dump-hir-stats) ==="
STATS_LOG="$TMPDIR/stats.log"
"$VIRC" --dump-hir-stats tests/typed_hir_contract/generic_structural_subst.vri -o "$TMPDIR/stats_bin" >"$STATS_LOG" 2>&1
STATS_LINE="$(grep 'HIR_STATS:' "$STATS_LOG" || true)"
if [ -z "$STATS_LINE" ]; then
    echo "FAIL: missing HIR_STATS telemetry output"
    cat "$STATS_LOG"
    exit 1
fi
echo "PASS: $STATS_LINE"

echo "=== 4. Zero Legacy String-Inference / Name-Table Symbols in compiler/src/lower/ ==="
python3 - <<'PY'
import pathlib, re, sys
patterns = {
    "infer": r"\binfer_expr_type_name\b",
    "var_tbl": r"\b(get_var_type|set_var_type|set_var_type_desc|get_var_tdesc|g_var_type_hash|g_program_var_type_hash|set_program_var_type|set_lower_binding_type|get_lower_binding_type)\b",
    "str_pred": r"\b(is_string_type_name|is_float_type_name)\b",
    "quant_str": r"\b(quant_meta_from_type|set_quantized_instr_metadata)\b",
    "gen_lex": r"\bgeneric_substitute_type\b",
    "field_base": r"\bfind_field_index_for_base\b",
    "hir_bypass": r"\bg_use_hir_pipeline\b",
}
bad = 0
for p in sorted(pathlib.Path("compiler/src/lower").rglob("*.vri")):
    txt = p.read_text(encoding="utf-8")
    for k, pat in patterns.items():
        hits = re.findall(pat, txt)
        if hits:
            print(f"FAIL: {p} still references banned symbol category {k}: {hits}")
            bad += len(hits)
if bad != 0:
    sys.exit(1)
print("PASS: 0 legacy string-inference / name-table / bypass symbols in compiler/src/lower/")
PY

echo "=== ALL TYPED HIR CONTRACT CHECKS PASSED ==="
