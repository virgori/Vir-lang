#!/usr/bin/env bash
# External pinned Rubber Band R3 (-3 Finer) oracle for STLB-ISS-0063 (Flexion).
# Exits 77 (BLOCKED) if rubberband or librosa are unavailable.
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
cd "$root"
compiler=${VIRC:-./bin/virc}

for tool in rubberband python3; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "BLOCKED: missing $tool"
        exit 77
    fi
done
if ! python3 -c "import numpy, scipy, librosa" >/dev/null 2>&1; then
    echo "BLOCKED: missing python3 librosa/numpy/scipy"
    exit 77
fi

work=$(mktemp -d "$root/scratch/oracle-flexion.XXXXXX")
trap 'rm -rf "$work" /tmp/vir_oracle_flex_*' EXIT

echo "=== External Oracle Versions ==="
rubberband --version 2>&1 | head -n 1 || true
python3 -c "import librosa, numpy; print(f'librosa={librosa.__version__} numpy={numpy.__version__}')"

"$compiler" --sysroot "$root" tests/external_oracles/oracle_flexion.vri -O2 -o "$work/oracle_flexion"
if [ "$(uname -s)" = Darwin ]; then codesign -s - -f "$work/oracle_flexion" >/dev/null 2>&1; fi

/usr/bin/time -l "$work/oracle_flexion" > "$work/vir.log" 2>&1
awk '
    /vir_flexion_125x_rep_us=/ { getline v; printf "vir_flexion_125x_rep_ms=%.2f (%.2fx RT)\n", v/1000.0, 1000000.0/v }
    /ORACLE_FLEXION_EMIT_OK|real|peak memory footprint|maximum resident/ { print }
' "$work/vir.log"

# Run Rubber Band 4.0.0 -3 (R3 Finer) on the EXACT same input WAV
rubberband -q -3 -t 1.5 /tmp/vir_oracle_flex_in.wav "$work/rb_15x.wav"
rubberband -q -3 -p 5 /tmp/vir_oracle_flex_in.wav "$work/rb_p5.wav"
rubberband -q -3 -t 1.25 -p 4 /tmp/vir_oracle_flex_in.wav "$work/rb_comb.wav"

# Controlled Rubber Band R3 throughput (1 warmup + 3 reps of -3 -t 1.25)
rubberband -q -3 -t 1.25 /tmp/vir_oracle_flex_in.wav "$work/rb_warm.wav"
for rep in 1 2 3; do
    /usr/bin/time -l rubberband -q -3 -t 1.25 /tmp/vir_oracle_flex_in.wav "$work/rb_rep${rep}.wav" 2>&1 \
      | grep -E "real|peak memory footprint" | sed "s/^/rb3_rep${rep}: /"
done

python3 - "$work" <<'PY'
import math, os, sys
import numpy as np
import scipy.io.wavfile as wavfile
import librosa

work = sys.argv[1]

def read_wav_f64(path):
    sr, data = wavfile.read(path)
    arr = data.astype(np.float64) / 32768.0
    assert np.all(np.isfinite(arr)), f"Non-finite samples in {path}"
    return sr, arr

def measure_f0(arr, sr):
    mid = arr[len(arr)//4 : 3*len(arr)//4]
    f0 = librosa.yin(mid, fmin=150.0, fmax=1200.0, sr=sr, frame_length=1024, hop_length=256)
    return float(np.median(f0))

def cents(actual, expected):
    return abs(1200.0 * math.log2(actual / expected))

def check_pair(label, vir_path, rb_path, expected_len, expected_hz, max_cents=5.0):
    sr_v, y_v = read_wav_f64(vir_path)
    sr_r, y_r = read_wav_f64(rb_path)
    assert sr_v == 16000 and sr_r == 16000
    assert len(y_v) == expected_len, f"{label}: vir len {len(y_v)} != {expected_len}"
    assert len(y_r) == expected_len, f"{label}: rb3 len {len(y_r)} != {expected_len}"
    f0_v = measure_f0(y_v, sr_v)
    f0_r = measure_f0(y_r, sr_r)
    c_v = cents(f0_v, expected_hz)
    c_r = cents(f0_r, expected_hz)
    print(f"PASS {label:16s} len={len(y_v)}=={len(y_r)} vir_f0={f0_v:.2f}Hz ({c_v:.2f}c) rb3_f0={f0_r:.2f}Hz ({c_r:.2f}c)")
    assert c_v <= max_cents, f"{label}: vir pitch error {c_v:.2f}c > {max_cents}c"
    assert c_r <= max_cents, f"{label}: rb3 pitch error {c_r:.2f}c > {max_cents}c"

check_pair("stretch_1.5x", "/tmp/vir_oracle_flex_15x.wav", os.path.join(work, "rb_15x.wav"), 24000, 440.0)
check_pair("pitch_+5st", "/tmp/vir_oracle_flex_p5.wav", os.path.join(work, "rb_p5.wav"), 16000, 440.0 * (2.0 ** (5.0 / 12.0)))
check_pair("comb_1.25x_+4st", "/tmp/vir_oracle_flex_comb.wav", os.path.join(work, "rb_comb.wav"), 20000, 440.0 * (2.0 ** (4.0 / 12.0)))

# Negative control 1: truncated length must be rejected
trunc_path = os.path.join(work, "trunc.wav")
sr0, d0 = wavfile.read("/tmp/vir_oracle_flex_15x.wav")
wavfile.write(trunc_path, sr0, d0[:-100])
try:
    check_pair("neg_trunc", trunc_path, os.path.join(work, "rb_15x.wav"), 24000, 440.0)
    raise SystemExit("FAIL: truncated WAV negative control not rejected")
except AssertionError:
    print("PASS negative-control-truncated-length rejected")

# Negative control 2: wrong expected pitch (+2 st off) must be rejected
try:
    check_pair("neg_pitch", "/tmp/vir_oracle_flex_p5.wav", os.path.join(work, "rb_p5.wav"), 16000, 440.0 * (2.0 ** (7.0 / 12.0)))
    raise SystemExit("FAIL: pitch-error negative control not rejected")
except AssertionError:
    print("PASS negative-control-pitch-error rejected")

print("FLEXION_EXTERNAL_ORACLE_PASS")
PY
