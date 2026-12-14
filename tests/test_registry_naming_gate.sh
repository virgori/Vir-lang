#!/bin/bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT_DIR"

work=$(mktemp -d "$ROOT_DIR/scratch/registry-naming-check.XXXXXX")
cleanup() {
    rm -rf "$work"
}
trap cleanup EXIT

# 1. Base check on all production registry documents
python3 tools/check_registry_naming.py

# 2. Seeded violation: canonical API ID containing snake_case
cat > "$work/seeded_id_violation.md" << 'EOF'
## API

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `sample_id` | `sampleSym` | `sampleSym() -> void` | stable |
EOF

if python3 tools/check_registry_naming.py "$work/seeded_id_violation.md" > "$work/out1.log" 2>&1; then
    echo "FAIL: expected seeded API ID violation to be rejected" >&2
    exit 1
fi
grep -Fq "Canonical API ID contains snake_case: 'sample_id'" "$work/out1.log"

# 3. Seeded violation: canonical symbol containing snake_case
cat > "$work/seeded_sym_violation.md" << 'EOF'
## API

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `sample.func` | `sample_sym` | `sample_sym() -> void` | stable |
EOF

if python3 tools/check_registry_naming.py "$work/seeded_sym_violation.md" > "$work/out2.log" 2>&1; then
    echo "FAIL: expected seeded symbol violation to be rejected" >&2
    exit 1
fi
grep -Fq "Canonical API symbol contains snake_case: 'sample_sym'" "$work/out2.log"

# 4. Seeded violation: canonical parameter containing snake_case
cat > "$work/seeded_param_violation.md" << 'EOF'
## `sample.func`

<!--
id: sample.func
api: sample.func
-->

### Parameters

#### `old_path: string`

The path.
EOF

if python3 tools/check_registry_naming.py "$work/seeded_param_violation.md" > "$work/out3.log" 2>&1; then
    echo "FAIL: expected seeded parameter violation to be rejected" >&2
    exit 1
fi
grep -Fq "Canonical parameter contains snake_case: 'old_path'" "$work/out3.log"

# 5. Seeded violation: forbidden abbreviation
cat > "$work/seeded_abbrev_violation.md" << 'EOF'
## `sample.func`

<!--
id: sample.func
api: sample.func
-->

### Parameters

#### `buf: Slice`

The buffer.
EOF

if python3 tools/check_registry_naming.py "$work/seeded_abbrev_violation.md" > "$work/out4.log" 2>&1; then
    echo "FAIL: expected seeded abbreviation violation to be rejected" >&2
    exit 1
fi
grep -Fq "Canonical parameter uses forbidden abbreviation: 'buf'" "$work/out4.log"

# 6. Seeded positive: migration map retains legacy snake_case names
cat > "$work/seeded_migration_positive.md" << 'EOF'
## Migration map

| Legacy (internal only) | Public | Action |
|---|---|---|
| `tcp_connect_host` | `net.connectHost` | **remove** public export |
| `socket_addr` | `net.socketAddress` | **rename** public constructor |
| `old_len` | `newLen` | **rename** parameter |

## API

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `sample.func` | `sampleFunc` | `sampleFunc() -> void` | stable |
EOF

python3 tools/check_registry_naming.py "$work/seeded_migration_positive.md" > "$work/out5.log" 2>&1

echo "PASS registry naming gate tests"
