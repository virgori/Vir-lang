package main

import (
	"fmt"
	"os"
	"strconv"
)

func main() {
	side := 512
	if len(os.Args) > 1 {
		side, _ = strconv.Atoi(os.Args[1])
	}
	if side < 4 {
		fmt.Println("invalid side")
		os.Exit(1)
	}
	total := side * side
	src := make([]float64, total)
	dst := make([]float64, total)
	for i := 0; i < side; i++ {
		src[i], dst[i] = 100.0, 100.0
		src[i*side], dst[i*side] = 50.0, 50.0
	}
	limit := side - 1
	for step := 0; step < 200; step++ {
		for r := 1; r < limit; r++ {
			row := r * side
			up, down := row-side, row+side
			for c := 1; c < limit; c++ {
				dst[row+c] = 0.25 * (src[up+c] + src[down+c] + src[row+c-1] + src[row+c+1])
			}
		}
		src, dst = dst, src
	}
	checksum := 0.0
	for _, v := range src {
		checksum += v
	}
	fmt.Println(int64(checksum * 1000.0))
}
