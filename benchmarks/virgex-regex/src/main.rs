use regex::Regex;
use std::env;
use std::process;
use std::time::Instant;

const DEFAULT_ITERATIONS: usize = 1_000;
const DEFAULT_WARMUP_ITERATIONS: usize = 50;

fn positive_arg(index: usize, fallback: usize) -> usize {
    let Some(text) = env::args().nth(index) else {
        return fallback;
    };
    match text.parse::<usize>() {
        Ok(value) if value > 0 => value,
        _ => {
            eprintln!("iterations must be positive integers");
            process::exit(2);
        }
    }
}

fn run_full_match(pattern: &Regex, text: &str, iterations: usize) -> usize {
    let mut checksum = 0;
    for _ in 0..iterations {
        if pattern.is_match(text) {
            checksum += 1;
        }
    }
    checksum
}

fn run_search(pattern: &Regex, text: &str, iterations: usize) -> usize {
    let mut checksum = 0;
    for _ in 0..iterations {
        if pattern.is_match(text) {
            checksum += 1;
        }
    }
    checksum
}

fn run_find_all(pattern: &Regex, text: &str, iterations: usize) -> usize {
    let mut checksum = 0;
    for _ in 0..iterations {
        let matches: Vec<&str> = pattern
            .find_iter(text)
            .map(|found| found.as_str())
            .collect();
        checksum += matches.len();
    }
    checksum
}

fn measure(name: &str, iterations: usize, operation: impl FnOnce() -> usize) {
    let started = Instant::now();
    let checksum = operation();
    let elapsed = started.elapsed().as_nanos();
    println!(
        "RESULT implementation=rust workload={name} iterations={iterations} checksum={checksum} elapsed_ns={elapsed}"
    );
}

fn main() {
    let iterations = positive_arg(1, DEFAULT_ITERATIONS);
    let warmup_iterations = positive_arg(2, DEFAULT_WARMUP_ITERATIONS);

    let plate = Regex::new(r"^[A-Z]{2}-[0-9]{5}$").unwrap();
    let digits = Regex::new(r"[0-9]{8}").unwrap();
    let triples = Regex::new(r"[0-9]{3}").unwrap();
    let late_hit = "a".repeat(512) + "12345678";
    let search_miss = "a".repeat(520);
    let dense = "abc123def456ghi789jkl012".repeat(16);

    let _ = run_full_match(&plate, "HN-12345", warmup_iterations);
    let _ = run_full_match(&plate, "hn-12345", warmup_iterations);
    let _ = run_search(&digits, &late_hit, warmup_iterations);
    let _ = run_search(&digits, &search_miss, warmup_iterations);
    let _ = run_find_all(&triples, &dense, warmup_iterations);

    measure("fullmatch_hit", iterations, || {
        run_full_match(&plate, "HN-12345", iterations)
    });
    measure("fullmatch_miss", iterations, || {
        run_full_match(&plate, "hn-12345", iterations)
    });
    measure("search_late_hit", iterations, || {
        run_search(&digits, &late_hit, iterations)
    });
    measure("search_miss", iterations, || {
        run_search(&digits, &search_miss, iterations)
    });
    measure("find_all_dense", iterations, || {
        run_find_all(&triples, &dense, iterations)
    });
}
