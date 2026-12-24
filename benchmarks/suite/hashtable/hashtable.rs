use std::env;

fn main() {
    let mut ops: i64 = 10_000_000;
    if let Some(arg) = env::args().nth(1) {
        ops = arg.parse::<i64>().expect("invalid ops");
    }
    if ops < 1 {
        println!("invalid ops");
        return;
    }

    const TABLE_CAP: usize = 1_048_576;
    const TABLE_MASK: usize = 1_048_575;
    let mut keys = vec![0i64; TABLE_CAP];
    let mut vals = vec![0i64; TABLE_CAP];

    let mut seed: i64 = 987_654_321;
    for _ in 0..ops {
        seed = (seed * 1_103_515_245 + 12_345) & 2_147_483_647;
        let key = (seed & 524_287) + 1;
        let mut slot = (((key * 2_654_435_761) >> 12) as usize) & TABLE_MASK;
        loop {
            let cur = keys[slot];
            if cur == 0 {
                keys[slot] = key;
                vals[slot] = 1;
                break;
            }
            if cur == key {
                vals[slot] += 1;
                break;
            }
            slot = (slot + 1) & TABLE_MASK;
        }
    }

    let mut distinct_count: i64 = 0;
    let mut weighted_sum: i64 = 0;
    for idx in 0..TABLE_CAP {
        let k = keys[idx];
        if k != 0 {
            distinct_count += 1;
            weighted_sum += k * vals[idx];
        }
    }

    println!("{}\n{}", distinct_count, weighted_sum);
}
