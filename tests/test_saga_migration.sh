#!/bin/bash
set -euo pipefail
repo_root=$(cd "$(dirname "$0")/.." && pwd)
cd "$repo_root"
compiler=${VIRC:-./bin/virc}
bootstrap=${BOOTSTRAP_VIRC:-$compiler}
work=$(mktemp -d "$repo_root/scratch/saga-migration.XXXXXX")
trap 'rm -rf "$work"' EXIT
"$bootstrap" compiler/src/tools/saga_migrate.vri -O1 -o "$work/migrate" > "$work/build.log" 2>&1 || {
    cat "$work/build.log"
    exit 1
}
"$work/migrate" tests/language_closure/sagaMigrationInput.vri "$work/output.vri"
cmp tests/language_closure/sagaMigrationExpected.vri "$work/output.vri"
"$work/migrate" "$work/output.vri" "$work/again.vri"
cmp "$work/output.vri" "$work/again.vri"
printf 'migration.output = output.vri\n' > "$work/module.list"
printf '2\nresume retry / resume revert\n7\n0\n' > "$work/expected.stdout"
for optimization in -O0 -O1 -O2 -O3; do
    "$compiler" "$work/output.vri" "$optimization" -o "$work/program" > "$work/compile.log" 2>&1 || {
        cat "$work/compile.log"
        exit 1
    }
    "$work/program" > "$work/actual.stdout"
    cmp "$work/expected.stdout" "$work/actual.stdout"
done
printf 'func main:\n    print("unterminated)\nend.\n' > "$work/invalid.vri"
if "$work/migrate" "$work/invalid.vri" "$work/invalid-output.vri" > "$work/error.log" 2>&1; then
    echo 'FAIL: lexical error accepted by migration' >&2
    exit 1
fi
test ! -e "$work/invalid-output.vri"
printf 'func main:\nend.\n\000discarded bytes\n' > "$work/nul.vri"
if "$work/migrate" "$work/nul.vri" "$work/nul-output.vri" > "$work/error.log" 2>&1; then
    echo 'FAIL: NUL input was truncated by migration' >&2
    exit 1
fi
test ! -e "$work/nul-output.vri"
echo 'PASS: native Saga migration preserves text, is idempotent, rejects malformed input and runs at O0-O3'
