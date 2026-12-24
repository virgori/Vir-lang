#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <vector>
int main(int argc, char **argv) {
    int passes = argc > 1 ? std::atoi(argv[1]) : 8;
    if (passes < 1) { std::printf("invalid passes\n"); return 1; }
    const long size = 67108864;
    uint32_t table[256];
    for (uint32_t n = 0; n < 256; n++) {
        uint32_t c = n;
        for (int k = 0; k < 8; k++) c = (c & 1) ? 0xEDB88320u ^ (c >> 1) : c >> 1;
        table[n] = c;
    }
    std::vector<uint8_t> buf(size);
    for (long i = 0; i < size; i++) buf[i] = (uint8_t)((i * 31 + (i >> 7)) & 255);
    uint32_t crc = 0xFFFFFFFFu;
    for (int p = 0; p < passes; p++)
        for (long i = 0; i < size; i++) crc = table[(crc ^ buf[i]) & 255] ^ (crc >> 8);
    std::printf("%u\n", crc ^ 0xFFFFFFFFu);
    return 0;
}
