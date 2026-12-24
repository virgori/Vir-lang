use std::env;

fn main() {
    let limit: i64 = env::args().nth(1).map(|a| a.parse().unwrap()).unwrap_or(5_000_000);
    if limit < 1 { println!("invalid limit"); return; }
    let (mut total_steps, mut max_steps, mut best_start) = (0i64, 0i64, 1i64);
    for start in 1..=limit {
        let mut n = start;
        let mut steps = 0i64;
        while n != 1 {
            if (n & 1) == 0 { n >>= 1; } else { n = 3 * n + 1; }
            steps += 1;
        }
        total_steps += steps;
        if steps > max_steps {
            max_steps = steps;
            best_start = start;
        }
    }
    println!("{}\n{}\n{}", total_steps, max_steps, best_start);
}
