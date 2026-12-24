#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#define SOLAR_MASS (4.0 * 3.141592653589793 * 3.141592653589793)
#define DAYS_PER_YEAR 365.24
static double b[5][7] = {
    {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0*SOLAR_MASS},
    {4.84143144246472090, -1.16032004402742839, -0.103622044471123109, 0.00166007664274403694*DAYS_PER_YEAR, 0.00769901118419740425*DAYS_PER_YEAR, -0.0000690460016972063023*DAYS_PER_YEAR, 0.000954791938424326609*SOLAR_MASS},
    {8.34336671824457987, 4.12479856412430479, -0.403523417114321381, -0.00276742510726862411*DAYS_PER_YEAR, 0.00499852801234917238*DAYS_PER_YEAR, 0.0000230417297573763929*DAYS_PER_YEAR, 0.000285885980666130812*SOLAR_MASS},
    {12.8943695621391310, -15.1111514016986312, -0.223307578892655734, 0.00296460137564761618*DAYS_PER_YEAR, 0.00237847173959480950*DAYS_PER_YEAR, -0.0000296589568540237556*DAYS_PER_YEAR, 0.0000436624404335156298*SOLAR_MASS},
    {15.3796971148509165, -25.9193146099879641, 0.179258772950371181, 0.00268067772490389322*DAYS_PER_YEAR, 0.00162824170038242295*DAYS_PER_YEAR, -0.0000951592254519715870*DAYS_PER_YEAR, 0.0000515138902046611451*SOLAR_MASS},
};
static double energy(void) {
    double e = 0.0;
    for (int i = 0; i < 5; i++) {
        e += 0.5 * b[i][6] * (b[i][3]*b[i][3] + b[i][4]*b[i][4] + b[i][5]*b[i][5]);
        for (int j = i + 1; j < 5; j++) {
            double dx = b[i][0]-b[j][0], dy = b[i][1]-b[j][1], dz = b[i][2]-b[j][2];
            e -= b[i][6] * b[j][6] / sqrt(dx*dx + dy*dy + dz*dz);
        }
    }
    return e;
}
static void advance(double dt) {
    for (int i = 0; i < 5; i++) {
        for (int j = i + 1; j < 5; j++) {
            double dx = b[i][0]-b[j][0], dy = b[i][1]-b[j][1], dz = b[i][2]-b[j][2];
            double d2 = dx*dx + dy*dy + dz*dz;
            double mag = dt / (d2 * sqrt(d2));
            b[i][3] -= dx * b[j][6] * mag; b[i][4] -= dy * b[j][6] * mag; b[i][5] -= dz * b[j][6] * mag;
            b[j][3] += dx * b[i][6] * mag; b[j][4] += dy * b[i][6] * mag; b[j][5] += dz * b[i][6] * mag;
        }
    }
    for (int i = 0; i < 5; i++) {
        b[i][0] += dt * b[i][3]; b[i][1] += dt * b[i][4]; b[i][2] += dt * b[i][5];
    }
}
int main(int argc, char **argv) {
    long long steps = argc > 1 ? atoll(argv[1]) : 5000000;
    if (steps < 1) { printf("invalid steps\n"); return 1; }
    double px = 0, py = 0, pz = 0;
    for (int i = 0; i < 5; i++) { px += b[i][3]*b[i][6]; py += b[i][4]*b[i][6]; pz += b[i][5]*b[i][6]; }
    b[0][3] = -px / SOLAR_MASS; b[0][4] = -py / SOLAR_MASS; b[0][5] = -pz / SOLAR_MASS;
    printf("%lld\n", (long long)(energy() * 1000000000.0));
    for (long long s = 0; s < steps; s++) advance(0.01);
    printf("%lld\n", (long long)(energy() * 1000000000.0));
    return 0;
}
