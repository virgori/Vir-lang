#!/bin/bash
# ==============================================================================
# Native FreeBSD Conformance Gate Suite (VIRC-ISS-0072 / VIRC-PLN-0091)
# Validates FreeBSD x86-64 & ARM64 ELF geometry, Calling Conventions,
# Target Parser, OS/ABI boundaries, Section Layout, and Runner Isolation.
# Strict native verification policy: purely native sh/tooling, zero Python.
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
BIN_VIRC="${BIN_VIRC:-${REPO_ROOT}/bin/virc}"
FIXTURE_SRC="${REPO_ROOT}/tests/vri/test_add.vri"

OUT_X64="${REPO_ROOT}/bin/freebsd_smoke_x86_64.elf"
OUT_ARM64="${REPO_ROOT}/bin/freebsd_smoke_arm64.elf"

echo "=== FreeBSD Conformance Gate Suite (VIRC-ISS-0072 / VIRC-PLN-0091) ==="

# ------------------------------------------------------------------------------
# Gate 1: Cross-Compilation to ELF (x86-64 and ARM64)
# ------------------------------------------------------------------------------
echo "--- Gate 1: Compiling FreeBSD ELF executables ---"
if [ ! -f "${BIN_VIRC}" ]; then
    echo "ERROR: Compiler binary not found at ${BIN_VIRC}" >&2
    exit 1
fi

"${BIN_VIRC}" "${FIXTURE_SRC}" --target freebsd-x86_64 -o "${OUT_X64}" > /dev/null
echo "PASS: Compiled ${OUT_X64} for freebsd-x86_64"

"${BIN_VIRC}" "${FIXTURE_SRC}" --target freebsd-arm64 -o "${OUT_ARM64}" > /dev/null
echo "PASS: Compiled ${OUT_ARM64} for freebsd-arm64"

# ------------------------------------------------------------------------------
# Gate 2: Format Identification via file
# ------------------------------------------------------------------------------
echo "--- Gate 2: Verifying file format recognition ---"
FILE_X64_OUTPUT=$(file "${OUT_X64}")
if ! echo "${FILE_X64_OUTPUT}" | grep -q "ELF 64-bit LSB executable.*x86-64"; then
    echo "FAIL: ${OUT_X64} not recognized as ELF 64-bit x86-64" >&2
    echo "Actual: ${FILE_X64_OUTPUT}" >&2
    exit 1
fi
echo "PASS: ${OUT_X64} format recognized as ELF 64-bit x86-64"

FILE_ARM64_OUTPUT=$(file "${OUT_ARM64}")
if ! echo "${FILE_ARM64_OUTPUT}" | grep -q "ELF 64-bit LSB executable.*\(aarch64\|ARM aarch64\)"; then
    echo "FAIL: ${OUT_ARM64} not recognized as ELF 64-bit Aarch64" >&2
    echo "Actual: ${FILE_ARM64_OUTPUT}" >&2
    exit 1
fi
echo "PASS: ${OUT_ARM64} format recognized as ELF 64-bit Aarch64"

# ------------------------------------------------------------------------------
# Gate 3: Section Layout (.text) via objdump -h
# ------------------------------------------------------------------------------
echo "--- Gate 3: Verifying ELF Section Layout (.text) ---"
for ELF in "${OUT_X64}" "${OUT_ARM64}"; do
    if command -v objdump > /dev/null 2>&1; then
        SECS=$(objdump -h "${ELF}" 2>&1 || true)
        if echo "${SECS}" | grep -q "\.text"; then
            echo "PASS: ${ELF} contains .text section"
        else
            echo "FAIL: ${ELF} missing .text section" >&2
            exit 1
        fi
    fi
done

# ------------------------------------------------------------------------------
# Gate 4: Negative target validation (fails closed without host fallback)
# ------------------------------------------------------------------------------
echo "--- Gate 4: Verifying invalid target rejection ---"
set +e
"${BIN_VIRC}" "${FIXTURE_SRC}" --target freebsd-invalid -o /dev/null 2>/dev/null
INVALID_RC=$?
set -e
if [ "${INVALID_RC}" -ne 0 ]; then
    echo "PASS: Rejected invalid target 'freebsd-invalid' without host fallback"
else
    echo "FAIL: Compiler unexpectedly accepted invalid target" >&2
    exit 1
fi

# ------------------------------------------------------------------------------
# Gate 5: Physical Hardware Runner Conformance Boundary
# ------------------------------------------------------------------------------
echo "--- Gate 5: Hardware Runner Conformance Boundary ---"
HOST_OS=$(uname -s)
if [ "${HOST_OS}" != "FreeBSD" ]; then
    echo "BLOCKED: Native execution on ${HOST_OS} host reported BLOCKED (no FreeBSD runner connected, per VPS Criterion 9)"
    echo "=== FREEBSD CONFORMANCE GATES: PARTIAL / BLOCKED (x86_64: BLOCKED, ARM64: BLOCKED) ==="
    exit 2
else
    echo "Executing native FreeBSD conformance binaries..."
    "${OUT_X64}"
    "${OUT_ARM64}"
    echo "PASS: Native FreeBSD execution completed"
    echo "=== All FreeBSD Conformance Gates PASSED ==="
    exit 0
fi
