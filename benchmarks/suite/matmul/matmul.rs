use std::env;

fn main() {
    let mut side: usize = 1024;
    if let Some(arg) = env::args().nth(1) {
        side = arg.parse::<usize>().expect("invalid size");
    }
    if side < 1 {
        println!("invalid size");
        return;
    }

    let total = side * side;
    let mut mat_a = vec![0.0f64; total];
    let mut mat_b = vec![0.0f64; total];
    let mut mat_c = vec![0.0f64; total];

    for i in 0..side {
        let row = i * side;
        for j in 0..side {
            mat_a[row + j] = ((i * 3 + j) % 7) as f64;
            mat_b[row + j] = ((i + j * 5) % 11) as f64;
        }
    }

    for i in 0..side {
        let row_a = i * side;
        for k in 0..side {
            let aik = mat_a[row_a + k];
            let row_b = k * side;
            let c_row = &mut mat_c[row_a..row_a + side];
            let b_row = &mat_b[row_b..row_b + side];
            for j in 0..side {
                c_row[j] += aik * b_row[j];
            }
        }
    }

    let mut checksum: f64 = 0.0;
    for &v in &mat_c {
        checksum += v;
    }

    println!(
        "{}\n{}\n{}",
        checksum as i64,
        mat_c[0] as i64,
        mat_c[total - 1] as i64
    );
}
