#!/bin/bash
# VIRC-ISS-0120: Regression gate verifying portable DT_NEEDED matching across
# GNU binutils objdump padding, LLVM objdump two-space padding, and negative controls.
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT_DIR"

GATE="$ROOT_DIR/tests/backend_convergence/test_elf_dynamic_ffi.sh"
GNU_HEADER="$ROOT_DIR/docs/evidence/acceptance-2026-11-26/linux-arm64-runtime/bin/ffi-bind_c-O0.elf.headers"
WORK=$(mktemp -d "${TMPDIR:-/tmp}/vir-elf-needed-oracle.XXXXXX")
trap 'rm -rf "$WORK"' EXIT

# 1. Real GNU binutils objdump header (Debian 13 aarch64 evidence)
test -f "$GNU_HEADER"
bash "$GATE" --check-needed-file "$GNU_HEADER" "libc.so.6"
bash "$GATE" --check-needed-file "$GNU_HEADER" "libm.so.6"
if bash "$GATE" --check-needed-file "$GNU_HEADER" "libc.so.6.evil"; then
    echo "FAIL: accepted suffix lookalike against real GNU objdump header" >&2
    exit 1
fi
if bash "$GATE" --check-needed-file "$GNU_HEADER" "libz.so.1"; then
    echo "FAIL: accepted missing library against real GNU objdump header" >&2
    exit 1
fi

# 2. LLVM objdump two-space padding and tab-padded formatting
cat > "$WORK/llvm.headers" <<'EOF'
Dynamic Section:
  NEEDED  libc.so.6
  NEEDED	libvirffi0084.so
  SONAME  libfake.so.1
  NEEDED  libc.so.6.evil
  NEEDED  libc.so.6 trailing_token
EOF

bash "$GATE" --check-needed-file "$WORK/llvm.headers" "libc.so.6"
bash "$GATE" --check-needed-file "$WORK/llvm.headers" "libvirffi0084.so"

# 3. Negative controls: wrong tag, prefix/substring/suffix lookalikes, trailing tokens
for bad in "libfake.so.1" "libc.so" "bc.so.6" "libvirffi0084" "libc.so.6 trailing_token" "libmissing.so"; do
    if bash "$GATE" --check-needed-file "$WORK/llvm.headers" "$bad"; then
        echo "FAIL: accepted invalid DT_NEEDED library '$bad'" >&2
        exit 1
    fi
done

# 4. Suffix-only file must not match shorter prefix
cat > "$WORK/suffix_only.headers" <<'EOF'
Dynamic Section:
  NEEDED               libc.so.6.evil
  NEEDED               my_libc.so.6
EOF
if bash "$GATE" --check-needed-file "$WORK/suffix_only.headers" "libc.so.6"; then
    echo "FAIL: accepted prefix/suffix lookalike as exact libc.so.6" >&2
    exit 1
fi

# Additional exact-token controls: duplicate rows, tabs and regex-like names.
printf 'Dynamic Section:\n\tNEEDED\tlibwith.+[brackets].so\n  NEEDED libc.so.6\n  NEEDED libc.so.6\n' > "$WORK/adversarial.headers"
bash "$GATE" --check-needed-file "$WORK/adversarial.headers" 'libwith.+[brackets].so'
bash "$GATE" --check-needed-file "$WORK/adversarial.headers" 'libc.so.6'
for bad in 'libwithZzzb.so' 'libwith' 'libc.so.6.evil'; do
    if bash "$GATE" --check-needed-file "$WORK/adversarial.headers" "$bad"; then
        echo "FAIL: accepted regex/substring lookalike '$bad'" >&2
        exit 1
    fi
done
printf 'Dynamic Section:\n  SONAME libc.so.6\n  NEEDED libc.so.6 extra\n' > "$WORK/malformed.headers"
if bash "$GATE" --check-needed-file "$WORK/malformed.headers" 'libc.so.6'; then
    echo 'FAIL: SONAME/trailing-token row counted as an exact NEEDED row' >&2
    exit 1
fi

echo "PASS: ELF DT_NEEDED oracle accepts GNU/LLVM padding and rejects non-exact names (VIRC-ISS-0120)"
