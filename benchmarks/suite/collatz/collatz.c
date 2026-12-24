#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv) {
    int64_t limit = argc > 1 ? strtoll(argv[1], NULL, 10) : 5000000;
    if (limit < 1) { printf("invalid limit\n"); return 1; }
    int64_t totalSteps = 0, maxSteps = 0, bestStart = 1;
    for (int64_t start = 1; start <= limit; start++) {
        int64_t n = start, steps = 0;
        while (n != 1) {
            if ((n & 1) == 0) n >>= 1;
            else n = 3 * n + 1;
            steps++;
        }
        totalSteps += steps;
        if (steps > maxSteps) {
            maxSteps = steps;
            bestStart = start;
        }
    }
    printf("%lld\n%lld\n%lld\n", (long long)totalSteps, (long long)maxSteps, (long long)bestStart);
    return 0;
}
