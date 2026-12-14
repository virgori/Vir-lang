#!/bin/sh
set -eu

benchmark_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
repo_root=$(CDPATH= cd -- "$benchmark_dir/../.." && pwd)
virc=${VIRC:-"$repo_root/bin/virc"}
python=${PYTHON:-python3}
iterations=${ITERATIONS:-1000}
warmup_iterations=${WARMUP_ITERATIONS:-50}
runs=${RUNS:-3}

case "$iterations:$warmup_iterations:$runs" in
    *[!0-9:]*|:*|*::*|*:|*:*:)
        echo "ITERATIONS, WARMUP_ITERATIONS, and RUNS must be positive integers" >&2
        exit 2
        ;;
esac
if [ "$iterations" -lt 1 ] || [ "$warmup_iterations" -lt 1 ] || [ "$runs" -lt 1 ]; then
    echo "ITERATIONS, WARMUP_ITERATIONS, and RUNS must be positive integers" >&2
    exit 2
fi
if [ ! -x "$virc" ]; then
    echo "Vir compiler not found or not executable: $virc" >&2
    exit 2
fi
for tool in go cargo "$python"; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "Required tool not found: $tool" >&2
        exit 2
    fi
done

scratch_dir=$(mktemp -d "${TMPDIR:-/tmp}/virgex-regex.XXXXXX")
trap 'rm -rf "$scratch_dir"' EXIT HUP INT TERM

vir_bin="$scratch_dir/virgex-bench"
go_bin="$scratch_dir/go-regex-bench"
rust_target="$scratch_dir/rust-target"
rust_bin="$rust_target/release/virgex-regex-benchmark"
go_cache="$scratch_dir/go-cache"
results="$scratch_dir/results.tsv"

echo "Compiling benchmarks (excluded from measurements)..."
"$virc" "$benchmark_dir/virgex_bench.vri" -O3 -q -o "$vir_bin"
mkdir -p "$go_cache"
GOCACHE="$go_cache" go build -trimpath -o "$go_bin" "$benchmark_dir/bench.go"
CARGO_TARGET_DIR="$rust_target" cargo build \
    --offline --locked --release --manifest-path "$benchmark_dir/Cargo.toml" --quiet

run_implementation() {
    implementation=$1
    run_number=$2
    shift 2

    output_file="$scratch_dir/${implementation}_${run_number}.out"
    "$@" "$iterations" "$warmup_iterations" >"$output_file"

    awk -v expected_impl="$implementation" -v run_number="$run_number" '
        BEGIN { OFS = "\t" }
        /^RESULT / {
            delete value
            for (field_index = 2; field_index <= NF; field_index++) {
                split($field_index, pair, "=")
                value[pair[1]] = pair[2]
            }
            if (value["implementation"] != expected_impl ||
                value["workload"] == "" ||
                value["iterations"] !~ /^[0-9]+$/ ||
                value["checksum"] !~ /^[0-9]+$/ ||
                value["elapsed_ns"] !~ /^[0-9]+$/) {
                exit 2
            }
            print value["implementation"], value["workload"], run_number,
                  value["iterations"], value["checksum"], value["elapsed_ns"]
            seen++
        }
        END {
            if (seen != 5) exit 3
        }
    ' "$output_file" >>"$results" || {
        echo "Invalid output from $implementation (run $run_number):" >&2
        cat "$output_file" >&2
        exit 1
    }
    printf '  run %-2s %-7s complete\n' "$run_number" "$implementation"
}

echo "Measuring $iterations operation(s) per workload, $runs run(s)..."
run_number=1
while [ "$run_number" -le "$runs" ]; do
    rotation=$((run_number % 4))
    if [ "$rotation" -eq 1 ]; then
        run_implementation virgex "$run_number" "$vir_bin"
        run_implementation go "$run_number" "$go_bin"
        run_implementation rust "$run_number" "$rust_bin"
        run_implementation python "$run_number" "$python" "$benchmark_dir/bench.py"
    elif [ "$rotation" -eq 2 ]; then
        run_implementation go "$run_number" "$go_bin"
        run_implementation rust "$run_number" "$rust_bin"
        run_implementation python "$run_number" "$python" "$benchmark_dir/bench.py"
        run_implementation virgex "$run_number" "$vir_bin"
    elif [ "$rotation" -eq 3 ]; then
        run_implementation rust "$run_number" "$rust_bin"
        run_implementation python "$run_number" "$python" "$benchmark_dir/bench.py"
        run_implementation virgex "$run_number" "$vir_bin"
        run_implementation go "$run_number" "$go_bin"
    else
        run_implementation python "$run_number" "$python" "$benchmark_dir/bench.py"
        run_implementation virgex "$run_number" "$vir_bin"
        run_implementation go "$run_number" "$go_bin"
        run_implementation rust "$run_number" "$rust_bin"
    fi
    run_number=$((run_number + 1))
done

awk -F '\t' '
    {
        key = $2 SUBSEP $3
        if (!(key in expected)) expected[key] = $5
        if (expected[key] != $5) {
            printf "checksum mismatch: workload=%s run=%s implementation=%s expected=%s actual=%s\n",
                   $2, $3, $1, expected[key], $5 > "/dev/stderr"
            failed = 1
        }
    }
    END { exit failed }
' "$results"

echo
awk -F '\t' '
    function median(key,    sample_index, other_index, count, temporary) {
        count = counts[key]
        for (sample_index = 1; sample_index <= count; sample_index++) scratch[sample_index] = samples[key, sample_index]
        for (sample_index = 1; sample_index <= count; sample_index++) {
            for (other_index = sample_index + 1; other_index <= count; other_index++) {
                if (scratch[other_index] < scratch[sample_index]) {
                    temporary = scratch[sample_index]
                    scratch[sample_index] = scratch[other_index]
                    scratch[other_index] = temporary
                }
            }
        }
        if (count % 2 == 1) return scratch[(count + 1) / 2]
        return (scratch[count / 2] + scratch[count / 2 + 1]) / 2
    }
    {
        key = $2 SUBSEP $1
        counts[key]++
        samples[key, counts[key]] = $6 + 0
        operations[key] = $4 + 0
        workloads[$2] = 1
    }
    END {
        order[1] = "virgex"
        order[2] = "go"
        order[3] = "rust"
        order[4] = "python"
        workload_order[1] = "fullmatch_hit"
        workload_order[2] = "fullmatch_miss"
        workload_order[3] = "search_late_hit"
        workload_order[4] = "search_miss"
        workload_order[5] = "find_all_dense"
        printf "%-18s %-9s %12s %14s %10s\n", "workload", "impl", "median ms", "ns/op", "vs Go"
        for (workload_index = 1; workload_index <= 5; workload_index++) {
            workload = workload_order[workload_index]
            go_key = workload SUBSEP "go"
            go_median = median(go_key)
            for (impl_index = 1; impl_index <= 4; impl_index++) {
                implementation = order[impl_index]
                key = workload SUBSEP implementation
                measured = median(key)
                printf "%-18s %-9s %12.3f %14.1f %9.2fx\n",
                       workload, implementation, measured / 1000000,
                       measured / operations[key], measured / go_median
            }
            print ""
        }
    }
' "$results"

echo "Toolchains:"
"$virc" --version 2>&1 | awk '/^virc / { print "  " $0; exit }'
go version | sed 's/^/  /'
rustc --version | sed 's/^/  /'
cargo tree --offline --locked --manifest-path "$benchmark_dir/Cargo.toml" \
    --invert regex --depth 0 2>/dev/null | sed 's/^/  /'
"$python" --version 2>&1 | sed 's/^/  /'
