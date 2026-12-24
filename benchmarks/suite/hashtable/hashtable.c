#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv) {
    int64_t ops = 10000000;
    if (argc > 1) {
        ops = strtoll(argv[1], NULL, 10);
    }
    if (ops < 1) {
        printf("invalid ops\n");
        return 1;
    }

    const int64_t table_cap = 1048576;
    const int64_t table_mask = 1048575;
    int64_t *keys = (int64_t *)calloc((size_t)table_cap, sizeof(int64_t));
    int64_t *vals = (int64_t *)calloc((size_t)table_cap, sizeof(int64_t));
    if (!keys || !vals) {
        return 1;
    }

    int64_t seed = 987654321;
    for (int64_t i = 0; i < ops; i++) {
        seed = (seed * 1103515245 + 12345) & 2147483647;
        int64_t key = (seed & 524287) + 1;
        int64_t slot = ((key * 2654435761LL) >> 12) & table_mask;
        for (;;) {
            int64_t cur = keys[slot];
            if (cur == 0) {
                keys[slot] = key;
                vals[slot] = 1;
                break;
            }
            if (cur == key) {
                vals[slot]++;
                break;
            }
            slot = (slot + 1) & table_mask;
        }
    }

    int64_t distinct_count = 0;
    int64_t weighted_sum = 0;
    for (int64_t idx = 0; idx < table_cap; idx++) {
        int64_t k = keys[idx];
        if (k != 0) {
            distinct_count++;
            weighted_sum += k * vals[idx];
        }
    }

    printf("%lld\n%lld\n", (long long)distinct_count, (long long)weighted_sum);
    free(keys);
    free(vals);
    return 0;
}
