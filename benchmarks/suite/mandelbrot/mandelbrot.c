#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv) {
    int64_t size = 4000;
    if (argc > 1) {
        size = strtoll(argv[1], NULL, 10);
    }
    if (size < 1) {
        printf("invalid size\n");
        return 1;
    }

    const int max_iter = 50;
    const double inv_size = 2.0 / (double)size;
    int64_t inside_count = 0;

    for (int64_t y = 0; y < size; y++) {
        double ci = (double)y * inv_size - 1.0;
        for (int64_t x = 0; x < size; x++) {
            double cr = (double)x * inv_size - 1.5;
            double zr = 0.0;
            double zi = 0.0;
            int escaped = 0;
            for (int iter = 0; iter < max_iter; iter++) {
                double zr2 = zr * zr;
                double zi2 = zi * zi;
                if (zr2 + zi2 > 4.0) {
                    escaped = 1;
                    break;
                }
                zi = 2.0 * zr * zi + ci;
                zr = zr2 - zi2 + cr;
            }
            if (escaped == 0) {
                inside_count++;
            }
        }
    }

    printf("%lld\n", (long long)inside_count);
    return 0;
}
