use std::env;

fn main() {
    let mut size: i64 = 4000;
    if let Some(arg) = env::args().nth(1) {
        size = arg.parse::<i64>().expect("invalid size");
    }
    if size < 1 {
        println!("invalid size");
        return;
    }

    let max_iter = 50;
    let inv_size = 2.0 / (size as f64);
    let mut inside_count: i64 = 0;

    for y in 0..size {
        let ci = (y as f64) * inv_size - 1.0;
        for x in 0..size {
            let cr = (x as f64) * inv_size - 1.5;
            let mut zr = 0.0f64;
            let mut zi = 0.0f64;
            let mut escaped = false;
            for _ in 0..max_iter {
                let zr2 = zr * zr;
                let zi2 = zi * zi;
                if zr2 + zi2 > 4.0 {
                    escaped = true;
                    break;
                }
                zi = 2.0 * zr * zi + ci;
                zr = zr2 - zi2 + cr;
            }
            if !escaped {
                inside_count += 1;
            }
        }
    }

    println!("{}", inside_count);
}
