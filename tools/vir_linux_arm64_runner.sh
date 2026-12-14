#!/bin/bash
set -euo pipefail

TARGET_BIN="$1"
shift || true

STAGE_DIR=$(mktemp -d "/tmp/vir_linux_arm64_stage.XXXXXX")
cleanup() {
    rm -rf "$STAGE_DIR"
}
trap cleanup EXIT

cp "$TARGET_BIN" "$STAGE_DIR/entrypoint"
chmod +x "$STAGE_DIR/entrypoint"

if [ -n "${LD_LIBRARY_PATH:-}" ]; then
    IFS=':' read -ra DIRS <<< "$LD_LIBRARY_PATH"
    for d in "${DIRS[@]}"; do
        if [ -d "$d" ]; then
            for f in "$d"/*.so*; do
                if [ -f "$f" ]; then
                    cp "$f" "$STAGE_DIR/"
                fi
            done
        fi
    done
fi

if [ "$#" -gt 0 ]; then
    printf "%s\n" "$@" > "$STAGE_DIR/args.txt"
fi

tar -C "$STAGE_DIR" -cf - . | ssh -o LogLevel=ERROR quizzman 'python3 -c '\''
import sys, os, tempfile, tarfile, subprocess, shutil
d = tempfile.mkdtemp(prefix="vir_arm64_run_")
try:
    with tarfile.open(fileobj=sys.stdin.buffer, mode="r|*") as t:
        t.extractall(path=d)
    bp = os.path.join(d, "entrypoint")
    os.chmod(bp, 0o755)
    env = os.environ.copy()
    env["LD_LIBRARY_PATH"] = d + (":" + env["LD_LIBRARY_PATH"] if env.get("LD_LIBRARY_PATH") else "")
    args = []
    af = os.path.join(d, "args.txt")
    if os.path.exists(af):
        args = [l.rstrip("\r\n") for l in open(af)]
    p = subprocess.run(["timeout", "-s", "KILL", "20", bp] + args, env=env)
    sys.exit(p.returncode)
finally:
    shutil.rmtree(d, ignore_errors=True)
'\'''
