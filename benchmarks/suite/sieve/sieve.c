#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv) {
    int64_t limit = 50000000;
    if (argc > 1) {
        limit = strtoll(argv[1], NULL, 10);
    }
    if (limit < 2) {
        printf("invalid limit\n");
        return 1;
    }

    uint8_t *is_composite = (uint8_t *)calloc((size_t)(limit + 1), 1);
    if (!is_composite) {
        return 1;
    }

    for (int64_t i = 2; i * i <= limit; i++) {
        if (is_composite[i] == 0) {
            for (int64_t j = i * i; j <= limit; j += i) {
                is_composite[j] = 1;
            }
        }
    }

    int64_t prime_count = 0;
    int64_t prime_sum = 0;
    for (int64_t k = 2; k <= limit; k++) {
        if (is_composite[k] == 0) {
            prime_count++;
            prime_sum += k;
        }
    }

    printf("%lld\n%lld\n", (long long)prime_count, (long long)prime_sum);
    free(is_composite);
    return 0;
}
