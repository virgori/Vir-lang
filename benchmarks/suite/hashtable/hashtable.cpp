#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <vector>

int main(int argc, char **argv) {
    int64_t ops = 10000000;
    if (argc > 1) {
        ops = std::strtoll(argv[1], nullptr, 10);
    }
    if (ops < 1) {
        std::cout << "invalid ops\n";
        return 1;
    }

    constexpr int64_t table_cap = 1048576;
    constexpr int64_t table_mask = 1048575;
    std::vector<int64_t> keys(static_cast<size_t>(table_cap), 0);
    std::vector<int64_t> vals(static_cast<size_t>(table_cap), 0);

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

    std::cout << distinct_count << '\n' << weighted_sum << '\n';
    return 0;
}
