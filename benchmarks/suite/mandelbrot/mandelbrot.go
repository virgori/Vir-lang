package main

import (
	"fmt"
	"os"
	"strconv"
)

func main() {
	var size int64 = 4000
	if len(os.Args) > 1 {
		v, err := strconv.ParseInt(os.Args[1], 10, 64)
		if err != nil {
			fmt.Println("invalid size")
			os.Exit(1)
		}
		size = v
	}
	if size < 1 {
		fmt.Println("invalid size")
		os.Exit(1)
	}

	const maxIter = 50
	invSize := 2.0 / float64(size)
	var insideCount int64 = 0

	for y := int64(0); y < size; y++ {
		ci := float64(y)*invSize - 1.0
		for x := int64(0); x < size; x++ {
			cr := float64(x)*invSize - 1.5
			zr := 0.0
			zi := 0.0
			escaped := false
			for iter := 0; iter < maxIter; iter++ {
				zr2 := zr * zr
				zi2 := zi * zi
				if zr2+zi2 > 4.0 {
					escaped = true
					break
				}
				zi = 2.0*zr*zi + ci
				zr = zr2 - zi2 + cr
			}
			if !escaped {
				insideCount++
			}
		}
	}

	fmt.Println(insideCount)
}
