#!/usr/bin/env bash
# Independent decode oracle for artifacts produced by closure-audit media mode.
set -euo pipefail
for tool in ffprobe ffmpeg node djpeg; do
    if ! command -v "$tool" >/dev/null 2>&1; then echo "BLOCKED: missing $tool"; exit 77; fi
done
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
for variant in baseline progressive; do
    # Match the accepted libjpeg-turbo fancy-chroma reference, not FFmpeg's
    # different default JPEG chroma reconstruction policy.
    djpeg -ppm -outfile "$work/reference.ppm" "tests/multimedia/fixtures/${variant}_420.jpg"
    ffmpeg -v error -xerror -y -i "$work/reference.ppm" -f rawvideo -pix_fmt rgba "$work/reference.rgba"
    node - "/tmp/vir_pictura_$variant.rgba" "$work/reference.rgba" <<'JS'
const fs = require('node:fs'), assert = require('node:assert/strict');
const [actual, reference] = process.argv.slice(2).map(p => fs.readFileSync(p));
assert.equal(actual.length, 48 * 32 * 4);
assert.equal(reference.length, actual.length);
let error = 0, samples = 0;
for (let i = 0; i < actual.length; i++) {
    if (i % 4 === 3) { assert.equal(actual[i], 255); continue; }
    error += (actual[i] - reference[i]) ** 2; samples++;
}
const psnr = error === 0 ? Infinity : 10 * Math.log10(255 * 255 * samples / error);
assert.ok(psnr >= 45, `JPEG PSNR ${psnr} < 45 dB`);
console.log(`PASS: independent JPEG decoder PSNR=${psnr.toFixed(2)} dB; all pixels/alpha`);
JS
    rm "$work/reference.rgba"
done
ffmpeg -version | head -n 1
for name in vir_zero_ffmpeg_h264 vir_zero_ffmpeg_hevc vir_1080p_lyric_demo; do
    file="/tmp/$name.mp4"
    test -s "$file"
    ffprobe -v error -show_entries stream=codec_name,codec_type,width,height,r_frame_rate,sample_rate,duration,nb_frames -of json "$file" > "$work/probe.json"
    node - "$work/probe.json" "$name" "$file" <<'JS'
const fs = require('node:fs');
const assert = require('node:assert/strict');
const [probe, name, file] = process.argv.slice(2);
const streams = JSON.parse(fs.readFileSync(probe)).streams;
const video = streams.filter(s => s.codec_type === 'video');
const audio = streams.filter(s => s.codec_type === 'audio');
assert.equal(video.length, 1);
const v = video[0], hevc = name.includes('hevc'), full = name.includes('1080p');
assert.equal(v.codec_name, hevc ? 'hevc' : 'h264');
assert.equal(v.width, full ? 1920 : 640);
assert.equal(v.height, full ? 1080 : 360);
assert.equal(v.r_frame_rate, '30/1');
assert.equal(Number(v.nb_frames), hevc ? 15 : 30);
assert.equal(Number(v.duration), hevc ? 0.5 : 1);
assert.equal(audio.length, hevc ? 0 : 1);
if (!hevc) {
    assert.equal(audio[0].codec_name, 'aac');
    assert.equal(Number(audio[0].sample_rate), 48000);
    assert.ok(Number.isFinite(Number(audio[0].duration)));
    assert.ok(Math.abs(Number(audio[0].duration) - Number(v.duration)) <= 1 / 30);
}
// Walk top-level boxes; searching byte strings could match payload by accident.
const bytes = fs.readFileSync(file), boxes = [];
for (let p = 0; p < bytes.length;) {
    assert.ok(p + 8 <= bytes.length);
    const size = bytes.readUInt32BE(p), kind = bytes.toString('ascii', p + 4, p + 8);
    assert.ok(size >= 8 && p + size <= bytes.length);
    boxes.push(kind); p += size;
}
assert.ok(boxes.includes('moov') && boxes.includes('mdat'));
assert.ok(boxes.indexOf('moov') < boxes.indexOf('mdat'));
JS
    ffmpeg -v error -xerror -i "$file" -f null - > "$work/decode.log" 2>&1 || { cat "$work/decode.log"; exit 1; }
    test ! -s "$work/decode.log"
    echo "PASS: $name exact streams, A/V duration, faststart boxes and independent decode"
done
