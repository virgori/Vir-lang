use std::env;

fn quick_sort(arr: &mut [i64], left: isize, right: isize) {
    let mut lo = left;
    let mut hi = right;
    while lo < hi {
        let mid = lo + (hi - lo) / 2;
        let pivot = arr[mid as usize];
        let mut i = lo;
        let mut j = hi;
        while i <= j {
            while arr[i as usize] < pivot {
                i += 1;
            }
            while arr[j as usize] > pivot {
                j -= 1;
            }
            if i <= j {
                arr.swap(i as usize, j as usize);
                i += 1;
                j -= 1;
            }
        }
        if j - lo < hi - i {
            if lo < j {
                quick_sort(arr, lo, j);
            }
            lo = i;
        } else {
            if i < hi {
                quick_sort(arr, i, hi);
            }
            hi = j;
        }
    }
}

fn main() {
    let mut count: usize = 5_000_000;
    if let Some(arg) = env::args().nth(1) {
        count = arg.parse::<usize>().expect("invalid count");
    }
    if count < 2 {
        println!("invalid count");
        return;
    }

    let mut arr = vec![0i64; count];
    let mut seed: i64 = 123456789;
    for x in arr.iter_mut() {
        seed = (seed * 1103515245 + 12345) & 2147483647;
        *x = seed;
    }

    quick_sort(&mut arr, 0, (count - 1) as isize);

    let mut sorted = 1;
    for k in 1..count {
        if arr[k - 1] > arr[k] {
            sorted = 0;
        }
    }

    println!(
        "{}\n{}\n{}\n{}",
        sorted,
        arr[0],
        arr[count / 2],
        arr[count - 1]
    );
}
