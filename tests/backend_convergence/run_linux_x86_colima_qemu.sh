#!/bin/bash
set -euo pipefail

# Optional emulated runner, NOT native Linux x86 qualification. The existing
# Colima VM must mount the artifact's absolute host path at the same location.
# Keep timeout in the ARM64 parent, avoiding extra emulated shell/fork layers.
# QEMU 7.0's default VA layout crashes even clang-only static exit controls in
# this VM. Reserving guest VA is process-local; no binfmt/VM setting is changed.
# The configurable reservation is a runner constraint, not a Vir memory limit.
if [ "$#" -ne 1 ] || [[ "$1" != /* ]] || [ ! -f "$1" ]; then
    echo 'BLOCKED: runner requires one existing absolute ELF path' >&2
    exit 77
fi
if ! command -v colima >/dev/null 2>&1; then
    echo 'BLOCKED: Colima is unavailable' >&2
    exit 77
fi
# Colima's CLI maps a remote nonzero status to local 1. Keep the guest status
# in a per-invocation side channel, without contaminating program stdout.
status_file=$(mktemp "$1.runner-status.XXXXXX")
trap 'rm -f "$status_file"' EXIT
if colima ssh -- sh -c '
    /usr/bin/timeout -s KILL 20 /usr/bin/qemu-x86_64 -R "$3" "$1"
    result=$?
    printf "%s\n" "$result" > "$2"
' sh "$1" "$status_file" "${VIR_QEMU_RESERVED_VA:-4G}"; then
    result=$(<"$status_file")
    if [[ ! "$result" =~ ^[0-9]+$ ]] || [ "$result" -gt 255 ]; then
        echo 'BLOCKED: runner did not receive a valid guest exit status' >&2
        exit 77
    fi
    exit "$result"
else
    echo 'FAIL: Colima runner transport failed' >&2
    exit 1
fi
