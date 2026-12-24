#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv) {
    int64_t side = 1024;
    if (argc > 1) {
        side = strtoll(argv[1], NULL, 10);
    }
    if (side < 1) {
        printf("invalid size\n");
        return 1;
    }

    int64_t total = side * side;
    double *mat_a = (double *)malloc((size_t)total * sizeof(double));
    double *mat_b = (double *)malloc((size_t)total * sizeof(double));
    double *mat_c = (double *)calloc((size_t)total, sizeof(double));
    if (!mat_a || !mat_b || !mat_c) {
        return 1;
    }

    for (int64_t i = 0; i < side; i++) {
        int64_t row = i * side;
        for (int64_t j = 0; j < side; j++) {
            mat_a[row + j] = (double)((i * 3 + j) % 7);
            mat_b[row + j] = (double)((i + j * 5) % 11);
        }
    }

    for (int64_t i = 0; i < side; i++) {
        int64_t row_a = i * side;
        for (int64_t k = 0; k < side; k++) {
            double aik = mat_a[row_a + k];
            int64_t row_b = k * side;
            for (int64_t j = 0; j < side; j++) {
                mat_c[row_a + j] += aik * mat_b[row_b + j];
            }
        }
    }

    double checksum = 0.0;
    for (int64_t idx = 0; idx < total; idx++) {
        checksum += mat_c[idx];
    }

    printf("%lld\n%lld\n%lld\n",
           (long long)checksum,
           (long long)mat_c[0],
           (long long)mat_c[total - 1]);

    free(mat_a);
    free(mat_b);
    free(mat_c);
    return 0;
}
