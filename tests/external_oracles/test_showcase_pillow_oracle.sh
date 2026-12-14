#!/usr/bin/env bash
# External 180-frame 1080p@30fps Showcase & Python+Pillow+NumPy+FFmpeg comparison oracle
# for STLB-ISS-0071 / STLB-ISS-0074 (VIRC-ISS-0136).
# Exits 77 (BLOCKED) if macOS Metal/VideoToolbox or ffmpeg/ffprobe/Pillow/numpy are unavailable.
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
cd "$root"
compiler=${VIRC:-./bin/virc}

if [ "$(uname -s)" != Darwin ] || [ "$(uname -m)" != arm64 ]; then
    echo "BLOCKED: 1080p Metal/VideoToolbox showcase oracle requires macOS ARM64"
    exit 77
fi
for tool in ffmpeg ffprobe python3; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "BLOCKED: missing $tool"
        exit 77
    fi
done
if ! python3 -c "import PIL, numpy" >/dev/null 2>&1; then
    echo "BLOCKED: missing python3 Pillow/numpy"
    exit 77
fi

work=$(mktemp -d "$root/scratch/oracle-showcase.XXXXXX")
trap 'rm -rf "$work"' EXIT

echo "=== External Oracle Versions ==="
ffmpeg -version | head -n 1
ffprobe -version | head -n 1
python3 -c "import PIL, numpy; print(f'Pillow={PIL.__version__} numpy={numpy.__version__}')"

# 1. Build and run actual 180-frame Vir 3.0 lyric showcase (1 warmup + 3 measured reps)
"$compiler" --sysroot "$root" examples/multimedia/vir_lyric_showcase.vri -O2 -o "$work/vir_showcase"
codesign -s - -f "$work/vir_showcase" >/dev/null 2>&1

echo "=== Vir 3.0 Showcase (1 warmup + 3 measured reps, 180f 1920x1080@30fps) ==="
"$work/vir_showcase" > "$work/vir_warm.log" 2>&1
if ! grep -Fq "SHOWCASE_RENDER_OK" "$work/vir_warm.log"; then
    cat "$work/vir_warm.log"
    exit 1
fi

for rep in 1 2 3; do
    /usr/bin/time -l "$work/vir_showcase" > "$work/vir_rep${rep}.log" 2>&1
    awk -v rep="$rep" '
        /setup_ms=/ { getline v; setup=v }
        /render_encode_180f_ms=/ { getline v; re=v }
        /total_ms=/ { getline v; tot=v }
        / real / { wall=$1 }
        /peak memory footprint/ { mem=$1 / 1048576 }
        END {
            fps = (re > 0) ? (180.0 / (re / 1000.0)) : 0
            printf "vir_rep%d: setup_ms=%s render_encode_180f_ms=%s (%.1f fps) total_ms=%s wall=%.2fs peak_mem=%.2fMiB\n", rep, setup, re, fps, tot, wall, mem
        }' "$work/vir_rep${rep}.log"
done

# 2. Apples-to-apples Python + Pillow + NumPy + FFmpeg comparison (h264_videotoolbox & libx264)
echo "=== Python + Pillow + NumPy + FFmpeg comparison (180f 1920x1080@30fps) ==="
python3 - "$work" <<'PY'
import json, math, os, struct, subprocess, sys, time
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

work = sys.argv[1]
W, H, FRAMES, FPS = 1920, 1080, 180, 30

def load_font(size):
    for p in ("/System/Library/Fonts/Avenir Next.ttc", "/System/Library/Fonts/Helvetica.ttc"):
        if os.path.exists(p):
            try:
                return ImageFont.truetype(p, size, index=4 if p.endswith("Avenir Next.ttc") else 0)
            except Exception:
                return ImageFont.truetype(p, size)
    return ImageFont.load_default()

def run_pillow_bench(encoder_name, extra_args, out_mp4):
    t0 = time.perf_counter()
    # Backdrop (linear gradient + bokeh blur + rounded frame border)
    y = np.linspace(0.0, 1.0, H, dtype=np.float32)[:, None]
    x = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
    g = 0.5 * (x + y)
    bg_arr = np.zeros((H, W, 4), dtype=np.uint8)
    bg_arr[..., 0] = (10 + 36 * g).astype(np.uint8)
    bg_arr[..., 1] = 18
    bg_arr[..., 2] = (42 - 6 * g).astype(np.uint8)
    bg_arr[..., 3] = 255
    bg = Image.fromarray(bg_arr)
    bokeh = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    bd = ImageDraw.Draw(bokeh)
    for cx, cy, r, col in [
        (280, 320, 85, (255, 200, 110, 55)),
        (1620, 260, 110, (110, 195, 255, 50)),
        (1480, 520, 62, (255, 130, 175, 48)),
        (440, 560, 54, (140, 230, 210, 46)),
    ]:
        bd.ellipse((cx - r, cy - r, cx + r, cy + r), fill=col)
    bokeh = bokeh.filter(ImageFilter.GaussianBlur(radius=14))
    bg = Image.alpha_composite(bg, bokeh)
    d_bg = ImageDraw.Draw(bg)
    d_bg.rounded_rectangle((36, 32, 1884, 1048), radius=24, outline=(255, 225, 165, 55), width=2)
    font_title = load_font(44)
    font_lyric = load_font(56)
    base_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(base_layer).text((640, 680), "Vir 3.0 Native Multimedia Showcase", font=font_lyric, fill=(235, 240, 255, 255))
    hi_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(hi_layer).text((640, 680), "Vir 3.0 Native Multimedia Showcase", font=font_lyric, fill=(255, 210, 95, 255))
    t_setup = time.perf_counter()

    # Audio 6s 48kHz stereo WAV
    sr = 48000
    t_aud = np.arange(sr * 6, dtype=np.float32) / sr
    sig = (0.3 * np.sin(2 * np.pi * 220.0 * t_aud) + 0.2 * np.sin(2 * np.pi * 330.0 * t_aud))
    pcm = np.clip(sig * 32767.0, -32768, 32767).astype("<i2")
    stereo = np.stack([pcm, pcm], axis=1)
    wav_path = os.path.join(work, f"aud_{encoder_name}.raw")
    stereo.tofile(wav_path)

    cmd = [
        "ffmpeg", "-v", "error", "-y",
        "-f", "rawvideo", "-pix_fmt", "rgba", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "pipe:0",
        "-f", "s16le", "-ar", str(sr), "-ac", "2", "-i", wav_path,
        "-c:v", encoder_name, *extra_args, "-pix_fmt", "yuv420p",
        "-c:a", "aac", "-b:a", "320k", "-movflags", "+faststart", out_mp4
    ]
    t_loop0 = time.perf_counter()
    proc = subprocess.Popen(cmd, stdin=subprocess.PIPE)
    for f in range(FRAMES):
        frame = bg.copy()
        draw = ImageDraw.Draw(frame)
        # 56-bar rounded equalizer
        for b in range(56):
            bh = int(30 + 140 * abs(math.sin(0.18 * f + 0.27 * b)))
            bx = 160 + b * 28
            draw.rounded_rectangle((bx, 940 - bh, bx + 20, 940), radius=6, fill=(255, 195, 95, 220))
        # Karaoke clip sweep
        sweep_x = 640 + int(680 * ((f % 60) / 60.0))
        frame.alpha_composite(base_layer)
        crop = hi_layer.crop((0, 0, sweep_x, H))
        frame.alpha_composite(crop, (0, 0))
        proc.stdin.write(frame.tobytes())
    proc.stdin.close()
    rc = proc.wait()
    t_end = time.perf_counter()
    assert rc == 0, f"ffmpeg {encoder_name} failed rc={rc}"
    setup_ms = (t_setup - t0) * 1000.0
    re_ms = (t_end - t_loop0) * 1000.0
    tot_ms = (t_end - t0) * 1000.0
    fps = FRAMES / (re_ms / 1000.0)
    print(f"python_{encoder_name}: setup_ms={setup_ms:.1f} render_encode_180f_ms={re_ms:.1f} ({fps:.1f} fps) total_ms={tot_ms:.1f}")
    return re_ms, tot_ms, fps

vt_mp4 = os.path.join(work, "py_vt.mp4")
x264_mp4 = os.path.join(work, "py_x264.mp4")
py_vt_re, py_vt_tot, py_vt_fps = run_pillow_bench("h264_videotoolbox", ["-b:v", "10M"], vt_mp4)
py_x264_re, py_x264_tot, py_x264_fps = run_pillow_bench("libx264", ["-preset", "veryfast", "-b:v", "10M"], x264_mp4)

# 3. Independent ffprobe + faststart box + zero-error decode oracle on Vir & Python MP4s
def verify_mp4(path, label):
    assert os.path.getsize(path) > 100000, f"{label}: file too small"
    probe = json.loads(subprocess.check_output([
        "ffprobe", "-v", "error",
        "-show_entries", "stream=codec_name,codec_type,width,height,r_frame_rate,sample_rate,duration,nb_frames",
        "-of", "json", path
    ], text=True))
    streams = probe["streams"]
    vs = [s for s in streams if s["codec_type"] == "video"]
    aus = [s for s in streams if s["codec_type"] == "audio"]
    assert len(vs) == 1 and len(aus) == 1, f"{label}: stream count mismatch"
    v, a = vs[0], aus[0]
    assert v["codec_name"] == "h264" and v["width"] == 1920 and v["height"] == 1080
    assert v["r_frame_rate"] == "30/1" and int(v["nb_frames"]) == 180
    assert a["codec_name"] == "aac" and int(a["sample_rate"]) == 48000
    assert abs(float(v["duration"]) - 6.0) <= 0.05
    assert abs(float(a["duration"]) - float(v["duration"])) <= 0.1
    # Faststart MP4 top-level box walk: moov before mdat
    raw = open(path, "rb").read()
    boxes = []
    pos = 0
    while pos < len(raw):
        assert pos + 8 <= len(raw)
        sz, kind = struct.unpack(">I4s", raw[pos:pos+8])
        assert sz >= 8 and pos + sz <= len(raw)
        boxes.append(kind.decode("ascii"))
        pos += sz
    assert "moov" in boxes and "mdat" in boxes and boxes.index("moov") < boxes.index("mdat"), f"{label}: not faststart ({boxes})"
    dec = subprocess.run(["ffmpeg", "-v", "error", "-xerror", "-i", path, "-f", "null", "-"],
                         stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
    assert dec.returncode == 0 and dec.stderr.strip() == "", f"{label}: ffmpeg decode errors: {dec.stderr}"
    print(f"PASS mp4_oracle({label}): 1920x1080@30fps 180f h264+aac faststart=1 decode_errors=0")

vir_mp4 = "examples/multimedia/vir_multimedia_showcase_1080p.mp4"
verify_mp4(vir_mp4, "vir_3.0_showcase")
verify_mp4(vt_mp4, "python_pillow_videotoolbox")
verify_mp4(x264_mp4, "python_pillow_libx264")

# Parse median Vir render_encode_180f_ms across 3 measured reps & compare against Python+Pillow
import re
vir_re_list = []
vir_tot_list = []
for rep in (1, 2, 3):
    txt = open(os.path.join(work, f"vir_rep{rep}.log")).read()
    m_re = re.search(r"render_encode_180f_ms=\s*(\d+)", txt)
    m_tot = re.search(r"total_ms=\s*(\d+)", txt)
    assert m_re and m_tot, f"Missing timing fields in vir_rep{rep}.log"
    vir_re_list.append(float(m_re.group(1)))
    vir_tot_list.append(float(m_tot.group(1)))
vir_re_med = float(np.median(vir_re_list))
vir_tot_med = float(np.median(vir_tot_list))
vir_fps_med = FRAMES / (vir_re_med / 1000.0)
print(f"SUMMARY Vir median: render_encode={vir_re_med:.1f}ms ({vir_fps_med:.1f} fps), total={vir_tot_med:.1f}ms")
print(f"SUMMARY Speedup vs Python+Pillow+VT: render_encode={py_vt_re/vir_re_med:.2f}x, total={py_vt_tot/vir_tot_med:.2f}x")
print(f"SUMMARY Speedup vs Python+Pillow+x264: render_encode={py_x264_re/vir_re_med:.2f}x, total={py_x264_tot/vir_tot_med:.2f}x")
assert vir_re_med < py_vt_re, f"Expected Vir render+encode ({vir_re_med:.1f}ms) faster than Python+Pillow+VT ({py_vt_re:.1f}ms)"

# 4. Negative control: corrupt MP4 moov/box header -> independent decode oracle MUST reject
bad_mp4 = os.path.join(work, "corrupt.mp4")
raw_bad = bytearray(open(vir_mp4, "rb").read())
raw_bad[32:96] = b"\xFF" * 64
open(bad_mp4, "wb").write(raw_bad)
try:
    verify_mp4(bad_mp4, "neg_corrupt_mp4")
    raise SystemExit("FAIL: corrupted MP4 negative control was not rejected")
except (AssertionError, subprocess.CalledProcessError, UnicodeDecodeError):
    print("PASS negative-control-corrupt-mp4 rejected")

print("SHOWCASE_PILLOW_ORACLE_PASS")
PY
