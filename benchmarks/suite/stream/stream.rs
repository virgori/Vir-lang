use std::env;

fn main() {
    let n: usize = env::args().nth(1).map(|a| a.parse().unwrap()).unwrap_or(10_000_000);
    if n < 8 { println!("invalid n"); return; }
    let mut a = vec![0.0f64; n];
    let b = vec![1.0f64; n];
    let c = vec![2.0f64; n];
    let q = 3.0f64;
    for _ in 0..20 {
        for i in 0..n {
            a[i] = b[i] + q * c[i];
        }
    }
    println!("{}\n{}", a[0] as i64, a[n - 1] as i64);
}
