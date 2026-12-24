package main

import (
	"fmt"
	"math"
	"os"
	"strconv"
)

func evalA(i, j int) float64 {
	s := i + j
	return 1.0 / float64((s*(s+1))/2+i+1)
}

func multAv(v, out []float64) {
	n := len(v)
	for i := 0; i < n; i++ {
		sum := 0.0
		for j := 0; j < n; j++ {
			sum += evalA(i, j) * v[j]
		}
		out[i] = sum
	}
}

func multAtv(v, out []float64) {
	n := len(v)
	for i := 0; i < n; i++ {
		sum := 0.0
		for j := 0; j < n; j++ {
			sum += evalA(j, i) * v[j]
		}
		out[i] = sum
	}
}

func multAtAv(v, tmp, out []float64) {
	multAv(v, tmp)
	multAtv(tmp, out)
}

func main() {
	n := 2000
	if len(os.Args) > 1 {
		n, _ = strconv.Atoi(os.Args[1])
	}
	if n < 2 {
		fmt.Println("invalid n")
		os.Exit(1)
	}
	u := make([]float64, n)
	v := make([]float64, n)
	tmp := make([]float64, n)
	for i := range u {
		u[i] = 1.0
	}
	for iter := 0; iter < 10; iter++ {
		multAtAv(u, tmp, v)
		multAtAv(v, tmp, u)
	}
	vBv, vv := 0.0, 0.0
	for i := 0; i < n; i++ {
		vBv += u[i] * v[i]
		vv += v[i] * v[i]
	}
	fmt.Println(int64(math.Sqrt(vBv/vv) * 1e9))
}
