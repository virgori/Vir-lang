#!/bin/bash
# VIRC-ISS-0065 / VIR-SPC-0021 §2.7: single dependency form per canonical Module ID.
# Asserts E2115 fails early with both dependency sites and no secondary E2004/E2002.
VIRC="${VIRC:-./bin/virc}"
OUT="$(mktemp -t single_form.XXXXXX)"
trap 'rm -f "$OUT"' EXIT
fail=0
for f in \
    tests/modules/test_include_selective_import_rejected.vri \
    tests/modules/test_selective_import_preceding_include_rejected.vri \
    tests/modules/test_selective_import_alias_include_rejected.vri \
    tests/modules/test_selective_import_spelling_convergence_rejected.vri \
    tests/modules/test_transitive_mixed_include_selective_import_rejected.vri; do
    out=$("$VIRC" "$f" -o "$OUT" 2>&1)
    rc=$?
    if [ $rc -eq 0 ]; then echo "FAIL: $f unexpectedly compiled"; fail=1; continue; fi
    if ! grep -Fq "[E2115]" <<<"$out"; then echo "FAIL: $f missing E2115"; fail=1; fi
    if ! grep -Fq "Related Location" <<<"$out"; then echo "FAIL: $f missing related location"; fail=1; fi
    if grep -Eq "\[E2004\]|\[E2002\]" <<<"$out"; then echo "FAIL: $f has secondary E2004/E2002"; fail=1; fi
done
if [ $fail -ne 0 ]; then exit 1; fi
echo "PASS: single-form dependency enforcement (E2115, related sites, no secondary diagnostics)"
