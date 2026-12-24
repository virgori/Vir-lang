#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <vector>

int main(int argc, char **argv) {
    int64_t limit = 50000000;
    if (argc > 1) {
        limit = std::strtoll(argv[1], nullptr, 10);
    }
    if (limit < 2) {
        std::cout << "invalid limit\n";
        return 1;
    }

    std::vector<uint8_t> is_composite(static_cast<size_t>(limit + 1), 0);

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

    std::cout << prime_count << '\n' << prime_sum << '\n';
    return 0;
}
