#include <stdio.h>
#include <stdlib.h>
#include <vector>
int main(int argc, char **argv) {
    int n = argc > 1 ? atoi(argv[1]) : 10;
    if (n < 3) { printf("invalid n\n"); return 1; }
    std::vector<long long> perm1v(n), permv(n), countv(n); long long *perm1 = perm1v.data(), *perm = permv.data(), *count = countv.data();
    for (int i = 0; i < n; i++) perm1[i] = i;
    long long r = n, permCount = 0, checksum = 0, maxFlips = 0;
    int done = 0;
    while (!done) {
        while (r != 1) { count[r - 1] = r; r--; }
        for (int i = 0; i < n; i++) perm[i] = perm1[i];
        long long flips = 0, k = perm[0];
        while (k != 0) {
            long long lo = 0, hi = k;
            while (lo < hi) { long long t = perm[lo]; perm[lo] = perm[hi]; perm[hi] = t; lo++; hi--; }
            flips++;
            k = perm[0];
        }
        if (flips > maxFlips) maxFlips = flips;
        checksum += (permCount % 2 == 0) ? flips : -flips;
        int more = 1;
        while (more) {
            if (r == n) { done = 1; more = 0; }
            else {
                long long first = perm1[0];
                for (long long i = 0; i < r; i++) perm1[i] = perm1[i + 1];
                perm1[r] = first;
                long long c = count[r] - 1;
                count[r] = c;
                if (c > 0) more = 0; else r++;
            }
        }
        permCount++;
    }
    printf("%lld\n%lld\n", checksum, maxFlips);
    return 0;
}
