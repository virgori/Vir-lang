#include <math.h>
#include <stdio.h>

int main(void) {
    volatile double a = 0x1.0000002p+0;
    volatile double b = 0x1.ffffffcp-1;
    volatile double c = -1.0;
    volatile double product = a * b;
    double separate = product + c;
    double fused = fma(a, b, c);
    printf("mul_then_add=%a\nfused=%a\n", separate, fused);
    return separate == fused;
}
