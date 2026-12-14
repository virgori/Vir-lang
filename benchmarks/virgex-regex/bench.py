#!/usr/bin/env python3

import re
import sys
import time
from collections.abc import Callable

DEFAULT_ITERATIONS = 1_000
DEFAULT_WARMUP_ITERATIONS = 50


def positive_arg(index: int, fallback: int) -> int:
    if len(sys.argv) <= index:
        return fallback
    try:
        value = int(sys.argv[index])
    except ValueError:
        value = 0
    if value < 1:
        raise SystemExit("iterations must be positive integers")
    return value


def run_full_match(pattern: re.Pattern[str], text: str, iterations: int) -> int:
    checksum = 0
    for _ in range(iterations):
        checksum += pattern.fullmatch(text) is not None
    return checksum


def run_search(pattern: re.Pattern[str], text: str, iterations: int) -> int:
    checksum = 0
    for _ in range(iterations):
        checksum += pattern.search(text) is not None
    return checksum


def run_find_all(pattern: re.Pattern[str], text: str, iterations: int) -> int:
    checksum = 0
    for _ in range(iterations):
        checksum += len(pattern.findall(text))
    return checksum


def measure(name: str, iterations: int, operation: Callable[[], int]) -> None:
    started = time.perf_counter_ns()
    checksum = operation()
    elapsed = time.perf_counter_ns() - started
    print(
        "RESULT implementation=python"
        f" workload={name} iterations={iterations}"
        f" checksum={checksum} elapsed_ns={elapsed}"
    )


def main() -> None:
    iterations = positive_arg(1, DEFAULT_ITERATIONS)
    warmup_iterations = positive_arg(2, DEFAULT_WARMUP_ITERATIONS)

    plate = re.compile(r"^[A-Z]{2}-[0-9]{5}$", re.ASCII)
    digits = re.compile(r"[0-9]{8}", re.ASCII)
    triples = re.compile(r"[0-9]{3}", re.ASCII)
    late_hit = "a" * 512 + "12345678"
    search_miss = "a" * 520
    dense = "abc123def456ghi789jkl012" * 16

    run_full_match(plate, "HN-12345", warmup_iterations)
    run_full_match(plate, "hn-12345", warmup_iterations)
    run_search(digits, late_hit, warmup_iterations)
    run_search(digits, search_miss, warmup_iterations)
    run_find_all(triples, dense, warmup_iterations)

    measure(
        "fullmatch_hit",
        iterations,
        lambda: run_full_match(plate, "HN-12345", iterations),
    )
    measure(
        "fullmatch_miss",
        iterations,
        lambda: run_full_match(plate, "hn-12345", iterations),
    )
    measure(
        "search_late_hit",
        iterations,
        lambda: run_search(digits, late_hit, iterations),
    )
    measure(
        "search_miss",
        iterations,
        lambda: run_search(digits, search_miss, iterations),
    )
    measure(
        "find_all_dense",
        iterations,
        lambda: run_find_all(triples, dense, iterations),
    )


if __name__ == "__main__":
    main()
