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
cpu_model=${VIR_BENCH_CPU_MODEL:-}
if [ -z "$cpu_model" ]; then
    cpu_model=$(sysctl -n machdep.cpu.brand_string 2>/dev/null || true)
fi
if [ -z "$cpu_model" ]; then
    cpu_model=$(sysctl -n hw.model 2>/dev/null || true)
fi
cpu_model=${cpu_model:-unknown}
power_source=$(pmset -g batt 2>/dev/null | sed -n "1s/^Now drawing from '\(.*\)'$/\1/p" || true)
power_source=${power_source:-unknown}

{
    echo "revision=$revision"
    echo "compiler=$($virc --version 2>&1 | sed -n '/^virc 20[0-9][0-9]\.[0-9][0-9]*\.[0-9][0-9]*/p' | tail -n 1)"
    echo "host_os=$host_os"
    echo "host_arch=$host_arch"
    echo "cpu_model=$cpu_model"
    echo "power_source=$power_source"
    echo "warmup_per_process=1"
    echo "kernel_repeats=1"
    echo "kernel_shape=2048x2048"
    echo "measured_scope=transformed_locality_kernel_and_checksum_only"
    echo "rollout_mode=default_target_policy"
    echo "fixture=uninitialized_fixed_arrays_avoid_literal_fill_expansion"
    echo "tile_candidates=8,16,32,64"
    echo "tile_selection_policy=smallest_candidate_within_5_percent_of_best_median"
    echo "default_tile_size=32"
    echo "candidate_samples=11"
    echo "paired_samples=11"
    echo "paired_order=alternating"
    echo "compile_batch_repeats=25"
} >"$artifact_dir/metadata.txt"

disabled_bin="$scratch_dir/disabled"
preflight_tiled_json="$scratch_dir/preflight_tiled.json"
preflight_disabled_json="$scratch_dir/preflight_disabled.json"
"$virc" "$source_file" -O2 --json -q -o "$scratch_dir/preflight_tiled" >"$preflight_tiled_json"
if ! grep -Fq '"function":"bench_once","transform":"loop_tiling","changed":1,"reason":"changed","verified":1' "$preflight_tiled_json"; then
    echo "benchmark preflight failed: bench_once was not tiled and verified" >&2
    exit 1
fi
"$virc" "$source_file" -O2 --disable-loop-tiling --json -q -o "$scratch_dir/preflight_disabled" >"$preflight_disabled_json"
if ! grep -Fq '"function":"bench_once","transform":"loop_tiling","changed":0,"reason":"disabled_by_flag","verified":1' "$preflight_disabled_json"; then
    echo "benchmark preflight failed: disabled baseline did not report disabled_by_flag" >&2
    exit 1
fi

compile_raw="$artifact_dir/compile_samples.txt"
: >"$compile_raw"
compile_sample=1
while [ "$compile_sample" -le 3 ]; do
    compile_time_file="$scratch_dir/disabled_compile_$compile_sample.txt"
    /usr/bin/time -p sh -c '
        compiler=$1
        source_file=$2
        output_file=$3
        repeat=1
        while [ "$repeat" -le 25 ]; do
            "$compiler" "$source_file" -O2 --disable-loop-tiling -q -o "$output_file"
            repeat=$((repeat + 1))
        done
    ' sh "$virc" "$source_file" "$disabled_bin" 2>"$compile_time_file"
    compile_seconds=$(sed -n 's/^real[[:space:]]*//p' "$compile_time_file" | tail -n 1)
    echo "mode=disabled sample=$compile_sample real_seconds=$compile_seconds" >>"$compile_raw"
    compile_sample=$((compile_sample + 1))
done

candidate_raw="$artifact_dir/candidates.txt"
: >"$candidate_raw"
for tile_size in 8 16 32 64; do
    candidate_bin="$scratch_dir/tile_$tile_size"
    "$virc" "$source_file" -O2 "--loop-tile-size=$tile_size" -q -o "$candidate_bin"
    sample=1
    while [ "$sample" -le 11 ]; do
        elapsed=$("$candidate_bin" | sed -n 's/^elapsed_ns=//p')
        echo "tile_size=$tile_size sample=$sample elapsed_ns=$elapsed" >>"$candidate_raw"
        sample=$((sample + 1))
    done
done

selected_tile=$(awk '
{
    split($1, tile_field, "=")
    split($3, elapsed, "=")
    tile_size = tile_field[2]
    count[tile_size] += 1
    value[tile_size, count[tile_size]] = elapsed[2]
}
END {
    best_median = 0
    for (tile_size in count) {
        for (i = 2; i <= count[tile_size]; i++) {
            candidate = value[tile_size, i]
            j = i - 1
            while (j >= 1 && value[tile_size, j] > candidate) {
                value[tile_size, j + 1] = value[tile_size, j]
                j--
            }
            value[tile_size, j + 1] = candidate
        }
        candidate_median = value[tile_size, int((count[tile_size] + 1) / 2)]
        median[tile_size] = candidate_median
        if (best_median == 0 || candidate_median < best_median) {
            best_median = candidate_median
        }
    }
    selected = 0
    for (tile_size in median) {
        if (median[tile_size] <= best_median * 1.05 && (selected == 0 || tile_size + 0 < selected + 0)) {
            selected = tile_size
        }
    }
    print selected
}' "$candidate_raw")

if [ "$selected_tile" -ne 32 ]; then
    echo "benchmark selection failed: measured tile $selected_tile does not match Darwin ARM64 default 32" >&2
    exit 1
fi

selected_bin="$scratch_dir/tiled"
compile_sample=1
while [ "$compile_sample" -le 3 ]; do
    compile_time_file="$scratch_dir/tiled_compile_$compile_sample.txt"
    /usr/bin/time -p sh -c '
        compiler=$1
        source_file=$2
        output_file=$3
        repeat=1
        while [ "$repeat" -le 25 ]; do
            "$compiler" "$source_file" -O2 -q -o "$output_file"
            repeat=$((repeat + 1))
        done
    ' sh "$virc" "$source_file" "$selected_bin" 2>"$compile_time_file"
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
    if (checksum != "257") bad_checksum = 1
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
