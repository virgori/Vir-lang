use std::env;
fn main() {
    let n: usize = env::args().nth(1).map(|a| a.parse().unwrap()).unwrap_or(10);
    if n < 3 { println!("invalid n"); return; }
    let mut perm1: Vec<i64> = (0..n as i64).collect();
    let mut perm = vec![0i64; n];
    let mut count = vec![0i64; n];
    let (mut r, mut perm_count, mut checksum, mut max_flips) = (n, 0i64, 0i64, 0i64);
    let mut done = false;
    while !done {
        while r != 1 { count[r - 1] = r as i64; r -= 1; }
        perm.copy_from_slice(&perm1);
        let mut flips = 0i64;
        let mut k = perm[0] as usize;
        while k != 0 {
            perm[..=k].reverse();
            flips += 1;
            k = perm[0] as usize;
        }
        if flips > max_flips { max_flips = flips; }
        checksum += if perm_count % 2 == 0 { flips } else { -flips };
        loop {
            if r == n { done = true; break; }
            let first = perm1[0];
            for i in 0..r { perm1[i] = perm1[i + 1]; }
            perm1[r] = first;
            count[r] -= 1;
            if count[r] > 0 { break; }
            r += 1;
        }
        perm_count += 1;
    }
    println!("{}\n{}", checksum, max_flips);
}
