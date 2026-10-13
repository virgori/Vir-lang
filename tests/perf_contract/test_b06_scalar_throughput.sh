#!/bin/sh
# tests/perf_contract/test_b06_scalar_throughput.sh
# Automated B06 Scalar CPU Throughput Runner
# Governed by VIRC-ISS-0041 and VIRC-PLN-0052.
set -eu

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
virc=${1:-"$repo_root/bin/virc"}
opt_flag=${2:-"-O2"}
artifact_dir=${3:-${B06_ARTIFACT_DIR:-"$repo_root/tests/perf_contract/artifacts/b06/latest"}}

scratch_dir=$(mktemp -d "${TMPDIR:-/tmp}/vir-b06-bench.XXXXXX")
trap 'rm -rf "$scratch_dir"' EXIT HUP INT TERM
mkdir -p "$artifact_dir"

go_src="$repo_root/tests/perf_contract/b06_bench.go"
vir_src="$repo_root/tests/perf_contract/b06_bench.vri"

go_bin="$scratch_dir/b06_go"
vir_bin="$scratch_dir/b06_vir"

echo "=========================================================================="
echo "  B06 SCALAR CPU THROUGHPUT BENCHMARK HARNESS"
echo "  Governed by VIRC-ISS-0041 & VIRC-PLN-0052"
echo "=========================================================================="

echo "[1/4] Environment Inspection"
git_rev=$(git -C "$repo_root" rev-parse HEAD 2>/dev/null || echo "unknown")
git_tree_state=clean
if [ -n "$(git -C "$repo_root" status --porcelain --untracked-files=normal 2>/dev/null | sed -n '1p')" ]; then
  git_tree_state=dirty
fi
require_clean=${B06_REQUIRE_CLEAN:-0}
case "$require_clean" in
  0|1) ;;
  *)
    echo "ERROR: B06_REQUIRE_CLEAN must be 0 or 1" >&2
    exit 1
    ;;
esac
echo "  Git revision : $git_rev"
echo "  Git tree     : $git_tree_state"
if [ "$require_clean" = "1" ] && [ "$git_tree_state" != "clean" ]; then
  echo "ERROR: closure evidence requires a clean Git tree" >&2
  exit 1
fi
vir_ver=$("$virc" --version 2>&1 | sed -n 's/^virc \(.*\)$/\1/p' | head -n 1)
echo "  Vir compiler : $vir_ver"
go_ver=$(go version)
echo "  Go compiler  : $go_ver"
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
if [ -z "$cpu_model" ] && [ -r /proc/cpuinfo ]; then
  cpu_model=$(awk -F ': ' '/model name/ { print $2; exit }' /proc/cpuinfo)
fi
if [ -z "$cpu_brand" ]; then
  cpu_brand=$cpu_model
fi
cpu_model=${cpu_model:-unknown}
cpu_brand=${cpu_brand:-unknown}
power_source=$(pmset -g batt 2>/dev/null | sed -n "1s/^Now drawing from '\(.*\)'$/\1/p" || true)
power_source=${power_source:-unknown}
timestamp_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)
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
require_clean=$require_clean
vir_compiler=$vir_ver
go_compiler=$go_ver
host_os=$uname_s
host_arch=$uname_m
cpu_model=$cpu_model
cpu_brand=$cpu_brand
power_source=$power_source
optimization=$opt_flag
warmup=warmup scenario before measured runs
measured_runs=3
execution_order=alternating:go-vir,vir-go,go-vir
noise_controls=warmup;alternating_execution_order;median_of_3;compile_time_excluded
EOF

echo "[2/4] Compiling Benchmark Binaries"
go build -o "$go_bin" "$go_src"
"$virc" "$vir_src" "$opt_flag" -o "$vir_bin" >/dev/null
mir_dump="$scratch_dir/b06_mir_o2.txt"
lir_dump="$scratch_dir/b06_lir_o2.txt"
disasm_dump="$scratch_dir/b06_disasm_arm64.txt"
"$virc" "$vir_src" "$opt_flag" --dump-mir -o "$scratch_dir/b06_mir_bin" >"$mir_dump" 2>&1
"$virc" "$vir_src" "$opt_flag" --dump-lir -o "$scratch_dir/b06_lir_bin" >"$lir_dump" 2>&1
if ! command -v objdump >/dev/null 2>&1; then
  echo "ERROR: objdump is required for B06 disassembly evidence" >&2
  exit 1
fi
objdump -d "$vir_bin" >"$disasm_dump" 2>&1
for evidence in "$mir_dump" "$lir_dump" "$disasm_dump"; do
  if [ ! -s "$evidence" ]; then
    echo "ERROR: missing or empty B06 evidence: $evidence" >&2
    exit 1
  fi
done
cp "$mir_dump" "$artifact_dir/b06_mir_o2.txt"
cp "$lir_dump" "$artifact_dir/b06_lir_o2.txt"
cp "$disasm_dump" "$artifact_dir/b06_disasm_arm64.txt"

echo "[3/4] Warming Up"
"$go_bin" warmup >/dev/null
"$vir_bin" warmup >/dev/null

echo "[4/4] Executing 3 Measured Runs"
go_out1="$scratch_dir/go_run1.txt"
go_out2="$scratch_dir/go_run2.txt"
go_out3="$scratch_dir/go_run3.txt"
vir_out1="$scratch_dir/vir_run1.txt"
vir_out2="$scratch_dir/vir_run2.txt"
vir_out3="$scratch_dir/vir_run3.txt"

"$go_bin" all >"$go_out1"
"$vir_bin" all >"$vir_out1"
"$vir_bin" all >"$vir_out2"
"$go_bin" all >"$go_out2"
"$go_bin" all >"$go_out3"
"$vir_bin" all >"$vir_out3"

cp "$go_out1" "$artifact_dir/go_run1.txt"
cp "$go_out2" "$artifact_dir/go_run2.txt"
cp "$go_out3" "$artifact_dir/go_run3.txt"
cp "$vir_out1" "$artifact_dir/vir_run1.txt"
cp "$vir_out2" "$artifact_dir/vir_run2.txt"
cp "$vir_out3" "$artifact_dir/vir_run3.txt"

awk \
  -v summary_path="$artifact_dir/summary.json" \
  -v go1="$go_out1" -v go2="$go_out2" -v go3="$go_out3" \
  -v vir1="$vir_out1" -v vir2="$vir_out2" -v vir3="$vir_out3" '
function median3(a, b, c) {
  if ((a >= b && a <= c) || (a >= c && a <= b)) return a
  if ((b >= a && b <= c) || (b >= c && b <= a)) return b
  return c
}

function bool_json(value) {
  return value ? "true" : "false"
}

BEGIN {
  workloads[1] = "v1_integer_alu"
  workloads[2] = "v2_modulo"
  workloads[3] = "v3_memory_loop"
  workloads[4] = "v4_bounds_check"
  workloads[5] = "v5_branch_loop"
  workloads[6] = "v6_reg_pressure"
  passed = 1
}

{
  implementation = ""
  run = 0
  if (FILENAME == go1) { implementation = "go"; run = 1 }
  else if (FILENAME == go2) { implementation = "go"; run = 2 }
  else if (FILENAME == go3) { implementation = "go"; run = 3 }
  else if (FILENAME == vir1) { implementation = "vir"; run = 1 }
  else if (FILENAME == vir2) { implementation = "vir"; run = 2 }
  else if (FILENAME == vir3) { implementation = "vir"; run = 3 }

  workload = ""
  checksum = ""
  elapsed_ms = ""
  for (field = 1; field <= NF; field++) {
    split($field, pair, "=")
    if (pair[1] == "workload") workload = pair[2]
    else if (pair[1] == "checksum") checksum = pair[2]
    else if (pair[1] == "time_ms") elapsed_ms = pair[2]
  }
  if (implementation != "" && workload != "" && checksum != "" && elapsed_ms != "") {
    key = implementation SUBSEP run SUBSEP workload
    checksums[key] = checksum
    times[key] = elapsed_ms + 0.0
    present[key] = 1
  }
}

END {
  print ""
  print "========================================================================="
  printf "%-18s | %-16s | %-8s | %-8s | %-8s\n", "Workload", "Checksum Status", "Go ms", "Vir ms", "Ratio"
  print "--------------------------------------------------------------------------"

  for (workload_index = 1; workload_index <= 6; workload_index++) {
    workload = workloads[workload_index]
    missing = 0
    for (run = 1; run <= 3; run++) {
      if (!present["go" SUBSEP run SUBSEP workload] ||
          !present["vir" SUBSEP run SUBSEP workload]) {
        missing = 1
      }
    }
    workload_missing[workload] = missing
    if (missing) {
      printf "%-18s | MISSING\n", workload
      workload_passed[workload] = 0
      passed = 0
      continue
    }

    go_checksum_1 = checksums["go" SUBSEP 1 SUBSEP workload]
    go_checksum_2 = checksums["go" SUBSEP 2 SUBSEP workload]
    go_checksum_3 = checksums["go" SUBSEP 3 SUBSEP workload]
    vir_checksum_1 = checksums["vir" SUBSEP 1 SUBSEP workload]
    vir_checksum_2 = checksums["vir" SUBSEP 2 SUBSEP workload]
    vir_checksum_3 = checksums["vir" SUBSEP 3 SUBSEP workload]
    checksum_ok = ("x" go_checksum_1 == "x" go_checksum_2 &&
                   "x" go_checksum_1 == "x" go_checksum_3 &&
                   "x" go_checksum_1 == "x" vir_checksum_1 &&
                   "x" go_checksum_1 == "x" vir_checksum_2 &&
                   "x" go_checksum_1 == "x" vir_checksum_3)

    go_time_1 = times["go" SUBSEP 1 SUBSEP workload]
    go_time_2 = times["go" SUBSEP 2 SUBSEP workload]
    go_time_3 = times["go" SUBSEP 3 SUBSEP workload]
    vir_time_1 = times["vir" SUBSEP 1 SUBSEP workload]
    vir_time_2 = times["vir" SUBSEP 2 SUBSEP workload]
    vir_time_3 = times["vir" SUBSEP 3 SUBSEP workload]
    go_median = median3(go_time_1, go_time_2, go_time_3)
    vir_median = median3(vir_time_1, vir_time_2, vir_time_3)
    ratio = vir_median > 0.0 ? go_median / vir_median : 0.0
    current_passed = checksum_ok && ratio >= 0.90

    workload_checksum_ok[workload] = checksum_ok
    workload_go_median[workload] = go_median
    workload_vir_median[workload] = vir_median
    workload_ratio[workload] = ratio
    workload_passed[workload] = current_passed
    total_go_median += go_median
    total_vir_median += vir_median
    if (!current_passed) passed = 0

    checksum_status = checksum_ok ? "PASS (" go_checksum_1 ")" : "FAIL"
    gate_status = current_passed ? "PASS" : "BELOW_GATE"
    printf "%-18s | %-16s | %8.2f | %8.2f | %7.2fx %s\n", workload, checksum_status, go_median, vir_median, ratio, gate_status
  }

  composite_ratio = total_vir_median > 0.0 ? total_go_median / total_vir_median : 0.0
  composite_gate = composite_ratio >= 0.90
  passed = passed && composite_gate
  print "--------------------------------------------------------------------------"
  printf "%-18s | %-16s | %8.2f | %8.2f | %7.2fx\n", "TOTAL (Composite)", "-", total_go_median, total_vir_median, composite_ratio
  print "========================================================================="

  print "{" > summary_path
  printf "  \"composite_gate\": %s,\n", bool_json(composite_gate) >> summary_path
  printf "  \"composite_ratio\": %.12g,\n", composite_ratio >> summary_path
  printf "  \"go_median_total_ms\": %.12g,\n", total_go_median >> summary_path
  printf "  \"passed\": %s,\n", bool_json(passed) >> summary_path
  printf "  \"vir_median_total_ms\": %.12g,\n", total_vir_median >> summary_path
  print "  \"workloads\": {" >> summary_path
  for (workload_index = 1; workload_index <= 6; workload_index++) {
    workload = workloads[workload_index]
    suffix = workload_index < 6 ? "," : ""
    printf "    \"%s\": {\n", workload >> summary_path
    if (workload_missing[workload]) {
      print "      \"passed\": false," >> summary_path
      print "      \"reason\": \"missing workload\"" >> summary_path
    } else {
      printf "      \"checksum_ok\": %s,\n", bool_json(workload_checksum_ok[workload]) >> summary_path
      printf "      \"go_checksums\": [%s, %s, %s],\n", checksums["go" SUBSEP 1 SUBSEP workload], checksums["go" SUBSEP 2 SUBSEP workload], checksums["go" SUBSEP 3 SUBSEP workload] >> summary_path
      printf "      \"go_median_ms\": %.12g,\n", workload_go_median[workload] >> summary_path
      printf "      \"go_times_ms\": [%.12g, %.12g, %.12g],\n", times["go" SUBSEP 1 SUBSEP workload], times["go" SUBSEP 2 SUBSEP workload], times["go" SUBSEP 3 SUBSEP workload] >> summary_path
      printf "      \"passed\": %s,\n", bool_json(workload_passed[workload]) >> summary_path
      printf "      \"ratio\": %.12g,\n", workload_ratio[workload] >> summary_path
      printf "      \"vir_checksums\": [%s, %s, %s],\n", checksums["vir" SUBSEP 1 SUBSEP workload], checksums["vir" SUBSEP 2 SUBSEP workload], checksums["vir" SUBSEP 3 SUBSEP workload] >> summary_path
      printf "      \"vir_median_ms\": %.12g,\n", workload_vir_median[workload] >> summary_path
      printf "      \"vir_times_ms\": [%.12g, %.12g, %.12g]\n", times["vir" SUBSEP 1 SUBSEP workload], times["vir" SUBSEP 2 SUBSEP workload], times["vir" SUBSEP 3 SUBSEP workload] >> summary_path
    }
    printf "    }%s\n", suffix >> summary_path
  }
  print "  }" >> summary_path
  print "}" >> summary_path
  close(summary_path)

  if (passed) {
    printf "VERIFICATION RESULT: PASS (Throughput ratio %.2fx >= 0.90x)\n", composite_ratio
    exit 0
  }
  printf "VERIFICATION RESULT: BELOW_GATE (Throughput ratio %.2fx < 0.90x)\n", composite_ratio
  exit 1
}
' "$go_out1" "$go_out2" "$go_out3" "$vir_out1" "$vir_out2" "$vir_out3"
