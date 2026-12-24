use std::env;

fn main() {
    let side: usize = env::args().nth(1).map(|a| a.parse().unwrap()).unwrap_or(512);
    if side < 4 { println!("invalid side"); return; }
    let total = side * side;
    let mut src = vec![0.0f64; total];
    let mut dst = vec![0.0f64; total];
    for i in 0..side {
        src[i] = 100.0; dst[i] = 100.0;
        src[i * side] = 50.0; dst[i * side] = 50.0;
    }
    let limit = side - 1;
    for _ in 0..200 {
        for r in 1..limit {
            let row = r * side;
            let up = row - side;
            let down = row + side;
            for c in 1..limit {
                dst[row + c] = 0.25 * (src[up + c] + src[down + c] + src[row + c - 1] + src[row + c + 1]);
            }
        }
        std::mem::swap(&mut src, &mut dst);
    }
    let checksum: f64 = src.iter().sum();
    println!("{}", (checksum * 1000.0) as i64);
}
