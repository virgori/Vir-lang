#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv) {
    int64_t n = argc > 1 ? strtoll(argv[1], NULL, 10) : 10000000;
    if (n < 8) { printf("invalid n\n"); return 1; }
    double *a = (double *)malloc((size_t)n * sizeof(double));
    double *b = (double *)malloc((size_t)n * sizeof(double));
    double *c = (double *)malloc((size_t)n * sizeof(double));
    for (int64_t i = 0; i < n; i++) { a[i] = 0.0; b[i] = 1.0; c[i] = 2.0; }
    double q = 3.0;
    for (int p = 0; p < 20; p++) {
        for (int64_t i = 0; i < n; i++) {
            a[i] = b[i] + q * c[i];
        }
    }
    printf("%lld\n%lld\n", (long long)a[0], (long long)a[n - 1]);
    free(a); free(b); free(c);
    return 0;
}
