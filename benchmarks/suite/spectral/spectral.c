#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

static inline double evalA(int64_t i, int64_t j) {
    int64_t s = i + j;
    int64_t denom = (s * (s + 1)) / 2 + i + 1;
    return 1.0 / (double)denom;
}

static void multAv(int64_t n, const double *v, double *outVec) {
    for (int64_t i = 0; i < n; i++) {
        double sum = 0.0;
        for (int64_t j = 0; j < n; j++) {
            sum += evalA(i, j) * v[j];
        }
        outVec[i] = sum;
    }
}

static void multAtv(int64_t n, const double *v, double *outVec) {
    for (int64_t i = 0; i < n; i++) {
        double sum = 0.0;
        for (int64_t j = 0; j < n; j++) {
            sum += evalA(j, i) * v[j];
        }
        outVec[i] = sum;
    }
}

static void multAtAv(int64_t n, const double *v, double *tmp, double *outVec) {
    multAv(n, v, tmp);
    multAtv(n, tmp, outVec);
}

int main(int argc, char **argv) {
    int64_t n = argc > 1 ? strtoll(argv[1], NULL, 10) : 2000;
    if (n < 2) { printf("invalid n\n"); return 1; }
    double *u = (double *)malloc((size_t)n * sizeof(double));
    double *v = (double *)malloc((size_t)n * sizeof(double));
    double *tmp = (double *)malloc((size_t)n * sizeof(double));
    for (int64_t i = 0; i < n; i++) { u[i] = 1.0; v[i] = 0.0; }
    for (int iter = 0; iter < 10; iter++) {
        multAtAv(n, u, tmp, v);
        multAtAv(n, v, tmp, u);
    }
    double vBv = 0.0, vv = 0.0;
    for (int64_t i = 0; i < n; i++) {
        vBv += u[i] * v[i];
        vv += v[i] * v[i];
    }
    printf("%lld\n", (long long)(sqrt(vBv / vv) * 1000000000.0));
    free(u); free(v); free(tmp);
    return 0;
}
