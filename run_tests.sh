#!/bin/bash
# ==========================================================================
# Vir Compiler Self-Hosting Test Suite — Categorized by Spec v2.0 (§1 - §31)
# ==========================================================================
# Cách sử dụng:
#   ./run_tests.sh min     # Bộ test cốt lõi nhanh (31 nhóm)
#   ./run_tests.sh full    # Toàn bộ test suite (> 400 bài không trùng lặp)
#   ./run_tests.sh <1..31> # Chạy riêng 1 nhóm cụ thể (ví dụ: ./run_tests.sh 26)
# Mặc định: min
# ==========================================================================

cd "$(dirname "$0")"
VIRC="${VIRC:-./bin/virc}"
BOOTSTRAP_VIRC="${BOOTSTRAP_VIRC:-$VIRC}"
export VIRC_UI=classic
detect_host_target() {
    local os_name arch_name
    os_name="$(uname -s 2>/dev/null || echo Darwin)"
    arch_name="$(uname -m 2>/dev/null || echo arm64)"
    case "$os_name" in
        Darwin)
            echo "macos-arm64"
            ;;
        Linux)
            case "$arch_name" in
                aarch64|arm64) echo "linux-arm64" ;;
                x86_64|amd64)  echo "linux-x86_64" ;;
                riscv64)       echo "linux-riscv64" ;;
                *)             echo "linux-arm64" ;;
            esac
            ;;
        MINGW*|MSYS*|CYGWIN*)
            case "$arch_name" in
                aarch64|arm64) echo "windows-arm64" ;;
                *)             echo "windows-x86_64" ;;
            esac
            ;;
        *)
            echo "macos-arm64"
            ;;
    esac
}
HOST_TARGET="${VIR_HOST_TARGET:-$(detect_host_target)}"
if [ ! -x "$VIRC" ]; then
    echo "Lỗi: Compiler không tồn tại hoặc không executable: $VIRC" >&2
    exit 1
fi
A_OUT="./scratch/a_test.$$.out"
COMPILER_INGEST_OUT="./scratch/virc_project_ingestion.$$.out"
mkdir -p scratch
trap 'rm -f "$A_OUT" "$COMPILER_INGEST_OUT"' EXIT

MODE="${1:-min}"
TARGET_GROUP=""

# Retrospective ISSUE closure verification: fail-closed strengthened oracles.
if [ "$MODE" = "closure-audit" ]; then
    shift
    exec bash tests/test_recent_closure_audit.sh "$@"
fi

# Native Viron registry/OAuth integration has a focused mode as well as its
# group-3 registration; a missing dependency or failed case exits nonzero.
if [ "$MODE" = "viron-web" ]; then
    exec bash tests/test_viron_web.sh
fi
if [ "$MODE" = "lsp-completion" ]; then
    exec bash tests/test_lsp_saga_completion.sh
fi
if [ "$MODE" = "language-boundary" ]; then
    exec bash tests/test_language_library_boundary.sh
fi
if [ "$MODE" = "saga-migration" ]; then
    exec bash tests/test_saga_migration.sh
fi
if [ "$MODE" = "generic-migration" ]; then
    exec bash tests/test_generic_migration.sh
fi
if [ "$MODE" = "ffi-oracle" ]; then
    exec bash tests/test_ffi_oracle.sh
fi
if [ "$MODE" = "semantic-identity" ]; then
    exec bash tests/test_semantic_identity.sh
fi
if [ "$MODE" = "perf-hotspots" ]; then
    exec bash tests/perf_contract/test_hotspots.sh
fi

# Contract/release-gate spelling: `all` is an alias for the exhaustive suite.
if [ "$MODE" = "all" ]; then
    MODE="full"
fi

if [[ "$MODE" =~ ^[0-9]+$ ]]; then
    TARGET_GROUP="$MODE"
    if [ "$TARGET_GROUP" -lt 1 ] || [ "$TARGET_GROUP" -gt 34 ]; then
        echo "Lỗi: Nhóm phải từ 1 đến 34."
        exit 1
    fi
    MODE="single"
elif [ "$MODE" != "min" ] && [ "$MODE" != "full" ]; then
    echo "Chế độ không hợp lệ: $MODE"
    echo "Cách dùng: $0 [min|full|all|<1..34>]"
    exit 1
fi

TOTAL_PASS=0
TOTAL_FAIL=0
declare -a GP_PASS
declare -a GP_FAIL
for i in $(seq 1 34); do GP_PASS[$i]=0; GP_FAIL[$i]=0; done


RUNNER_DIR="$(cd "$(dirname "$0")/tests/runner" && pwd)"
source "$RUNNER_DIR/lib.sh"
source "$RUNNER_DIR/groups_01_05.sh"
source "$RUNNER_DIR/groups_06_11.sh"
source "$RUNNER_DIR/groups_12_18.sh"
source "$RUNNER_DIR/groups_19_25.sh"
source "$RUNNER_DIR/groups_26_31.sh"
source "$RUNNER_DIR/group_32_audio.sh"
source "$RUNNER_DIR/group_33_multimedia.sh"
source "$RUNNER_DIR/group_34_ui.sh"

echo "=========================================================================="
if [ "$MODE" = "single" ]; then
    echo "  VIR COMPILER TEST SUITE — NHÓM $TARGET_GROUP"
else
    MODE_UPPER=$(echo "$MODE" | tr '[:lower:]' '[:upper:]')
    echo "  VIR COMPILER TEST SUITE — CHẾ ĐỘ [$MODE_UPPER]"
fi
echo "=========================================================================="
echo ""

if [ "$MODE" = "single" ]; then
    "run_group_$TARGET_GROUP"
else
    run_group_1
    run_group_2
    run_group_3
    run_group_4
    run_group_5
    run_group_6
    run_group_7
    run_group_8
    run_group_9
    run_group_10
    run_group_11
    run_group_12
    run_group_13
    run_group_14
    run_group_15
    run_group_16
    run_group_17
    run_group_18
    run_group_19
    run_group_20
    run_group_21
    run_group_22
    run_group_23
    run_group_24
    run_group_25
    run_group_26
    run_group_27
    run_group_28
    run_group_29
    run_group_30
    run_group_31
    run_group_32
    run_group_33
    run_group_34
fi

source "$RUNNER_DIR/summary.sh"
