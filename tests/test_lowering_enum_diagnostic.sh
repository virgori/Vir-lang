#!/bin/bash
# VIRC-ISS-0078: exercise the real AST-to-MIR diagnostic after semantic succeeds.
set -euo pipefail
cd "$(dirname "$0")/.."
VIRC="${VIRC:-./bin/virc}"
FIXTURE="tests/modules/lowering_enum_diagnostic_control.vri"
mkdir -p scratch
OUT_DIR=$(mktemp -d "$PWD/scratch/lowering_enum_diag.XXXXXX")
trap 'rm -f "$OUT_DIR/control" "$OUT_DIR/rejected" "$OUT_DIR/result.json" "$OUT_DIR/classic.log"; rmdir "$OUT_DIR"' EXIT

# The original source is valid, and --check must stop before the test mutation.
"$VIRC" "$FIXTURE" --check --mutate-ast=unresolved_enum -q >/dev/null
"$VIRC" "$FIXTURE" -q -o "$OUT_DIR/control" >/dev/null
if [ "$(uname -s)" = Darwin ]; then codesign -s - -f "$OUT_DIR/control" >/dev/null 2>&1; fi
test "$("$OUT_DIR/control")" = 42

check_json() {
    perl -MJSON::PP -0777 -e '
        my ($log, $fixture) = @ARGV;
        open my $f, "<:raw", $log or die "$log: $!";
        my $r = decode_json(<$f>);
        die "wrong result/code" if $r->{success} || $r->{code} ne "E2002" || $r->{error_count} != 1;
        my $d = $r->{diagnostics}[0];
        die "missing qualified symbol" unless $d->{message} =~ /__vir_mutated_missing_enum\.Known/;
        my $s = $d->{primary_span};
        die "wrong file" unless $s->{file} =~ /\Q$fixture\E$/;
        die "wrong span" unless $s->{start_line} == 7 && $s->{start_column} == 34;
        my %phases = map { $_->{id} => $_->{state} } @{$r->{session}{phases}};
        die "failure did not occur after semantic, in lowering" unless
            $phases{5} eq "succeeded" && $phases{6} eq "failed" && $r->{session}{exitCode} == 1;
    ' "$OUT_DIR/result.json" "$FIXTURE"
}

for opt in -O0 -O1 -O2 -O3; do
    for format in json classic; do
        log="$OUT_DIR/result.json"
        flags=(--json)
        if [ "$format" = classic ]; then log="$OUT_DIR/classic.log"; flags=(--ui=classic); fi
        if "$VIRC" "$FIXTURE" "$opt" --mutate-ast=unresolved_enum --color=never "${flags[@]}" -o "$OUT_DIR/rejected" >"$log" 2>&1; then
            echo "FAIL: lowering mutation compiled ($opt/$format)"; exit 1
        else
            rc=$?
        fi
        test "$rc" -eq 1
        test ! -e "$OUT_DIR/rejected"
        if [ "$format" = json ]; then
            check_json
        else
            grep -Fq '[E2002]' "$log"
            grep -Fq '__vir_mutated_missing_enum.Known' "$log"
            grep -Fq "$FIXTURE" "$log"
            grep -Eq 'Line[[:space:]]*:[[:space:]]*7$' "$log"
            grep -Eq 'Column[[:space:]]*:[[:space:]]*34$' "$log"
        fi
    done
done

# Assembly output is equally fail-closed, rather than bypassing the fallback.
if "$VIRC" "$FIXTURE" -S --json --mutate-ast=unresolved_enum -o "$OUT_DIR/rejected" >"$OUT_DIR/result.json" 2>&1; then
    echo "FAIL: lowering mutation emitted assembly"; exit 1
else
    rc=$?
fi
test "$rc" -eq 1
test ! -e "$OUT_DIR/rejected"
check_json
echo 'PASS: lowering E2002 after semantic success, JSON/classic provenance, O0-O3, no binary/assembly artifact'
