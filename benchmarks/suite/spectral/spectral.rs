use std::env;

#[inline]
fn eval_a(i: usize, j: usize) -> f64 {
    let s = i + j;
    let denom = (s * (s + 1)) / 2 + i + 1;
    1.0 / (denom as f64)
}

fn mult_av(v: &[f64], out: &mut [f64]) {
    let n = v.len();
    for i in 0..n {
        let mut sum = 0.0;
        for j in 0..n {
            sum += eval_a(i, j) * v[j];
        }
        out[i] = sum;
    }
}

fn mult_atv(v: &[f64], out: &mut [f64]) {
    let n = v.len();
    for i in 0..n {
        let mut sum = 0.0;
        for j in 0..n {
            sum += eval_a(j, i) * v[j];
        }
        out[i] = sum;
    }
}

fn mult_at_av(v: &[f64], tmp: &mut [f64], out: &mut [f64]) {
    mult_av(v, tmp);
    mult_atv(tmp, out);
}

fn main() {
    let n: usize = env::args().nth(1).map(|a| a.parse().unwrap()).unwrap_or(2000);
    if n < 2 { println!("invalid n"); return; }
    let mut u = vec![1.0f64; n];
    let mut v = vec![0.0f64; n];
    let mut tmp = vec![0.0f64; n];
    for _ in 0..10 {
        mult_at_av(&u, &mut tmp, &mut v);
        mult_at_av(&v, &mut tmp, &mut u);
    }
    let (mut vbv, mut vv) = (0.0, 0.0);
    for i in 0..n {
        vbv += u[i] * v[i];
        vv += v[i] * v[i];
    }
    println!("{}", ((vbv / vv).sqrt() * 1_000_000_000.0) as i64);
}
