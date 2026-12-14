#!/usr/bin/env python3

import sys


DEFAULT_LIMIT = 1_000_000_000


def count_to(limit: int) -> int:
    value = 0
    while value < limit:
        value += 1
    return value


def main() -> None:
    limit = int(sys.argv[1]) if len(sys.argv) > 1 else DEFAULT_LIMIT
    if limit < 0:
        raise SystemExit("limit must be non-negative")
    print(count_to(limit))


if __name__ == "__main__":
    main()
