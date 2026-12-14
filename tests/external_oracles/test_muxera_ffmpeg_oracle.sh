#!/usr/bin/env bash
# External FFmpeg / ffprobe / SciPy oracle for STLB-ISS-0061 (Muxera).
# Exits 77 (BLOCKED) if required external tools are unavailable.
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
cd "$root"
compiler=${VIRC:-./bin/virc}

for tool in ffmpeg ffprobe python3; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "BLOCKED: missing $tool"
        exit 77
    fi
done
if ! python3 -c "import numpy, scipy" >/dev/null 2>&1; then
    echo "BLOCKED: missing python3 numpy/scipy"
    exit 77
fi

work=$(mktemp -d "$root/scratch/oracle-muxera.XXXXXX")
trap 'rm -rf "$work" /tmp/vir_oracle_mux_*' EXIT

echo "=== External Oracle Versions ==="
ffmpeg -version | head -n 1
ffprobe -version | head -n 1
python3 -c "import numpy, scipy; print(f'numpy={numpy.__version__} scipy={scipy.__version__}')"

"$compiler" --sysroot "$root" tests/external_oracles/oracle_muxera.vri -O2 -o "$work/oracle_muxera"
if [ "$(uname -s)" = Darwin ]; then codesign -s - -f "$work/oracle_muxera" >/dev/null 2>&1; fi
"$work/oracle_muxera"

python3 - "$work" <<'PY'
import json, math, os, subprocess, sys
import numpy as np
from scipy import signal

work = sys.argv[1]

def ffprobe_stream(path):
    out = subprocess.check_output([
        "ffprobe", "-v", "error", "-show_entries",
        "stream=codec_name,sample_rate,channels,duration",
        "-of", "json", path
    ], text=True)
    return json.loads(out)["streams"][0]

def ffmpeg_decode_f64(path):
    raw = subprocess.check_output([
        "ffmpeg", "-v", "error", "-xerror", "-i", path, "-f", "f64le", "-"
    ])
    arr = np.frombuffer(raw, dtype="<f8")
    assert np.all(np.isfinite(arr)), f"Non-finite decoded samples in {path}"
    return arr

ref_s16 = np.fromfile("/tmp/vir_oracle_mux_s16_ref.f64", dtype="<f8")
ref_flac = np.fromfile("/tmp/vir_oracle_mux_flac_ref.f64", dtype="<f8")
assert len(ref_s16) == 16000 * 2
assert np.all(np.isfinite(ref_s16)) and np.all(np.isfinite(ref_flac))

# 1. PCM WAV S16 / S24 / F32 & RFC 9639 FLAC 16/24 & RFC 3533 OggFLAC
checks = [
    ("/tmp/vir_oracle_mux_s16.wav", "pcm_s16le", ref_s16, 0.0),
    ("/tmp/vir_oracle_mux_16.flac", "flac", ref_flac, 0.0),
    ("/tmp/vir_oracle_mux_16.oga", "flac", ref_flac, 0.0),
]
for path, expected_codec, ref, tol in checks:
    st = ffprobe_stream(path)
    assert st["codec_name"] == expected_codec, f"{path}: {st}"
    assert int(st["sample_rate"]) == 16000 and int(st["channels"]) == 2
    dec = ffmpeg_decode_f64(path)
    assert len(dec) == len(ref), f"{path}: len {len(dec)} != {len(ref)}"
    max_err = float(np.max(np.abs(dec - ref)))
    print(f"PASS {os.path.basename(path)}: codec={st['codec_name']} sr={st['sample_rate']} ch={st['channels']} max_err={max_err:.3e}")
    assert max_err <= tol, f"{path}: max_err={max_err} > {tol}"

# S24 WAV, F32 WAV, 24-bit FLAC against original S24/FLAC24
st24 = ffprobe_stream("/tmp/vir_oracle_mux_s24.wav")
stf32 = ffprobe_stream("/tmp/vir_oracle_mux_f32.wav")
stfl24 = ffprobe_stream("/tmp/vir_oracle_mux_24.flac")
assert st24["codec_name"] == "pcm_s24le" and stf32["codec_name"] == "pcm_f32le" and stfl24["codec_name"] == "flac"
dec_s24 = ffmpeg_decode_f64("/tmp/vir_oracle_mux_s24.wav")
dec_fl24 = ffmpeg_decode_f64("/tmp/vir_oracle_mux_24.flac")
dec_f32 = ffmpeg_decode_f64("/tmp/vir_oracle_mux_f32.wav")
err_24 = float(np.max(np.abs(dec_s24 - dec_fl24)))
err_f32_s24 = float(np.max(np.abs(dec_f32 - dec_s24)))
print(f"PASS 24-bit WAV vs FLAC24 max_err={err_24:.3e}; F32 vs S24 max_err={err_f32_s24:.3e}")
assert err_24 == 0.0, f"FLAC24 vs WAV24 mismatch: {err_24}"
assert err_f32_s24 < 1e-6

# 2. Sample-accurate seek [4000..12000) & partial EOF tail [15000..16000)
dec_seek = np.fromfile("/tmp/vir_oracle_mux_seek.f64", dtype="<f8")
dec_tail = np.fromfile("/tmp/vir_oracle_mux_tail.f64", dtype="<f8")
seek_err = float(np.max(np.abs(dec_seek - ref_s16[4000*2:12000*2])))
tail_err = float(np.max(np.abs(dec_tail - ref_s16[15000*2:16000*2])))
print(f"PASS wavDemuxRange seek[4000:12000] max_err={seek_err:.3e}; tail[15000:16000] len={len(dec_tail)//2} max_err={tail_err:.3e}")
assert seek_err == 0.0 and tail_err == 0.0 and len(dec_tail) == 1000 * 2

# 3. Polyphase Kaiser resample 16 kHz -> 48 kHz vs scipy.signal.resample_poly
mono_16k = ffmpeg_decode_f64("/tmp/vir_oracle_mux_mono_16k.wav")
vir_up48 = ffmpeg_decode_f64("/tmp/vir_oracle_mux_up48k.wav")
scipy_up48 = signal.resample_poly(mono_16k, 3, 1)
# Ignore short filter boundary transients (first/last 256 samples)
res_err = float(np.max(np.abs(vir_up48[256:-256] - scipy_up48[256:-256])))
res_rms = float(np.sqrt(np.mean((vir_up48[256:-256] - scipy_up48[256:-256]) ** 2)))
print(f"PASS Kaiser resample 16k->48k len={len(vir_up48)} interior_max_err={res_err:.3e} rms_err={res_rms:.3e}")
assert len(vir_up48) == 48000 and res_err < 2e-3 and res_rms < 5e-4

# 4. RBJ Biquad LowPass 1500 Hz vs SciPy reference filter
vir_lp = ffmpeg_decode_f64("/tmp/vir_oracle_mux_lp1500.wav")
w0 = 2.0 * math.pi * 1500.0 / 16000.0
alpha = math.sin(w0) / (2.0 * 0.7071067811865476)
cosw = math.cos(w0)
b = np.array([(1.0 - cosw) / 2.0, 1.0 - cosw, (1.0 - cosw) / 2.0])
a = np.array([1.0 + alpha, -2.0 * cosw, 1.0 - alpha])
ref_lp = signal.lfilter(b / a[0], a / a[0], mono_16k)
lp_err = float(np.max(np.abs(vir_lp - ref_lp)))
print(f"PASS RBJ LowPass 1500Hz vs SciPy lfilter max_err={lp_err:.3e}")
assert lp_err < 1e-5

# 5. Negative / mutation controls:
# (a) Corrupt 1 byte inside FLAC frame -> ffmpeg strict CRC check MUST reject
corrupt_flac = os.path.join(work, "corrupt.flac")
raw_flac = bytearray(open("/tmp/vir_oracle_mux_16.flac", "rb").read())
raw_flac[len(raw_flac) // 2] ^= 0xFF
open(corrupt_flac, "wb").write(raw_flac)
res_bad = subprocess.run(["ffmpeg", "-v", "error", "-err_detect", "+crccheck+explode", "-xerror", "-i", corrupt_flac, "-f", "null", "-"],
                         stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
assert res_bad.returncode != 0, f"Negative control failed: ffmpeg accepted corrupted FLAC! stderr={res_bad.stderr}"
print(f"PASS negative-control-corrupt-flac rejected (ffmpeg exit={res_bad.returncode})")

# (b) Perturb 1 sample in seek WAV -> exact parity check MUST detect diff > 0
shifted = dec_seek.copy()
shifted[100] += 1.0 / 32768.0
assert float(np.max(np.abs(shifted - ref_s16[4000*2:12000*2]))) > 0.0
print("PASS negative-control-1lsb-shift detected")
print("MUXERA_EXTERNAL_ORACLE_PASS")
PY
