#!/usr/bin/env bash
# External pinned librosa / NumPy / SciPy numeric oracle for STLB-ISS-0062 (Resona).
# Exits 77 (BLOCKED) if librosa/numpy/scipy are unavailable.
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
cd "$root"
compiler=${VIRC:-./bin/virc}

if ! command -v python3 >/dev/null 2>&1; then
    echo "BLOCKED: missing python3"
    exit 77
fi
if ! python3 -c "import numpy, scipy, librosa" >/dev/null 2>&1; then
    echo "BLOCKED: missing python3 librosa/numpy/scipy"
    exit 77
fi

work=$(mktemp -d "$root/scratch/oracle-resona.XXXXXX")
trap 'rm -rf "$work" /tmp/vir_oracle_resona_*' EXIT

echo "=== External Oracle Versions ==="
python3 -c "import numpy, scipy, librosa; print(f'librosa={librosa.__version__} numpy={numpy.__version__} scipy={scipy.__version__}')"

"$compiler" --sysroot "$root" tests/external_oracles/oracle_resona.vri -O2 -o "$work/oracle_resona"
if [ "$(uname -s)" = Darwin ]; then codesign -s - -f "$work/oracle_resona" >/dev/null 2>&1; fi
"$work/oracle_resona"

python3 - <<'PY'
import math, numpy as np, librosa

y = np.fromfile("/tmp/vir_oracle_resona_input.f64", dtype="<f8")
m = np.fromfile("/tmp/vir_oracle_resona_metrics.f64", dtype="<f8")
assert len(y) == 16000 and len(m) == 16

def verify_metrics(metrics):
    assert np.all(np.isfinite(metrics)), "Non-finite metric detected!"
    sr = 16000
    fIdx = 60
    yIdx = 30
    S_c = librosa.stft(y, n_fft=512, hop_length=128, win_length=512, window="hann", center=True, pad_mode="reflect")
    S_mag = np.abs(S_c)
    cent = librosa.feature.spectral_centroid(S=S_mag, sr=sr, n_fft=512)[0, fIdx]
    bw = librosa.feature.spectral_bandwidth(S=S_mag, sr=sr, n_fft=512, p=2.0)[0, fIdx]
    roll = librosa.feature.spectral_rolloff(S=S_mag, sr=sr, n_fft=512, roll_percent=0.85)[0, fIdx]
    flat = librosa.feature.spectral_flatness(S=S_mag, amin=1e-10, power=2.0)[0, fIdx]
    rms = librosa.feature.rms(y=y, frame_length=512, hop_length=128, center=True)[0, fIdx]
    zcr = librosa.feature.zero_crossing_rate(y=y, frame_length=512, hop_length=128, center=True)[0, fIdx]
    mel = librosa.feature.melspectrogram(S=S_mag**2, sr=sr, n_fft=512, n_mels=40, fmin=0.0, fmax=8000.0, htk=False, norm="slaney")[5, fIdx]
    mf = librosa.feature.mfcc(S=librosa.power_to_db(
        librosa.feature.melspectrogram(S=S_mag**2, sr=sr, n_fft=512, n_mels=40, fmin=0.0, fmax=8000.0, htk=False, norm="slaney"),
        ref=1.0, amin=1e-10, top_db=80.0
    ), n_mfcc=13, dct_type=2, norm="ortho")[1, fIdx]
    pre = librosa.effects.preemphasis(y, coef=0.97)[100]
    yin = librosa.yin(y, fmin=80.0, fmax=1000.0, sr=sr, frame_length=1024, hop_length=256, center=False)[yIdx]

    rows = [
        ("stft_frames", metrics[0], float(S_c.shape[1]), 0.0, "abs"),
        ("stft_istft_err", metrics[1], 0.0, 1e-9, "abs"),
        ("centroid_hz", metrics[2], float(cent), 1e-6, "rel"),
        ("bandwidth_hz", metrics[3], float(bw), 1e-6, "rel"),
        ("rolloff85_hz", metrics[4], float(roll), 1e-6, "rel"),
        ("flatness", metrics[5], float(flat), 1e-6, "abs"),
        ("rms", metrics[6], float(rms), 1e-6, "rel"),
        ("zcr", metrics[7], float(zcr), 1e-6, "rel"),
        ("mel_bin5", metrics[8], float(mel), 1e-6, "rel"),
        ("mfcc_c1", metrics[9], float(mf), 1e-6, "rel"),
        ("preemph_100", metrics[10], float(pre), 1e-6, "rel"),
        ("yin_f0_hz", metrics[11], float(yin), 5e-4, "rel"),
        ("cqt_a4_bin", metrics[12], 24.0, 0.0, "abs"),
        ("effect_stretch_1_5_len", metrics[13], float(int(round(16000 / 1.5))), 256.0, "abs"),
        ("effect_pitch_len", metrics[14], 16000.0, 0.0, "abs"),
        ("effect_pitch_plus4_hz", metrics[15], 440.0 * (2.0 ** (4.0 / 12.0)), 0.015, "rel"),
    ]
    for name, actual, expected, tol, kind in rows:
        abs_err = abs(actual - expected)
        rel_err = abs_err / max(abs(expected), 1e-15)
        err = abs_err if kind == "abs" else rel_err
        print(f"  {name:24s} vir={actual:14.6f} ref={expected:14.6f} abs={abs_err:.3e} rel={rel_err:.3e} ({kind}<={tol:.1e})")
        assert err <= tol, f"Metric {name} exceeded tolerance: {err} > {tol}"

print("=== Resona vs librosa quantitative matrix ===")
verify_metrics(m)

# Negative control 1: NaN injection must be rejected
m_nan = m.copy()
m_nan[2] = float("nan")
try:
    verify_metrics(m_nan)
    raise SystemExit("FAIL: NaN negative control was not rejected")
except AssertionError:
    print("PASS negative-control-nan rejected")

# Negative control 2: +5% centroid drift must be rejected
m_drift = m.copy()
m_drift[2] *= 1.05
try:
    verify_metrics(m_drift)
    raise SystemExit("FAIL: centroid drift negative control was not rejected")
except AssertionError:
    print("PASS negative-control-centroid-drift rejected")

print("RESONA_EXTERNAL_ORACLE_PASS")
PY
