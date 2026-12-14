/* Independent Linux/x86-64 execution control for the nine-f64 provider. */
extern double vir_ffi_sum9_f64(double, double, double, double, double,
                               double, double, double, double);

int main(void) {
    return vir_ffi_sum9_f64(1.0, 2.0, 3.0, 4.0, 5.0,
                            6.0, 7.0, 8.0, 9.0) == 45.0 ? 0 : 1;
}
