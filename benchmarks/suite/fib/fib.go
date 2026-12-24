package main

import (
	"fmt"
	"os"
	"strconv"
)

func fib(n int64) int64 {
	if n <= 1 {
		return n
	}
	return fib(n-1) + fib(n-2)
}

func main() {
	var n int64 = 40
	if len(os.Args) > 1 {
		v, err := strconv.ParseInt(os.Args[1], 10, 64)
		if err != nil {
			fmt.Println("invalid n")
			os.Exit(1)
		}
		n = v
	}
	if n < 0 {
		fmt.Println("invalid n")
		os.Exit(1)
	}
	fmt.Println(fib(n))
}
