#!/bin/bash
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
work=$(mktemp -d "$ROOT/scratch/async-oracle.XXXXXX")
trap 'rm -rf "$work"' EXIT
cat > "$work/compiler.sh" <<'COMPILER'
#!/bin/bash
phase=Semantic
message='await async executor wait task handle type cancel suspend'
file=fixture.vri
case "$VIR_FAKE_KIND" in
    path_only) file=$message; message='unrelated failure' ;;
    parser) phase=Parser ;;
    unclassified) phase='' ;;
    artifact)
        while [ "$#" -gt 0 ]; do
            if [ "$1" = -o ]; then shift; : > "$1"; break; fi
            shift
        done
        ;;
esac
printf '{"success":false,"diagnostics":[{"severity":"error","code":"E3001","phase":"%s","message":"%s","primary_span":{"file":"%s"}}]}\n' "$phase" "$message" "$file"
if [ "$VIR_FAKE_KIND" = crash ]; then exit 139; fi
exit 1
COMPILER
chmod +x "$work/compiler.sh"
for kind in good path_only parser unclassified artifact crash; do
    result=0
    VIR_FAKE_KIND="$kind" VIRC="$work/compiler.sh" \
        bash tests/async_contract/testSemanticRejections.sh ASYNCNEG > "$work/$kind.log" 2>&1 || result=$?
    if [ "$kind" = good ]; then
        [ "$result" -eq 0 ]
        grep -Fq 'Semantic rejection summary: PASS=6 FAIL=0' "$work/$kind.log"
    else
        [ "$result" -eq 1 ]
        grep -Fq 'Semantic rejection summary: PASS=0 FAIL=6' "$work/$kind.log"
    fi
    # The controlled negative harness intentionally retains its work directory;
    # remove only paths recorded by these invocations, all under this task root.
    retained=$(sed -n 's/^Evidence retained at //p' "$work/$kind.log" | tr -d '\r')
    if [ -n "$retained" ]; then
        case "$retained" in "$ROOT"/scratch/async-semantic.*|*/scratch/async-semantic.*) rm -rf "$retained" ;; *) exit 1 ;; esac
    fi
    echo "PASS: semantic oracle control $kind"
done
