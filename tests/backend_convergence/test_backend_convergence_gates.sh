#!/bin/bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT_DIR"
VIRC=${VIRC:-"$ROOT_DIR/bin/virc"}
export VIRC

MANIFEST="$ROOT_DIR/tests/backend_convergence/ownership_manifest.tsv"
XFAIL_MANIFEST="$ROOT_DIR/tests/backend_convergence/expected_failures_manifest.tsv"

if [ ! -f "$MANIFEST" ]; then
    echo "FAIL: ownership manifest not found at $MANIFEST" >&2
    exit 1
fi

if [ ! -f "$XFAIL_MANIFEST" ]; then
    echo "FAIL: expected failures manifest not found at $XFAIL_MANIFEST" >&2
    exit 1
fi

echo "Verifying backend ownership manifest schema and integrity..."

ALLOWED_JUSTIFICATIONS="SHARED|ISA_LEGALITY|FEATURE_COST|ABI_REGISTER|SCHEDULING_HAZARD|ENCODING_RELOCATION|ASM_DIALECT"

seen_ids=""
row_count=0
while IFS=$'\t' read -r category id stage component source_file owner target_dep opt_tier justification notes; do
    # Skip comments and empty lines
    [[ "$category" =~ ^#.*$ ]] && continue
    [ -z "$category" ] && continue
    
    row_count=$((row_count + 1))
    
    # Check duplicate ID
    if echo "$seen_ids" | grep -qw "$id"; then
        echo "FAIL: duplicate ID in ownership manifest: $id" >&2
        exit 1
    fi
    seen_ids="$seen_ids $id"

    # Check justification
    if ! echo "$justification" | grep -Eq "^($ALLOWED_JUSTIFICATIONS)$"; then
        echo "FAIL: invalid justification '$justification' for id '$id'" >&2
        exit 1
    fi

    # Check source file existence
    if [ ! -f "$ROOT_DIR/$source_file" ]; then
        echo "FAIL: source file '$source_file' does not exist for id '$id'" >&2
        exit 1
    fi
done < "$MANIFEST"

if [ "$row_count" -lt 20 ]; then
    echo "FAIL: ownership manifest has fewer rows than expected ($row_count)" >&2
    exit 1
fi
echo "PASS: ownership manifest verified ($row_count registered entries with valid justification categories)"

# Run mutation and fast assembly checks
tests/test_q80_codegen_contract.sh --test-mutation >/dev/null 2>&1
echo "PASS: opcode removal mutation detection verified"

tests/test_q80_codegen_contract.sh --asm-only >/dev/null 2>&1
echo "PASS: target-independent Q8 divergence assertion verified with explicit VIRC-ISS-0073 record"

# Run MCModule roundtrip & coverage manifest verification (Phase 3)
tests/backend_convergence/test_mc_roundtrip.sh
bash tests/backend_convergence/test_case_jump_table.sh
bash tests/backend_convergence/test_simd_matrix_contract.sh
bash tests/test_fma_single_rounding_gate.sh

if [ "$(uname -s)" = Darwin ] && [ "$(uname -m)" = arm64 ]; then
    bash tests/backend_convergence/test_array_growth_arm64_o0_o3.sh
fi

# Run stack argument boundary regression tests (4080/4096 bytes and > 32760 bytes)
echo "Running native stack argument boundary regression tests..."
"$VIRC" "$ROOT_DIR/tests/backend_convergence/fixtures/stack_args_521.vri" -o "$ROOT_DIR/bin/test_stack_args_521"
"$ROOT_DIR/bin/test_stack_args_521"
rm -f "$ROOT_DIR/bin/test_stack_args_521"

"$VIRC" "$ROOT_DIR/tests/backend_convergence/fixtures/stack_args_4106.vri" -o "$ROOT_DIR/bin/test_stack_args_4106"
"$ROOT_DIR/bin/test_stack_args_4106"
rm -f "$ROOT_DIR/bin/test_stack_args_4106"

echo "PASS: stack argument boundary tests passed (4080, 4096, 32760 bytes)"

# Run Linux x86-64 backend convergence test (startup, data relocation, O0-O3 executable/assembly parity)
tests/backend_convergence/test_x86_convergence_o0_o3.sh
bash tests/backend_convergence/test_elf_dynamic_ffi_needed_oracle.sh

linux_x86_blocked=0
if { [ "$(uname -s)" = Linux ] && [ "$(uname -m)" = x86_64 ]; } || [ -n "${VIR_LINUX_X86_IMAGE:-}" ] || [ -n "${VIR_LINUX_X86_RUNNER:-}" ]; then
    rc=0
    if bash tests/backend_convergence/test_x86_runtime_o0_o3.sh; then :; else rc=$?; fi
    if [ "$rc" -eq 77 ]; then
        linux_x86_blocked=1
    elif [ "$rc" -ne 0 ]; then
        exit "$rc"
    else
        rc=0
        if VIR_ELF_FFI_TARGET=linux-x86_64 bash tests/backend_convergence/test_elf_dynamic_ffi.sh; then :; else rc=$?; fi
        if [ "$rc" -eq 77 ]; then
            linux_x86_blocked=1
        elif [ "$rc" -ne 0 ]; then
            exit "$rc"
        fi
    fi
else
    echo "BLOCKED: Linux x86 runtime/oracle parity needs a Linux runner; artifact checks above are structural only"
    linux_x86_blocked=1
fi

linux_arm64_blocked=0
if { [ "$(uname -s)" = Linux ] && [ "$(uname -m)" = aarch64 ]; } || [ -n "${VIR_LINUX_ARM64_IMAGE:-}" ] || [ -n "${VIR_LINUX_ARM64_RUNNER:-}" ]; then
    rc=0
    if VIR_ELF_FFI_TARGET=linux-arm64 bash tests/backend_convergence/test_elf_dynamic_ffi.sh; then :; else rc=$?; fi
    if [ "$rc" -eq 77 ]; then
        linux_arm64_blocked=1
    elif [ "$rc" -ne 0 ]; then
        exit "$rc"
    fi
else
    echo "BLOCKED: Linux ARM64 dynamic FFI runtime needs a Linux ARM64 runner"
    linux_arm64_blocked=1
fi

x86_status=$([ "$linux_x86_blocked" -eq 0 ] && echo "PASS" || echo "BLOCKED")
arm64_status=$([ "$linux_arm64_blocked" -eq 0 ] && echo "PASS" || echo "BLOCKED")

if [ "$linux_x86_blocked" -eq 0 ] && [ "$linux_arm64_blocked" -eq 0 ]; then
    echo "PASS: all backend convergence gates passed (all target runtime runners verified)"
    echo "=== BACKEND CONFORMANCE GATES: PASS (host structural: PASS, linux-x86_64: PASS, linux-arm64: PASS) ==="
elif [ "$linux_x86_blocked" -ne 0 ] && [ "$linux_arm64_blocked" -ne 0 ]; then
    echo "=== BACKEND CONFORMANCE GATES: BLOCKED (host structural: PASS, linux-x86_64: BLOCKED, linux-arm64: BLOCKED) ==="
    if [ "${REQUIRE_ALL_RUNNERS:-0}" = "1" ]; then
        exit 2
    fi
else
    echo "=== BACKEND CONFORMANCE GATES: PARTIAL (host structural: PASS, linux-x86_64: $x86_status, linux-arm64: $arm64_status) ==="
    if [ "${REQUIRE_ALL_RUNNERS:-0}" = "1" ]; then
        exit 2
    fi
fi
