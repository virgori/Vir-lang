// tests/perf_contract/b06_bench.go
// B06 Scalar CPU Throughput Benchmark — Go Comparator
// Governed by VIRC-ISS-0041 and VIRC-PLN-0052.
package main

import (
	"fmt"
	"os"
	"time"
)

func kernelIntegerALU(iters int) int64 {
	var x uint64 = 123456789
	var y uint64 = 987654321
	for i := 0; i < iters; i++ {
		x = ((x*1103515245 + 12345) ^ (x >> 16)) + (y*6364136223846793005 + 1)
		y = (y ^ x) + uint64(i)
	}
	return int64(x + y)
}

func runIntegerALU(iters int) (int64, int64) {
	start := time.Now()
	chk := kernelIntegerALU(iters)
	elapsed := time.Since(start).Nanoseconds()
	return chk, elapsed
}

func kernelModulo(iters int) int64 {
	var sum int64 = 0
	var v int64 = 1
	var m int64 = 10007
	for i := 0; i < iters; i++ {
		v = (v * 1664525 + 1013904223)
		c1 := v % 64
		c2 := v % 1024
		c3 := v % 17
		c4 := v % m
		sum += c1 + c2 + c3 + c4
	}
	return sum
}

func runModulo(iters int) (int64, int64) {
	start := time.Now()
	chk := kernelModulo(iters)
	elapsed := time.Since(start).Nanoseconds()
	return chk, elapsed
}

func kernelMemoryLoop(buf []int64, size int, passes int) int64 {
	for p := 0; p < passes; p++ {
		for i := 1; i < size; i++ {
			buf[i] = buf[i-1]*3 + buf[i] + 7
		}
	}
	return buf[size-1]
}

func runMemoryLoop(size int, passes int) (int64, int64) {
	buf := make([]int64, size)
	for i := range buf {
		buf[i] = int64(i & 255)
	}
	start := time.Now()
	last := kernelMemoryLoop(buf, size, passes)
	elapsed := time.Since(start).Nanoseconds()
	return last, elapsed
}

func kernelBoundsCheck(arr []int64, size int, passes int) int64 {
	var sum int64 = 0
	for p := 0; p < passes; p++ {
		for i := 0; i < size; i++ {
			sum += arr[i]
		}
	}
	return sum
}

func runBoundsCheck(size int, passes int) (int64, int64) {
	arr := make([]int64, size)
	for i := range arr {
		arr[i] = int64(i)
	}
	start := time.Now()
	sum := kernelBoundsCheck(arr, size, passes)
	elapsed := time.Since(start).Nanoseconds()
	return sum, elapsed
}

func kernelBranchLoop(iters int) int64 {
	var count int64 = 0
	for i := 1; i <= iters; i++ {
		n := int64(i)
		steps := int64(0)
		for n > 1 && steps < 100 {
			if n%2 == 0 {
				n = n / 2
			} else {
				n = 3*n + 1
			}
			steps++
		}
		count += steps
	}
	return count
}

func runBranchLoop(iters int) (int64, int64) {
	start := time.Now()
	count := kernelBranchLoop(iters)
	elapsed := time.Since(start).Nanoseconds()
	return count, elapsed
}

func kernelRegPressure(iters int) int64 {
	var a, b, c, d, e, f, g, h, i_var, j, k, l int64 = 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12
	for it := 0; it < iters; it++ {
		a = a + b*c - d
		b = b + c*d - e
		c = c + d*e - f
		d = d + e*f - g
		e = e + f*g - h
		f = f + g*h - i_var
		g = g + h*i_var - j
		h = h + i_var*j - k
		i_var = i_var + j*k - l
		j = j + k*l - a
		k = k + l*a - b
		l = l + a*b - c
	}
	return a + b + c + d + e + f + g + h + i_var + j + k + l
}

func runRegPressure(iters int) (int64, int64) {
	start := time.Now()
	total := kernelRegPressure(iters)
	elapsed := time.Since(start).Nanoseconds()
	return total, elapsed
}

func main() {
	scenario := "all"
	if len(os.Args) > 1 {
		scenario = os.Args[1]
	}

	if scenario == "warmup" {
		runIntegerALU(100000)
		runModulo(100000)
		runMemoryLoop(10000, 2)
		runBoundsCheck(10000, 2)
		runBranchLoop(5000)
		runRegPressure(100000)
		return
	}

	if scenario == "1" || scenario == "integer_alu" || scenario == "all" {
		chk, ns := runIntegerALU(20000000)
		ms := float64(ns) / 1e6
		fmt.Printf("workload=v1_integer_alu checksum=%d time_ms=%.2f\n", chk, ms)
	}
	if scenario == "2" || scenario == "modulo" || scenario == "all" {
		chk, ns := runModulo(10000000)
		ms := float64(ns) / 1e6
		fmt.Printf("workload=v2_modulo checksum=%d time_ms=%.2f\n", chk, ms)
	}
	if scenario == "3" || scenario == "memory_loop" || scenario == "all" {
		chk, ns := runMemoryLoop(1000000, 20)
		ms := float64(ns) / 1e6
		fmt.Printf("workload=v3_memory_loop checksum=%d time_ms=%.2f\n", chk, ms)
	}
	if scenario == "4" || scenario == "bounds_check" || scenario == "all" {
		chk, ns := runBoundsCheck(1000000, 20)
		ms := float64(ns) / 1e6
		fmt.Printf("workload=v4_bounds_check checksum=%d time_ms=%.2f\n", chk, ms)
	}
	if scenario == "5" || scenario == "branch_loop" || scenario == "all" {
		chk, ns := runBranchLoop(500000)
		ms := float64(ns) / 1e6
		fmt.Printf("workload=v5_branch_loop checksum=%d time_ms=%.2f\n", chk, ms)
	}
	if scenario == "6" || scenario == "reg_pressure" || scenario == "all" {
		chk, ns := runRegPressure(20000000)
		ms := float64(ns) / 1e6
		fmt.Printf("workload=v6_reg_pressure checksum=%d time_ms=%.2f\n", chk, ms)
	}
}
