#include <cstdint>
#include <cstdlib>
#include <iostream>

static int64_t fib(int64_t n) {
    if (n <= 1) {
        return n;
    }
    return fib(n - 1) + fib(n - 2);
}

int main(int argc, char **argv) {
    int64_t n = 40;
    if (argc > 1) {
        n = std::strtoll(argv[1], nullptr, 10);
    }
    if (n < 0) {
        std::cout << "invalid n\n";
        return 1;
    }
    std::cout << fib(n) << '\n';
    return 0;
}
