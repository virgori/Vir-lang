/*
 * tools/media_apple/vir_media_apple.c
 * ===================================
 * STLB-PLN-0060 Phase 3: Opt-in macOS native media provider bridging Apple
 * VideoToolbox (H.264 / HEVC hardware encoder) and AudioToolbox (AAC-LC encoder)
 * into a synchronous, callback-free 64-bit C ABI loaded lazily by Vir via dlopen.
 *
 * Links exclusively against built-in macOS system frameworks (zero third-party
 * dependencies, zero ffmpeg).
 */

#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <pthread.h>

#include <CoreFoundation/CoreFoundation.h>
#include <CoreMedia/CoreMedia.h>
#include <CoreVideo/CoreVideo.h>
#include <VideoToolbox/VideoToolbox.h>
#include <AudioToolbox/AudioToolbox.h>

/* ═══════════════════════════════════════════════════════════════════════════
 * VideoToolbox Hardware H.264 / HEVC Encoder
 * ═══════════════════════════════════════════════════════════════════════════ */

typedef struct {
    uint8_t *data;
    int64_t  size;
    int64_t  pts;
    int64_t  duration;
    int64_t  is_keyframe;
} VirVideoPacket;

typedef struct {
    VTCompressionSessionRef session;
    int64_t width;
    int64_t height;
    int64_t fps_num;
    int64_t fps_den;
    int64_t codec_id; /* 0 = H264, 1 = HEVC */
    int64_t full_range;

    pthread_mutex_t lock;
    uint8_t *extradata;
    int64_t  extradata_size;

    VirVideoPacket *packets;
    int64_t packet_count;
    int64_t packet_cap;
    int32_t last_status;
} VirVtEncoder;

static void vt_output_callback(
    void *outputCallbackRefCon,
    void *sourceFrameRefCon,
    OSStatus status,
    VTEncodeInfoFlags infoFlags,
    CMSampleBufferRef sampleBuffer
) {
    (void)sourceFrameRefCon;
    (void)infoFlags;
    VirVtEncoder *enc = (VirVtEncoder *)outputCallbackRefCon;
    if (!enc) return;

    pthread_mutex_lock(&enc->lock);
    if (status != noErr || !sampleBuffer || !CMSampleBufferDataIsReady(sampleBuffer)) {
        if (status != noErr) enc->last_status = (int32_t)status;
        pthread_mutex_unlock(&enc->lock);
        return;
    }

    /* Extract avcC / hvcC decoder config record once */
    if (!enc->extradata) {
        CMFormatDescriptionRef fmt = CMSampleBufferGetFormatDescription(sampleBuffer);
        if (fmt) {
            CFDictionaryRef atoms = (CFDictionaryRef)CMFormatDescriptionGetExtension(
                fmt, kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms
            );
            if (atoms) {
                CFStringRef key = (enc->codec_id == 1) ? CFSTR("hvcC") : CFSTR("avcC");
                CFDataRef cfgData = (CFDataRef)CFDictionaryGetValue(atoms, key);
                if (cfgData && CFDataGetLength(cfgData) > 0) {
                    CFIndex cfgLen = CFDataGetLength(cfgData);
                    enc->extradata = (uint8_t *)malloc((size_t)cfgLen);
                    if (enc->extradata) {
                        memcpy(enc->extradata, CFDataGetBytePtr(cfgData), (size_t)cfgLen);
                        enc->extradata_size = (int64_t)cfgLen;
                    }
                }
            }
        }
    }

    /* Determine sync/keyframe flag */
    int64_t is_key = 1;
    CFArrayRef attachments = CMSampleBufferGetSampleAttachmentsArray(sampleBuffer, false);
    if (attachments && CFArrayGetCount(attachments) > 0) {
        CFDictionaryRef dict = (CFDictionaryRef)CFArrayGetValueAtIndex(attachments, 0);
        if (dict) {
            CFBooleanRef notSync = (CFBooleanRef)CFDictionaryGetValue(dict, kCMSampleAttachmentKey_NotSync);
            if (notSync && CFBooleanGetValue(notSync)) {
                is_key = 0;
            }
        }
    }

    CMBlockBufferRef blockBuf = CMSampleBufferGetDataBuffer(sampleBuffer);
    if (!blockBuf) {
        pthread_mutex_unlock(&enc->lock);
        return;
    }
    size_t totalLen = CMBlockBufferGetDataLength(blockBuf);
    if (totalLen == 0) {
        pthread_mutex_unlock(&enc->lock);
        return;
    }

    uint8_t *copyBuf = (uint8_t *)malloc(totalLen);
    if (!copyBuf) {
        enc->last_status = -108;
        pthread_mutex_unlock(&enc->lock);
        return;
    }
    OSStatus copyErr = CMBlockBufferCopyDataBytes(blockBuf, 0, totalLen, copyBuf);
    if (copyErr != noErr) {
        free(copyBuf);
        enc->last_status = (int32_t)copyErr;
        pthread_mutex_unlock(&enc->lock);
        return;
    }

    if (enc->packet_count >= enc->packet_cap) {
        int64_t newCap = enc->packet_cap == 0 ? 64 : enc->packet_cap * 2;
        VirVideoPacket *grown = (VirVideoPacket *)realloc(enc->packets, (size_t)newCap * sizeof(VirVideoPacket));
        if (!grown) {
            free(copyBuf);
            enc->last_status = -108;
            pthread_mutex_unlock(&enc->lock);
            return;
        }
        enc->packets = grown;
        enc->packet_cap = newCap;
    }

    CMTime pts = CMSampleBufferGetPresentationTimeStamp(sampleBuffer);
    CMTime dur = CMSampleBufferGetDuration(sampleBuffer);
    int64_t ptsVal = CMTIME_IS_VALID(pts) ? pts.value : enc->packet_count;
    int64_t durVal = (CMTIME_IS_VALID(dur) && dur.value > 0) ? dur.value : enc->fps_den;

    VirVideoPacket *pkt = &enc->packets[enc->packet_count++];
    pkt->data = copyBuf;
    pkt->size = (int64_t)totalLen;
    pkt->pts = ptsVal;
    pkt->duration = durVal;
    pkt->is_keyframe = is_key;

    pthread_mutex_unlock(&enc->lock);
}

int64_t vir_vt_is_available(void) {
    return 1;
}

void *vir_vt_open(
    int64_t width,
    int64_t height,
    int64_t fps_num,
    int64_t fps_den,
    int64_t bitrate_bps,
    int64_t gop_size,
    int64_t codec_id,
    int64_t full_range
) {
    if (width <= 0 || height <= 0 || (width & 1) != 0 || (height & 1) != 0) return NULL;
    if (fps_num <= 0 || fps_den <= 0 || bitrate_bps <= 0) return NULL;
    if (codec_id != 0 && codec_id != 1) return NULL;

    VirVtEncoder *enc = (VirVtEncoder *)calloc(1, sizeof(VirVtEncoder));
    if (!enc) return NULL;
    enc->width = width;
    enc->height = height;
    enc->fps_num = fps_num;
    enc->fps_den = fps_den;
    enc->codec_id = codec_id;
    enc->full_range = full_range;
    pthread_mutex_init(&enc->lock, NULL);

    OSType pixFmt = full_range
        ? kCVPixelFormatType_420YpCbCr8BiPlanarFullRange
        : kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange;
    CFMutableDictionaryRef srcAttrs = CFDictionaryCreateMutable(
        kCFAllocatorDefault, 5,
        &kCFTypeDictionaryKeyCallBacks,
        &kCFTypeDictionaryValueCallBacks
    );
    if (srcAttrs) {
        int32_t fmt32 = (int32_t)pixFmt;
        int32_t w32 = (int32_t)width;
        int32_t h32 = (int32_t)height;
        CFNumberRef fmtNum = CFNumberCreate(kCFAllocatorDefault, kCFNumberSInt32Type, &fmt32);
        CFNumberRef wNum = CFNumberCreate(kCFAllocatorDefault, kCFNumberSInt32Type, &w32);
        CFNumberRef hNum = CFNumberCreate(kCFAllocatorDefault, kCFNumberSInt32Type, &h32);
        CFDictionaryRef ioProps = CFDictionaryCreate(
            kCFAllocatorDefault, NULL, NULL, 0,
            &kCFTypeDictionaryKeyCallBacks,
            &kCFTypeDictionaryValueCallBacks
        );
        if (fmtNum) { CFDictionarySetValue(srcAttrs, kCVPixelBufferPixelFormatTypeKey, fmtNum); CFRelease(fmtNum); }
        if (wNum) { CFDictionarySetValue(srcAttrs, kCVPixelBufferWidthKey, wNum); CFRelease(wNum); }
        if (hNum) { CFDictionarySetValue(srcAttrs, kCVPixelBufferHeightKey, hNum); CFRelease(hNum); }
        if (ioProps) { CFDictionarySetValue(srcAttrs, kCVPixelBufferIOSurfacePropertiesKey, ioProps); CFRelease(ioProps); }
        CFDictionarySetValue(srcAttrs, kCVPixelBufferMetalCompatibilityKey, kCFBooleanTrue);
    }

    CMVideoCodecType cmCodec = (codec_id == 1) ? kCMVideoCodecType_HEVC : kCMVideoCodecType_H264;
    OSStatus err = VTCompressionSessionCreate(
        kCFAllocatorDefault,
        (int32_t)width,
        (int32_t)height,
        cmCodec,
        NULL,
        srcAttrs,
        kCFAllocatorDefault,
        vt_output_callback,
        enc,
        &enc->session
    );
    if (srcAttrs) CFRelease(srcAttrs);
    if (err != noErr || !enc->session) {
        pthread_mutex_destroy(&enc->lock);
        free(enc);
        return NULL;
    }

    VTSessionSetProperty(enc->session, kVTCompressionPropertyKey_RealTime, kCFBooleanFalse);
    VTSessionSetProperty(enc->session, kVTCompressionPropertyKey_AllowFrameReordering, kCFBooleanFalse);

    int32_t br32 = (int32_t)bitrate_bps;
    CFNumberRef brNum = CFNumberCreate(kCFAllocatorDefault, kCFNumberSInt32Type, &br32);
    if (brNum) {
        VTSessionSetProperty(enc->session, kVTCompressionPropertyKey_AverageBitRate, brNum);
        CFRelease(brNum);
    }

    if (gop_size > 0) {
        int32_t gop32 = (int32_t)gop_size;
        CFNumberRef gopNum = CFNumberCreate(kCFAllocatorDefault, kCFNumberSInt32Type, &gop32);
        if (gopNum) {
            VTSessionSetProperty(enc->session, kVTCompressionPropertyKey_MaxKeyFrameInterval, gopNum);
            CFRelease(gopNum);
        }
    }

    double fpsVal = (double)fps_num / (double)fps_den;
    CFNumberRef fpsCf = CFNumberCreate(kCFAllocatorDefault, kCFNumberFloat64Type, &fpsVal);
    if (fpsCf) {
        VTSessionSetProperty(enc->session, kVTCompressionPropertyKey_ExpectedFrameRate, fpsCf);
        CFRelease(fpsCf);
    }

    CFStringRef profile = (codec_id == 1)
        ? kVTProfileLevel_HEVC_Main_AutoLevel
        : kVTProfileLevel_H264_High_AutoLevel;
    VTSessionSetProperty(enc->session, kVTCompressionPropertyKey_ProfileLevel, profile);

    VTSessionSetProperty(enc->session, kVTCompressionPropertyKey_ColorPrimaries, kCVImageBufferColorPrimaries_ITU_R_709_2);
    VTSessionSetProperty(enc->session, kVTCompressionPropertyKey_TransferFunction, kCVImageBufferTransferFunction_ITU_R_709_2);
    VTSessionSetProperty(enc->session, kVTCompressionPropertyKey_YCbCrMatrix, kCVImageBufferYCbCrMatrix_ITU_R_709_2);

    err = VTCompressionSessionPrepareToEncodeFrames(enc->session);
    if (err != noErr) {
        VTCompressionSessionInvalidate(enc->session);
        CFRelease(enc->session);
        pthread_mutex_destroy(&enc->lock);
        free(enc);
        return NULL;
    }
    return enc;
}

int64_t vir_vt_push_nv12(
    void *handle,
    const uint8_t *y_plane,
    const uint8_t *uv_plane,
    int64_t y_stride,
    int64_t uv_stride,
    int64_t frame_index
) {
    VirVtEncoder *enc = (VirVtEncoder *)handle;
    if (!enc || !enc->session || !y_plane || !uv_plane) return -1;

    OSType pixFmt = enc->full_range
        ? kCVPixelFormatType_420YpCbCr8BiPlanarFullRange
        : kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange;

    CVPixelBufferRef pixBuf = NULL;
    CVReturn cvErr = CVPixelBufferCreate(
        kCFAllocatorDefault,
        (size_t)enc->width,
        (size_t)enc->height,
        pixFmt,
        NULL,
        &pixBuf
    );
    if (cvErr != kCVReturnSuccess || !pixBuf) return -2;

    CVPixelBufferLockBaseAddress(pixBuf, 0);
    uint8_t *dstY = (uint8_t *)CVPixelBufferGetBaseAddressOfPlane(pixBuf, 0);
    size_t dstYStride = CVPixelBufferGetBytesPerRowOfPlane(pixBuf, 0);
    uint8_t *dstUV = (uint8_t *)CVPixelBufferGetBaseAddressOfPlane(pixBuf, 1);
    size_t dstUVStride = CVPixelBufferGetBytesPerRowOfPlane(pixBuf, 1);

    for (int64_t row = 0; row < enc->height; ++row) {
        memcpy(dstY + (size_t)row * dstYStride, y_plane + (size_t)row * (size_t)y_stride, (size_t)enc->width);
    }
    int64_t uvHeight = enc->height / 2;
    for (int64_t row = 0; row < uvHeight; ++row) {
        memcpy(dstUV + (size_t)row * dstUVStride, uv_plane + (size_t)row * (size_t)uv_stride, (size_t)enc->width);
    }
    CVPixelBufferUnlockBaseAddress(pixBuf, 0);

    CMTime pts = CMTimeMake(frame_index * enc->fps_den, (int32_t)enc->fps_num);
    CMTime dur = CMTimeMake(enc->fps_den, (int32_t)enc->fps_num);
    VTEncodeInfoFlags flags = 0;
    OSStatus err = VTCompressionSessionEncodeFrame(enc->session, pixBuf, pts, dur, NULL, NULL, &flags);
    CVPixelBufferRelease(pixBuf);
    return (err == noErr) ? 0 : (int64_t)err;
}

void *vir_vt_acquire_pixel_buffer(void *handle) {
    VirVtEncoder *enc = (VirVtEncoder *)handle;
    if (!enc || !enc->session) return NULL;
    CVPixelBufferRef pixBuf = NULL;
    CVPixelBufferPoolRef pool = VTCompressionSessionGetPixelBufferPool(enc->session);
    if (pool) {
        CVReturn err = CVPixelBufferPoolCreatePixelBuffer(kCFAllocatorDefault, pool, &pixBuf);
        if (err == kCVReturnSuccess && pixBuf && CVPixelBufferGetIOSurface(pixBuf) != NULL) {
            return (void *)pixBuf;
        }
        if (pixBuf) {
            CVPixelBufferRelease(pixBuf);
            pixBuf = NULL;
        }
    }
    OSType pixFmt = enc->full_range
        ? kCVPixelFormatType_420YpCbCr8BiPlanarFullRange
        : kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange;
    CFMutableDictionaryRef attrs = CFDictionaryCreateMutable(
        kCFAllocatorDefault, 2,
        &kCFTypeDictionaryKeyCallBacks,
        &kCFTypeDictionaryValueCallBacks
    );
    if (attrs) {
        CFDictionaryRef ioProps = CFDictionaryCreate(
            kCFAllocatorDefault, NULL, NULL, 0,
            &kCFTypeDictionaryKeyCallBacks,
            &kCFTypeDictionaryValueCallBacks
        );
        if (ioProps) {
            CFDictionarySetValue(attrs, kCVPixelBufferIOSurfacePropertiesKey, ioProps);
            CFRelease(ioProps);
        }
        CFDictionarySetValue(attrs, kCVPixelBufferMetalCompatibilityKey, kCFBooleanTrue);
    }
    CVReturn err = CVPixelBufferCreate(
        kCFAllocatorDefault,
        (size_t)enc->width,
        (size_t)enc->height,
        pixFmt,
        attrs,
        &pixBuf
    );
    if (attrs) CFRelease(attrs);
    if (err != kCVReturnSuccess || !pixBuf) return NULL;
    return (void *)pixBuf;
}

void *vir_vt_pixel_buffer_iosurface(void *pixel_buffer) {
    if (!pixel_buffer) return NULL;
    return (void *)CVPixelBufferGetIOSurface((CVPixelBufferRef)pixel_buffer);
}

int64_t vir_vt_push_pixel_buffer(void *handle, void *pixel_buffer, int64_t frame_index) {
    VirVtEncoder *enc = (VirVtEncoder *)handle;
    CVPixelBufferRef pixBuf = (CVPixelBufferRef)pixel_buffer;
    if (!enc || !enc->session || !pixBuf) {
        if (pixBuf) CVPixelBufferRelease(pixBuf);
        return -1;
    }
    CMTime pts = CMTimeMake(frame_index * enc->fps_den, (int32_t)enc->fps_num);
    CMTime dur = CMTimeMake(enc->fps_den, (int32_t)enc->fps_num);
    VTEncodeInfoFlags flags = 0;
    OSStatus err = VTCompressionSessionEncodeFrame(enc->session, pixBuf, pts, dur, NULL, NULL, &flags);
    CVPixelBufferRelease(pixBuf);
    return (err == noErr) ? 0 : (int64_t)err;
}

int64_t vir_vt_release_pixel_buffer(void *pixel_buffer) {
    if (pixel_buffer) {
        CVPixelBufferRelease((CVPixelBufferRef)pixel_buffer);
    }
    return 0;
}

int64_t vir_vt_finish(void *handle) {
    VirVtEncoder *enc = (VirVtEncoder *)handle;
    if (!enc || !enc->session) return -1;
    OSStatus err = VTCompressionSessionCompleteFrames(enc->session, kCMTimeInvalid);
    return (err == noErr && enc->last_status == 0) ? 0 : (err != noErr ? (int64_t)err : (int64_t)enc->last_status);
}

int64_t vir_vt_get_extradata_size(void *handle) {
    VirVtEncoder *enc = (VirVtEncoder *)handle;
    if (!enc) return 0;
    pthread_mutex_lock(&enc->lock);
    int64_t sz = enc->extradata_size;
    pthread_mutex_unlock(&enc->lock);
    return sz;
}

int64_t vir_vt_copy_extradata(void *handle, uint8_t *dst, int64_t max_len) {
    VirVtEncoder *enc = (VirVtEncoder *)handle;
    if (!enc || !dst || max_len <= 0) return -1;
    pthread_mutex_lock(&enc->lock);
    int64_t n = enc->extradata_size;
    if (n <= 0 || n > max_len || !enc->extradata) {
        pthread_mutex_unlock(&enc->lock);
        return -1;
    }
    memcpy(dst, enc->extradata, (size_t)n);
    pthread_mutex_unlock(&enc->lock);
    return n;
}

int64_t vir_vt_packet_count(void *handle) {
    VirVtEncoder *enc = (VirVtEncoder *)handle;
    if (!enc) return 0;
    pthread_mutex_lock(&enc->lock);
    int64_t c = enc->packet_count;
    pthread_mutex_unlock(&enc->lock);
    return c;
}

int64_t vir_vt_packet_info(
    void *handle,
    int64_t index,
    int64_t *out_size,
    int64_t *out_pts,
    int64_t *out_duration,
    int64_t *out_keyframe
) {
    VirVtEncoder *enc = (VirVtEncoder *)handle;
    if (!enc || index < 0) return -1;
    pthread_mutex_lock(&enc->lock);
    if (index >= enc->packet_count) {
        pthread_mutex_unlock(&enc->lock);
        return -1;
    }
    VirVideoPacket *pkt = &enc->packets[index];
    if (out_size) *out_size = pkt->size;
    if (out_pts) *out_pts = pkt->pts;
    if (out_duration) *out_duration = pkt->duration;
    if (out_keyframe) *out_keyframe = pkt->is_keyframe;
    pthread_mutex_unlock(&enc->lock);
    return 0;
}

int64_t vir_vt_packet_copy(void *handle, int64_t index, uint8_t *dst, int64_t max_len) {
    VirVtEncoder *enc = (VirVtEncoder *)handle;
    if (!enc || !dst || index < 0) return -1;
    pthread_mutex_lock(&enc->lock);
    if (index >= enc->packet_count) {
        pthread_mutex_unlock(&enc->lock);
        return -1;
    }
    VirVideoPacket *pkt = &enc->packets[index];
    if (pkt->size > max_len) {
        pthread_mutex_unlock(&enc->lock);
        return -2;
    }
    memcpy(dst, pkt->data, (size_t)pkt->size);
    int64_t sz = pkt->size;
    pthread_mutex_unlock(&enc->lock);
    return sz;
}

void vir_vt_close(void *handle) {
    VirVtEncoder *enc = (VirVtEncoder *)handle;
    if (!enc) return;
    if (enc->session) {
        VTCompressionSessionInvalidate(enc->session);
        CFRelease(enc->session);
    }
    pthread_mutex_lock(&enc->lock);
    for (int64_t i = 0; i < enc->packet_count; ++i) {
        free(enc->packets[i].data);
    }
    free(enc->packets);
    free(enc->extradata);
    pthread_mutex_unlock(&enc->lock);
    pthread_mutex_destroy(&enc->lock);
    free(enc);
}

/* ═══════════════════════════════════════════════════════════════════════════
 * AudioToolbox Hardware/System AAC-LC Encoder
 * ═══════════════════════════════════════════════════════════════════════════ */

typedef struct {
    uint8_t *data;
    int64_t  size;
    int64_t  samples;
} VirAacPacket;

typedef struct {
    AudioConverterRef converter;
    int64_t sample_rate;
    int64_t channels;
    int64_t bitrate_bps;
    uint8_t asc[2];

    float   *pcm_fifo;
    int64_t  fifo_frames;
    int64_t  fifo_cap;
    int64_t  feed_cursor_frames;

    VirAacPacket *packets;
    int64_t packet_count;
    int64_t packet_cap;
} VirAacEncoder;

static int aac_sample_rate_index(int64_t sr) {
    static const int64_t rates[13] = {
        96000, 88200, 64000, 48000, 44100, 32000,
        24000, 22050, 16000, 12000, 11025, 8000, 7350
    };
    for (int i = 0; i < 13; ++i) {
        if (rates[i] == sr) return i;
    }
    return 3; /* fallback 48000 */
}

static OSStatus aac_input_data_proc(
    AudioConverterRef inAudioConverter,
    UInt32 *ioNumberDataPackets,
    AudioBufferList *ioData,
    AudioStreamPacketDescription **outDataPacketDescription,
    void *inUserData
) {
    (void)inAudioConverter;
    (void)outDataPacketDescription;
    VirAacEncoder *enc = (VirAacEncoder *)inUserData;
    int64_t avail = enc->fifo_frames - enc->feed_cursor_frames;
    if (avail <= 0) {
        *ioNumberDataPackets = 0;
        ioData->mBuffers[0].mData = NULL;
        ioData->mBuffers[0].mDataByteSize = 0;
        return noErr;
    }
    UInt32 toProvide = *ioNumberDataPackets;
    if ((int64_t)toProvide > avail) toProvide = (UInt32)avail;

    ioData->mBuffers[0].mNumberChannels = (UInt32)enc->channels;
    ioData->mBuffers[0].mData = enc->pcm_fifo + enc->feed_cursor_frames * enc->channels;
    ioData->mBuffers[0].mDataByteSize = toProvide * (UInt32)(enc->channels * sizeof(float));
    *ioNumberDataPackets = toProvide;
    enc->feed_cursor_frames += (int64_t)toProvide;
    return noErr;
}

static int64_t aac_drain_available(VirAacEncoder *enc) {
    uint8_t outBuf[8192];
    while (enc->fifo_frames - enc->feed_cursor_frames >= 1024) {
        AudioBufferList outList;
        outList.mNumberBuffers = 1;
        outList.mBuffers[0].mNumberChannels = (UInt32)enc->channels;
        outList.mBuffers[0].mDataByteSize = sizeof(outBuf);
        outList.mBuffers[0].mData = outBuf;

        AudioStreamPacketDescription pktDesc;
        memset(&pktDesc, 0, sizeof(pktDesc));
        UInt32 ioOutPackets = 1;

        OSStatus err = AudioConverterFillComplexBuffer(
            enc->converter,
            aac_input_data_proc,
            enc,
            &ioOutPackets,
            &outList,
            &pktDesc
        );
        if (err != noErr) return (int64_t)err;
        if (ioOutPackets == 0 || outList.mBuffers[0].mDataByteSize == 0) break;

        uint32_t pktLen = pktDesc.mDataByteSize > 0
            ? pktDesc.mDataByteSize
            : outList.mBuffers[0].mDataByteSize;
        uint32_t pktOff = (uint32_t)pktDesc.mStartOffset;
        if (pktOff + pktLen > sizeof(outBuf)) return -3;

        uint8_t *copyBuf = (uint8_t *)malloc(pktLen);
        if (!copyBuf) return -108;
        memcpy(copyBuf, outBuf + pktOff, pktLen);

        if (enc->packet_count >= enc->packet_cap) {
            int64_t newCap = enc->packet_cap == 0 ? 64 : enc->packet_cap * 2;
            VirAacPacket *grown = (VirAacPacket *)realloc(enc->packets, (size_t)newCap * sizeof(VirAacPacket));
            if (!grown) {
                free(copyBuf);
                return -108;
            }
            enc->packets = grown;
            enc->packet_cap = newCap;
        }
        VirAacPacket *pkt = &enc->packets[enc->packet_count++];
        pkt->data = copyBuf;
        pkt->size = (int64_t)pktLen;
        pkt->samples = 1024;
    }

    /* Compact consumed FIFO samples */
    if (enc->feed_cursor_frames > 0) {
        int64_t rem = enc->fifo_frames - enc->feed_cursor_frames;
        if (rem > 0) {
            memmove(
                enc->pcm_fifo,
                enc->pcm_fifo + enc->feed_cursor_frames * enc->channels,
                (size_t)(rem * enc->channels) * sizeof(float)
            );
        }
        enc->fifo_frames = rem;
        enc->feed_cursor_frames = 0;
    }
    return 0;
}

int64_t vir_aac_is_available(void) {
    return 1;
}

void *vir_aac_open(int64_t sample_rate, int64_t channels, int64_t bitrate_bps) {
    if (sample_rate <= 0 || (channels != 1 && channels != 2) || bitrate_bps <= 0) return NULL;

    AudioStreamBasicDescription inDesc;
    memset(&inDesc, 0, sizeof(inDesc));
    inDesc.mSampleRate = (Float64)sample_rate;
    inDesc.mFormatID = kAudioFormatLinearPCM;
    inDesc.mFormatFlags = kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked;
    inDesc.mBytesPerPacket = (UInt32)(channels * sizeof(float));
    inDesc.mFramesPerPacket = 1;
    inDesc.mBytesPerFrame = (UInt32)(channels * sizeof(float));
    inDesc.mChannelsPerFrame = (UInt32)channels;
    inDesc.mBitsPerChannel = 32;

    AudioStreamBasicDescription outDesc;
    memset(&outDesc, 0, sizeof(outDesc));
    outDesc.mSampleRate = (Float64)sample_rate;
    outDesc.mFormatID = kAudioFormatMPEG4AAC;
    outDesc.mFormatFlags = kMPEG4Object_AAC_LC;
    outDesc.mFramesPerPacket = 1024;
    outDesc.mChannelsPerFrame = (UInt32)channels;

    AudioConverterRef conv = NULL;
    OSStatus err = AudioConverterNew(&inDesc, &outDesc, &conv);
    if (err != noErr || !conv) return NULL;

    UInt32 br = (UInt32)bitrate_bps;
    AudioConverterSetProperty(conv, kAudioConverterEncodeBitRate, sizeof(br), &br);

    VirAacEncoder *enc = (VirAacEncoder *)calloc(1, sizeof(VirAacEncoder));
    if (!enc) {
        AudioConverterDispose(conv);
        return NULL;
    }
    enc->converter = conv;
    enc->sample_rate = sample_rate;
    enc->channels = channels;
    enc->bitrate_bps = bitrate_bps;

    /* ISO 14496-3 AudioSpecificConfig: 5b objectType(2=AAC-LC) + 4b srIdx + 4b chan + 3b 0 */
    int srIdx = aac_sample_rate_index(sample_rate);
    uint16_t asc16 = (uint16_t)((2u << 11) | ((uint16_t)(srIdx & 0xF) << 7) | ((uint16_t)(channels & 0xF) << 3));
    enc->asc[0] = (uint8_t)((asc16 >> 8) & 0xFF);
    enc->asc[1] = (uint8_t)(asc16 & 0xFF);
    return enc;
}

int64_t vir_aac_push_f32_interleaved(void *handle, const float *samples, int64_t frame_count) {
    VirAacEncoder *enc = (VirAacEncoder *)handle;
    if (!enc || !enc->converter || !samples || frame_count <= 0) return -1;

    int64_t needed = enc->fifo_frames + frame_count;
    if (needed > enc->fifo_cap) {
        int64_t newCap = enc->fifo_cap == 0 ? 8192 : enc->fifo_cap * 2;
        while (newCap < needed) newCap *= 2;
        float *grown = (float *)realloc(enc->pcm_fifo, (size_t)(newCap * enc->channels) * sizeof(float));
        if (!grown) return -108;
        enc->pcm_fifo = grown;
        enc->fifo_cap = newCap;
    }
    memcpy(
        enc->pcm_fifo + enc->fifo_frames * enc->channels,
        samples,
        (size_t)(frame_count * enc->channels) * sizeof(float)
    );
    enc->fifo_frames += frame_count;
    return aac_drain_available(enc);
}

int64_t vir_aac_finish(void *handle) {
    VirAacEncoder *enc = (VirAacEncoder *)handle;
    if (!enc || !enc->converter) return -1;
    int64_t rem = enc->fifo_frames - enc->feed_cursor_frames;
    if (rem > 0 && rem < 1024) {
        int64_t pad = 1024 - rem;
        float zeros[2048];
        memset(zeros, 0, sizeof(zeros));
        int64_t err = vir_aac_push_f32_interleaved(enc, zeros, pad);
        if (err != 0) return err;
    }
    return aac_drain_available(enc);
}

int64_t vir_aac_get_asc_size(void *handle) {
    VirAacEncoder *enc = (VirAacEncoder *)handle;
    return enc ? 2 : 0;
}

int64_t vir_aac_copy_asc(void *handle, uint8_t *dst, int64_t max_len) {
    VirAacEncoder *enc = (VirAacEncoder *)handle;
    if (!enc || !dst || max_len < 2) return -1;
    dst[0] = enc->asc[0];
    dst[1] = enc->asc[1];
    return 2;
}

int64_t vir_aac_packet_count(void *handle) {
    VirAacEncoder *enc = (VirAacEncoder *)handle;
    return enc ? enc->packet_count : 0;
}

int64_t vir_aac_packet_info(void *handle, int64_t index, int64_t *out_size, int64_t *out_samples) {
    VirAacEncoder *enc = (VirAacEncoder *)handle;
    if (!enc || index < 0 || index >= enc->packet_count) return -1;
    if (out_size) *out_size = enc->packets[index].size;
    if (out_samples) *out_samples = enc->packets[index].samples;
    return 0;
}

int64_t vir_aac_packet_copy(void *handle, int64_t index, uint8_t *dst, int64_t max_len) {
    VirAacEncoder *enc = (VirAacEncoder *)handle;
    if (!enc || !dst || index < 0 || index >= enc->packet_count) return -1;
    VirAacPacket *pkt = &enc->packets[index];
    if (pkt->size > max_len) return -2;
    memcpy(dst, pkt->data, (size_t)pkt->size);
    return pkt->size;
}

void vir_aac_close(void *handle) {
    VirAacEncoder *enc = (VirAacEncoder *)handle;
    if (!enc) return;
    if (enc->converter) AudioConverterDispose(enc->converter);
    for (int64_t i = 0; i < enc->packet_count; ++i) {
        free(enc->packets[i].data);
    }
    free(enc->packets);
    free(enc->pcm_fifo);
    free(enc);
}
