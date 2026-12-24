package main

import (
	"fmt"
	"os"
	"strconv"
)

func emitOp(code []int64, idx int, op, a, b, c int64) {
	off := idx * 4
	code[off], code[off+1], code[off+2], code[off+3] = op, a, b, c
}

func main() {
	var iters int64 = 10000000
	if len(os.Args) > 1 {
		iters, _ = strconv.ParseInt(os.Args[1], 10, 64)
	}
	if iters < 1 {
		fmt.Println("invalid iters")
		os.Exit(1)
	}
	var code [32 * 4]int64
	var regs [16]int64

	emitOp(code[:], 0, 1, 0, iters, 0)
	emitOp(code[:], 1, 1, 1, 1, 0)
	emitOp(code[:], 2, 1, 2, 1234567, 0)
	emitOp(code[:], 3, 1, 3, 2654435761, 0)
	emitOp(code[:], 4, 3, 2, 2, 0)
	emitOp(code[:], 5, 6, 2, 2, 3)
	emitOp(code[:], 6, 9, 4, 2, 1)
	emitOp(code[:], 7, 10, 5, 2, 3)
	emitOp(code[:], 8, 3, 2, 4, 5)
	emitOp(code[:], 9, 11, 2, 2, 2147483647)
	emitOp(code[:], 10, 4, 0, 0, 1)
	emitOp(code[:], 11, 15, 0, 4, 0)
	emitOp(code[:], 12, 0, 0, 0, 0)

	pc := 0
	running := true
	for running {
		off := pc * 4
		op, a, b, c := code[off], code[off+1], code[off+2], code[off+3]
		pc++
		switch op {
		case 0:
			running = false
		case 1:
			regs[a] = b
		case 2:
			regs[a] = regs[b]
		case 3:
			regs[a] = regs[b] + regs[c]
		case 4:
			regs[a] = regs[b] - regs[c]
		case 5:
			regs[a] = regs[b] * regs[c]
		case 6:
			regs[a] = regs[b] ^ regs[c]
		case 7:
			regs[a] = regs[b] & regs[c]
		case 8:
			regs[a] = regs[b] | regs[c]
		case 9:
			regs[a] = regs[b] << uint(c)
		case 10:
			regs[a] = int64(uint64(regs[b]) >> uint(c))
		case 11:
			regs[a] = regs[b] & c
		case 12:
			regs[a]++
		case 13:
			regs[a]--
		case 14:
			if regs[a] == 0 {
				pc = int(b)
			}
		case 15:
			if regs[a] != 0 {
				pc = int(b)
			}
		default:
			running = false
		}
	}
	fmt.Println(regs[2])
}
