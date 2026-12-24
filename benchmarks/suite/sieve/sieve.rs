use std::env;

fn main() {
    let mut limit: usize = 50_000_000;
    if let Some(arg) = env::args().nth(1) {
        limit = arg.parse::<usize>().expect("invalid limit");
    }
    if limit < 2 {
        println!("invalid limit");
        return;
    }

    let mut is_composite = vec![0u8; limit + 1];

    let mut i: usize = 2;
    while i * i <= limit {
        if is_composite[i] == 0 {
            let mut j = i * i;
            while j <= limit {
                is_composite[j] = 1;
                j += i;
            }
        }
        i += 1;
    }

    let mut prime_count: i64 = 0;
    let mut prime_sum: i64 = 0;
    for k in 2..=limit {
        if is_composite[k] == 0 {
            prime_count += 1;
            prime_sum += k as i64;
        }
    }

    println!("{}\n{}", prime_count, prime_sum);
}
