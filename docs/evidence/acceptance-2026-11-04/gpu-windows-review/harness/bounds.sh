#!/bin/bash
# ==============================================================================
# Negative Test Suite for PE/COFF Layout Bounds and Slot Verification
# Governed by VIRC-ISS-0076 / VIRC-PLN-0058 Acceptance Criteria
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT='/Users/gengyang/Vir-3.0'
AUDIT_OUTPUT_DIR='/private/tmp/vir-backend-review/gates'
BIN_VIRC="${BIN_VIRC:-${AUDIT_OUTPUT_DIR}/virc}"

echo "=== Negative Layout Bounds Contract Verification ==="

# ------------------------------------------------------------------------------
# Test 1: Layout Slot Overflow Detection
# ------------------------------------------------------------------------------
echo "--- Test 1: Verifying layout slot overflow fail-closed abort ---"
OVERFLOW_SRC="${REPO_ROOT}/tests/windows_conformance/fixtures/pe_bounds_overflow_test.vri"
OVERFLOW_BIN="${AUDIT_OUTPUT_DIR}/pe_bounds_overflow_test"

"${BIN_VIRC}" "${OVERFLOW_SRC}" -o "${OVERFLOW_BIN}" > /dev/null

set +e
OVERFLOW_OUT=$("${OVERFLOW_BIN}" 2>&1)
OVERFLOW_CODE=$?
set -euo pipefail

if [ "${OVERFLOW_CODE}" -ne 1 ]; then
    echo "FAIL: Expected exit code 1 on slot overflow, got ${OVERFLOW_CODE}" >&2
    exit 1
fi

if ! echo "${OVERFLOW_OUT}" | grep -q "Layout overflow / slot bounds violated"; then
    echo "FAIL: Missing expected fatal layout overflow diagnostic" >&2
    echo "Actual output: ${OVERFLOW_OUT}" >&2
    exit 1
fi
echo "PASS: Layout slot overflow detected and aborted fail-closed (exit code 1)"

# ------------------------------------------------------------------------------
# Test 2: Layout Slot Start Mismatch Detection
# ------------------------------------------------------------------------------
echo "--- Test 2: Verifying layout slot start mismatch fail-closed abort ---"
MISMATCH_SRC="${REPO_ROOT}/tests/windows_conformance/fixtures/pe_bounds_mismatch_test.vri"
MISMATCH_BIN="${AUDIT_OUTPUT_DIR}/pe_bounds_mismatch_test"

"${BIN_VIRC}" "${MISMATCH_SRC}" -o "${MISMATCH_BIN}" > /dev/null

set +e
MISMATCH_OUT=$("${MISMATCH_BIN}" 2>&1)
MISMATCH_CODE=$?
set -euo pipefail

if [ "${MISMATCH_CODE}" -ne 1 ]; then
    echo "FAIL: Expected exit code 1 on slot start mismatch, got ${MISMATCH_CODE}" >&2
    exit 1
fi

if ! echo "${MISMATCH_OUT}" | grep -q "Slot start mismatch for"; then
    echo "FAIL: Missing expected fatal slot start mismatch diagnostic" >&2
    echo "Actual output: ${MISMATCH_OUT}" >&2
    exit 1
fi
echo "PASS: Layout slot start mismatch detected and aborted fail-closed (exit code 1)"

echo "=== ALL NEGATIVE BOUNDS TESTS PASSED ==="
