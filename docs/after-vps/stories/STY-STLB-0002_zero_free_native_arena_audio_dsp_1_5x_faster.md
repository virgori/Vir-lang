---
id: "STY-STLB-0002"
domain: "STLB"
tier: "T0"
category: "performance-memory"
status: "CONCLUDED"
date: "2026-12-03"
title: "Xóa sạch 21 hàm *Free() & 223 lời gọi free trên 37 module âm thanh (audio/resona/muxera/flexion): chuyển 100% sang Arena bản địa và tăng tốc thêm 1.40×–1.58×"
parent: null
children: []
vps_refs:
  - "VIR-SPC-0005"
  - "VIR-SPC-0020"
  - "STLB-ISS-0061"
  - "STLB-ISS-0062"
  - "STLB-ISS-0063"
  - "STLB-RPT-0059"
  - "STLB-RPT-0060"
  - "STLB-RPT-0061"
tags:
  - "arena"
  - "zero-free"
  - "audio-dsp"
  - "resona"
  - "muxera"
  - "flexion"
  - "neon"
---

# STY-STLB-0002 — Xóa sạch `free()` thủ công trên 37 module âm thanh (`audio`/`resona`/`muxera`/`flexion`): Arena bản địa 100% nhanh hơn `1.40×–1.58×`

## 1. Tóm tắt một dòng
Thay vì chấp nhận 21 hàm `*Free(...)` kiểu C/C++ rải khắp 3 thư viện âm thanh native (**Resona** / Librosa, **Muxera** / FFmpeg, **Flexion** / Rubber Band R3), toàn bộ 37 module được chuyển sang **arena bản địa 100% (`arena: ... end`)** với **0 lệnh `free()` thủ công** — vừa dọn sạch API lẫn 223 lời gọi `*Free()` trong test, vừa **tăng tốc toàn bộ workload DSP thêm `1.40×–1.58×`** nhờ thu hồi $O(1)$ chỉ bằng 1 lệnh `STR` ARM64 (`MIR_MEM_RESET`).

## 2. Cơ chế thực thi & bằng chứng hạ mã (`virc 2026.2.49`)
- **Xác minh ARM64 (`intrinsics_builtin.vri`):** `alloc()` cấp phát trực tiếp bằng inline bump-pointer trên native arena (`x28`); `arena: ... end` và vòng lặp thu hồi $O(1)$ chỉ bằng 1 lệnh `STR` (`MIR_MEM_RESET`).
- **Chiến lược zero-copy + zero-free:** Pre-alloc output buffer trước khối `arena: ... end` (chỉ rõ *cái gì được phép thoát* theo đúng triết lý `VIR-SPC-0005`), bọc toàn bộ scratchpad/buffer trung gian vào `arena: ... end` để tự thu hồi tức thì.
- **Dọn sạch hoàn toàn `free()` thủ công:**
  - Xóa **21 hàm `*Free(...)`** khỏi **37 module** `stdlib/vir/{audio,resona,muxera,flexion}/` (`audioBufferFree`, `spectrogramFree`, `byteBufferFree`, `mediaFrameFree`, `flexionResultFree`, `featureSeriesFree`, `analysisPlanFree`, `flexionLiveFree`, ...).
  - Xóa **223 lời gọi `*Free(...)`** trên toàn bộ 18 file trong `tests/audio/` và `tests/audio/benchAudioSuite.vri` (`0` lời gọi `free(`/`Free(` còn sót).

## 3. Kiểm chứng & Benchmark `-O2` NEON (`1.0s @ 16 kHz`, `virc 2026.2.49`)
- `./run_tests.sh 32`: **18/18 PASS** (`-O0`), gồm `testAudioArenaStress.vri` (**>395 MB** cấp phát tích lũy chạy gọn dưới trần **256 MB** với **zero `free`**).
- `-O1` & `-O2`: **PASS 100%** trên stress & full-contract suites (`Resona`, `Muxera`, `Flexion`).
- `python3 tools/check_registry_naming.py`: **PASS 62 file(s)** (`VIR-SPC-0020`).

| Workload (`benchAudioSuite.vri`) | Trước (`-O2` manual `free`) | Sau (Arena bản địa `-O2` median) | Best (3 lượt) | Tốc độ Realtime |
| :--- | ---: | ---: | ---: | ---: |
| Resona STFT + ISTFT (1s mono) | `12.26 ms` | **`8.77 ms`** | `8.48 ms` | **113.9× RT** (best `117.8×`) |
| Resona STFT + Mel40 + MFCC13 + Centroid | — | **`36.04 ms`** | `35.73 ms` | **27.7× RT** |
| Resona YIN Pitch Track (1s mono) | `10.15 ms` | **`6.43 ms`** | `6.25 ms` | **155.5× RT** (best `159.9×`) |
| Muxera Biquad + Comp + Limiter (1s stereo) | — | **`30.96 ms`** | `30.63 ms` | **32.2× RT** |
| Muxera Kaiser Resample 16k→48k (1s) | `11.13 ms` | **`7.60 ms`** | `7.07 ms` | **131.4× RT** (best `141.3×`) |
| Muxera FLAC Encode FIXED+Rice (1s stereo) | `10.95 ms` | **`7.09 ms`** | `6.82 ms` | **140.8× RT** (best `146.4×`) |
| Muxera FLAC Decode (1s stereo) | `6.60 ms` | **`4.19 ms`** | `4.18 ms` | **238.2× RT** (best `239.1×`) |
| Muxera OggFLAC Mux+Demux (1s stereo) | — | **`17.04 ms`** | `16.79 ms` | **58.6× RT** |
| Flexion R3 3-Scale Stretch 1.25× (1s) | `107.93 ms` | **`71.89 ms`** | `71.20 ms` | **13.9× RT** (best `14.0×`) |
| Flexion R3 Pitch +4 st + Formant (1s) | `207.47 ms` | **`135.56 ms`** | `135.00 ms` | **7.3× RT** (best `7.4×`) |

## 4. Ý nghĩa đối với triết lý Vir
Đây là bằng chứng thực nghiệm sắc nét nhất cho luận điểm thiết kế của Vir (`VIR-SPC-0005` — *"thay đổi câu hỏi quản trị từ 'phải giải phóng cái gì' sang 'cái gì được phép thoát'"*): **bỏ `free()` thủ công không những làm API gọn sạch và an toàn hơn, mà còn nhanh hơn chính bản quản lý bộ nhớ thủ công từ `1.40×` đến `1.58×` trên workload DSP nặng.**
