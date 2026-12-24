#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <vector>

static void quick_sort(int64_t *arr, int64_t left, int64_t right) {
    int64_t lo = left;
    int64_t hi = right;
    while (lo < hi) {
        int64_t mid = lo + (hi - lo) / 2;
        int64_t pivot = arr[mid];
        int64_t i = lo;
        int64_t j = hi;
        while (i <= j) {
            while (arr[i] < pivot) {
                i++;
            }
            while (arr[j] > pivot) {
                j--;
            }
            if (i <= j) {
                int64_t tmp = arr[i];
                arr[i] = arr[j];
                arr[j] = tmp;
                i++;
                j--;
            }
        }
        if (j - lo < hi - i) {
            if (lo < j) {
                quick_sort(arr, lo, j);
            }
            lo = i;
        } else {
            if (i < hi) {
                quick_sort(arr, i, hi);
            }
            hi = j;
        }
    }
}

int main(int argc, char **argv) {
    int64_t count = 5000000;
    if (argc > 1) {
        count = std::strtoll(argv[1], nullptr, 10);
    }
    if (count < 2) {
        std::cout << "invalid count\n";
        return 1;
    }

    std::vector<int64_t> arr(static_cast<size_t>(count));

    int64_t seed = 123456789;
    for (int64_t i = 0; i < count; i++) {
        seed = (seed * 1103515245 + 12345) & 2147483647;
        arr[i] = seed;
    }

    quick_sort(arr.data(), 0, count - 1);

    int64_t sorted = 1;
    for (int64_t k = 1; k < count; k++) {
        if (arr[k - 1] > arr[k]) {
            sorted = 0;
        }
    }

    std::cout << sorted << '\n'
              << arr[0] << '\n'
              << arr[count / 2] << '\n'
              << arr[count - 1] << '\n';
    return 0;
}
