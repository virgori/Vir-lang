#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

typedef struct { double x, y, z; } Vec3;

static inline Vec3 vecSub(Vec3 a, Vec3 b) { return (Vec3){a.x - b.x, a.y - b.y, a.z - b.z}; }
static inline Vec3 vecAdd(Vec3 a, Vec3 b) { return (Vec3){a.x + b.x, a.y + b.y, a.z + b.z}; }
static inline Vec3 vecScale(Vec3 a, double s) { return (Vec3){a.x * s, a.y * s, a.z * s}; }
static inline double vecDot(Vec3 a, Vec3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
static inline Vec3 vecNorm(Vec3 a) { return vecScale(a, 1.0 / sqrt(vecDot(a, a))); }

static inline double hitSphere(Vec3 ro, Vec3 rd, Vec3 center, double radius) {
    Vec3 oc = vecSub(ro, center);
    double b = vecDot(oc, rd);
    double c = vecDot(oc, oc) - radius * radius;
    double disc = b * b - c;
    if (disc < 0.0) return -1.0;
    double t = -b - sqrt(disc);
    if (t > 0.001) return t;
    return -1.0;
}

int main(int argc, char **argv) {
    int64_t size = argc > 1 ? strtoll(argv[1], NULL, 10) : 1024;
    if (size < 8) { printf("invalid size\n"); return 1; }
    Vec3 ro = {0.0, 0.0, 0.0};
    Vec3 lightDir = vecNorm((Vec3){0.5, 0.8, 0.6});
    Vec3 s0 = {-0.6, -0.1, -2.2};
    Vec3 s1 = {0.65, 0.1, -2.5};
    Vec3 s2 = {0.0, 0.55, -3.0};
    Vec3 s3 = {0.0, -101.0, -2.5};
    double invSize = 2.0 / (double)size;

    int64_t totalShade = 0, hitCount = 0;
    for (int64_t y = 0; y < size; y++) {
        double py = 1.0 - ((double)y + 0.5) * invSize;
        for (int64_t x = 0; x < size; x++) {
            double px = ((double)x + 0.5) * invSize - 1.0;
            Vec3 rd = vecNorm((Vec3){px, py, -1.5});
            double bestT = 1000000.0;
            int hitIdx = -1;
            double t0 = hitSphere(ro, rd, s0, 0.55);
            if (t0 > 0.0 && t0 < bestT) { bestT = t0; hitIdx = 0; }
            double t1 = hitSphere(ro, rd, s1, 0.6);
            if (t1 > 0.0 && t1 < bestT) { bestT = t1; hitIdx = 1; }
            double t2 = hitSphere(ro, rd, s2, 0.5);
            if (t2 > 0.0 && t2 < bestT) { bestT = t2; hitIdx = 2; }
            double t3 = hitSphere(ro, rd, s3, 100.0);
            if (t3 > 0.0 && t3 < bestT) { bestT = t3; hitIdx = 3; }

            if (hitIdx >= 0) {
                hitCount++;
                Vec3 hitPos = vecAdd(ro, vecScale(rd, bestT));
                Vec3 center = hitIdx == 0 ? s0 : (hitIdx == 1 ? s1 : (hitIdx == 2 ? s2 : s3));
                Vec3 normal = vecNorm(vecSub(hitPos, center));
                double ndotl = vecDot(normal, lightDir);
                if (ndotl > 0.0) totalShade += (int64_t)(ndotl * 255.0);
            }
        }
    }
    printf("%lld\n%lld\n", (long long)hitCount, (long long)totalShade);
    return 0;
}
