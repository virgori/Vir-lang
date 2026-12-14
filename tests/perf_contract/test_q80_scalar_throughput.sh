#!/bin/sh
# tests/perf_contract/test_q80_scalar_throughput.sh
# Automated Q8_0 Scalar GEMV Throughput & Register Transfer Benchmark Runner
# Governed by VIRC-ISS-0091 and VIRC-PLN-0068.
set -eu

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
virc=${1:-"$repo_root/bin/virc"}
opt_flag=${2:-"-O3"}
artifact_dir=${3:-${Q80_ARTIFACT_DIR:-"$repo_root/tests/perf_contract/artifacts/q80_scalar/latest"}}

scratch_dir=$(mktemp -d "${TMPDIR:-/tmp}/vir-q80-bench.XXXXXX")
trap 'rm -rf "$scratch_dir"' EXIT HUP INT TERM
mkdir -p "$artifact_dir"

vir_src="$repo_root/tests/perf_contract/q80_scalar_gemv_bench.vri"
vir_bin="$scratch_dir/q80_scalar_bench"
asm_dump="$scratch_dir/q80_scalar_bench.s"

echo "=========================================================================="
echo "  Q8_0 SCALAR GEMV THROUGHPUT & REGISTER TRANSFER BENCHMARK HARNESS"
echo "  Governed by VIRC-ISS-0091 & VIRC-PLN-0068"
echo "=========================================================================="

echo "[1/4] Environment Inspection"
git_rev=$(git -C "$repo_root" rev-parse HEAD 2>/dev/null || echo "unknown")
git_tree_state=clean
if [ -n "$(git -C "$repo_root" status --porcelain --untracked-files=normal 2>/dev/null | sed -n '1p')" ]; then
  git_tree_state=dirty
fi
vir_ver=$("$virc" --version 2>&1 | sed -n 's/^virc \(.*\)$/\1/p' | head -n 1)
uname_m=$(uname -m)
uname_s=$(uname -s)
cpu_model=$(sysctl -n hw.model 2>/dev/null || true)
cpu_brand=$(sysctl -n machdep.cpu.brand_string 2>/dev/null || true)
if [ "$uname_s" = "Darwin" ] && command -v system_profiler >/dev/null 2>&1; then
  hardware_overview=$(system_profiler SPHardwareDataType 2>/dev/null || true)
  if [ -z "$cpu_model" ]; then
    cpu_model=$(printf '%s\n' "$hardware_overview" | awk -F ': ' '/Model Identifier:/ { print $2; exit }')
  fi
  if [ -z "$cpu_brand" ]; then
    cpu_brand=$(printf '%s\n' "$hardware_overview" | awk -F ': ' '/Chip:|Processor Name:/ { print $2; exit }')
  fi
fi
cpu_model=${cpu_model:-unknown}
cpu_brand=${cpu_brand:-unknown}
power_source=$(pmset -g batt 2>/dev/null | sed -n "1s/^Now drawing from '\(.*\)'$/\1/p" || true)
power_source=${power_source:-unknown}
timestamp_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)

echo "  Git revision : $git_rev"
echo "  Git tree     : $git_tree_state"
echo "  Vir compiler : $vir_ver"
echo "  Host target  : $uname_s $uname_m"
echo "  CPU model    : $cpu_model"
echo "  CPU brand    : $cpu_brand"
echo "  Power source : $power_source"
echo "  Opt flag     : $opt_flag"
echo "  Artifacts    : $artifact_dir"

cat >"$artifact_dir/metadata.txt" <<EOF
timestamp_utc=$timestamp_utc
git_revision=$git_rev
git_tree_state=$git_tree_state
vir_compiler=$vir_ver
host_os=$uname_s
host_arch=$uname_m
cpu_model=$cpu_model
cpu_brand=$cpu_brand
power_source=$power_source
optimization=$opt_flag
benchmark=q80_scalar_gemv
rows=128
columns=2048
samples_per_trial=11
trials=3
EOF

echo "[2/4] Compiling Benchmark Binary and Extracting Assembly"
"$virc" "$vir_src" "$opt_flag" -o "$vir_bin" >/dev/null
if [ "$uname_s" = "Darwin" ] && command -v codesign >/dev/null 2>&1; then
  codesign -s - -f "$vir_bin" 2>/dev/null || true
fi
"$virc" "$vir_src" "$opt_flag" -S -o "$asm_dump" >/dev/null

# Extract static instruction counts for q80GemvScalar
fmov_count=$(grep -c "fmov" "$asm_dump" || echo 0)
scvtf_count=$(grep -c "scvtf" "$asm_dump" || echo 0)
fadd_count=$(grep -c "fadd" "$asm_dump" || echo 0)
fmul_count=$(grep -c "fmul" "$asm_dump" || echo 0)
ldr_count=$(grep -c "ldr" "$asm_dump" || echo 0)
str_count=$(grep -c "str" "$asm_dump" || echo 0)

echo "  Static codegen instruction profile (whole assembly):"
echo "    fmov  : $fmov_count"
echo "    scvtf : $scvtf_count"
echo "    fadd  : $fadd_count"
echo "    fmul  : $fmul_count"
echo "    ldr   : $ldr_count"
echo "    str   : $str_count"

cat >"$artifact_dir/static_counts.txt" <<EOF
fmov=$fmov_count
scvtf=$scvtf_count
fadd=$fadd_count
fmul=$fmul_count
ldr=$ldr_count
str=$str_count
EOF
cp "$asm_dump" "$artifact_dir/q80_scalar_bench.s"

echo "[3/4] Warming Up"
"$vir_bin" >/dev/null

echo "[4/4] Executing 3 Independent Measured Trials"
vir_out1="$scratch_dir/trial1.txt"
vir_out2="$scratch_dir/trial2.txt"
vir_out3="$scratch_dir/trial3.txt"

"$vir_bin" >"$vir_out1"
"$vir_bin" >"$vir_out2"
"$vir_bin" >"$vir_out3"

cp "$vir_out1" "$artifact_dir/trial1.txt"
cp "$vir_out2" "$artifact_dir/trial2.txt"
cp "$vir_out3" "$artifact_dir/trial3.txt"

chk1=$(awk -F '=' '/checksum/ { print $2 }' "$vir_out1")
chk2=$(awk -F '=' '/checksum/ { print $2 }' "$vir_out2")
chk3=$(awk -F '=' '/checksum/ { print $2 }' "$vir_out3")

if [ "$chk1" != "$chk2" ] || [ "$chk1" != "$chk3" ]; then
  echo "FAIL: Checksum mismatch between trials: $chk1 vs $chk2 vs $chk3" >&2
  exit 1
fi
echo "  Checksum verified deterministic : $chk1"

med1=$(awk -F '=' '/median_ns/ { print $2 }' "$vir_out1")
med2=$(awk -F '=' '/median_ns/ { print $2 }' "$vir_out2")
med3=$(awk -F '=' '/median_ns/ { print $2 }' "$vir_out3")

echo "  Trial 1 median : $med1 ns ($((med1 / 1000)) us)"
echo "  Trial 2 median : $med2 ns ($((med2 / 1000)) us)"
echo "  Trial 3 median : $med3 ns ($((med3 / 1000)) us)"

# Compute median of the 3 trial medians
overall_med=$(printf "%s\n%s\n%s\n" "$med1" "$med2" "$med3" | sort -n | sed -n '2p')
echo "  Overall baseline median : $overall_med ns ($((overall_med / 1000)) us)"

cat >"$artifact_dir/baseline_summary.txt" <<EOF
checksum=$chk1
trial1_ns=$med1
trial2_ns=$med2
trial3_ns=$med3
median_ns=$overall_med
median_us=$((overall_med / 1000))
EOF

echo "Artifacts preserved at $artifact_dir"
echo "Phase 1 Baseline complete."
