package main

import (
	"fmt"
	"os"
	"strconv"
)

const defaultLimit int64 = 1_000_000_000

func countTo(limit int64) int64 {
	var value int64
	for value < limit {
		value++
	}
	return value
}

func main() {
	limit := defaultLimit
	if len(os.Args) > 1 {
		parsed, err := strconv.ParseInt(os.Args[1], 10, 64)
		if err != nil || parsed < 0 {
			fmt.Fprintln(os.Stderr, "limit must be a non-negative 64-bit integer")
			os.Exit(2)
		}
		limit = parsed
	}

	fmt.Println(countTo(limit))
}
