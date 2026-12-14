#!/bin/sh
set -eu

benchmark_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
repo_root=$(CDPATH= cd -- "$benchmark_dir/../.." && pwd)
virc=${VIRC:-"$repo_root/bin/virc"}
python=${PYTHON:-python3}
count=${COUNT:-1000000000}
runs=${RUNS:-3}
warmup_count=${WARMUP_COUNT:-1000000}

case "$count:$runs:$warmup_count" in
    *[!0-9:]*|:*|*::*|*:|*:*:)
        echo "COUNT, RUNS, and WARMUP_COUNT must be non-negative integers" >&2
        exit 2
        ;;
esac
if [ "$runs" -lt 1 ]; then
    echo "RUNS must be at least 1" >&2
    exit 2
fi
if [ ! -x "$virc" ]; then
    echo "Vir compiler not found or not executable: $virc" >&2
    exit 2
fi
if ! command -v go >/dev/null 2>&1; then
    echo "Go compiler not found" >&2
    exit 2
fi
if ! command -v "$python" >/dev/null 2>&1; then
    echo "Python interpreter not found: $python" >&2
    exit 2
fi
if ! command -v rustc >/dev/null 2>&1; then
    echo "Rust compiler not found" >&2
    exit 2
fi

scratch_dir=$(mktemp -d "${TMPDIR:-/tmp}/vir-count-billion.XXXXXX")
trap 'rm -rf "$scratch_dir"' EXIT HUP INT TERM

vir_bin="$scratch_dir/count-billion-vir"
go_bin="$scratch_dir/count-billion-go"
rust_bin="$scratch_dir/count-billion-rust"
go_cache="$scratch_dir/go-cache"
results="$scratch_dir/results.tsv"

echo "Compiling (compile time is excluded)..."
"$virc" "$benchmark_dir/count_billion.vri" -O3 -q -o "$vir_bin"
mkdir -p "$go_cache"
GOCACHE="$go_cache" go build -trimpath -o "$go_bin" "$benchmark_dir/count_billion.go"
rustc -C opt-level=3 -C debuginfo=0 -C strip=symbols \
    -o "$rust_bin" "$benchmark_dir/count_billion.rs"

echo "Warm-up: $warmup_count iterations per implementation"
"$vir_bin" "$warmup_count" >/dev/null
"$go_bin" "$warmup_count" >/dev/null
"$rust_bin" "$warmup_count" >/dev/null
"$python" "$benchmark_dir/count_billion.py" "$warmup_count" >/dev/null

measure() {
    language=$1
    run_number=$2
    shift 2

    output_file="$scratch_dir/${language}_${run_number}.out"
    time_file="$scratch_dir/${language}_${run_number}.time"
    /usr/bin/time -p -o "$time_file" "$@" "$count" >"$output_file"

    actual=$(tr -d '[:space:]' <"$output_file")
    if [ "$actual" != "$count" ]; then
        echo "ERROR: $language returned '$actual'; expected '$count'" >&2
        exit 1
    fi

    seconds=$(awk '$1 == "real" { print $2 }' "$time_file")
    printf '%s\t%s\t%s\n' "$language" "$run_number" "$seconds" >>"$results"
    printf '  run %-2s %-6s %8.2f s\n' "$run_number" "$language" "$seconds"
}

echo "Measuring $count increments ($runs run(s), rotating order)..."
run_number=1
while [ "$run_number" -le "$runs" ]; do
    rotation=$((run_number % 4))
    if [ "$rotation" -eq 1 ]; then
        measure vir "$run_number" "$vir_bin"
        measure go "$run_number" "$go_bin"
        measure rust "$run_number" "$rust_bin"
        measure python "$run_number" "$python" "$benchmark_dir/count_billion.py"
    elif [ "$rotation" -eq 2 ]; then
        measure go "$run_number" "$go_bin"
        measure rust "$run_number" "$rust_bin"
        measure python "$run_number" "$python" "$benchmark_dir/count_billion.py"
        measure vir "$run_number" "$vir_bin"
    elif [ "$rotation" -eq 3 ]; then
        measure rust "$run_number" "$rust_bin"
        measure python "$run_number" "$python" "$benchmark_dir/count_billion.py"
        measure vir "$run_number" "$vir_bin"
        measure go "$run_number" "$go_bin"
    else
        measure python "$run_number" "$python" "$benchmark_dir/count_billion.py"
        measure vir "$run_number" "$vir_bin"
        measure go "$run_number" "$go_bin"
        measure rust "$run_number" "$rust_bin"
    fi
    run_number=$((run_number + 1))
done

echo
awk -F '\t' '
function median(language,    i, j, n, tmp) {
    n = counts[language]
    for (i = 1; i <= n; i++) sorted[i] = values[language, i]
    for (i = 1; i <= n; i++) {
        for (j = i + 1; j <= n; j++) {
            if (sorted[j] < sorted[i]) {
                tmp = sorted[i]
                sorted[i] = sorted[j]
                sorted[j] = tmp
            }
        }
    }
    if (n % 2 == 1) return sorted[(n + 1) / 2]
    return (sorted[n / 2] + sorted[n / 2 + 1]) / 2
}
{
    language = $1
    counts[language]++
    values[language, counts[language]] = $3 + 0
}
END {
    languages[1] = "vir"
    languages[2] = "go"
    languages[3] = "rust"
    languages[4] = "python"
    for (i = 1; i <= 4; i++) med[languages[i]] = median(languages[i])
    printf "%-8s %12s %12s\n", "language", "median (s)", "vs Go"
    for (i = 1; i <= 4; i++) {
        language = languages[i]
        if (med["go"] > 0) {
            ratio = med[language] / med["go"]
            printf "%-8s %12.2f %11.2fx\n", language, med[language], ratio
        } else {
            printf "%-8s %12.2f %12s\n", language, med[language], "n/a"
        }
    }
}
' "$results"

echo
echo "Toolchains:"
"$virc" --version 2>&1 | awk '/^virc / { print "  " $0; exit }'
go version | sed 's/^/  /'
rustc --version | sed 's/^/  /'
"$python" --version 2>&1 | sed 's/^/  /'
