long vir_ffi_sum9(long a, long b, long c, long d, long e,
                  long f, long g, long h, long i) {
    return a + b + c + d + e + f + g + h + i;
}

double vir_ffi_sum9_f64(double a, double b, double c, double d,
                        double e, double f, double g, double h,
                        double i) {
    return a + b + c + d + e + f + g + h + i;
}

double vir_ffi_mixed_banks(long left, double a, double b, double c,
                           long right, double d, double e, double f,
                           double g, double h, double i) {
    return (double)(left + right) + a + b + c + d + e + f + g + h + i;
}
