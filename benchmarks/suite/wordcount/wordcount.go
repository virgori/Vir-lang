package main

import (
	"fmt"
	"os"
	"strconv"
)

func eqSlice(buf []byte, offA, offB, length int) bool {
	for i := 0; i < length; i++ {
		if buf[offA+i] != buf[offB+i] {
			return false
		}
	}
	return true
}

func main() {
	size := 33554432
	if len(os.Args) > 1 {
		size, _ = strconv.Atoi(os.Args[1])
	}
	if size < 16 {
		fmt.Println("invalid size")
		os.Exit(1)
	}
	const tableCap = 131072
	const tableMask = 131071

	buf := make([]byte, size+1)
	slotOff := make([]int, tableCap)
	slotLen := make([]int, tableCap)
	slotCnt := make([]int64, tableCap)

	var seed int64 = 135792468
	pos := 0
	for pos < size {
		seed = (seed*1103515245 + 12345) & 2147483647
		wlen := 3 + int((seed>>16)&3)
		for k := 0; k < wlen && pos < size; k++ {
			seed = (seed*1103515245 + 12345) & 2147483647
			buf[pos] = byte(97 + ((seed >> 16) & 7))
			pos++
		}
		if pos < size {
			buf[pos] = 32
			pos++
		}
	}

	var wordCount, distinctCount int64
	i := 0
	for i < size {
		for i < size && buf[i] == 32 {
			i++
		}
		if i >= size {
			break
		}
		start := i
		var h uint32 = 2166136261
		for i < size {
			ch := buf[i]
			if ch == 32 {
				break
			}
			h = (h ^ uint32(ch)) * 16777619
			i++
		}
		wlen := i - start
		wordCount++

		slot := int(h) & tableMask
		for {
			curLen := slotLen[slot]
			if curLen == 0 {
				slotOff[slot] = start
				slotLen[slot] = wlen
				slotCnt[slot] = 1
				distinctCount++
				break
			}
			if curLen == wlen && eqSlice(buf, slotOff[slot], start, wlen) {
				slotCnt[slot]++
				break
			}
			slot = (slot + 1) & tableMask
		}
	}

	var maxFreq int64
	for _, c := range slotCnt {
		if c > maxFreq {
			maxFreq = c
		}
	}
	fmt.Printf("%d\n%d\n%d\n", wordCount, distinctCount, maxFreq)
}
