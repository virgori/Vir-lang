package main

import (
	"fmt"
	"os"
	"strconv"
)

func main() {
	n := 10000000
	if len(os.Args) > 1 {
		n, _ = strconv.Atoi(os.Args[1])
	}
	if n < 8 {
		fmt.Println("invalid n")
		os.Exit(1)
	}
	a := make([]float64, n)
	b := make([]float64, n)
	c := make([]float64, n)
	for i := 0; i < n; i++ {
		b[i], c[i] = 1.0, 2.0
	}
	q := 3.0
	for p := 0; p < 20; p++ {
		for i := 0; i < n; i++ {
			a[i] = b[i] + q*c[i]
		}
	}
	fmt.Printf("%d\n%d\n", int64(a[0]), int64(a[n-1]))
}
