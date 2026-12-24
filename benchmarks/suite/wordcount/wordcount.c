#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static inline int eqSlice(const uint8_t *buf, int64_t offA, int64_t offB, int64_t len) {
    for (int64_t i = 0; i < len; i++) {
        if (buf[offA + i] != buf[offB + i]) return 0;
    }
    return 1;
}

int main(int argc, char **argv) {
    int64_t size = argc > 1 ? strtoll(argv[1], NULL, 10) : 33554432;
    if (size < 16) { printf("invalid size\n"); return 1; }
    const int64_t tableCap = 131072, tableMask = 131071;

    uint8_t *buf = (uint8_t *)malloc((size_t)(size + 1));
    int64_t *slotOff = (int64_t *)calloc((size_t)tableCap, sizeof(int64_t));
    int64_t *slotLen = (int64_t *)calloc((size_t)tableCap, sizeof(int64_t));
    int64_t *slotCnt = (int64_t *)calloc((size_t)tableCap, sizeof(int64_t));

    int64_t seed = 135792468, pos = 0;
    while (pos < size) {
        seed = (seed * 1103515245 + 12345) & 2147483647;
        int64_t wlen = 3 + ((seed >> 16) & 3);
        for (int64_t k = 0; k < wlen && pos < size; k++) {
            seed = (seed * 1103515245 + 12345) & 2147483647;
            buf[pos++] = (uint8_t)(97 + ((seed >> 16) & 7));
        }
        if (pos < size) buf[pos++] = 32;
    }
    buf[size] = 0;

    int64_t wordCount = 0, distinctCount = 0, i = 0;
    while (i < size) {
        while (i < size && buf[i] == 32) i++;
        if (i >= size) break;
        int64_t start = i;
        uint32_t h = 2166136261u;
        while (i < size) {
            uint8_t ch = buf[i];
            if (ch == 32) break;
            h = (h ^ ch) * 16777619u;
            i++;
        }
        int64_t wlen = i - start;
        wordCount++;

        int64_t slot = h & tableMask;
        for (;;) {
            int64_t curLen = slotLen[slot];
            if (curLen == 0) {
                slotOff[slot] = start;
                slotLen[slot] = wlen;
                slotCnt[slot] = 1;
                distinctCount++;
                break;
            }
            if (curLen == wlen && eqSlice(buf, slotOff[slot], start, wlen)) {
                slotCnt[slot]++;
                break;
            }
            slot = (slot + 1) & tableMask;
        }
    }

    int64_t maxFreq = 0;
    for (int64_t idx = 0; idx < tableCap; idx++) {
        if (slotCnt[idx] > maxFreq) maxFreq = slotCnt[idx];
    }
    printf("%lld\n%lld\n%lld\n", (long long)wordCount, (long long)distinctCount, (long long)maxFreq);
    free(buf); free(slotOff); free(slotLen); free(slotCnt);
    return 0;
}
