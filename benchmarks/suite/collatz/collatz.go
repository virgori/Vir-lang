package main

import (
	"fmt"
	"os"
	"strconv"
)

func main() {
	var limit int64 = 5000000
	if len(os.Args) > 1 {
		limit, _ = strconv.ParseInt(os.Args[1], 10, 64)
	}
	if limit < 1 {
		fmt.Println("invalid limit")
		os.Exit(1)
	}
	var totalSteps, maxSteps, bestStart int64 = 0, 0, 1
	for start := int64(1); start <= limit; start++ {
		n := start
		var steps int64 = 0
		for n != 1 {
			if (n & 1) == 0 {
				n >>= 1
			} else {
				n = 3*n + 1
			}
			steps++
		}
		totalSteps += steps
		if steps > maxSteps {
			maxSteps = steps
			bestStart = start
		}
	}
	fmt.Printf("%d\n%d\n%d\n", totalSteps, maxSteps, bestStart)
}
