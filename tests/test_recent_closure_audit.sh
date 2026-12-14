#!/usr/bin/env bash
# Retrospective closure audit. Native compiler/runner only; no product fixes.
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
compiler=${VIRC:-./bin/virc}
case "$compiler" in
    /*) compiler_abs="$compiler" ;;
    *) compiler_abs="$root/$compiler" ;;
esac
mode=${1:-all}
evidence=${VIR_CLOSURE_AUDIT_EVIDENCE:-"$root/scratch/closure-audit-evidence"}
mkdir -p "$evidence"
work=$(mktemp -d "$root/scratch/closure-audit.XXXXXX")
trap 'rm -rf "$work"' EXIT
failures=0
blocked=0
executed=0

record() {
    local name="$1" state="$2" code="$3" log="$4"
    printf '%s\t%s\t%s\t%s\n' "$name" "$state" "$code" "$log" >> "$evidence/results.tsv"
    printf '[%s] %s (exit %s)\n' "$state" "$name" "$code"
    executed=$((executed + 1))
    if [ "$state" = FAIL ]; then failures=$((failures + 1)); fi
    if [ "$state" = BLOCKED ]; then blocked=$((blocked + 1)); fi
}

run_logged() {
    local name="$1"
    shift
    local log="$evidence/$name.log" rc=0
    "$@" > "$log" 2>&1 || rc=$?
    if [ "$rc" -eq 0 ]; then record "$name" PASS "$rc" "$log"
    elif [ "$rc" -eq 77 ]; then record "$name" BLOCKED "$rc" "$log"
    else record "$name" FAIL "$rc" "$log"; fi
}

native_cases() {
    local runner="$work/vir-test"
    if ! "$compiler" tools/vir-test/src/main.vri -O1 -o "$runner" > "$evidence/native-runner-build.log" 2>&1; then
        record native-runner-build FAIL 1 "$evidence/native-runner-build.log"
        return
    fi
    if [ "$(uname -s)" = Darwin ]; then codesign -s - -f "$runner" >/dev/null 2>&1; fi
    for opt in -O0 -O1 -O2 -O3; do
        run_logged "native-${opt#-}" "$runner" --manifest tests/closure_audit_20261207/manifest.tsv \
          --fixtures tests/closure_audit_20261207 --virc "$compiler" --target macos-arm64 \
          --require-metadata --opt-level "$opt" --compile-timeout 120 --verbose
        run_logged "compiler-native-${opt#-}" "$runner" --manifest compiler/tests/manifest.tsv \
          --fixtures compiler/tests --virc "$compiler" --target macos-arm64 \
          --require-metadata --opt-level "$opt" --compile-timeout 120 --verbose
    done
}

oracle_cases() {
    local source="$root/tests/audio/testResonaParity.vri"
    local mutant="$work/nanOracle.vri" bin="$work/nanOracle"
    local log="$evidence/audio-nan-negative-control.log" rc=0
    awk '/^func main/ {print; print "    let auditZero = 0.0"; print "    assertClose(auditZero / auditZero, 0.0, 0.000001, \"AUDIT_ORACLE_NAN\")"; next} {print}' "$source" > "$mutant"
    if ! "$compiler" --sysroot "$root" "$mutant" -O0 -o "$bin" > "$log" 2>&1; then
        record audio-nan-negative-control FAIL 1 "$log"
    else
        perl -e 'alarm 15; exec @ARGV' "$bin" >> "$log" 2>&1 || rc=$?
        if [ "$rc" -gt 0 ] && [ "$rc" -lt 128 ] && grep -Fq AUDIT_ORACLE_NAN "$log"; then
            record audio-nan-negative-control PASS "$rc" "$log"
        else
            record audio-nan-negative-control FAIL "$rc" "$log"
        fi
    fi

    mutant="$work/test_case_jump_table.vri"
    bin="$work/caseMutant"
    log="$evidence/case-swapped-arm-negative-control.log"
    awk '{if ($0 == "        0: z = 0") print "        0: z = 1"; else if ($0 == "        1: z = 1") print "        1: z = 0"; else print}' tests/backend_convergence/test_case_jump_table.vri > "$mutant"
    rc=0
    if ! "$compiler" --sysroot "$root" "$mutant" -O0 -o "$bin" > "$log" 2>&1; then
        record case-swapped-arm-negative-control FAIL 1 "$log"
    else
        perl -e 'alarm 15; exec @ARGV' "$bin" >> "$log" 2>&1 || rc=$?
        if [ "$rc" -eq 61 ] && grep -Fq 'FAIL: zigzag64 exact arm' "$log"; then
            record case-swapped-arm-negative-control PASS "$rc" "$log"
        else
            record case-swapped-arm-negative-control FAIL "$rc" "$log"
        fi
    fi
    run_logged case-jump-table bash tests/backend_convergence/test_case_jump_table.sh
    run_logged needed-oracle bash tests/backend_convergence/test_elf_dynamic_ffi_needed_oracle.sh
    run_logged raw-offset-source bash tests/test_no_raw_struct_offsets.sh
    run_logged raw-offset-mutations bash tests/test_raw_offset_oracle.sh
}

media_cases() {
    local source name bin log rc marker
    for source in testPicturaContract testScaenaContract testPicturaTensorContract testCineraMuxeraMp4Contract testMultimedia1080pEndToEnd; do
        name="media-$source"
        bin="$work/$source"
        log="$evidence/$name.log"
        if ! "$compiler" "tests/multimedia/$source.vri" -O1 -o "$bin" > "$log" 2>&1; then
            record "$name" FAIL 1 "$log"
            continue
        fi
        rc=0
        perl -e 'alarm 60; exec @ARGV' "$bin" >> "$log" 2>&1 || rc=$?
        if [ "$rc" -ne 0 ]; then
            record "$name" FAIL "$rc" "$log"
            continue
        fi
        marker=""
        case "$source" in
            testPicturaContract) marker=PICTURA_GPU_PARITY_OK ;;
            testScaenaContract) marker=SCAENA_IOSURFACE_ENCODE_OK ;;
            testMultimedia1080pEndToEnd) marker=MULTIMEDIA_1080P_E2E_PASS ;;
            testCineraMuxeraMp4Contract) marker=ZERO_FFMPEG_MP4_OK ;;
        esac
        if [ -n "$marker" ] && ! grep -Fq "$marker" "$log"; then
            record "$name" BLOCKED 77 "$log"
        else
            record "$name" PASS 0 "$log"
        fi
    done
    run_logged media-independent-decode bash tests/multimedia/test_media_decode_oracle.sh
}

sort_cases() {
    local runner="$work/sort-runner"
    if ! "$compiler" tools/vir-test/src/main.vri -O1 -o "$runner" > "$evidence/sort-runner-build.log" 2>&1; then
        record sort-runner-build FAIL 1 "$evidence/sort-runner-build.log"
        return
    fi
    if [ "$(uname -s)" = Darwin ]; then codesign -s - -f "$runner" >/dev/null 2>&1; fi
    awk -F '\t' '$1 == "STD-SORT-001" || $1 == "STD-SORT-002"' tests/stdlib_contract/manifest.tsv > "$work/sort.tsv"
    for opt in 0 1 2 3; do
        run_logged "sort-O$opt" "$runner" --manifest "$work/sort.tsv" \
            --fixtures tests/stdlib_contract --virc "$compiler" --target macos-arm64 \
            --require-metadata --opt-level "-O$opt" --verbose
    done
}

audio_cases() {
    local source name bin log rc
    for opt in 0 1 2 3; do
        while IFS= read -r source; do
            name="audio-O$opt-$(basename "$source" .vri)"
            bin="$work/audio"
            log="$evidence/$name.log"
            if ! "$compiler" "$source" "-O$opt" -o "$bin" > "$log" 2>&1; then
                record "$name" FAIL 1 "$log"
                continue
            fi
            rc=0
            perl -e 'alarm 90; exec @ARGV' "$bin" >> "$log" 2>&1 || rc=$?
            if [ "$rc" -ne 0 ]; then record "$name" FAIL "$rc" "$log"
            elif grep -q '^SKIP:' "$log"; then record "$name" BLOCKED 77 "$log"
            elif [ "$(basename "$source")" = testAudioGpuContract.vri ] && ! grep -Fq AUDIO_GPU_EXECUTED_OK "$log"; then
                record "$name" BLOCKED 77 "$log"
            else record "$name" PASS 0 "$log"; fi
        done < <(sed -n '/^run_group_32()/,/^}/p' run_tests.sh | sed -n 's/.*run_test_in_group 32 "\([^"]*\)".*/\1/p')
    done
}

intervir_cases() {
    local checkout=${INTERVIR_ROOT:-/Users/gengyang/Desktop/Repo/intervir}
    local name log rc
    if [ ! -f "$checkout/tests/unit/test_middleware_compress.vri" ]; then
        record intervir-checkout BLOCKED 77 "$checkout"
        return
    fi
    # Run the accepted real integration fixture unchanged in its owning registry.
    for opt in 0 1 2 3; do
        name="intervir-O$opt"
        log="$evidence/$name.log"
        rc=0
        (cd "$checkout" && "$compiler_abs" tests/unit/test_middleware_compress.vri \
            --sysroot "$root" "-O$opt" -o "$work/intervir") > "$log" 2>&1 || rc=$?
        if [ "$rc" -eq 0 ]; then
            perl -e 'alarm 60; exec @ARGV' "$work/intervir" >> "$log" 2>&1 || rc=$?
        fi
        if [ "$rc" -eq 0 ]; then record "$name" PASS 0 "$log"
        else record "$name" FAIL "$rc" "$log"; fi
    done
}

perf_cases() {
    local opt name log rc
    if [ "$(uname -s)" != Darwin ] || [ "$(uname -m)" != arm64 ]; then
        record selfbuild-target BLOCKED 77 "Performance acceptance is macOS ARM64/time -l only"
        return
    fi
    # Run with other compiler workloads idle. Footprint and RSS are distinct.
    for opt in 0 1; do
        name="selfbuild-O$opt"
        log="$evidence/$name.log"
        rc=0
        /usr/bin/time -l "$compiler" --sysroot "$root" compiler/generated/virc.vri \
            "-O$opt" --timings -o "$work/self-O$opt" > "$log" 2>&1 || rc=$?
        if [ "$rc" -eq 0 ]; then
            awk -v opt="$opt" '
                / real / {seconds=$1}
                /peak memory footprint/ {footprint=$1 / 1048576}
                END {
                    maxSeconds = opt == 0 ? 18 : 38
                    maxMiB = opt == 0 ? 360 : 390
                    printf "AUDIT measured O%d: %.2fs %.2fMiB; limit %.0fs %.0fMiB\n", opt, seconds, footprint, maxSeconds, maxMiB
                    exit !(seconds > 0 && footprint > 0 && seconds <= maxSeconds && footprint <= maxMiB)
                }' "$log" >> "$evidence/selfbuild-budget.summary.log" || rc=$?
        fi
        if [ "$rc" -eq 0 ]; then record "$name" PASS 0 "$log"
        else record "$name" FAIL "$rc" "$log"; fi
    done
    run_logged regalloc-scalability bash tests/perf_contract/test_o0_regalloc_scalability.sh
    run_logged arena-codegen-perf bash tests/perf_contract/test_arena_and_codegen_perf.sh
}

external_oracle_cases() {
    run_logged external-muxera-ffmpeg bash tests/external_oracles/test_muxera_ffmpeg_oracle.sh
    run_logged external-resona-librosa bash tests/external_oracles/test_resona_librosa_oracle.sh
    run_logged external-flexion-rubberband bash tests/external_oracles/test_flexion_rubberband_oracle.sh
    run_logged external-showcase-pillow bash tests/external_oracles/test_showcase_pillow_oracle.sh
    run_logged external-case-x26-bench bash tests/external_oracles/test_case_x26_bench_oracle.sh
}

case "$mode" in
    native) native_cases ;;
    oracles) oracle_cases ;;
    media) media_cases ;;
    sort) sort_cases ;;
    audio) audio_cases ;;
    intervir) intervir_cases ;;
    perf) perf_cases ;;
    regalloc) run_logged regalloc-scalability bash tests/perf_contract/test_o0_regalloc_scalability.sh ;;
    arena) run_logged arena-codegen-perf bash tests/perf_contract/test_arena_and_codegen_perf.sh ;;
    external-oracles) external_oracle_cases ;;
    all)
        native_cases
        oracle_cases
        run_logged audio-group32 bash ./run_tests.sh 32
        media_cases
        sort_cases
        audio_cases
        intervir_cases
        perf_cases
        run_logged module-group3 bash ./run_tests.sh 3
        run_logged control-group9 bash ./run_tests.sh 9
        run_logged perf-group27 bash ./run_tests.sh 27
        ;;
    *) echo "Usage: $0 [all|native|oracles|external-oracles|media|sort|audio|intervir|perf|regalloc|arena]" >&2; exit 2 ;;
esac
printf 'AUDIT TOTAL=%s FAIL=%s BLOCKED=%s\n' "$executed" "$failures" "$blocked"
if [ "$executed" -eq 0 ] || [ "$failures" -ne 0 ] || [ "$blocked" -ne 0 ]; then exit 1; fi
