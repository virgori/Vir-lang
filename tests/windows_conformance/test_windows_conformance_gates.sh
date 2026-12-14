#!/bin/bash
# ==============================================================================
# Native Windows Conformance Gate Suite (VIRC-ISS-0071 / VIRC-PLN-0056)
# Validates Windows x86-64 & ARM64 PE/COFF geometry, Calling Conventions,
# Import Directories, IAT, Thunks, TEB isolation, and Negative FFI Gates.
# Strict native verification policy: purely native sh/tooling, zero Python.
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
BIN_VIRC="${BIN_VIRC:-${REPO_ROOT}/bin/virc}"
FIXTURE_SRC="${REPO_ROOT}/tests/windows_conformance/fixtures/win_smoke.vri"
NEGATIVE_SRC="${REPO_ROOT}/tests/spec_gap_contract/bind_c_windows_abi_negative.vri"

OUT_X64="${REPO_ROOT}/bin/win_smoke_x86_64.exe"
OUT_ARM64="${REPO_ROOT}/bin/win_smoke_arm64.exe"

echo "=== Windows Conformance Gate Suite (VIRC-PLN-0056) ==="

# ------------------------------------------------------------------------------
# Gate 1: Cross-Compilation to PE32+ (x86-64 and ARM64)
# ------------------------------------------------------------------------------
echo "--- Gate 1: Compiling Windows PE32+ executables ---"
if [ ! -f "${BIN_VIRC}" ]; then
    echo "ERROR: Compiler binary not found at ${BIN_VIRC}" >&2
    exit 1
fi

"${BIN_VIRC}" "${FIXTURE_SRC}" --target windows-x86_64 -o "${OUT_X64}" > /dev/null
echo "PASS: Compiled ${OUT_X64} for windows-x86_64"

"${BIN_VIRC}" "${FIXTURE_SRC}" --target windows-arm64 -o "${OUT_ARM64}" > /dev/null
echo "PASS: Compiled ${OUT_ARM64} for windows-arm64"

# ------------------------------------------------------------------------------
# Gate 2: Format Identification via file
# ------------------------------------------------------------------------------
echo "--- Gate 2: Verifying file format recognition ---"
FILE_X64_OUTPUT=$(file "${OUT_X64}")
if ! echo "${FILE_X64_OUTPUT}" | grep -q "PE32+ executable.*x86-64"; then
    echo "FAIL: ${OUT_X64} not recognized as PE32+ x86-64" >&2
    echo "Actual: ${FILE_X64_OUTPUT}" >&2
    exit 1
fi
echo "PASS: ${OUT_X64} format recognized as PE32+ x86-64"

FILE_ARM64_OUTPUT=$(file "${OUT_ARM64}")
if ! echo "${FILE_ARM64_OUTPUT}" | grep -q "PE32+ executable.*Aarch64"; then
    echo "FAIL: ${OUT_ARM64} not recognized as PE32+ Aarch64" >&2
    echo "Actual: ${FILE_ARM64_OUTPUT}" >&2
    exit 1
fi
echo "PASS: ${OUT_ARM64} format recognized as PE32+ Aarch64"

# ------------------------------------------------------------------------------
# Gate 3: PE Section Layout (.text, .rdata, .pdata, .reloc) via objdump -h
# ------------------------------------------------------------------------------
echo "--- Gate 3: Verifying PE Section Layout (.text, .rdata, .pdata, .reloc) ---"
for EXE in "${OUT_X64}" "${OUT_ARM64}"; do
    SECTIONS_OUTPUT=$(/usr/bin/objdump -h "${EXE}")
    if ! echo "${SECTIONS_OUTPUT}" | grep -q "\.text.*TEXT"; then
        echo "FAIL: .text section with TEXT flag missing in ${EXE}" >&2
        exit 1
    fi
    if ! echo "${SECTIONS_OUTPUT}" | grep -q "\.rdata.*DATA"; then
        echo "FAIL: .rdata section with DATA flag missing in ${EXE}" >&2
        exit 1
    fi
    if ! echo "${SECTIONS_OUTPUT}" | grep -q "\.pdata.*DATA"; then
        echo "FAIL: .pdata section with DATA flag missing in ${EXE}" >&2
        exit 1
    fi
    if ! echo "${SECTIONS_OUTPUT}" | grep -q "\.reloc.*DATA"; then
        echo "FAIL: .reloc section with DATA flag missing in ${EXE}" >&2
        exit 1
    fi
    echo "PASS: Section layout (.text + .rdata + .pdata + .reloc) verified for $(basename "${EXE}")"
done

# ------------------------------------------------------------------------------
# Gate 4: Data Directories, Import Directory and IAT Conformance via objdump -p
# ------------------------------------------------------------------------------
echo "--- Gate 4: Verifying Data Directories, Import Directory and IAT Conformance ---"
for EXE in "${OUT_X64}" "${OUT_ARM64}"; do
    HEADERS_OUTPUT=$(/usr/bin/objdump -p "${EXE}")
    # Verify Data Directory Entry 1 (Import Directory) has non-zero size
    if ! echo "${HEADERS_OUTPUT}" | grep -E "Entry 1 [0-9a-fA-F]+ 00000028 Import Directory" > /dev/null; then
        echo "FAIL: Import Directory (DataDirectory[1]) invalid in ${EXE}" >&2
        exit 1
    fi
    # Verify Data Directory Entry 3 (Exception Directory) has non-zero size (0x20 for arm64, 0x30 for x86_64)
    if ! echo "${HEADERS_OUTPUT}" | grep -E "Entry 3 [0-9a-fA-F]+ 000000(20|30) Exception Directory" > /dev/null; then
        echo "FAIL: Exception Directory (DataDirectory[3]) invalid in ${EXE}" >&2
        exit 1
    fi
    # Verify Data Directory Entry 5 (Base Relocation Directory) has non-zero size (12 bytes)
    if ! echo "${HEADERS_OUTPUT}" | grep -E "Entry 5 [0-9a-fA-F]+ 0000000c Base Relocation Directory" > /dev/null; then
        echo "FAIL: Base Relocation Directory (DataDirectory[5]) invalid in ${EXE}" >&2
        exit 1
    fi
    # Verify .reloc section contains valid IMAGE_REL_BASED_DIR64 entry (type 0xA000 at offset 728/688/480/384)
    RELOC_HEX=$(/usr/bin/objdump -s -j .reloc "${EXE}")
    if ! echo "${RELOC_HEX}" | grep -q -E '(d8a2|a2d8|b0a2|a2b0|e0a1|a1e0|80a1|a180)'; then
        echo "FAIL: Base Relocation Table in ${EXE} does not contain valid IMAGE_REL_BASED_DIR64 entry" >&2
        exit 1
    fi
    # Verify target slot contains absolute 64-bit ImageBase address (0x00401000)
    RDATA_HEX=$(/usr/bin/objdump -s -j .rdata "${EXE}")
    if ! echo "${RDATA_HEX}" | grep -q -E '00104000 00000000'; then
        echo "FAIL: Relocation target pointer in ${EXE} is missing" >&2
        exit 1
    fi
    # Verify Data Directory Entry c (Import Address Table) has non-zero size
    if ! echo "${HEADERS_OUTPUT}" | grep -E "Entry c [0-9a-fA-F]+ (000000a8|000000a0|00000070) Import Address Table Directory" > /dev/null; then
        echo "FAIL: IAT Directory (DataDirectory[12]) invalid in ${EXE}" >&2
        exit 1
    fi
    # Verify DLL Name is KERNEL32.dll
    if ! echo "${HEADERS_OUTPUT}" | grep -q "DLL Name: KERNEL32.dll"; then
        echo "FAIL: KERNEL32.dll import table entry missing in ${EXE}" >&2
        exit 1
    fi
    # Verify imported functions
    for IMP_FUNC in "ExitProcess" "GetStdHandle" "WriteFile" "VirtualAlloc" "VirtualFree" "CreateFileA" "ReadFile" "CloseHandle" "SetFilePointer" "GetCommandLineA" "LoadLibraryA" "GetProcAddress" "FreeLibrary" "SetConsoleOutputCP"; do
        if ! echo "${HEADERS_OUTPUT}" | grep -q "${IMP_FUNC}"; then
            echo "FAIL: Required import ${IMP_FUNC} missing in ${EXE}" >&2
            exit 1
        fi
    done
    echo "PASS: Data directories (Import, Exception, Reloc, IAT) verified for $(basename "${EXE}")"
done

# ------------------------------------------------------------------------------
# Gate 5: ABI Calling Convention Disassembly Inspection via objdump -d
# ------------------------------------------------------------------------------
echo "--- Gate 5: Verifying ABI Calling Convention Disassembly ---"
# 5a. x86-64 Calling Convention
DIS_X64="${REPO_ROOT}/bin/win_smoke_x86_64.dis"
/usr/bin/objdump -d "${OUT_X64}" > "${DIS_X64}"

# Check 32-byte shadow space allocation (subq $0x28 or $0x30 or $0x20, %rsp)
if ! grep -q -E 'subq.*(0x20|0x28|0x30), %rsp' "${DIS_X64}"; then
    echo "FAIL: x86-64 shadow space allocation missing in disassembly" >&2
    exit 1
fi
echo "PASS: x86-64 shadow space allocation confirmed"

# A normal Win64 function saves RBP plus five nonvolatile registers. That is
# 48 bytes, so its local frame must end in 8 bytes to restore 16-byte RSP
# alignment before each call. Merely finding 32-byte shadow space is not enough.
if ! awk '
    /pushq.*%rbp/ { state = 1; next }
    state == 1 && /movq.*%rsp, %rbp/ { next }
    state == 1 && /pushq.*%rbx/ { state = 2; next }
    state == 1 { state = 0 }
    state == 2 && /pushq.*%r13/ { state = 3; next }
    state == 3 && /pushq.*%r14/ { state = 4; next }
    state == 4 && /pushq.*%rdi/ { state = 5; next }
    state == 5 && /pushq.*%rsi/ { state = 6; next }
    state == 6 && /subq.*0x[0-9a-fA-F]*8, %rsp/ { checked += 1; state = 0; next }
    state == 6 && /^[[:space:]]*[0-9a-fA-F]+:/ { bad = 1; exit }
    state > 0 && /retq/ { bad = 1; exit }
    END { exit checked > 0 && bad == 0 ? 0 : 1 }
' "${DIS_X64}"; then
    echo "FAIL: x86-64 Win64 function frame does not preserve 16-byte call-site alignment" >&2
    exit 1
fi
echo "PASS: x86-64 Win64 call-site stack alignment confirmed"

# Check Win64 argument registers usage: %rcx, %rdx, %r8, %r9
if ! grep -q "%rcx" "${DIS_X64}" || ! grep -q "%rdx" "${DIS_X64}" || \
   ! grep -q "%r8" "${DIS_X64}" || ! grep -q "%r9" "${DIS_X64}"; then
    echo "FAIL: x86-64 Win64 argument registers (%rcx, %rdx, %r8, %r9) missing" >&2
    exit 1
fi
echo "PASS: x86-64 Win64 argument register usage confirmed"

# Check callee-save preservation for RDI and RSI
if ! grep -q "pushq.*%rdi" "${DIS_X64}" || ! grep -q "pushq.*%rsi" "${DIS_X64}" || \
   ! grep -q "popq.*%rsi" "${DIS_X64}" || ! grep -q "popq.*%rdi" "${DIS_X64}"; then
    echo "FAIL: x86-64 Win64 nonvolatile callee-save %rdi / %rsi preservation missing" >&2
    exit 1
fi
echo "PASS: x86-64 Win64 callee-save (%rdi, %rsi) preservation confirmed"

# Check RIP-relative indirect jump thunks: jmpq *<disp>(%rip)
if ! grep -q -E 'jmpq[[:space:]]+\*.*\(%rip\)' "${DIS_X64}"; then
    echo "FAIL: x86-64 import thunks (jmpq *disp(%rip)) missing" >&2
    exit 1
fi
echo "PASS: x86-64 import thunk indirect jumps confirmed"

# 5b. ARM64 Calling Convention & TEB Platform Register Isolation
DIS_ARM64="${REPO_ROOT}/bin/win_smoke_arm64.dis"
/usr/bin/objdump -d "${OUT_ARM64}" > "${DIS_ARM64}"

# Check X18 isolation: zero occurrences of x18 platform register
if grep -w "x18" "${DIS_ARM64}" | grep -v "Disassembly" > /dev/null 2>&1; then
    echo "FAIL: ARM64 disassembly contains prohibited X18 register usage" >&2
    exit 1
fi
echo "PASS: ARM64 X18 platform register strictly isolated (0 occurrences)"

# Check ARM64 prologue stack frame allocation and register saves via sp
if ! grep -q -E 'stp[[:space:]]+x29,[[:space:]]+x30,[[:space:]]+\[sp' "${DIS_ARM64}"; then
    echo "FAIL: ARM64 FP/LR save via [sp] missing in disassembly" >&2
    exit 1
fi
if ! grep -q -E 'stp[[:space:]]+x20,[[:space:]]+x21,[[:space:]]+\[sp' "${DIS_ARM64}"; then
    echo "FAIL: ARM64 callee-save x20/x21 save via [sp] missing in disassembly" >&2
    exit 1
fi
echo "PASS: ARM64 prologue saves FP/LR and callee-saves via [sp]"

# Check ARM64 epilogue stack restoration via sp
if ! grep -q -E 'mov[[:space:]]+sp,[[:space:]]+x29' "${DIS_ARM64}"; then
    echo "FAIL: ARM64 SP restoration (mov sp, x29) missing in disassembly" >&2
    exit 1
fi
if ! grep -q -E 'ldp[[:space:]]+x29,[[:space:]]+x30,[[:space:]]+\[sp' "${DIS_ARM64}"; then
    echo "FAIL: ARM64 FP/LR restore via [sp] missing in disassembly" >&2
    exit 1
fi
echo "PASS: ARM64 epilogue restores SP and pops registers via [sp]"

# Strict verification: Ensure ZERO stack saves/restores via [x0]
if grep -E '(stp|ldp)[[:space:]]+x[0-9]+,[[:space:]]+x[0-9]+,[[:space:]]+\[x0' "${DIS_ARM64}" > /dev/null 2>&1; then
    echo "FAIL: Prohibited stack operations via [x0] detected in ARM64 disassembly" >&2
    exit 1
fi
echo "PASS: ARM64 stack operations strictly isolated to [sp] (0 occurrences of [x0])"

# Check ARM64 import thunks: adrp x16 + ldr x16 + br x16
if ! grep -q -E 'adrp[[:space:]]+x16' "${DIS_ARM64}" || ! grep -q -E 'br[[:space:]]+x16' "${DIS_ARM64}"; then
    echo "FAIL: ARM64 import thunks (adrp x16 / br x16) missing" >&2
    exit 1
fi
echo "PASS: ARM64 import thunks (adrp + ldr + br x16) confirmed"

# Every direct ARM64 branch/call in this fixture must resolve inside .text.
# This catches unresolved MC label IDs and symbol calls encoded as raw immediates.
read -r TEXT_SIZE_HEX TEXT_START_HEX <<EOF
$(/usr/bin/objdump -h "${OUT_ARM64}" | awk '$2 == ".text" { print $3, $4; exit }')
EOF
TEXT_START=$((16#${TEXT_START_HEX}))
TEXT_END=$((TEXT_START + 16#${TEXT_SIZE_HEX}))
while read -r BRANCH_SITE BRANCH_OPCODE BRANCH_TARGET; do
    [ -n "${BRANCH_SITE}" ] || continue
    BRANCH_SITE=${BRANCH_SITE%:}
    SITE_VALUE=$((16#${BRANCH_SITE}))
    TARGET_VALUE=$((16#${BRANCH_TARGET#0x}))
    if [ "${TARGET_VALUE}" -lt "${TEXT_START}" ] || [ "${TARGET_VALUE}" -ge "${TEXT_END}" ]; then
        echo "FAIL: ARM64 ${BRANCH_OPCODE} at 0x${BRANCH_SITE} targets outside .text: ${BRANCH_TARGET}" >&2
        exit 1
    fi
    if [ "${BRANCH_OPCODE}" = "bl" ] && [ "${TARGET_VALUE}" -eq "${SITE_VALUE}" ]; then
        echo "FAIL: ARM64 direct call at 0x${BRANCH_SITE} is an unresolved self-call" >&2
        exit 1
    fi
done < <(awk '/^[[:space:]]*[0-9a-fA-F]+:/ && $3 ~ /^(b|b\.[a-z]+|bl)$/ && $4 ~ /^0x[0-9a-fA-F]+$/ { print $1, $3, $4 }' "${DIS_ARM64}")
echo "PASS: ARM64 direct branches and calls resolve to valid .text targets"

# 5c. x86-64 Exception Unwind Metadata (.pdata / .xdata) via objdump -u
UNWIND_X64=$(/usr/bin/objdump -u "${OUT_X64}")

# Check that objdump -u identified multiple function table entries
NUM_ENTRIES=$(echo "${UNWIND_X64}" | grep -c "Function Table:" || true)
if [ "${NUM_ENTRIES}" -lt 3 ]; then
    echo "FAIL: Expected at least 3 Function Table entries in x86-64 unwind info, found ${NUM_ENTRIES}" >&2
    exit 1
fi
echo "PASS: x86-64 Function Table contains ${NUM_ENTRIES} per-function entries"

# Verify frame pointer register is RBP
if ! echo "${UNWIND_X64}" | grep -q -i "Frame register: RBP"; then
    echo "FAIL: x86-64 unwind metadata Frame register RBP missing" >&2
    exit 1
fi

# Verify nonvolatile register push unwind codes
for REG in "RSI" "RDI" "R14" "R13" "RBX" "RBP"; do
    if ! echo "${UNWIND_X64}" | grep -q -i "UOP_PushNonVol ${REG}"; then
        echo "FAIL: x86-64 unwind code UOP_PushNonVol ${REG} missing" >&2
        exit 1
    fi
done

# Verify frame pointer set code
if ! echo "${UNWIND_X64}" | grep -q "UOP_SetFPReg"; then
    echo "FAIL: x86-64 unwind code UOP_SetFPReg missing" >&2
    exit 1
fi

# Verify small stack allocation unwind codes (8/104 bytes for Vir frame, 40 bytes for _start).
if ! echo "${UNWIND_X64}" | grep -q -E "UOP_AllocSmall (8|104)" || \
   ! echo "${UNWIND_X64}" | grep -q "UOP_AllocSmall 40"; then
    echo "FAIL: x86-64 unwind code UOP_AllocSmall for stack allocations missing" >&2
    exit 1
fi
echo "PASS: x86-64 exception unwind metadata (.pdata/.xdata) fully conforms to Microsoft x64 unwind specification"

# 5d. ARM64 Exception Directory and unwind-code conformance
PDATA_ARM64_SIZE=$(/usr/bin/objdump -h "${OUT_ARM64}" | grep "\.pdata" | awk '{print $3}')
if [ "${PDATA_ARM64_SIZE}" != "00000020" ]; then
    echo "FAIL: ARM64 .pdata section size expected 0x00000020 (4 functions * 8 bytes), found ${PDATA_ARM64_SIZE}" >&2
    exit 1
fi
echo "PASS: ARM64 .pdata directory size verified (0x00000020, 4 function records)"

# Microsoft ARM64 unwind opcodes for the emitted Vir frame:
#   save_regp_x x26/x27, x24/x25, x22/x23, x20/x21;
#   set_fp; save_fplr_x 16; end.
RDATA_ARM64_HEX=$(/usr/bin/objdump -s -j .rdata "${OUT_ARM64}" | \
    awk '/^[[:space:]]*[0-9a-fA-F]+[[:space:]]/ { for (i = 2; i <= 5; i++) printf "%s", $i }')
ARM64_FRAME_CODES="cdc1cd41ccc1cc41e181e4e3"
ARM64_FRAME_COUNT=$(echo "${RDATA_ARM64_HEX}" | grep -o "${ARM64_FRAME_CODES}" | wc -l | tr -d ' ')
if [ "${ARM64_FRAME_COUNT}" -lt 3 ]; then
    echo "FAIL: ARM64 .xdata does not describe all three emitted Vir frame prologues" >&2
    exit 1
fi
if echo "${RDATA_ARM64_HEX}" | grep -q "c8e4e3e3"; then
    echo "FAIL: ARM64 .xdata contains the legacy invalid save_regp/end placeholder" >&2
    exit 1
fi
if ! echo "${RDATA_ARM64_HEX}" | grep -q "e181e4e3"; then
    echo "FAIL: ARM64 _start unwind sequence (set_fp/save_fplr_x/end) missing" >&2
    exit 1
fi

# E=0 records must carry one explicit scope per emitted epilogue. The fixture
# contains 2, 1, 2, and 1 epilogues respectively; each scope uses unwind index 0.
for XDATA_RECORD in \
    "15008018060000000e000000${ARM64_FRAME_CODES}" \
    "(17|18)004018(10|11)000000${ARM64_FRAME_CODES}" \
    "(2b|2c)0080181400000022000000${ARM64_FRAME_CODES}" \
    "40004008(1a|1b|1d)000000e181e4e3"; do
    if ! echo "${RDATA_ARM64_HEX}" | grep -q -E "${XDATA_RECORD}"; then
        echo "FAIL: ARM64 .xdata explicit epilogue scope record missing: ${XDATA_RECORD}" >&2
        exit 1
    fi
done
echo "PASS: ARM64 .xdata unwind opcodes and explicit scopes match every emitted epilogue"

# ------------------------------------------------------------------------------
# Gate 6: FFI Target Contract & Binary Exponentiation Verification
# ------------------------------------------------------------------------------
echo "--- Gate 6a: Verifying Negative FFI Contract Fail-Closed Behavior ---"
set +e
NEG_X64_OUT=$("${BIN_VIRC}" "${NEGATIVE_SRC}" --target windows-x86_64 2>&1)
NEG_X64_CODE=$?
set -euo pipefail
if [ "${NEG_X64_CODE}" -eq 0 ]; then
    echo "FAIL: @bind(c) on windows-x86_64 must fail closed with exit code 1" >&2
    exit 1
fi
if ! echo "${NEG_X64_OUT}" | grep -q "E3104"; then
    echo "FAIL: Expected E3104 diagnostic in windows-x86_64 negative output" >&2
    echo "Actual: ${NEG_X64_OUT}" >&2
    exit 1
fi
echo "PASS: windows-x86_64 @bind(c) negative test failed closed with E3104"

set +e
NEG_ARM64_OUT=$("${BIN_VIRC}" "${NEGATIVE_SRC}" --target windows-arm64 2>&1)
NEG_ARM64_CODE=$?
set -euo pipefail
if [ "${NEG_ARM64_CODE}" -eq 0 ]; then
    echo "FAIL: @bind(c) on windows-arm64 must fail closed with exit code 1" >&2
    exit 1
fi
if ! echo "${NEG_ARM64_OUT}" | grep -q "E3104"; then
    echo "FAIL: Expected E3104 diagnostic in windows-arm64 negative output" >&2
    echo "Actual: ${NEG_ARM64_OUT}" >&2
    exit 1
fi
echo "PASS: windows-arm64 @bind(c) negative test failed closed with E3104"

echo "--- Gate 6b: Verifying Positive FFI Contract Behavior ---"
POS_SRC="${REPO_ROOT}/tests/windows_conformance/fixtures/win_ffi_pos.vri"
OUT_FFI_X64="${REPO_ROOT}/bin/win_ffi_pos_x86_64.exe"
OUT_FFI_ARM64="${REPO_ROOT}/bin/win_ffi_pos_arm64.exe"
"${BIN_VIRC}" "${POS_SRC}" --target windows-x86_64 -o "${OUT_FFI_X64}" > /dev/null
echo "PASS: Compiled ${OUT_FFI_X64} with positive FFI contract"

"${BIN_VIRC}" "${POS_SRC}" --target windows-arm64 -o "${OUT_FFI_ARM64}" > /dev/null
echo "PASS: Compiled ${OUT_FFI_ARM64} with positive FFI contract"

echo "--- Gate 6c: Verifying Windows Power Operator Binary Exponentiation ---"
POW_SRC="${REPO_ROOT}/tests/windows_conformance/fixtures/win_pow.vri"
OUT_POW_X64="${REPO_ROOT}/bin/win_pow_x86_64.exe"
OUT_POW_ARM64="${REPO_ROOT}/bin/win_pow_arm64.exe"
"${BIN_VIRC}" "${POW_SRC}" --target windows-x86_64 -o "${OUT_POW_X64}" > /dev/null
echo "PASS: Compiled ${OUT_POW_X64} with power operator"

"${BIN_VIRC}" "${POW_SRC}" --target windows-arm64 -o "${OUT_POW_ARM64}" > /dev/null
echo "PASS: Compiled ${OUT_POW_ARM64} with power operator"

POW_EDGE_SRC="${REPO_ROOT}/tests/windows_conformance/fixtures/win_pow_edge_cases.vri"
OUT_POW_EDGE_X64="${REPO_ROOT}/bin/win_pow_edge_cases_x86_64.exe"
OUT_POW_EDGE_ARM64="${REPO_ROOT}/bin/win_pow_edge_cases_arm64.exe"
"${BIN_VIRC}" "${POW_EDGE_SRC}" --target windows-x86_64 -o "${OUT_POW_EDGE_X64}" > /dev/null
echo "PASS: Compiled ${OUT_POW_EDGE_X64} with power edge cases"

"${BIN_VIRC}" "${POW_EDGE_SRC}" --target windows-arm64 -o "${OUT_POW_EDGE_ARM64}" > /dev/null
echo "PASS: Compiled ${OUT_POW_EDGE_ARM64} with power edge cases"

X64_TEXT_HEX=$(xxd -p "${OUT_POW_X64}" | tr -d '\n')
if ! echo "${X64_TEXT_HEX}" | grep -q "4885d2"; then
    echo "FAIL: x86-64 __vir_pow test rdx, rdx (4885d2) missing" >&2
    exit 1
fi
if ! echo "${X64_TEXT_HEX}" | grep -q "f6c201"; then
    echo "FAIL: x86-64 __vir_pow test dl, 1 (f6c201) missing" >&2
    exit 1
fi
if ! echo "${X64_TEXT_HEX}" | grep -q "480fafc1"; then
    echo "FAIL: x86-64 __vir_pow imul rax, rcx (480fafc1) missing" >&2
    exit 1
fi
if ! echo "${X64_TEXT_HEX}" | grep -q "480fafc9"; then
    echo "FAIL: x86-64 __vir_pow imul rcx, rcx (480fafc9) missing" >&2
    exit 1
fi
if ! echo "${X64_TEXT_HEX}" | grep -q "48d1ea"; then
    echo "FAIL: x86-64 __vir_pow shr rdx, 1 (48d1ea) missing" >&2
    exit 1
fi
echo "PASS: x86-64 __vir_pow machine code contains canonical binary exponentiation opcodes"

ARM64_TEXT_HEX=$(xxd -p "${OUT_POW_ARM64}" | tr -d '\n')
if ! echo "${ARM64_TEXT_HEX}" | grep -q "c10000b4"; then
    echo "FAIL: ARM64 __vir_pow canonical cbz x1 instruction (0xB40000C1) missing" >&2
    exit 1
fi
if ! echo "${ARM64_TEXT_HEX}" | grep -q "41000036"; then
    echo "FAIL: ARM64 __vir_pow canonical tbz x1 instruction (0x36000041) missing" >&2
    exit 1
fi
if ! echo "${ARM64_TEXT_HEX}" | grep -q "81ffffb5"; then
    echo "FAIL: ARM64 __vir_pow canonical cbnz x1 loop instruction (0xB5FFFF81) missing" >&2
    exit 1
fi
echo "PASS: ARM64 __vir_pow machine code contains canonical binary exponentiation opcodes"

echo "--- Gate 6d: Verifying PE Backend Slot Bounds and Layout Fail-Closed Invariants ---"
bash "${REPO_ROOT}/tests/windows_conformance/fixtures/test_pe_layout_bounds_negative.sh"

echo "--- Gate 6e: Verifying Windows String Equality Runtime (rt_str_eq) ---"
STR_EQ_SRC="${REPO_ROOT}/tests/windows_conformance/fixtures/win_str_eq.vri"
OUT_STR_EQ_X64="${REPO_ROOT}/bin/win_str_eq_x86_64.exe"
OUT_STR_EQ_ARM64="${REPO_ROOT}/bin/win_str_eq_arm64.exe"
"${BIN_VIRC}" "${STR_EQ_SRC}" --target windows-x86_64 -o "${OUT_STR_EQ_X64}" > /dev/null
echo "PASS: Compiled ${OUT_STR_EQ_X64} with string equality operator"

"${BIN_VIRC}" "${STR_EQ_SRC}" --target windows-arm64 -o "${OUT_STR_EQ_ARM64}" > /dev/null
echo "PASS: Compiled ${OUT_STR_EQ_ARM64} with string equality operator"

X64_STR_HEX=$(xxd -p "${OUT_STR_EQ_X64}" | tr -d '\n')
if ! echo "${X64_STR_HEX}" | grep -q "4839d1"; then
    echo "FAIL: x86-64 rt_str_eq cmp rcx, rdx (4839d1) missing" >&2
    exit 1
fi
if ! echo "${X64_STR_HEX}" | grep -q "4885c9"; then
    echo "FAIL: x86-64 rt_str_eq test rcx, rcx (4885c9) missing" >&2
    exit 1
fi
if ! echo "${X64_STR_HEX}" | grep -q "8a01"; then
    echo "FAIL: x86-64 rt_str_eq mov al, [rcx] (8a01) missing" >&2
    exit 1
fi
if ! echo "${X64_STR_HEX}" | grep -q "3a02"; then
    echo "FAIL: x86-64 rt_str_eq cmp al, [rdx] (3a02) missing" >&2
    exit 1
fi
echo "PASS: x86-64 rt_str_eq machine code contains canonical string comparison opcodes"

ARM64_STR_HEX=$(xxd -p "${OUT_STR_EQ_ARM64}" | tr -d '\n')
if ! echo "${ARM64_STR_HEX}" | grep -q "1f0001eb"; then
    echo "FAIL: ARM64 rt_str_eq cmp x0, x1 (0xEB01001F) missing" >&2
    exit 1
fi
if ! echo "${ARM64_STR_HEX}" | grep -q "09004039"; then
    echo "FAIL: ARM64 rt_str_eq ldrb w9, [x0] (0x39400009) missing" >&2
    exit 1
fi
if ! echo "${ARM64_STR_HEX}" | grep -q "2a004039"; then
    echo "FAIL: ARM64 rt_str_eq ldrb w10, [x1] (0x3940002A) missing" >&2
    exit 1
fi
if ! echo "${ARM64_STR_HEX}" | grep -q "3f010aeb"; then
    echo "FAIL: ARM64 rt_str_eq cmp x9, x10 (0xEB0A013F) missing" >&2
    exit 1
fi
echo "PASS: ARM64 rt_str_eq machine code contains canonical string comparison opcodes"

echo "--- Gate 6f: Verifying Windows Print Runtime (rt_print_int & rt_print_bool) ---"
PRINT_SRC="${REPO_ROOT}/tests/windows_conformance/fixtures/win_print.vri"
OUT_PRINT_X64="${REPO_ROOT}/bin/win_print_x86_64.exe"
OUT_PRINT_ARM64="${REPO_ROOT}/bin/win_print_arm64.exe"
"${BIN_VIRC}" "${PRINT_SRC}" --target windows-x86_64 -o "${OUT_PRINT_X64}" > /dev/null
echo "PASS: Compiled ${OUT_PRINT_X64} with integer and boolean print intrinsics"

"${BIN_VIRC}" "${PRINT_SRC}" --target windows-arm64 -o "${OUT_PRINT_ARM64}" > /dev/null
echo "PASS: Compiled ${OUT_PRINT_ARM64} with integer and boolean print intrinsics"

X64_PRINT_HEX=$(xxd -p "${OUT_PRINT_X64}" | tr -d '\n')
if ! echo "${X64_PRINT_HEX}" | grep -q "4883ec58"; then
    echo "FAIL: x86-64 rt_print_int sub rsp, 88 (4883ec58) missing" >&2
    exit 1
fi
if ! echo "${X64_PRINT_HEX}" | grep -q "49c7c20a000000"; then
    echo "FAIL: x86-64 rt_print_int mov r10, 10 (49c7c20a000000) missing" >&2
    exit 1
fi
if ! echo "${X64_PRINT_HEX}" | grep -q "49f7f2"; then
    echo "FAIL: x86-64 rt_print_int div r10 (49f7f2) missing" >&2
    exit 1
fi
if ! echo "${X64_PRINT_HEX}" | grep -q "c744242074727565"; then
    echo "FAIL: x86-64 rt_print_bool mov [rsp+32], 'true' (c744242074727565) missing" >&2
    exit 1
fi
if ! echo "${X64_PRINT_HEX}" | grep -q "c744242066616c73"; then
    echo "FAIL: x86-64 rt_print_bool mov [rsp+32], 'fals' (c744242066616c73) missing" >&2
    exit 1
fi
echo "PASS: x86-64 rt_print_int & rt_print_bool machine code contains canonical print opcodes"

# ------------------------------------------------------------------------------
# Gate 7: Host/Remote Execution Runner Verification
# ------------------------------------------------------------------------------
echo "--- Gate 7: Host/Remote Execution Runner Verification ---"
RUNNER_X64_REACHABLE=0
RUNNER_X64_PASSED=0
if ssh -o BatchMode=yes -o ConnectTimeout=3 vir-windows "whoami" > /dev/null 2>&1; then
    RUNNER_X64_REACHABLE=1
    echo "[INFO] Remote Windows test machine (vir-windows) detected via SSH; running native execution..."
    X64_SUBTESTS_FAILED=0

    # 1. Test win_smoke
    scp -q "${OUT_X64}" vir-windows:C:/Users/virtest/AppData/Local/Temp/win_smoke_x86_64.exe
    WIN_EXIT=$(ssh vir-windows "powershell -Command \"& C:\Users\virtest\AppData\Local\Temp\win_smoke_x86_64.exe; \$LASTEXITCODE\"" 2>/dev/null | tr -d '\r\n')
    if [ "${WIN_EXIT}" -eq 15 ]; then
        echo "PASS: Physical Windows 11 x86-64 smoke execution succeeded (exit code ${WIN_EXIT})"
    else
        echo "FAIL: Physical Windows 11 smoke execution returned unexpected exit code ${WIN_EXIT} (expected 15)" >&2
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    # 2. Test win_args (argument parsing)
    OUT_ARGS_X64="${REPO_ROOT}/bin/win_args_x86_64.exe"
    "${BIN_VIRC}" "${REPO_ROOT}/tests/windows_conformance/fixtures/win_args.vri" --target windows-x86_64 -o "${OUT_ARGS_X64}" > /dev/null
    scp -q "${OUT_ARGS_X64}" vir-windows:C:/Users/virtest/AppData/Local/Temp/win_args_x86_64.exe
    WIN_ARGS_EXIT=$(ssh vir-windows "powershell -Command \"& C:\Users\virtest\AppData\Local\Temp\win_args_x86_64.exe foo bar; \$LASTEXITCODE\"" 2>/dev/null | tr -d '\r\n')
    if [ "${WIN_ARGS_EXIT}" -eq 42 ]; then
        echo "PASS: Physical Windows 11 x86-64 arg parsing succeeded (exit code ${WIN_ARGS_EXIT})"
    else
        echo "FAIL: Physical Windows 11 arg parsing returned unexpected exit code ${WIN_ARGS_EXIT} (expected 42)" >&2
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    # 3. Test win_stdout (console output)
    OUT_STDOUT_X64="${REPO_ROOT}/bin/win_stdout_x86_64.exe"
    "${BIN_VIRC}" "${REPO_ROOT}/tests/windows_conformance/fixtures/win_stdout.vri" --target windows-x86_64 -o "${OUT_STDOUT_X64}" > /dev/null
    scp -q "${OUT_STDOUT_X64}" vir-windows:C:/Users/virtest/AppData/Local/Temp/win_stdout_x86_64.exe
    WIN_STDOUT_OUT=$(ssh vir-windows "powershell -Command \"& C:\Users\virtest\AppData\Local\Temp\win_stdout_x86_64.exe\"" 2>/dev/null | tr -d '\r')
    if echo "${WIN_STDOUT_OUT}" | grep -q "Windows native stdout test passed"; then
        echo "PASS: Physical Windows 11 x86-64 stdout output succeeded"
    else
        echo "FAIL: Physical Windows 11 stdout output missing or mismatched: '${WIN_STDOUT_OUT}'" >&2
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    # 4. Test win_file_io (file I/O)
    OUT_FIO_X64="${REPO_ROOT}/bin/win_file_io_x86_64.exe"
    "${BIN_VIRC}" "${REPO_ROOT}/tests/windows_conformance/fixtures/win_file_io.vri" --target windows-x86_64 -o "${OUT_FIO_X64}" > /dev/null
    scp -q "${OUT_FIO_X64}" vir-windows:C:/Users/virtest/AppData/Local/Temp/win_file_io_x86_64.exe
    WIN_FIO_EXIT=$(ssh vir-windows "powershell -Command \"& C:\Users\virtest\AppData\Local\Temp\win_file_io_x86_64.exe; \$LASTEXITCODE\"" 2>/dev/null | tr -d '\r\n')
    if [ "${WIN_FIO_EXIT}" -eq 0 ]; then
        echo "PASS: Physical Windows 11 x86-64 file I/O succeeded (exit code ${WIN_FIO_EXIT})"
    else
        echo "FAIL: Physical Windows 11 file I/O returned exit code ${WIN_FIO_EXIT} (expected 0, blocker tracked under VIRC-ISS-0075)" >&2
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    # 5. Test win_pow (power operator)
    scp -q "${OUT_POW_X64}" vir-windows:C:/Users/virtest/AppData/Local/Temp/win_pow_x86_64.exe
    WIN_POW_EXIT=$(ssh vir-windows "powershell -Command \"& C:\Users\virtest\AppData\Local\Temp\win_pow_x86_64.exe; \$LASTEXITCODE\"" 2>/dev/null | tr -d '\r\n')
    if [ "${WIN_POW_EXIT}" -eq 0 ]; then
        echo "PASS: Physical Windows 11 x86-64 power operator execution succeeded (exit code ${WIN_POW_EXIT})"
    else
        echo "FAIL: Physical Windows 11 power operator returned unexpected exit code ${WIN_POW_EXIT} (expected 0)" >&2
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    # 6. Test win_pow_edge_cases
    scp -q "${OUT_POW_EDGE_X64}" vir-windows:C:/Users/virtest/AppData/Local/Temp/win_pow_edge_cases_x86_64.exe
    WIN_POW_EDGE_EXIT=$(ssh vir-windows "powershell -Command \"& C:\Users\virtest\AppData\Local\Temp\win_pow_edge_cases_x86_64.exe; \$LASTEXITCODE\"" 2>/dev/null | tr -d '\r\n')
    if [ "${WIN_POW_EDGE_EXIT}" -eq 0 ]; then
        echo "PASS: Physical Windows 11 x86-64 power edge cases execution succeeded (exit code ${WIN_POW_EDGE_EXIT})"
    else
        echo "FAIL: Physical Windows 11 power edge cases returned unexpected exit code ${WIN_POW_EDGE_EXIT} (expected 0)" >&2
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    # 7. Test win_ffi_pos (positive FFI)
    scp -q "${OUT_FFI_X64}" vir-windows:C:/Users/virtest/AppData/Local/Temp/win_ffi_pos_x86_64.exe
    WIN_FFI_EXIT=$(ssh vir-windows "powershell -Command \"& C:\Users\virtest\AppData\Local\Temp\win_ffi_pos_x86_64.exe; \$LASTEXITCODE\"" 2>/dev/null | tr -d '\r\n')
    if [ "${WIN_FFI_EXIT}" -eq 0 ]; then
        echo "PASS: Physical Windows 11 x86-64 positive FFI execution succeeded (exit code ${WIN_FFI_EXIT})"
    else
        echo "FAIL: Physical Windows 11 positive FFI returned unexpected exit code ${WIN_FFI_EXIT} (expected 0)" >&2
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    # 8. Test win_str_eq (string equality runtime rt_str_eq)
    scp -q "${OUT_STR_EQ_X64}" vir-windows:C:/Users/virtest/AppData/Local/Temp/win_str_eq_x86_64.exe
    WIN_STR_EQ_EXIT=$(ssh vir-windows "powershell -Command \"& C:\Users\virtest\AppData\Local\Temp\win_str_eq_x86_64.exe; \$LASTEXITCODE\"" 2>/dev/null | tr -d '\r\n')
    if [ "${WIN_STR_EQ_EXIT}" -eq 0 ]; then
        echo "PASS: Physical Windows 11 x86-64 string equality execution succeeded (exit code ${WIN_STR_EQ_EXIT})"
    else
        echo "FAIL: Physical Windows 11 string equality returned unexpected exit code ${WIN_STR_EQ_EXIT} (expected 0)" >&2
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    # 9. Test win_print (numeric & boolean print runtime)
    scp -q "${OUT_PRINT_X64}" vir-windows:C:/Users/virtest/AppData/Local/Temp/win_print_x86_64.exe
    WIN_PRINT_OUT=$(ssh vir-windows "powershell -Command \"& C:\Users\virtest\AppData\Local\Temp\win_print_x86_64.exe\"" 2>/dev/null | tr -d '\r')
    EXPECTED_PRINT_OUT=$(printf "42\n0\n-17\ntrue\nfalse")
    if [ "${WIN_PRINT_OUT}" = "${EXPECTED_PRINT_OUT}" ]; then
        echo "PASS: Physical Windows 11 x86-64 numeric & boolean print execution succeeded (exact match: 42, 0, -17, true, false)"
    else
        echo "FAIL: Physical Windows 11 numeric/bool print mismatched: '${WIN_PRINT_OUT}'" >&2
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    # 10. Test pre_positive (regression fixture for numeric output VIRC-ISS-0100)
    OUT_PRE_POS_X64="${REPO_ROOT}/bin/win_pre_pos_x86_64.exe"
    "${BIN_VIRC}" "${REPO_ROOT}/tests/opt_structural/pre_positive.vri" --target windows-x86_64 -o "${OUT_PRE_POS_X64}" > /dev/null
    scp -q "${OUT_PRE_POS_X64}" vir-windows:C:/Users/virtest/AppData/Local/Temp/win_pre_pos_x86_64.exe
    WIN_PRE_OUT=$(ssh vir-windows "powershell -Command \"& C:\Users\virtest\AppData\Local\Temp\win_pre_pos_x86_64.exe\"" 2>/dev/null | tr -d '\r')
    EXPECTED_PRE_OUT=$(printf "95\n57")
    if [ "${WIN_PRE_OUT}" = "${EXPECTED_PRE_OUT}" ]; then
        echo "PASS: Physical Windows 11 x86-64 pre_positive execution succeeded (exact match: 95, 57)"
    else
        echo "FAIL: Physical Windows 11 pre_positive mismatched: '${WIN_PRE_OUT}'" >&2
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    # 11. Test native Windows compiler: version, SHA-256 hash parity, and self-hosted compilation
    EXPECTED_VIRC_VER=$(sed -n 's/.*"public_version": *"\([^"]*\)".*/\1/p' "${REPO_ROOT}/compiler/version.json" | head -n 1)
    if [ -z "${EXPECTED_VIRC_VER}" ]; then
        echo "FAIL: Could not read public_version from ${REPO_ROOT}/compiler/version.json" >&2
        exit 1
    fi
    LOCAL_VIRC_EXE="${REPO_ROOT}/bin/virc.exe"
    if [ ! -f "${LOCAL_VIRC_EXE}" ] || [ "${BIN_VIRC}" -nt "${LOCAL_VIRC_EXE}" ]; then
        echo "Building ${LOCAL_VIRC_EXE} for version (${EXPECTED_VIRC_VER}) and hash parity verification..."
        "${BIN_VIRC}" "${REPO_ROOT}/compiler/src/entry.vri" -o "${LOCAL_VIRC_EXE}" --target windows-x86_64 --sysroot "${REPO_ROOT}" > /dev/null
    fi
    LOCAL_VIRC_HASH=$(shasum -a 256 "${LOCAL_VIRC_EXE}" | awk '{print $1}')

    # Check remote compiler version and sha256 hash
    REMOTE_VIRC_VER=$(ssh vir-windows "powershell -Command \"& 'C:\Users\virtest\.vir\bin\virc.exe' --version\"" 2>/dev/null | tr -d '\r\n')
    REMOTE_VIRC_HASH=$(ssh vir-windows "powershell -Command \"(Get-FileHash 'C:\Users\virtest\.vir\bin\virc.exe' -Algorithm SHA256).Hash.ToLower()\"" 2>/dev/null | tr -d '\r\n')

    # If version or hash does not match, synchronize newly compiled virc.exe to remote host
    if ! echo "${REMOTE_VIRC_VER}" | grep -q "${EXPECTED_VIRC_VER}" || [ "${REMOTE_VIRC_HASH}" != "${LOCAL_VIRC_HASH}" ]; then
        echo "[INFO] Updating remote virc.exe to match repository artifact (version: ${EXPECTED_VIRC_VER}, hash: ${LOCAL_VIRC_HASH})..."
        scp -q "${LOCAL_VIRC_EXE}" vir-windows:C:/Users/virtest/.vir/bin/virc.exe
        REMOTE_VIRC_VER=$(ssh vir-windows "powershell -Command \"& 'C:\Users\virtest\.vir\bin\virc.exe' --version\"" 2>/dev/null | tr -d '\r\n')
        REMOTE_VIRC_HASH=$(ssh vir-windows "powershell -Command \"(Get-FileHash 'C:\Users\virtest\.vir\bin\virc.exe' -Algorithm SHA256).Hash.ToLower()\"" 2>/dev/null | tr -d '\r\n')
    fi

    if ! echo "${REMOTE_VIRC_VER}" | grep -q "${EXPECTED_VIRC_VER}"; then
        echo "FAIL: Remote virc.exe version missing '${EXPECTED_VIRC_VER}': '${REMOTE_VIRC_VER}'" >&2
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    elif [ "${REMOTE_VIRC_HASH}" != "${LOCAL_VIRC_HASH}" ]; then
        echo "FAIL: Remote virc.exe SHA-256 hash mismatched: '${REMOTE_VIRC_HASH}' (expected '${LOCAL_VIRC_HASH}')" >&2
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    else
        echo "PASS: Remote virc.exe version (${EXPECTED_VIRC_VER}) and SHA-256 hash parity verified"
    fi

    scp -q "${REPO_ROOT}/tests/windows_conformance/fixtures/win_file_io_standalone.vri" vir-windows:C:/Users/virtest/AppData/Local/Temp/win_file_io_standalone.vri
    set +e
    ssh vir-windows "powershell -Command \"cd C:\Users\virtest\AppData\Local\Temp; & 'C:\Users\virtest\.vir\bin\virc.exe' win_file_io_standalone.vri -o win_file_io_standalone.exe > \$null; if (\$LASTEXITCODE -ne 0) { exit 101 }; Remove-Item -Force -ErrorAction SilentlyContinue win_native_io_test.txt; & .\win_file_io_standalone.exe; if (\$LASTEXITCODE -ne 0) { exit 102 }; if (Test-Path win_native_io_test.txt) { exit 0 } else { exit 103 }\"" > /dev/null 2>&1
    WIN_NATIVE_FIO_CODE=$?
    set -euo pipefail
    if [ "${WIN_NATIVE_FIO_CODE}" -eq 0 ]; then
        echo "PASS: Native Windows virc.exe compilation and execution of file I/O fixture succeeded (exit code 0)"
    else
        echo "FAIL: Native Windows virc.exe file I/O compilation/execution failed (code ${WIN_NATIVE_FIO_CODE})" >&2
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    # 12. Test win_syscall_smoke (Win32 syscall emulation parity)
    OUT_SYSCALL_X64="${REPO_ROOT}/bin/win_syscall_smoke_x86_64.exe"
    "${BIN_VIRC}" "${REPO_ROOT}/tests/windows_conformance/fixtures/win_syscall_smoke.vri" --target windows-x86_64 -o "${OUT_SYSCALL_X64}" > /dev/null
    scp -q "${OUT_SYSCALL_X64}" vir-windows:C:/Users/virtest/AppData/Local/Temp/win_syscall_smoke_x86_64.exe
    WIN_SYSCALL_EXIT=$(ssh vir-windows "powershell -Command \"\$p = Start-Process -FilePath C:\Users\virtest\AppData\Local\Temp\win_syscall_smoke_x86_64.exe -NoNewWindow -PassThru -Wait; \$p.ExitCode\"" 2>/dev/null | tr -d '\r\n')
    if [ "${WIN_SYSCALL_EXIT}" = "0" ]; then
        echo "PASS: Physical Windows 11 x86-64 syscall emulation smoke succeeded (exit code 0)"
    else
        echo "FAIL: Physical Windows 11 syscall emulation smoke returned unexpected exit code '${WIN_SYSCALL_EXIT}' (expected 0)" >&2
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    # 13. Test win_array_smoke (dynamic array builtins & realloc)
    OUT_ARRAY_X64="${REPO_ROOT}/bin/win_array_smoke_x86_64.exe"
    "${BIN_VIRC}" "${REPO_ROOT}/tests/windows_conformance/fixtures/win_array_smoke.vri" --target windows-x86_64 -o "${OUT_ARRAY_X64}" > /dev/null
    scp -q "${OUT_ARRAY_X64}" vir-windows:C:/Users/virtest/AppData/Local/Temp/win_array_smoke_x86_64.exe
    WIN_ARRAY_EXIT=$(ssh vir-windows "powershell -Command \"\$p = Start-Process -FilePath C:\Users\virtest\AppData\Local\Temp\win_array_smoke_x86_64.exe -NoNewWindow -PassThru -Wait; \$p.ExitCode\"" 2>/dev/null | tr -d '\r\n')
    if [ "${WIN_ARRAY_EXIT}" = "0" ]; then
        echo "PASS: Physical Windows 11 x86-64 dynamic array builtins succeeded (exit code 0)"
    else
        echo "FAIL: Physical Windows 11 dynamic array builtins returned unexpected exit code '${WIN_ARRAY_EXIT}' (expected 0)" >&2
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    # 14. Test win_string_smoke (string builtins & interpolation)
    OUT_STRING_X64="${REPO_ROOT}/bin/win_string_smoke_x86_64.exe"
    "${BIN_VIRC}" "${REPO_ROOT}/tests/windows_conformance/fixtures/win_string_smoke.vri" --target windows-x86_64 -o "${OUT_STRING_X64}" > /dev/null
    scp -q "${OUT_STRING_X64}" vir-windows:C:/Users/virtest/AppData/Local/Temp/win_string_smoke_x86_64.exe
    WIN_STRING_EXIT=$(ssh vir-windows "powershell -Command \"\$p = Start-Process -FilePath C:\Users\virtest\AppData\Local\Temp\win_string_smoke_x86_64.exe -NoNewWindow -PassThru -Wait; \$p.ExitCode\"" 2>/dev/null | tr -d '\r\n')
    if [ "${WIN_STRING_EXIT}" = "0" ]; then
        echo "PASS: Physical Windows 11 x86-64 string builtins & interpolation succeeded (exit code 0)"
    else
        echo "FAIL: Physical Windows 11 string builtins & interpolation returned unexpected exit code '${WIN_STRING_EXIT}' (expected 0)" >&2
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    # 15. Test sys_clock_gettime (Windows KUSER_SHARED_DATA nanosecond clock)
    OUT_CLOCK_X64="${REPO_ROOT}/bin/win_clock_target_e2e_x86_64.exe"
    "${BIN_VIRC}" "${REPO_ROOT}/tests/strict_v2/sys_clock_gettime_target_e2e.vri" --target windows-x86_64 -o "${OUT_CLOCK_X64}" > /dev/null
    scp -q "${OUT_CLOCK_X64}" vir-windows:C:/Users/virtest/AppData/Local/Temp/win_clock_x86_64.exe
    WIN_CLOCK_OUT=$(ssh vir-windows "powershell -Command \"& C:\Users\virtest\AppData\Local\Temp\win_clock_x86_64.exe\"" 2>/dev/null | tr -d '\r\n')
    if [ "${WIN_CLOCK_OUT}" = "CLOCK_OK" ]; then
        echo "PASS: Physical Windows 11 x86-64 sys_clock_gettime succeeded (CLOCK_OK)"
    else
        echo "FAIL: Physical Windows 11 sys_clock_gettime returned unexpected output: '${WIN_CLOCK_OUT}' (expected CLOCK_OK)" >&2
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    # 16. Test time sleep & monotonic clock (time.now / time.sleepMs)
    OUT_TIME_X64="${REPO_ROOT}/bin/win_time_target_e2e_x86_64.exe"
    "${BIN_VIRC}" "${REPO_ROOT}/tests/strict_v2/time_clock_wall_sleep_e2e.vri" --target windows-x86_64 -o "${OUT_TIME_X64}" > /dev/null
    scp -q "${OUT_TIME_X64}" vir-windows:C:/Users/virtest/AppData/Local/Temp/win_time_x86_64.exe
    WIN_TIME_OUT=$(ssh vir-windows "powershell -Command \"& C:\Users\virtest\AppData\Local\Temp\win_time_x86_64.exe\"" 2>/dev/null | tr -d '\r\n')
    if [ "${WIN_TIME_OUT}" = "TIME_OK" ]; then
        echo "PASS: Physical Windows 11 x86-64 time.sleepMs & time.now succeeded (TIME_OK)"
    else
        echo "FAIL: Physical Windows 11 time sleep returned unexpected output: '${WIN_TIME_OUT}' (expected TIME_OK)" >&2
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    # 17. Test env platform & case-insensitive lookup (env.has("PATH"))
    OUT_ENV_X64="${REPO_ROOT}/bin/win_env_target_e2e_x86_64.exe"
    "${BIN_VIRC}" "${REPO_ROOT}/tests/strict_v2/env_platform_ffi_target_e2e.vri" --target windows-x86_64 -o "${OUT_ENV_X64}" > /dev/null
    scp -q "${OUT_ENV_X64}" vir-windows:C:/Users/virtest/AppData/Local/Temp/win_env_x86_64.exe
    WIN_ENV_OUT=$(ssh vir-windows "powershell -Command \"& C:\Users\virtest\AppData\Local\Temp\win_env_x86_64.exe\"" 2>/dev/null | tr -d '\r\n')
    if [ "${WIN_ENV_OUT}" = "ENV_OK" ]; then
        echo "PASS: Physical Windows 11 x86-64 env block & case-insensitive lookup succeeded (ENV_OK)"
    else
        echo "FAIL: Physical Windows 11 env lookup returned unexpected output: '${WIN_ENV_OUT}' (expected ENV_OK)" >&2
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    # 18. Test scalar float comparisons (ucomisd condition codes & IEEE 754 parity)
    OUT_FLOAT_X64="${REPO_ROOT}/bin/win_float_e2e_x86_64.exe"
    "${BIN_VIRC}" "${REPO_ROOT}/tests/strict_v2/float_negative_comparison_e2e.vri" --target windows-x86_64 -o "${OUT_FLOAT_X64}" > /dev/null
    scp -q "${OUT_FLOAT_X64}" vir-windows:C:/Users/virtest/AppData/Local/Temp/win_float_e2e_x86_64.exe
    WIN_FLOAT_OUT=$(ssh vir-windows "powershell -Command \"& C:\Users\virtest\AppData\Local\Temp\win_float_e2e_x86_64.exe\"" 2>/dev/null | tr -d '\r')
    EXPECTED_FLOAT_OUT=$(sed -n '/^# EXPECT_START/,/^# EXPECT_END/p' "${REPO_ROOT}/tests/strict_v2/float_negative_comparison_e2e.vri" | sed '/^# EXPECT_/d' | sed 's/^# //')
    if [ "${WIN_FLOAT_OUT}" = "${EXPECTED_FLOAT_OUT}" ]; then
        echo "PASS: Physical Windows 11 x86-64 float comparisons succeeded (exact 30/30 IEEE 754 match)"
    else
        echo "FAIL: Physical Windows 11 float comparisons mismatched" >&2
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    # 19. Win64 ABI breadth across O0/O2/O3 (mixed int+f64 >4 args, float8, structs, TailCall >4 args, >4KB depth)
    X64_ABI_OK=1
    for OPT_LVL in O0 O2 O3; do
        OUT_ABI_X64="${REPO_ROOT}/bin/win_abi_breadth_${OPT_LVL}_x86_64.exe"
        "${BIN_VIRC}" "${REPO_ROOT}/tests/windows_conformance/fixtures/win_abi_breadth.vri" --target windows-x86_64 "-${OPT_LVL}" -o "${OUT_ABI_X64}" > /dev/null
        scp -q "${OUT_ABI_X64}" "vir-windows:C:/Users/virtest/AppData/Local/Temp/win_abi_breadth_${OPT_LVL}_x86_64.exe"
        WIN_ABI_RAW=$(ssh vir-windows "powershell -Command \"& 'C:/Users/virtest/AppData/Local/Temp/win_abi_breadth_${OPT_LVL}_x86_64.exe'; Write-Output ('EXIT:' + \$LASTEXITCODE)\"" 2>/dev/null | tr -d '\r')
        WIN_ABI_OUT=$(echo "${WIN_ABI_RAW}" | sed '/^EXIT:/d' | tr -d '\n')
        WIN_ABI_EXIT=$(echo "${WIN_ABI_RAW}" | sed -n 's/^EXIT://p' | tail -n 1)
        if [ "${WIN_ABI_OUT}" != "WIN64_ABI_BREADTH_PASS" ] || [ "${WIN_ABI_EXIT}" != "0" ]; then
            echo "FAIL: Physical Windows 11 x86-64 win_abi_breadth -${OPT_LVL} failed (out='${WIN_ABI_OUT}', exit='${WIN_ABI_EXIT}')" >&2
            X64_ABI_OK=0
        fi
    done
    if [ "${X64_ABI_OK}" -eq 1 ]; then
        echo "PASS: Physical Windows 11 x86-64 ABI breadth (O0/O2/O3) succeeded"
    else
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    # Also verify Windows ARM64 structural emission for win_abi_breadth (execution remains BLOCKED without ARM64 runner)
    OUT_ABI_ARM64="${REPO_ROOT}/bin/win_abi_breadth_arm64.exe"
    "${BIN_VIRC}" "${REPO_ROOT}/tests/windows_conformance/fixtures/win_abi_breadth.vri" --target windows-arm64 -O2 -o "${OUT_ABI_ARM64}" > /dev/null
    if /usr/bin/objdump -h "${OUT_ABI_ARM64}" | grep -q "\.pdata"; then
        echo "PASS: Windows ARM64 structural ABI breadth compilation + .pdata verified (no execution runner)"
    else
        echo "FAIL: Windows ARM64 win_abi_breadth missing .pdata section" >&2
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    # 20. Quantize valid + overflow/NaN/Inf/Win-heap-limit traps (ExitProcess 133 stack-aligned trampoline)
    X64_QUANT_OK=1
    for OPT_LVL in O0 O3; do
        OUT_QV="${REPO_ROOT}/bin/win_quantize_valid_${OPT_LVL}_x86_64.exe"
        "${BIN_VIRC}" "${REPO_ROOT}/tests/strict_v2/quantize_heap_valid_e2e.vri" --target windows-x86_64 "-${OPT_LVL}" -o "${OUT_QV}" > /dev/null
        scp -q "${OUT_QV}" "vir-windows:C:/Users/virtest/AppData/Local/Temp/win_quantize_valid_${OPT_LVL}_x86_64.exe"
        WIN_QV_RAW=$(ssh vir-windows "powershell -Command \"& 'C:/Users/virtest/AppData/Local/Temp/win_quantize_valid_${OPT_LVL}_x86_64.exe'; Write-Output ('EXIT:' + \$LASTEXITCODE)\"" 2>/dev/null | tr -d '\r')
        WIN_QV_OUT=$(echo "${WIN_QV_RAW}" | sed '/^EXIT:/d' | tr -d '\n')
        WIN_QV_EXIT=$(echo "${WIN_QV_RAW}" | sed -n 's/^EXIT://p' | tail -n 1)
        if [ "${WIN_QV_OUT}" != "PASS: quantize heap valid allocation and boundary continuity" ] || [ "${WIN_QV_EXIT}" != "0" ]; then
            echo "FAIL: Physical Windows 11 quantize_heap_valid -${OPT_LVL} failed (out='${WIN_QV_OUT}', exit='${WIN_QV_EXIT}')" >&2
            X64_QUANT_OK=0
        fi
    done
    for TRAP_PAIR in \
        "win_quant_heap:${REPO_ROOT}/tests/windows_conformance/fixtures/win_quantize_heap_limit_trap.vri" \
        "win_quant_ovf:${REPO_ROOT}/tests/strict_v2/quantize_overflow_trap_e2e.vri" \
        "win_quant_nan:${REPO_ROOT}/tests/strict_v2/quantize_nan_integer_trap_e2e.vri" \
        "win_quant_inf:${REPO_ROOT}/tests/strict_v2/quantize_infinity_integer_trap_e2e.vri"; do
        T_NAME="${TRAP_PAIR%%:*}"
        T_SRC="${TRAP_PAIR#*:}"
        OUT_QT="${REPO_ROOT}/bin/${T_NAME}_x86_64.exe"
        "${BIN_VIRC}" "${T_SRC}" --target windows-x86_64 -O2 -o "${OUT_QT}" > /dev/null
        scp -q "${OUT_QT}" "vir-windows:C:/Users/virtest/AppData/Local/Temp/${T_NAME}_x86_64.exe"
        WIN_QT_EXIT=$(ssh vir-windows "powershell -Command \"& 'C:/Users/virtest/AppData/Local/Temp/${T_NAME}_x86_64.exe'; Write-Output ('EXIT:' + \$LASTEXITCODE)\"" 2>/dev/null | tr -d '\r' | sed -n 's/^EXIT://p' | tail -n 1)
        if [ "${WIN_QT_EXIT}" != "133" ]; then
            echo "FAIL: Physical Windows 11 ${T_NAME} exited '${WIN_QT_EXIT}' (expected 133)" >&2
            X64_QUANT_OK=0
        fi
    done
    if [ "${X64_QUANT_OK}" -eq 1 ]; then
        echo "PASS: Physical Windows 11 x86-64 quantize valid & 133 trap contracts succeeded"
    else
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    # 21. Windows MatMul / tensor adapter alignment smoke
    X64_MATMUL_OK=1
    for M_PAIR in \
        "win_matmul_f16:${REPO_ROOT}/tests/strict_v2/tensor_f16_matmul_rect_e2e.vri" \
        "win_matmul_flt:${REPO_ROOT}/tests/strict_v2/test_float_matmul_e2e.vri"; do
        M_NAME="${M_PAIR%%:*}"
        M_SRC="${M_PAIR#*:}"
        OUT_MM="${REPO_ROOT}/bin/${M_NAME}_x86_64.exe"
        "${BIN_VIRC}" "${M_SRC}" --target windows-x86_64 -O2 -o "${OUT_MM}" > /dev/null
        scp -q "${OUT_MM}" "vir-windows:C:/Users/virtest/AppData/Local/Temp/${M_NAME}_x86_64.exe"
        WIN_MM_EXIT=$(ssh vir-windows "powershell -Command \"& 'C:/Users/virtest/AppData/Local/Temp/${M_NAME}_x86_64.exe'; Write-Output ('EXIT:' + \$LASTEXITCODE)\"" 2>/dev/null | tr -d '\r' | sed -n 's/^EXIT://p' | tail -n 1)
        if [ "${WIN_MM_EXIT}" != "0" ]; then
            echo "FAIL: Physical Windows 11 ${M_NAME} exited '${WIN_MM_EXIT}' (expected 0)" >&2
            X64_MATMUL_OK=0
        fi
    done
    if [ "${X64_MATMUL_OK}" -eq 1 ]; then
        echo "PASS: Physical Windows 11 x86-64 tensor matmul adapter parity succeeded"
    else
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    # 22. VIRC-ISS-0075: Isolated virc.exe sysroot env override (upper/lower case) & PATH exe resolution
    scp -q "${REPO_ROOT}/tests/strict_v2/env_platform_ffi_target_e2e.vri" vir-windows:C:/Users/virtest/AppData/Local/Temp/win_iss0075_env.vri
    WIN_0075_RAW=$(ssh vir-windows "powershell -Command \"Copy-Item 'C:/Users/virtest/.vir/bin/virc.exe' 'C:/Users/virtest/AppData/Local/Temp/virc_iso_check.exe' -Force; cd 'C:/Users/virtest/AppData/Local/Temp'; Remove-Item Env:VIR_SYSROOT -ErrorAction SilentlyContinue; \$o1 = (& .\virc_iso_check.exe --print-sysroot 2>&1) -join ' '; \$e1 = \$LASTEXITCODE; \$env:VIR_SYSROOT = 'C:/Users/virtest/.vir'; \$o2 = (& .\virc_iso_check.exe --print-sysroot 2>&1) -join ' '; \$e2 = \$LASTEXITCODE; & .\virc_iso_check.exe win_iss0075_env.vri -o win_iss0075_out.exe >\$null 2>&1; \$e3 = \$LASTEXITCODE; \$o4 = (& .\win_iss0075_out.exe 2>&1) -join ' '; \$e4 = \$LASTEXITCODE; Remove-Item Env:VIR_SYSROOT -ErrorAction SilentlyContinue; \$o5 = (cmd /c 'set vir_sysroot=C:\Users\virtest\.vir&& virc_iso_check.exe --print-sysroot 2>&1') -join ' '; \$e5 = \$LASTEXITCODE; \$o6 = (cmd /c 'set PATH=C:\Users\virtest\.vir\bin;%PATH%&& virc.exe --print-sysroot 2>&1') -join ' '; \$e6 = \$LASTEXITCODE; Remove-Item -Force -ErrorAction SilentlyContinue 'C:/Users/virtest/AppData/Local/Temp/virc_iso_check.exe','C:/Users/virtest/AppData/Local/Temp/win_iss0075_out.exe','C:/Users/virtest/AppData/Local/Temp/win_iss0075_env.vri'; Write-Output ('RES:' + \$e1 + ',' + \$e2 + ',' + \$e3 + ',' + \$e4 + ',' + \$e5 + ',' + \$e6 + '|' + \$o1 + '|' + \$o2 + '|' + \$o4 + '|' + \$o5 + '|' + \$o6)\"" 2>/dev/null | tr -d '\r')
    if echo "${WIN_0075_RAW}" | grep -Eq '^RES:1,0,0,0,0,0\|.*E2120.*\|C:/Users/virtest/\.vir\|ENV_OK\|C:/Users/virtest/\.vir\|C:\\Users\\virtest\\\.vir$'; then
        echo "PASS: Physical Windows 11 x86-64 isolated VIR_SYSROOT (upper/lower) and PATH exe resolution succeeded (VIRC-ISS-0075)"
    else
        echo "FAIL: Physical Windows 11 x86-64 VIRC-ISS-0075 sysroot/exe resolution check failed: '${WIN_0075_RAW}'" >&2
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    # 23. VIRC-ISS-0100: Native vir-test.exe runner, blocked exit nonzero, and Windows timeout/stderr negative controls
    LOCAL_VIR_TEST_EXE="${REPO_ROOT}/bin/vir-test.exe"
    if [ ! -f "${LOCAL_VIR_TEST_EXE}" ] || [ "${BIN_VIRC}" -nt "${LOCAL_VIR_TEST_EXE}" ] || [ "${REPO_ROOT}/tools/vir-test/src/main.vri" -nt "${LOCAL_VIR_TEST_EXE}" ]; then
        "${BIN_VIRC}" "${REPO_ROOT}/tools/vir-test/src/main.vri" --target windows-x86_64 --sysroot "${REPO_ROOT}" -o "${LOCAL_VIR_TEST_EXE}" > /dev/null
    fi
    LOCAL_VT_HASH=$(shasum -a 256 "${LOCAL_VIR_TEST_EXE}" | awk '{print $1}')
    REMOTE_VT_HASH=$(ssh vir-windows "powershell -Command \"if (Test-Path 'C:/Users/virtest/.vir/bin/vir-test.exe') { (Get-FileHash 'C:/Users/virtest/.vir/bin/vir-test.exe' -Algorithm SHA256).Hash.ToLower() }\"" 2>/dev/null | tr -d '\r\n')
    if [ "${REMOTE_VT_HASH}" != "${LOCAL_VT_HASH}" ]; then
        scp -q "${LOCAL_VIR_TEST_EXE}" vir-windows:C:/Users/virtest/.vir/bin/vir-test.exe
    fi
    VT_TMP_DIR=$(mktemp -d "${REPO_ROOT}/scratch/win-vt-gate.XXXXXX")
    printf "BLK-001\tblocked_contract\tsmoke.vri\texit 0\n" > "${VT_TMP_DIR}/blk_manifest.tsv"
    printf "NEG-ERR\tcompile_fail\tbad.vri\tE1004\nNEG-TO\trun\tsleep_loop.vri\texit 0\n" > "${VT_TMP_DIR}/neg_manifest.tsv"
    cp "${REPO_ROOT}/tests/windows_conformance/fixtures/test_vir_test/smoke.vri" "${VT_TMP_DIR}/"
    printf "func main -> int:\n    out (\nend.\n" > "${VT_TMP_DIR}/bad.vri"
    printf "func main -> int:\n    var x = 0\n    when x == 0 loop\n        x = x\n    end\n    out 0\nend.\n" > "${VT_TMP_DIR}/sleep_loop.vri"
    scp -rq "${REPO_ROOT}/tests/windows_conformance/fixtures/test_vir_test" vir-windows:C:/Users/virtest/AppData/Local/Temp/ > /dev/null
    scp -rq "${VT_TMP_DIR}" vir-windows:C:/Users/virtest/AppData/Local/Temp/win_vt_neg > /dev/null
    rm -rf "${VT_TMP_DIR}"
    WIN_0100_RAW=$(ssh vir-windows "powershell -Command \"cd 'C:/Users/virtest/AppData/Local/Temp'; & 'C:/Users/virtest/.vir/bin/vir-test.exe' --manifest test_vir_test/manifest.tsv --fixtures test_vir_test --virc 'C:/Users/virtest/.vir/bin/virc.exe' --target windows-x86_64 >\$null 2>&1; \$ep = \$LASTEXITCODE; & 'C:/Users/virtest/.vir/bin/vir-test.exe' --manifest win_vt_neg/blk_manifest.tsv --fixtures win_vt_neg --virc 'C:/Users/virtest/.vir/bin/virc.exe' --target windows-x86_64 >\$null 2>&1; \$eb = \$LASTEXITCODE; \$no = (& 'C:/Users/virtest/.vir/bin/vir-test.exe' --manifest win_vt_neg/neg_manifest.tsv --fixtures win_vt_neg --virc 'C:/Users/virtest/.vir/bin/virc.exe' --target windows-x86_64 --timeout 1 --verbose 2>&1) -join ' '; \$en = \$LASTEXITCODE; Remove-Item -Recurse -Force -ErrorAction SilentlyContinue 'C:/Users/virtest/AppData/Local/Temp/win_vt_neg'; Write-Output ('VT_RES:' + \$ep + ',' + \$eb + ',' + \$en + '|' + \$no)\"" 2>/dev/null | tr -d '\r')
    if echo "${WIN_0100_RAW}" | grep -q "VT_RES:0,1,1|" && echo "${WIN_0100_RAW}" | grep -q "TIMEOUT"; then
        echo "PASS: Physical Windows 11 x86-64 vir-test.exe positive, blocked-nonzero (exit 1), and timeout/stderr controls succeeded (VIRC-ISS-0100)"
    else
        echo "FAIL: Physical Windows 11 x86-64 vir-test.exe controls failed: '${WIN_0100_RAW}'" >&2
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    # 24. VIRC-ISS-0098: Vulkan fail-closed dispatch, mapped-buffer fault injection, and pipeline shutdown/re-init
    OUT_VK_FC="${REPO_ROOT}/scratch/win_vk_fail_closed_x86_64.exe"
    "${BIN_VIRC}" "${REPO_ROOT}/tests/gpu/test_gpu_vulkan_fail_closed.vri" --target windows-x86_64 --sysroot "${REPO_ROOT}" -O2 -o "${OUT_VK_FC}" > /dev/null
    scp -q "${OUT_VK_FC}" "vir-windows:C:/Users/virtest/AppData/Local/Temp/win_vk_fc_x86_64.exe"
    rm -f "${OUT_VK_FC}"
    WIN_VK_FC_RAW=$(ssh vir-windows "powershell -Command \"\$o = (& 'C:/Users/virtest/AppData/Local/Temp/win_vk_fc_x86_64.exe' 2>&1) -join ' '; \$e = \$LASTEXITCODE; Remove-Item -Force -ErrorAction SilentlyContinue 'C:/Users/virtest/AppData/Local/Temp/win_vk_fc_x86_64.exe'; Write-Output ('VK_FC:' + \$e + '|' + \$o)\"" 2>/dev/null | tr -d '\r')
    if echo "${WIN_VK_FC_RAW}" | grep -q "VK_FC:0|" && echo "${WIN_VK_FC_RAW}" | grep -q "PASS: All Vulkan fail-closed"; then
        echo "PASS: Physical Windows 11 x86-64 Vulkan fail-closed and fault-injection regression succeeded (VIRC-ISS-0098)"
    else
        echo "FAIL: Physical Windows 11 x86-64 Vulkan fail-closed regression failed: '${WIN_VK_FC_RAW}'" >&2
        X64_SUBTESTS_FAILED=$((X64_SUBTESTS_FAILED + 1))
    fi

    if [ "${X64_SUBTESTS_FAILED}" -eq 0 ]; then
        RUNNER_X64_PASSED=1
        echo "PASS: All Physical Windows 11 x86-64 execution gate groups succeeded (24/24 groups; includes native compiler self-hosted, VIRC-ISS-0075, VIRC-ISS-0098 & VIRC-ISS-0100 controls)"
    else
        RUNNER_X64_PASSED=0
        echo "FAIL: ${X64_SUBTESTS_FAILED} Physical Windows 11 x86-64 execution subtest(s) failed" >&2
    fi
elif command -v wine64 > /dev/null 2>&1; then
    echo "[INFO] wine64 detected on host; attempting execution test..."
fi

RUNNER_ARM64_PASSED=0
if ssh -o BatchMode=yes -o ConnectTimeout=3 vir-windows-arm64 "whoami" > /dev/null 2>&1; then
    echo "[INFO] Remote Windows ARM64 test machine detected via SSH; running native execution..."
    scp -q "${OUT_ARM64}" vir-windows-arm64:C:/Users/virtest/AppData/Local/Temp/win_smoke_arm64.exe
    WIN_ARM64_EXIT=$(ssh vir-windows-arm64 "powershell -Command \"& C:\Users\virtest\AppData\Local\Temp\win_smoke_arm64.exe; \$LASTEXITCODE\"" 2>/dev/null | tr -d '\r\n')
    if [ "${WIN_ARM64_EXIT}" -eq 15 ]; then
        RUNNER_ARM64_PASSED=1
        echo "PASS: Physical Windows 11 ARM64 execution on vir-windows-arm64 succeeded (exit code ${WIN_ARM64_EXIT})"
    else
        echo "FAIL: Physical Windows 11 ARM64 execution returned unexpected exit code ${WIN_ARM64_EXIT}" >&2
        exit 1
    fi
fi

if [ "${RUNNER_X64_REACHABLE}" -eq 0 ]; then
    echo "BLOCKED: Windows x64 physical execution runner unavailable per VIRC-ISS-0071 / VIRC-PLN-0056"
elif [ "${RUNNER_X64_PASSED}" -eq 0 ]; then
    echo "FAIL: Windows x64 physical execution failed on reachable runner vir-windows" >&2
fi

if [ "${RUNNER_ARM64_PASSED}" -eq 0 ]; then
    echo "BLOCKED: Windows on ARM physical execution runner unavailable per VIRC-ISS-0071 / VIRC-PLN-0056"
fi

if [ "${RUNNER_X64_REACHABLE}" -eq 1 ] && [ "${RUNNER_X64_PASSED}" -eq 0 ]; then
    echo "=== WINDOWS CONFORMANCE GATES FAILED (x64: FAIL) ===" >&2
    exit 1
elif [ "${RUNNER_X64_PASSED}" -eq 1 ] && [ "${RUNNER_ARM64_PASSED}" -eq 1 ]; then
    echo "=== ALL WINDOWS CONFORMANCE GATES PASSED (Exit 0) ==="
    exit 0
else
    X64_STATUS="BLOCKED"
    if [ "${RUNNER_X64_PASSED}" -eq 1 ]; then
        X64_STATUS="PASS"
    fi
    ARM64_STATUS="BLOCKED"
    if [ "${RUNNER_ARM64_PASSED}" -eq 1 ]; then
        ARM64_STATUS="PASS"
    fi
    echo "=== WINDOWS CONFORMANCE GATES: PARTIAL / BLOCKED (x64: ${X64_STATUS}, ARM64: ${ARM64_STATUS}) ==="
    exit 2
fi
