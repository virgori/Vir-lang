#!/bin/bash
set -u
set -o pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
VIRC=${VIRC:-./bin/virc}
category=${1:-ALL}
level=${2:--O0}
work=$(mktemp -d "$ROOT/scratch/async-semantic.XXXXXX")
failures=0
passes=0
cleanup() {
    if [ "$failures" -eq 0 ]; then rm -rf "$work"; else echo "Evidence retained at $work"; fi
}
trap cleanup EXIT
while IFS=$'\t' read -r id fixture pattern; do
    [[ "$id" == \#* ]] && continue
    [ -z "$id" ] && continue
    if [ "$category" != ALL ] && [[ "$id" != "$category"-* ]]; then continue; fi
    artifact="$work/$id.out"
    result=0
    perl -e 'alarm shift @ARGV; exec @ARGV' "${VIR_ASYNC_COMPILE_TIMEOUT:-30}" \
        "$VIRC" "tests/async_contract/$fixture" --json "$level" \
        --target macos-arm64 -o "$artifact" > "$work/$id.json" 2>&1 || result=$?
    if [ "$result" -eq 1 ] && [ ! -e "$artifact" ] &&
       perl -MJSON::PP -e '
            my $pattern = shift @ARGV;
            local $/;
            my $j = eval { decode_json(<>) };
            exit 1 if !$j || !exists($j->{success}) || $j->{success};
            for my $d (@{$j->{diagnostics} || []}) {
                next unless ($d->{severity} || "") eq "error";
                next unless ($d->{code} || "") =~ /^E[0-9]+$/;
                next unless length($d->{phase} || "");
                next if ($d->{phase} || "") =~ /Parser|Lexer/i;
                # Inspect the diagnostic message itself: filenames and source
                # excerpts must never accidentally satisfy this oracle.
                exit 0 if ($d->{message} || "") =~ /$pattern/i;
            }
            exit 1;
       ' "$pattern" "$work/$id.json"; then
        echo "PASS $id: classified semantic/executor rejection"
        passes=$((passes + 1))
    else
        echo "FAIL $id: requires a classified diagnostic about $pattern (exit=$result)"
        failures=$((failures + 1))
    fi
done < tests/async_contract/semanticNegative.tsv
if [ $((passes + failures)) -eq 0 ]; then
    echo "FAIL: no semantic rejection cases selected"
    failures=1
fi
echo "Semantic rejection summary: PASS=$passes FAIL=$failures"
test "$failures" -eq 0
