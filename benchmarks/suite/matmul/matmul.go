package main

import (
	"fmt"
	"os"
	"strconv"
)

func main() {
	side := 1024
	if len(os.Args) > 1 {
		v, err := strconv.Atoi(os.Args[1])
		if err != nil {
			fmt.Println("invalid size")
			os.Exit(1)
		}
		side = v
	}
	if side < 1 {
		fmt.Println("invalid size")
		os.Exit(1)
	}

	total := side * side
	matA := make([]float64, total)
	matB := make([]float64, total)
	matC := make([]float64, total)

	for i := 0; i < side; i++ {
		row := i * side
		for j := 0; j < side; j++ {
			matA[row+j] = float64((i*3 + j) % 7)
			matB[row+j] = float64((i + j*5) % 11)
		}
	}

	for i := 0; i < side; i++ {
		rowA := i * side
		cRow := matC[rowA : rowA+side]
		for k := 0; k < side; k++ {
			aik := matA[rowA+k]
			rowB := k * side
			bRow := matB[rowB : rowB+side]
			for j := 0; j < side; j++ {
				cRow[j] += aik * bRow[j]
			}
		}
	}

	checksum := 0.0
	for idx := 0; idx < total; idx++ {
		checksum += matC[idx]
	}

	fmt.Printf("%d\n%d\n%d\n", int64(checksum), int64(matC[0]), int64(matC[total-1]))
}
