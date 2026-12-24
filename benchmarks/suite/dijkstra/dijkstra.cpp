#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv) {
    int64_t n = argc > 1 ? strtoll(argv[1], NULL, 10) : 200000;
    if (n < 8) { printf("invalid n\n"); return 1; }
    const int64_t deg = 4;
    const int64_t infDist = 1000000000000000LL;
    int64_t edges = n * deg;
    int64_t heapCap = edges + n + 16;

    int64_t *edgeTo = (int64_t *)malloc((size_t)edges * sizeof(int64_t));
    int64_t *edgeW = (int64_t *)malloc((size_t)edges * sizeof(int64_t));
    int64_t *dist = (int64_t *)malloc((size_t)n * sizeof(int64_t));
    int64_t *heapDist = (int64_t *)malloc((size_t)heapCap * sizeof(int64_t));
    int64_t *heapNode = (int64_t *)malloc((size_t)heapCap * sizeof(int64_t));

    int64_t seed = 246813579;
    for (int64_t u = 0; u < n; u++) {
        int64_t base = u * deg;
        edgeTo[base] = (u + 1) % n;
        edgeW[base] = 1 + (u % 7);
        for (int64_t e = 1; e < deg; e++) {
            seed = (seed * 1103515245 + 12345) & 2147483647;
            int64_t v = seed % n;
            seed = (seed * 1103515245 + 12345) & 2147483647;
            int64_t w = 1 + ((seed >> 8) % 100);
            edgeTo[base + e] = v;
            edgeW[base + e] = w;
        }
        dist[u] = infDist;
    }

    dist[0] = 0;
    heapDist[0] = 0;
    heapNode[0] = 0;
    int64_t heapSize = 1;

    while (heapSize > 0) {
        int64_t d = heapDist[0];
        int64_t cur = heapNode[0];
        heapSize--;
        if (heapSize > 0) {
            int64_t lastD = heapDist[heapSize];
            int64_t lastN = heapNode[heapSize];
            int64_t pos = 0;
            for (;;) {
                int64_t left = pos * 2 + 1;
                if (left >= heapSize) break;
                int64_t best = left;
                int64_t right = left + 1;
                if (right < heapSize && heapDist[right] < heapDist[left]) best = right;
                int64_t bestD = heapDist[best];
                if (lastD <= bestD) break;
                heapDist[pos] = bestD;
                heapNode[pos] = heapNode[best];
                pos = best;
            }
            heapDist[pos] = lastD;
            heapNode[pos] = lastN;
        }

        if (d > dist[cur]) continue;

        int64_t base = cur * deg;
        for (int64_t e = 0; e < deg; e++) {
            int64_t nxt = edgeTo[base + e];
            int64_t nd = d + edgeW[base + e];
            if (nd < dist[nxt]) {
                dist[nxt] = nd;
                int64_t pos = heapSize++;
                while (pos > 0) {
                    int64_t parent = (pos - 1) >> 1;
                    int64_t pd = heapDist[parent];
                    if (nd >= pd) break;
                    heapDist[pos] = pd;
                    heapNode[pos] = heapNode[parent];
                    pos = parent;
                }
                heapDist[pos] = nd;
                heapNode[pos] = nxt;
            }
        }
    }

    int64_t sumDist = 0, maxDist = 0;
    for (int64_t i = 0; i < n; i++) {
        sumDist += dist[i];
        if (dist[i] > maxDist) maxDist = dist[i];
    }
    printf("%lld\n%lld\n", (long long)sumDist, (long long)maxDist);
    free(edgeTo); free(edgeW); free(dist); free(heapDist); free(heapNode);
    return 0;
}
