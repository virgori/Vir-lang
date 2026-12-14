#!/usr/bin/env bash
# ==============================================================================
# tests/stdlib_contract/test_conformance_negative.sh
# ==============================================================================
# Deterministic negative & capacity tests for bin/vir-stdlib-check
# (STLB-ISS-0035 AC5, AC8; STLB-ISS-0036 AC2; STLB-PLN-0005 Decision 5):
#   1. Invalid maturity value ('closed') in modules.tsv -> INVALID_MATURITY
#   2. Invalid frontmatter status ('closed') in registry doc -> INVALID_REGISTRY_STATUS
#   3. Unclassified active Module ID in stdlib.vri -> UNCLASSIFIED_MODULE
#   4. Missing contract doc for public stable module -> MISSING_CONTRACT_DOC
#   5. Stale required_tests path -> STALE_TEST_MAPPING
#   6. Security promotion violation in modules.tsv (sensitive/unsafe -> stable)
#   7. Security promotion violation in registry doc (status: stable over sensitive)
#   8. Broken compiler baseline separated from per-module failures (exit code 2)
#   9. Beyond-512 growable inventory capacity (>600 active Module IDs) -> PASS
# ==============================================================================
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT_DIR"

CHECKER="${VIR_STDLIB_CHECK:-./bin/vir-stdlib-check}"
if [ ! -x "$CHECKER" ]; then
    echo "FAIL: native verifier not found at $CHECKER" >&2
    exit 1
fi

WORK=$(mktemp -d "${TMPDIR:-/tmp}/vir-stdlib-neg.XXXXXX")
cleanup() {
    rm -rf "$WORK"
}
trap cleanup EXIT

cp stdlib/stdlib.vri "$WORK/stdlib.vri"
cp stdlib/conformance/modules.tsv "$WORK/modules.tsv"
cp stdlib/conformance/aliases.tsv "$WORK/aliases.tsv"
cp -R stdlib/registry "$WORK/registry"

expect_fail() {
    local label="$1"
    local expected_code="$2"
    shift 2
    set +e
    local out
    out=$("$CHECKER" "$@" 2>&1)
    local rc=$?
    set -e
    if [ "$rc" -eq 0 ]; then
        echo "FAIL [$label]: expected non-zero exit, got 0" >&2
        echo "$out" >&2
        exit 1
    fi
    if ! echo "$out" | grep -Fq "$expected_code"; then
        echo "FAIL [$label]: expected diagnostic '$expected_code'" >&2
        echo "$out" >&2
        exit 1
    fi
    echo "PASS [$label]: rejected with $expected_code (rc=$rc)"
}

# 1. Invalid maturity value ('closed') in modules.tsv
sed 's|^rand	rand/rand\.vri	public	rand	stable|rand	rand/rand.vri	public	rand	closed|' "$WORK/modules.tsv" > "$WORK/mod_invalid_mat.tsv"
expect_fail "NEG-CONF-001 invalid maturity 'closed'" "INVALID_MATURITY" \
    --validate-inventory \
    --stdlib-vri "$WORK/stdlib.vri" \
    --modules-tsv "$WORK/mod_invalid_mat.tsv" \
    --aliases-tsv "$WORK/aliases.tsv" \
    --unmapped-tsv skip \
    --registry-dir "$WORK/registry"

# 2. Invalid registry frontmatter status ('closed')
mkdir -p "$WORK/reg_closed"
cp "$WORK/registry"/*.md "$WORK/reg_closed/"
sed 's/^status: stable$/status: closed/' "$WORK/reg_closed/rand.md" > "$WORK/reg_closed/rand.md.tmp"
mv "$WORK/reg_closed/rand.md.tmp" "$WORK/reg_closed/rand.md"
expect_fail "NEG-CONF-002 invalid registry status 'closed'" "INVALID_REGISTRY_STATUS" \
    --validate-inventory \
    --stdlib-vri "$WORK/stdlib.vri" \
    --modules-tsv "$WORK/modules.tsv" \
    --aliases-tsv "$WORK/aliases.tsv" \
    --unmapped-tsv skip \
    --registry-dir "$WORK/reg_closed"

# 3. Unclassified active Module ID in stdlib.vri
cp "$WORK/stdlib.vri" "$WORK/stdlib_unclassified.vri"
echo "unclassified.probe = rand/rand.vri" >> "$WORK/stdlib_unclassified.vri"
expect_fail "NEG-CONF-003 unclassified module" "UNCLASSIFIED_MODULE" \
    --validate-inventory \
    --stdlib-vri "$WORK/stdlib_unclassified.vri" \
    --modules-tsv "$WORK/modules.tsv" \
    --aliases-tsv "$WORK/aliases.tsv" \
    --unmapped-tsv skip \
    --registry-dir "$WORK/registry"

# 4. Missing contract document for public stable module
sed 's|^rand	rand/rand\.vri	public	rand	stable|rand	rand/rand.vri	public	nonexistent_facade	stable|' "$WORK/modules.tsv" > "$WORK/mod_missing_doc.tsv"
expect_fail "NEG-CONF-004 missing contract doc" "MISSING_CONTRACT_DOC" \
    --validate-inventory \
    --stdlib-vri "$WORK/stdlib.vri" \
    --modules-tsv "$WORK/mod_missing_doc.tsv" \
    --aliases-tsv "$WORK/aliases.tsv" \
    --unmapped-tsv skip \
    --registry-dir "$WORK/registry"

# 5. Stale test mapping in required_tests
sed 's|tests/strict_v2/rand_canonical_consumer_e2e.vri|tests/strict_v2/does_not_exist_stale_test.vri|' "$WORK/modules.tsv" > "$WORK/mod_stale_test.tsv"
expect_fail "NEG-CONF-005 stale test mapping" "STALE_TEST_MAPPING" \
    --validate-inventory \
    --stdlib-vri "$WORK/stdlib.vri" \
    --modules-tsv "$WORK/mod_stale_test.tsv" \
    --aliases-tsv "$WORK/aliases.tsv" \
    --unmapped-tsv skip \
    --registry-dir "$WORK/registry"

# 6. Security promotion violation in modules.tsv (sensitive -> stable)
sed 's/^crypto\.aes	crypto\/aes\.vri	public	crypto	experimental/crypto.aes	crypto\/aes.vri	public	crypto	stable/' "$WORK/modules.tsv" > "$WORK/mod_sec_viol.tsv"
expect_fail "NEG-CONF-006 sensitive module promoted to stable" "SECURITY_PROMOTION_VIOLATION" \
    --validate-inventory \
    --stdlib-vri "$WORK/stdlib.vri" \
    --modules-tsv "$WORK/mod_sec_viol.tsv" \
    --aliases-tsv "$WORK/aliases.tsv" \
    --unmapped-tsv skip \
    --registry-dir "$WORK/registry"

# 7. Security promotion violation in registry doc (tls.md -> status: stable)
mkdir -p "$WORK/reg_sec_viol"
cp "$WORK/registry"/*.md "$WORK/reg_sec_viol/"
sed 's/^status: draft$/status: stable/' "$WORK/reg_sec_viol/tls.md" > "$WORK/reg_sec_viol/tls.md.tmp"
mv "$WORK/reg_sec_viol/tls.md.tmp" "$WORK/reg_sec_viol/tls.md"
expect_fail "NEG-CONF-007 registry doc stable over sensitive module" "SECURITY_PROMOTION_VIOLATION" \
    --validate-inventory \
    --stdlib-vri "$WORK/stdlib.vri" \
    --modules-tsv "$WORK/modules.tsv" \
    --aliases-tsv "$WORK/aliases.tsv" \
    --unmapped-tsv skip \
    --registry-dir "$WORK/reg_sec_viol"

# 8. Broken compiler baseline MUST fail with exit code 2 before attributing per-module failures
cat > "$WORK/broken_virc.sh" << 'EOF'
#!/bin/sh
exit 1
EOF
chmod +x "$WORK/broken_virc.sh"
set +e
base_out=$("$CHECKER" --validate-inventory --smoke --virc "$WORK/broken_virc.sh" 2>&1)
base_rc=$?
set -e
if [ "$base_rc" -ne 2 ]; then
    echo "FAIL [NEG-CONF-008 broken compiler baseline]: expected exit 2, got $base_rc" >&2
    echo "$base_out" >&2
    exit 1
fi
if ! echo "$base_out" | grep -Fq "BASELINE-FAIL"; then
    echo "FAIL [NEG-CONF-008 broken compiler baseline]: missing BASELINE-FAIL marker" >&2
    echo "$base_out" >&2
    exit 1
fi
echo "PASS [NEG-CONF-008 broken compiler baseline]: isolated with exit 2 and BASELINE-FAIL"

# 9. Beyond-512 growable inventory capacity stress (>620 active Module IDs)
mkdir -p "$WORK/big_root" "$WORK/big_reg"
printf 'root = vir\n' > "$WORK/big_stdlib.vri"
printf '# module_id\tsource_path\trole\tfacade\tmaturity\tcompatibility\tsecurity_tier\trequired_tests\ttracking_issue\n' > "$WORK/big_modules.tsv"
printf '# source_path\tcanonical_module_id\talias_module_id\trationale\n' > "$WORK/big_aliases.tsv"
for idx in $(seq 1 620); do
    printf 'func _p(): out end.\n' > "$WORK/big_root/m_${idx}.vri"
    printf 'synth.m%d = m_%d.vri\n' "$idx" "$idx" >> "$WORK/big_stdlib.vri"
    printf 'synth.m%d\tm_%d.vri\tinternal\tnone\tdraft\tinternal_only\tnone\tnone\tnone\n' "$idx" "$idx" >> "$WORK/big_modules.tsv"
done
cap_out=$("$CHECKER" --validate-inventory \
    --stdlib-vri "$WORK/big_stdlib.vri" \
    --modules-tsv "$WORK/big_modules.tsv" \
    --aliases-tsv "$WORK/big_aliases.tsv" \
    --unmapped-tsv skip \
    --registry-dir "$WORK/big_reg" \
    --stdlib-root "$WORK/big_root" 2>&1)
if ! echo "$cap_out" | grep -Fq "stdlib.vri=620 modules.tsv=620"; then
    echo "FAIL [NEG-CONF-009 growable capacity >600]: unexpected output" >&2
    echo "$cap_out" >&2
    exit 1
fi
echo "PASS [NEG-CONF-009 growable capacity >600]: validated 620 active Module IDs cleanly"

echo "PASS: all 9 stdlib conformance negative and capacity gates passed"
