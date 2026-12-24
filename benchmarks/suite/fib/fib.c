#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

static int64_t fib(int64_t n) {
    if (n <= 1) {
        return n;
    }
    return fib(n - 1) + fib(n - 2);
}

int main(int argc, char **argv) {
    int64_t n = 40;
    if (argc > 1) {
        n = strtoll(argv[1], NULL, 10);
    }
    if (n < 0) {
        printf("invalid n\n");
        return 1;
    }
    printf("%lld\n", (long long)fib(n));
    return 0;
}
