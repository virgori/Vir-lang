#include <cstdint>
#include <cstdlib>
#include <iostream>

int main(int argc, char **argv) {
    int64_t size = 4000;
    if (argc > 1) {
        size = std::strtoll(argv[1], nullptr, 10);
    }
    if (size < 1) {
        std::cout << "invalid size\n";
        return 1;
    }

    constexpr int max_iter = 50;
    const double inv_size = 2.0 / static_cast<double>(size);
    int64_t inside_count = 0;

    for (int64_t y = 0; y < size; y++) {
        double ci = static_cast<double>(y) * inv_size - 1.0;
        for (int64_t x = 0; x < size; x++) {
            double cr = static_cast<double>(x) * inv_size - 1.5;
            double zr = 0.0;
            double zi = 0.0;
            int escaped = 0;
            for (int iter = 0; iter < max_iter; iter++) {
                double zr2 = zr * zr;
                double zi2 = zi * zi;
                if (zr2 + zi2 > 4.0) {
                    escaped = 1;
                    break;
                }
                zi = 2.0 * zr * zi + ci;
                zr = zr2 - zi2 + cr;
            }
            if (escaped == 0) {
                inside_count++;
            }
        }
    }

    std::cout << inside_count << '\n';
    return 0;
}
