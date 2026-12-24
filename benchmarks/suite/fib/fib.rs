use std::env;

fn fib(n: i64) -> i64 {
    if n <= 1 {
        return n;
    }
    fib(n - 1) + fib(n - 2)
}

fn main() {
    let mut n: i64 = 40;
    if let Some(arg) = env::args().nth(1) {
        n = arg.parse::<i64>().expect("invalid n");
    }
    if n < 0 {
        println!("invalid n");
        return;
    }
    println!("{}", fib(n));
}
