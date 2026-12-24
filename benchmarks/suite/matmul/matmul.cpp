#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <vector>

int main(int argc, char **argv) {
    int64_t side = 1024;
    if (argc > 1) {
        side = std::strtoll(argv[1], nullptr, 10);
    }
    if (side < 1) {
        std::cout << "invalid size\n";
        return 1;
    }

    int64_t total = side * side;
    std::vector<double> mat_a(static_cast<size_t>(total));
    std::vector<double> mat_b(static_cast<size_t>(total));
    std::vector<double> mat_c(static_cast<size_t>(total), 0.0);

    for (int64_t i = 0; i < side; i++) {
        int64_t row = i * side;
        for (int64_t j = 0; j < side; j++) {
            mat_a[row + j] = static_cast<double>((i * 3 + j) % 7);
            mat_b[row + j] = static_cast<double>((i + j * 5) % 11);
        }
    }

    for (int64_t i = 0; i < side; i++) {
        int64_t row_a = i * side;
        for (int64_t k = 0; k < side; k++) {
            double aik = mat_a[row_a + k];
            int64_t row_b = k * side;
            for (int64_t j = 0; j < side; j++) {
                mat_c[row_a + j] += aik * mat_b[row_b + j];
            }
        }
    }

    double checksum = 0.0;
    for (int64_t idx = 0; idx < total; idx++) {
        checksum += mat_c[idx];
    }

    std::cout << static_cast<int64_t>(checksum) << '\n'
              << static_cast<int64_t>(mat_c[0]) << '\n'
              << static_cast<int64_t>(mat_c[total - 1]) << '\n';
    return 0;
}
