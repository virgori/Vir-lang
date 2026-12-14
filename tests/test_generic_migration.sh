#!/bin/bash
set -euo pipefail
repo_root=$(cd "$(dirname "$0")/.." && pwd)
cd "$repo_root"
compiler=${VIRC:-./bin/virc}
bootstrap=${BOOTSTRAP_VIRC:-$compiler}
work=$(mktemp -d "$repo_root/scratch/generic-migration.XXXXXX")
trap 'rm -rf "$work"' EXIT

"$bootstrap" compiler/src/tools/generic_migrate.vri -O1 -o "$work/migrate" > "$work/build.log" 2>&1 || {
    cat "$work/build.log"
    exit 1
}

# 1. Dry-run audit produces reviewable candidate and retained classifications
"$work/migrate" --audit tests/language_closure/genericMigrationInput.vri > "$work/audit.out"
grep -q '^CANDIDATE_LEGACY_GENERIC ' "$work/audit.out"
grep -q '^RETAINED_COMPARISON ' "$work/audit.out"
grep -q '^RETAINED_SHIFT ' "$work/audit.out"
grep -q 'manual_review=0$' "$work/audit.out"

# 2. Apply matches golden canonical output byte-for-byte
cp tests/language_closure/genericMigrationInput.vri "$work/original.vri"
cp "$work/original.vri" "$work/backup.vri"
"$work/migrate" --apply "$work/original.vri" "$work/output.vri"
cmp tests/language_closure/genericMigrationExpected.vri "$work/output.vri"

# 3. Idempotence: second apply produces identical bytes and 0 remaining candidates
"$work/migrate" --apply "$work/output.vri" "$work/again.vri"
cmp "$work/output.vri" "$work/again.vri"
"$work/migrate" --audit "$work/output.vri" > "$work/audit-after.out"
grep -q 'SUMMARY candidates=0 ' "$work/audit-after.out"
grep -q 'retained_comparisons=1 ' "$work/audit-after.out"
grep -q 'retained_shifts=2 ' "$work/audit-after.out"

# 3b. Nested angle-bracket `>>` closing rewrites cleanly to nested `of (...)`
printf 'func f(x: Box<Box<int>>) -> int:\n    out 0\nend.\n' > "$work/nested.vri"
printf 'func f(x: Box of (Box of (int))) -> int:\n    out 0\nend.\n' > "$work/nested.expected.vri"
"$work/migrate" --apply "$work/nested.vri" "$work/nested.out.vri"
cmp "$work/nested.expected.vri" "$work/nested.out.vri"
"$work/migrate" --apply "$work/nested.out.vri" "$work/nested.again.vri"
cmp "$work/nested.out.vri" "$work/nested.again.vri"

# 4. Migrated canonical output compiles and executes identically across O0-O3
printf '75\nVec<int> and Box<Box<string>> stay literal\n' > "$work/expected.stdout"
for optimization in -O0 -O1 -O2 -O3; do
    "$compiler" "$work/output.vri" "$optimization" -o "$work/program" > "$work/compile.log" 2>&1 || {
        cat "$work/compile.log"
        exit 1
    }
    "$work/program" > "$work/actual.stdout"
    cmp "$work/expected.stdout" "$work/actual.stdout"
done

# 5. Rollback restores original file byte-for-byte from backup
cp "$work/output.vri" "$work/target.vri"
"$work/migrate" --rollback "$work/backup.vri" "$work/target.vri"
cmp tests/language_closure/genericMigrationInput.vri "$work/target.vri"

# 6. Fail-closed on unbalanced generic angle list, lexical error, and NUL truncation
printf 'entity Broken<T:\n    value: T\nend.\n' > "$work/unbalanced.vri"
"$work/migrate" --audit "$work/unbalanced.vri" > "$work/audit-broken.out"
grep -q '^MANUAL_REVIEW ' "$work/audit-broken.out"
if "$work/migrate" --apply "$work/unbalanced.vri" "$work/unbalanced-out.vri" > "$work/err.log" 2>&1; then
    echo 'FAIL: unbalanced legacy generic accepted by --apply' >&2
    exit 1
fi
test ! -e "$work/unbalanced-out.vri"

printf 'func main:\n    print("unterminated)\nend.\n' > "$work/invalid.vri"
if "$work/migrate" --apply "$work/invalid.vri" "$work/invalid-out.vri" > "$work/err.log" 2>&1; then
    echo 'FAIL: lexical error accepted by generic migration' >&2
    exit 1
fi
test ! -e "$work/invalid-out.vri"

printf 'func main:\nend.\n\000discarded bytes\n' > "$work/nul.vri"
if "$work/migrate" --apply "$work/nul.vri" "$work/nul-out.vri" > "$work/err.log" 2>&1; then
    echo 'FAIL: NUL input was truncated by generic migration' >&2
    exit 1
fi
test ! -e "$work/nul-out.vri"

echo 'PASS: native generic of(...) audit, apply, idempotence, rollback, fail-closed, and O0-O3 execution'
