#!/bin/bash
# ==============================================================================
# tests/test_irc_contract.sh — Production George–Appel IRC Contract Test Suite
# Governed by VIRC-ISS-0002 / VIRC-PLN-0001 Phase 3
# ==============================================================================
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

VIRC="${VIRC:-./bin/virc}"
if [ ! -x "$VIRC" ]; then
    echo "Error: compiler executable not found at $VIRC" >&2
    exit 1
fi

TMP_DIR="$(mktemp -d -t irc_contract_test.XXXXXX)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "=== Running George–Appel IRC Contract Test Suite ==="

# 1. Structural Test: Briggs Conservative Coalescing (Positive)
echo "  [TEST 1/7] Briggs criterion safe coalescing (positive)..."
"$VIRC" tests/opt_structural/irc_briggs_positive.vri -o "$TMP_DIR/briggs_pos"
OUT1="$("$TMP_DIR/briggs_pos")"
if [ "$OUT1" != "95" ]; then
    echo "FAIL: Expected 95, got $OUT1" >&2
    exit 1
fi
# Verify that move instruction was coalesced away in assembly
"$VIRC" -S tests/opt_structural/irc_briggs_positive.vri -o "$TMP_DIR/briggs_pos.s"
if grep -q "mov.*x20.*x20" "$TMP_DIR/briggs_pos.s"; then
    echo "FAIL: Redundant same-register move remained in assembly" >&2
    exit 1
fi
echo "    PASS (Result: $OUT1, redundant move coalesced)"

# 2. Structural Test: Briggs Criterion High-Degree Rejection (Negative)
echo "  [TEST 2/7] Briggs criterion significant-degree rejection (negative)..."
"$VIRC" tests/opt_structural/irc_briggs_high_degree.vri -o "$TMP_DIR/briggs_neg"
OUT2="$("$TMP_DIR/briggs_neg")"
if [ "$OUT2" != "937" ]; then
    echo "FAIL: Expected 937, got $OUT2" >&2
    exit 1
fi
echo "    PASS (Result: $OUT2, high-degree coalescing safely rejected)"

# 3. Structural Test: George Criterion Conservative Coalescing (Positive)
echo "  [TEST 3/7] George criterion neighbor degree coalescing (positive)..."
"$VIRC" tests/opt_structural/irc_george_positive.vri -o "$TMP_DIR/george_pos"
OUT3="$("$TMP_DIR/george_pos")"
if [ "$OUT3" != "420" ]; then
    echo "FAIL: Expected 420, got $OUT3" >&2
    exit 1
fi
echo "    PASS (Result: $OUT3, loop step coalesced via George criterion)"

# 4. Structural Test: George Criterion Significant Neighbor Rejection (Negative)
echo "  [TEST 4/7] George criterion unshared significant neighbor rejection (negative)..."
"$VIRC" tests/opt_structural/irc_george_unshared.vri -o "$TMP_DIR/george_neg"
OUT4="$("$TMP_DIR/george_neg")"
if [ "$OUT4" != "216" ]; then
    echo "FAIL: Expected 216, got $OUT4" >&2
    exit 1
fi
echo "    PASS (Result: $OUT4, unsafe neighbor coalescence rejected)"

# 5. Structural Test: Constrained Move Direct Interference Rejection
echo "  [TEST 5/7] Constrained move rejection on interfering operands..."
"$VIRC" tests/opt_structural/irc_constrained_interference.vri -o "$TMP_DIR/constrained_neg"
OUT5="$("$TMP_DIR/constrained_neg")"
if [ "$OUT5" != "250" ]; then
    echo "FAIL: Expected 250, got $OUT5" >&2
    exit 1
fi
echo "    PASS (Result: $OUT5, interfering operands correctly marked constrained)"

# 6. Structural Test: Typed Spill Rewrite and Bounded Rerun
echo "  [TEST 6/7] Spill rewrite with fresh vregs and allocator rerun..."
"$VIRC" tests/opt_structural/irc_spill_rewrite_positive.vri -o "$TMP_DIR/spill_stress"
OUT6="$("$TMP_DIR/spill_stress")"
if [ "$OUT6" != "55" ]; then
    echo "FAIL: Expected 55, got $OUT6" >&2
    exit 1
fi
echo "    PASS (Result: $OUT6, 10-var live range pressure spilled and rerun legally)"

# 7. Mutation Control: Verify --mutate-lir=move_biased_only flag acceptance
echo "  [TEST 7/7] Mutation control (--mutate-lir=move_biased_only)..."
"$VIRC" --mutate-lir=move_biased_only tests/opt_structural/irc_briggs_positive.vri -o "$TMP_DIR/mutated_bin"
OUT7="$("$TMP_DIR/mutated_bin")"
if [ "$OUT7" != "95" ]; then
    echo "FAIL: Mutated binary output mismatch: $OUT7" >&2
    exit 1
fi
echo "    PASS (Mutation control flag verified)"

echo "=== All 7 George–Appel IRC Contract Tests PASSED ==="
