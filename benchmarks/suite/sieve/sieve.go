package main

import (
	"fmt"
	"os"
	"strconv"
)

func main() {
	limit := 50000000
	if len(os.Args) > 1 {
		v, err := strconv.Atoi(os.Args[1])
		if err != nil {
			fmt.Println("invalid limit")
			os.Exit(1)
		}
		limit = v
	}
	if limit < 2 {
		fmt.Println("invalid limit")
		os.Exit(1)
	}

	isComposite := make([]byte, limit+1)

	for i := 2; i*i <= limit; i++ {
		if isComposite[i] == 0 {
			for j := i * i; j <= limit; j += i {
				isComposite[j] = 1
			}
		}
	}

	var primeCount int64 = 0
	var primeSum int64 = 0
	for k := 2; k <= limit; k++ {
		if isComposite[k] == 0 {
			primeCount++
			primeSum += int64(k)
		}
	}

	fmt.Printf("%d\n%d\n", primeCount, primeSum)
}
