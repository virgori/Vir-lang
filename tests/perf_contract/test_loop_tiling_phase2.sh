#!/bin/sh
# Reproducible paired phase-2 tiling benchmark for VIRC-ISS-0027.
set -eu

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
virc=${1:-"$repo_root/bin/virc"}
artifact_dir=${2:-"$repo_root/tests/perf_contract/artifacts/loop_tiling_phase2/latest"}
source_file="$repo_root/tests/perf_contract/loop_tiling_phase2_bench.vri"
scratch_dir=$(mktemp -d "${TMPDIR:-/tmp}/vir-loop-tile-bench.XXXXXX")
trap 'rm -rf "$scratch_dir"' EXIT HUP INT TERM
mkdir -p "$artifact_dir"

revision=$(git -C "$repo_root" rev-parse HEAD 2>/dev/null || echo unknown)
host_os=$(uname -s)
host_arch=$(uname -m)
cpu_model=$(sysctl -n machdep.cpu.brand_string 2>/dev/null || true)
cpu_model=${cpu_model:-unknown}
power_source=$(pmset -g batt 2>/dev/null | sed -n "1s/^Now drawing from '\(.*\)'$/\1/p" || true)
power_source=${power_source:-unknown}

{
    echo "revision=$revision"
    echo "compiler=$($virc --version 2>&1 | sed -n '/20[0-9][0-9]\.[0-9][0-9]*\.[0-9][0-9]*/p' | head -n 1)"
    echo "host_os=$host_os"
    echo "host_arch=$host_arch"
    echo "cpu_model=$cpu_model"
    echo "power_source=$power_source"
    echo "warmup_per_process=1"
    echo "kernel_repeats=4096"
    echo "kernel_shape=64x64"
    echo "measured_scope=end_to_end_kernel_call_including_allocation_and_initialization"
    echo "limitation=large_fixed_array_locality_fixture_crashes_current_self_host_during_compile"
    echo "tile_candidates=8,16,32,64"
    echo "candidate_samples=3"
    echo "paired_samples=11"
    echo "paired_order=alternating"
} >"$artifact_dir/metadata.txt"

disabled_bin="$scratch_dir/disabled"
preflight_tiled_json="$scratch_dir/preflight_tiled.json"
preflight_disabled_json="$scratch_dir/preflight_disabled.json"
"$virc" "$source_file" -O2 --enable-loop-tiling-phase2 --loop-tile-size=8 --json -q -o "$scratch_dir/preflight_tiled" >"$preflight_tiled_json"
if ! grep -Fq '"function":"bench_once","transform":"loop_tiling","changed":1,"reason":"changed","verified":1' "$preflight_tiled_json"; then
    echo "benchmark preflight failed: bench_once was not tiled and verified" >&2
    exit 1
fi
"$virc" "$source_file" -O2 --enable-loop-tiling-phase2 --disable-loop-tiling --json -q -o "$scratch_dir/preflight_disabled" >"$preflight_disabled_json"
if ! grep -Fq '"function":"bench_once","transform":"loop_tiling","changed":0,"reason":"disabled_by_flag","verified":1' "$preflight_disabled_json"; then
    echo "benchmark preflight failed: disabled baseline did not report disabled_by_flag" >&2
    exit 1
fi

compile_raw="$artifact_dir/compile_samples.txt"
: >"$compile_raw"
compile_sample=1
while [ "$compile_sample" -le 3 ]; do
    compile_time_file="$scratch_dir/disabled_compile_$compile_sample.txt"
    /usr/bin/time -p "$virc" "$source_file" -O2 --enable-loop-tiling-phase2 --disable-loop-tiling -q -o "$disabled_bin" 2>"$compile_time_file"
    compile_seconds=$(sed -n 's/^real[[:space:]]*//p' "$compile_time_file" | tail -n 1)
    echo "mode=disabled sample=$compile_sample real_seconds=$compile_seconds" >>"$compile_raw"
    compile_sample=$((compile_sample + 1))
done

candidate_raw="$artifact_dir/candidates.txt"
: >"$candidate_raw"
for tile_size in 8 16 32 64; do
    candidate_bin="$scratch_dir/tile_$tile_size"
    "$virc" "$source_file" -O2 --enable-loop-tiling-phase2 "--loop-tile-size=$tile_size" -q -o "$candidate_bin"
    sample=1
    while [ "$sample" -le 3 ]; do
        elapsed=$("$candidate_bin" | sed -n 's/^elapsed_ns=//p')
        echo "tile_size=$tile_size sample=$sample elapsed_ns=$elapsed" >>"$candidate_raw"
        sample=$((sample + 1))
    done
done

selected_tile=$(awk '
function median3(a, b, c) {
    if ((a >= b && a <= c) || (a >= c && a <= b)) return a
    if ((b >= a && b <= c) || (b >= c && b <= a)) return b
    return c
}
{
    split($1, tile_field, "=")
    split($3, elapsed, "=")
    tile_size = tile_field[2]
    count[tile_size] += 1
    value[tile_size, count[tile_size]] = elapsed[2]
}
END {
    best = 0
    for (tile_size in count) {
        candidate_median = median3(value[tile_size, 1], value[tile_size, 2], value[tile_size, 3])
        if (best == 0 || candidate_median < best_median) {
            best = tile_size
            best_median = candidate_median
        }
    }
    print best
}' "$candidate_raw")

selected_bin="$scratch_dir/tiled"
compile_sample=1
while [ "$compile_sample" -le 3 ]; do
    compile_time_file="$scratch_dir/tiled_compile_$compile_sample.txt"
    /usr/bin/time -p "$virc" "$source_file" -O2 --enable-loop-tiling-phase2 "--loop-tile-size=$selected_tile" -q -o "$selected_bin" 2>"$compile_time_file"
    compile_seconds=$(sed -n 's/^real[[:space:]]*//p' "$compile_time_file" | tail -n 1)
    echo "mode=tiled sample=$compile_sample real_seconds=$compile_seconds" >>"$compile_raw"
    compile_sample=$((compile_sample + 1))
done

disabled_compile_seconds=$(awk -F '[ =]' '$2 == "disabled" { value[++count] = $6 } END {
    if ((value[1] >= value[2] && value[1] <= value[3]) || (value[1] >= value[3] && value[1] <= value[2])) print value[1]
    else if ((value[2] >= value[1] && value[2] <= value[3]) || (value[2] >= value[3] && value[2] <= value[1])) print value[2]
    else print value[3]
}' "$compile_raw")
selected_compile_seconds=$(awk -F '[ =]' '$2 == "tiled" { value[++count] = $6 } END {
    if ((value[1] >= value[2] && value[1] <= value[3]) || (value[1] >= value[3] && value[1] <= value[2])) print value[1]
    else if ((value[2] >= value[1] && value[2] <= value[3]) || (value[2] >= value[3] && value[2] <= value[1])) print value[2]
    else print value[3]
}' "$compile_raw")
paired_raw="$artifact_dir/paired.txt"
: >"$paired_raw"
pair=1
while [ "$pair" -le 11 ]; do
    if [ $((pair % 2)) -eq 1 ]; then
        first_mode=tiled
        first_bin="$selected_bin"
        second_mode=disabled
        second_bin="$disabled_bin"
    else
        first_mode=disabled
        first_bin="$disabled_bin"
        second_mode=tiled
        second_bin="$selected_bin"
    fi
    for mode_bin in "$first_mode:$first_bin" "$second_mode:$second_bin"; do
        mode=${mode_bin%%:*}
        binary=${mode_bin#*:}
        output=$($binary)
        elapsed=$(printf '%s\n' "$output" | sed -n 's/^elapsed_ns=//p')
        checksum=$(printf '%s\n' "$output" | sed -n 's/^checksum=//p')
        echo "pair=$pair mode=$mode elapsed_ns=$elapsed checksum=$checksum" >>"$paired_raw"
    done
    pair=$((pair + 1))
done

disabled_size=$(wc -c <"$disabled_bin" | tr -d ' ')
tiled_size=$(wc -c <"$selected_bin" | tr -d ' ')
awk -v selected_tile="$selected_tile" -v disabled_size="$disabled_size" -v tiled_size="$tiled_size" \
    -v disabled_compile_seconds="$disabled_compile_seconds" -v selected_compile_seconds="$selected_compile_seconds" '
function sort(values, count,   i, j, value) {
    for (i = 2; i <= count; i++) {
        value = values[i]
        j = i - 1
        while (j >= 1 && values[j] > value) {
            values[j + 1] = values[j]
            j--
        }
        values[j + 1] = value
    }
}
{
    split($1, pair_field, "=")
    split($2, mode_field, "=")
    split($3, elapsed_field, "=")
    split($4, checksum_field, "=")
    pair = pair_field[2]
    mode = mode_field[2]
    elapsed = elapsed_field[2] + 0
    checksum = checksum_field[2]
    if (checksum != "1052672") bad_checksum = 1
    time[mode, pair] = elapsed
    if (mode == "tiled") {
        tiled[++tiled_count] = elapsed
        tiled_sum += elapsed
        tiled_sumsq += elapsed * elapsed
    } else {
        disabled[++disabled_count] = elapsed
        disabled_sum += elapsed
        disabled_sumsq += elapsed * elapsed
    }
}
END {
    sort(tiled, tiled_count)
    sort(disabled, disabled_count)
    tiled_median = tiled[6]
    disabled_median = disabled[6]
    tiled_p95 = tiled[11]
    disabled_p95 = disabled[11]
    wins = 0
    for (pair = 1; pair <= 11; pair++) {
        if (time["tiled", pair] < time["disabled", pair]) wins++
    }
    benefit = (disabled_median - tiled_median) * 100.0 / disabled_median
    code_growth = (tiled_size - disabled_size) * 100.0 / disabled_size
    compile_growth = 0.0
    if (disabled_compile_seconds > 0) {
        compile_growth = (selected_compile_seconds - disabled_compile_seconds) * 100.0 / disabled_compile_seconds
    }
    tiled_mean = tiled_sum / tiled_count
    disabled_mean = disabled_sum / disabled_count
    tiled_variance = tiled_sumsq / tiled_count - tiled_mean * tiled_mean
    disabled_variance = disabled_sumsq / disabled_count - disabled_mean * disabled_mean
    passed = !bad_checksum && benefit >= 5.0 && wins >= 9 && code_growth <= 10.0 && compile_growth <= 5.0
    printf("{\n")
    printf("  \"selected_tile_size\": %d,\n", selected_tile)
    printf("  \"paired_samples\": 11,\n")
    printf("  \"paired_wins\": %d,\n", wins)
    printf("  \"disabled_median_ns\": %.0f,\n", disabled_median)
    printf("  \"tiled_median_ns\": %.0f,\n", tiled_median)
    printf("  \"disabled_p95_ns\": %.0f,\n", disabled_p95)
    printf("  \"tiled_p95_ns\": %.0f,\n", tiled_p95)
    printf("  \"disabled_variance_ns2\": %.0f,\n", disabled_variance)
    printf("  \"tiled_variance_ns2\": %.0f,\n", tiled_variance)
    printf("  \"median_benefit_percent\": %.3f,\n", benefit)
    printf("  \"disabled_code_bytes\": %d,\n", disabled_size)
    printf("  \"tiled_code_bytes\": %d,\n", tiled_size)
    printf("  \"code_growth_percent\": %.3f,\n", code_growth)
    printf("  \"disabled_compile_seconds\": %.3f,\n", disabled_compile_seconds)
    printf("  \"tiled_compile_seconds\": %.3f,\n", selected_compile_seconds)
    printf("  \"compile_growth_percent\": %.3f,\n", compile_growth)
    printf("  \"checksum_ok\": %s,\n", bad_checksum ? "false" : "true")
    printf("  \"rollout_gate_passed\": %s\n", passed ? "true" : "false")
    printf("}\n")
    if (!passed) exit 1
}' "$paired_raw" >"$artifact_dir/summary.json"

cat "$artifact_dir/summary.json"
