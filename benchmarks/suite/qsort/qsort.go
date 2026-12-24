package main

import (
	"fmt"
	"os"
	"strconv"
)

func quickSort(arr []int64, left, right int) {
	lo := left
	hi := right
	for lo < hi {
		mid := lo + (hi-lo)/2
		pivot := arr[mid]
		i := lo
		j := hi
		for i <= j {
			for arr[i] < pivot {
				i++
			}
			for arr[j] > pivot {
				j--
			}
			if i <= j {
				arr[i], arr[j] = arr[j], arr[i]
				i++
				j--
			}
		}
		if j-lo < hi-i {
			if lo < j {
				quickSort(arr, lo, j)
			}
			lo = i
		} else {
			if i < hi {
				quickSort(arr, i, hi)
			}
			hi = j
		}
	}
}

func main() {
	count := 5000000
	if len(os.Args) > 1 {
		v, err := strconv.Atoi(os.Args[1])
		if err != nil {
			fmt.Println("invalid count")
			os.Exit(1)
		}
		count = v
	}
	if count < 2 {
		fmt.Println("invalid count")
		os.Exit(1)
	}

	arr := make([]int64, count)
	var seed int64 = 123456789
	for i := 0; i < count; i++ {
		seed = (seed*1103515245 + 12345) & 2147483647
		arr[i] = seed
	}

	quickSort(arr, 0, count-1)

	sorted := 1
	for k := 1; k < count; k++ {
		if arr[k-1] > arr[k] {
			sorted = 0
		}
	}

	fmt.Printf("%d\n%d\n%d\n%d\n", sorted, arr[0], arr[count/2], arr[count-1])
}
