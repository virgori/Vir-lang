#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
gate="$root/tests/test_no_raw_struct_offsets.sh"
mkdir "$work/empty" "$work/source"
if bash "$gate" --scan-dir "$work/empty" > "$work/empty.log" 2>&1; then
    echo "FAIL: empty source set accepted"; exit 1
fi
cat > "$work/source/fixture.vri" <<'EOF'
# native_read_i64(pointer, 8) is a comment.
##
native_write_i64(pointer, 8, value) is a block comment.
##
func textOnly:
    let text = "native_read_i64(pointer, 16)"
    print(text)
end.
EOF
bash "$gate" --scan-dir "$work/source"
cat >> "$work/source/fixture.vri" <<'EOF'
func actualRead(pointer: int) -> int:
    out native_read_i64(pointer, 8)
end.
EOF
if bash "$gate" --scan-dir "$work/source" > "$work/read.log" 2>&1; then
    echo "FAIL: real raw-offset read escaped scanner"; exit 1
fi
grep -Fq 'native_read_i64(pointer, 8)' "$work/read.log"
cat > "$work/source/fixture.vri" <<'EOF'
func actualWrite(pointer: int, value: int):
    native_write_i64(pointer, 8, value)
end.
EOF
if bash "$gate" --scan-dir "$work/source" > "$work/write.log" 2>&1; then
    echo "FAIL: real raw-offset write escaped scanner"; exit 1
fi
grep -Fq 'native_write_i64(pointer, 8, value)' "$work/write.log"
echo 'PASS: raw-offset oracle ignores comment/string decoys, rejects real calls and empty selections'
