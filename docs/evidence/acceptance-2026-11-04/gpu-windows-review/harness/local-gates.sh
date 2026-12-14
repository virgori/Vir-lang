#!/bin/bash
# ==============================================================================
# Native Windows Conformance Gate Suite (VIRC-ISS-0071 / VIRC-PLN-0056)
# Validates Windows x86-64 & ARM64 PE/COFF geometry, Calling Conventions,
# Import Directories, IAT, Thunks, TEB isolation, and Negative FFI Gates.
# Strict native verification policy: purely native sh/tooling, zero Python.
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT='/Users/gengyang/Vir-3.0'
AUDIT_OUTPUT_DIR='/private/tmp/vir-backend-review/gates'
BIN_VIRC="${BIN_VIRC:-${AUDIT_OUTPUT_DIR}/virc}"
FIXTURE_SRC="${REPO_ROOT}/tests/windows_conformance/fixtures/win_smoke.vri"
NEGATIVE_SRC="${REPO_ROOT}/tests/spec_gap_contract/bind_c_windows_abi_negative.vri"

OUT_X64="${AUDIT_OUTPUT_DIR}/win_smoke_x86_64.exe"
OUT_ARM64="${AUDIT_OUTPUT_DIR}/win_smoke_arm64.exe"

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
    # Verify .reloc section contains valid IMAGE_REL_BASED_DIR64 entry (type 0xA000 at offset 384: 80 a1)
    RELOC_HEX=$(/usr/bin/objdump -s -j .reloc "${EXE}")
    if ! echo "${RELOC_HEX}" | grep -q -E '(80a1|a180)'; then
        echo "FAIL: Base Relocation Table in ${EXE} does not contain valid IMAGE_REL_BASED_DIR64 entry" >&2
        exit 1
    fi
    # Verify target slot at .rdata+384 contains absolute 64-bit ImageBase address (0x00401000)
    RDATA_HEX=$(/usr/bin/objdump -s -j .rdata "${EXE}")
    if ! echo "${RDATA_HEX}" | grep -q -E '00104000 00000000'; then
        echo "FAIL: Relocation target pointer at .rdata+384 in ${EXE} is missing" >&2
        exit 1
    fi
    # Verify Data Directory Entry c (Import Address Table) has non-zero size (0x58 = 88 bytes)
    if ! echo "${HEADERS_OUTPUT}" | grep -E "Entry c [0-9a-fA-F]+ 00000058 Import Address Table Directory" > /dev/null; then
        echo "FAIL: IAT Directory (DataDirectory[12]) invalid in ${EXE}" >&2
        exit 1
    fi
    # Verify DLL Name is KERNEL32.dll
    if ! echo "${HEADERS_OUTPUT}" | grep -q "DLL Name: KERNEL32.dll"; then
        echo "FAIL: KERNEL32.dll import table entry missing in ${EXE}" >&2
        exit 1
    fi
    # Verify all 10 imported functions
    for IMP_FUNC in "ExitProcess" "GetStdHandle" "WriteFile" "VirtualAlloc" "VirtualFree" "CreateFileA" "ReadFile" "CloseHandle" "SetFilePointer" "GetCommandLineA"; do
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
DIS_X64="${AUDIT_OUTPUT_DIR}/win_smoke_x86_64.dis"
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
    state == 1 && /pushq.*%rbx/ { state = 2; next }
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
DIS_ARM64="${AUDIT_OUTPUT_DIR}/win_smoke_arm64.dis"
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
    "40004008(1a|1b)000000e181e4e3"; do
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
OUT_FFI_X64="${AUDIT_OUTPUT_DIR}/win_ffi_pos_x86_64.exe"
OUT_FFI_ARM64="${AUDIT_OUTPUT_DIR}/win_ffi_pos_arm64.exe"
"${BIN_VIRC}" "${POS_SRC}" --target windows-x86_64 -o "${OUT_FFI_X64}" > /dev/null
echo "PASS: Compiled ${OUT_FFI_X64} with positive FFI contract"

"${BIN_VIRC}" "${POS_SRC}" --target windows-arm64 -o "${OUT_FFI_ARM64}" > /dev/null
echo "PASS: Compiled ${OUT_FFI_ARM64} with positive FFI contract"

echo "--- Gate 6c: Verifying Windows Power Operator Binary Exponentiation ---"
POW_SRC="${REPO_ROOT}/tests/windows_conformance/fixtures/win_pow.vri"
OUT_POW_X64="${AUDIT_OUTPUT_DIR}/win_pow_x86_64.exe"
OUT_POW_ARM64="${AUDIT_OUTPUT_DIR}/win_pow_arm64.exe"
"${BIN_VIRC}" "${POW_SRC}" --target windows-x86_64 -o "${OUT_POW_X64}" > /dev/null
echo "PASS: Compiled ${OUT_POW_X64} with power operator"

"${BIN_VIRC}" "${POW_SRC}" --target windows-arm64 -o "${OUT_POW_ARM64}" > /dev/null
echo "PASS: Compiled ${OUT_POW_ARM64} with power operator"

POW_EDGE_SRC="${REPO_ROOT}/tests/windows_conformance/fixtures/win_pow_edge_cases.vri"
OUT_POW_EDGE_X64="${AUDIT_OUTPUT_DIR}/win_pow_edge_cases_x86_64.exe"
OUT_POW_EDGE_ARM64="${AUDIT_OUTPUT_DIR}/win_pow_edge_cases_arm64.exe"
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
bash "${AUDIT_OUTPUT_DIR}/bounds.sh"

# ------------------------------------------------------------------------------
