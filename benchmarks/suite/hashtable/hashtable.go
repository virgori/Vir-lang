package main

import (
	"fmt"
	"os"
	"strconv"
)

func main() {
	var ops int64 = 10000000
	if len(os.Args) > 1 {
		v, err := strconv.ParseInt(os.Args[1], 10, 64)
		if err != nil {
			fmt.Println("invalid ops")
			os.Exit(1)
		}
		ops = v
	}
	if ops < 1 {
		fmt.Println("invalid ops")
		os.Exit(1)
	}

	const tableCap = 1048576
	const tableMask = 1048575
	keys := make([]int64, tableCap)
	vals := make([]int64, tableCap)

	var seed int64 = 987654321
	for i := int64(0); i < ops; i++ {
		seed = (seed*1103515245 + 12345) & 2147483647
		key := (seed & 524287) + 1
		slot := ((key * 2654435761) >> 12) & tableMask
		for {
			cur := keys[slot]
			if cur == 0 {
				keys[slot] = key
				vals[slot] = 1
				break
			}
			if cur == key {
				vals[slot]++
				break
			}
			slot = (slot + 1) & tableMask
		}
	}

	var distinctCount int64 = 0
	var weightedSum int64 = 0
	for idx := 0; idx < tableCap; idx++ {
		k := keys[idx]
		if k != 0 {
			distinctCount++
			weightedSum += k * vals[idx]
		}
	}

	fmt.Printf("%d\n%d\n", distinctCount, weightedSum)
}
