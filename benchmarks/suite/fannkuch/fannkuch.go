package main

import (
	"fmt"
	"os"
	"strconv"
)

func main() {
	n := 10
	if len(os.Args) > 1 {
		n, _ = strconv.Atoi(os.Args[1])
	}
	if n < 3 {
		fmt.Println("invalid n")
		os.Exit(1)
	}
	perm1 := make([]int64, n)
	perm := make([]int64, n)
	count := make([]int64, n)
	for i := range perm1 {
		perm1[i] = int64(i)
	}
	r := n
	var permCount, checksum, maxFlips int64
	done := false
	for !done {
		for r != 1 {
			count[r-1] = int64(r)
			r--
		}
		copy(perm, perm1)
		var flips int64
		k := perm[0]
		for k != 0 {
			lo, hi := int64(0), k
			for lo < hi {
				perm[lo], perm[hi] = perm[hi], perm[lo]
				lo++
				hi--
			}
			flips++
			k = perm[0]
		}
		if flips > maxFlips {
			maxFlips = flips
		}
		if permCount%2 == 0 {
			checksum += flips
		} else {
			checksum -= flips
		}
		for {
			if r == n {
				done = true
				break
			}
			first := perm1[0]
			for i := 0; i < r; i++ {
				perm1[i] = perm1[i+1]
			}
			perm1[r] = first
			count[r]--
			if count[r] > 0 {
				break
			}
			r++
		}
		permCount++
	}
	fmt.Printf("%d\n%d\n", checksum, maxFlips)
}
