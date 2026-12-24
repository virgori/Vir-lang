#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv) {
    int64_t side = argc > 1 ? strtoll(argv[1], NULL, 10) : 512;
    if (side < 4) { printf("invalid side\n"); return 1; }
    int64_t total = side * side;
    double *gridA = (double *)calloc((size_t)total, sizeof(double));
    double *gridB = (double *)calloc((size_t)total, sizeof(double));
    for (int64_t i = 0; i < side; i++) {
        gridA[i] = 100.0; gridB[i] = 100.0;
        gridA[i * side] = 50.0; gridB[i * side] = 50.0;
    }

    double *src = gridA, *dst = gridB;
    int64_t limit = side - 1;
    for (int step = 0; step < 200; step++) {
        for (int64_t r = 1; r < limit; r++) {
            int64_t row = r * side, up = row - side, down = row + side;
            for (int64_t c = 1; c < limit; c++) {
                dst[row + c] = 0.25 * (src[up + c] + src[down + c] + src[row + c - 1] + src[row + c + 1]);
            }
        }
        double *tmp = src; src = dst; dst = tmp;
    }

    double checksum = 0.0;
    for (int64_t idx = 0; idx < total; idx++) checksum += src[idx];
    printf("%lld\n", (long long)(checksum * 1000.0));
    free(gridA); free(gridB);
    return 0;
}
