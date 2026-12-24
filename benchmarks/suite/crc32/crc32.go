package main

import (
	"fmt"
	"os"
	"strconv"
)

func main() {
	passes := 8
	if len(os.Args) > 1 {
		passes, _ = strconv.Atoi(os.Args[1])
	}
	if passes < 1 {
		fmt.Println("invalid passes")
		os.Exit(1)
	}
	const size = 67108864
	var table [256]uint32
	for n := uint32(0); n < 256; n++ {
		c := n
		for k := 0; k < 8; k++ {
			if c&1 == 1 {
				c = 0xEDB88320 ^ (c >> 1)
			} else {
				c >>= 1
			}
		}
		table[n] = c
	}
	buf := make([]byte, size)
	for i := 0; i < size; i++ {
		buf[i] = byte((i*31 + (i >> 7)) & 255)
	}
	crc := uint32(0xFFFFFFFF)
	for p := 0; p < passes; p++ {
		for i := 0; i < size; i++ {
			crc = table[(crc^uint32(buf[i]))&255] ^ (crc >> 8)
		}
	}
	fmt.Println(crc ^ 0xFFFFFFFF)
}
