package main

import (
	"fmt"
	"os"
	"strconv"
)

func main() {
	n := 200000
	if len(os.Args) > 1 {
		n, _ = strconv.Atoi(os.Args[1])
	}
	if n < 8 {
		fmt.Println("invalid n")
		os.Exit(1)
	}
	const deg = 4
	const infDist int64 = 1000000000000000
	edges := n * deg
	heapCap := edges + n + 16

	edgeTo := make([]int, edges)
	edgeW := make([]int64, edges)
	dist := make([]int64, n)
	heapDist := make([]int64, heapCap)
	heapNode := make([]int, heapCap)

	var seed int64 = 246813579
	for u := 0; u < n; u++ {
		base := u * deg
		edgeTo[base] = (u + 1) % n
		edgeW[base] = int64(1 + u%7)
		for e := 1; e < deg; e++ {
			seed = (seed*1103515245 + 12345) & 2147483647
			v := int(seed) % n
			seed = (seed*1103515245 + 12345) & 2147483647
			w := 1 + ((seed >> 8) % 100)
			edgeTo[base+e] = v
			edgeW[base+e] = w
		}
		dist[u] = infDist
	}

	dist[0] = 0
	heapDist[0] = 0
	heapNode[0] = 0
	heapSize := 1

	for heapSize > 0 {
		d := heapDist[0]
		cur := heapNode[0]
		heapSize--
		if heapSize > 0 {
			lastD := heapDist[heapSize]
			lastN := heapNode[heapSize]
			pos := 0
			for {
				left := pos*2 + 1
				if left >= heapSize {
					break
				}
				best := left
				right := left + 1
				if right < heapSize && heapDist[right] < heapDist[left] {
					best = right
				}
				bestD := heapDist[best]
				if lastD <= bestD {
					break
				}
				heapDist[pos] = bestD
				heapNode[pos] = heapNode[best]
				pos = best
			}
			heapDist[pos] = lastD
			heapNode[pos] = lastN
		}

		if d > dist[cur] {
			continue
		}

		base := cur * deg
		for e := 0; e < deg; e++ {
			nxt := edgeTo[base+e]
			nd := d + edgeW[base+e]
			if nd < dist[nxt] {
				dist[nxt] = nd
				pos := heapSize
				heapSize++
				for pos > 0 {
					parent := (pos - 1) >> 1
					pd := heapDist[parent]
					if nd >= pd {
						break
					}
					heapDist[pos] = pd
					heapNode[pos] = heapNode[parent]
					pos = parent
				}
				heapDist[pos] = nd
				heapNode[pos] = nxt
			}
		}
	}

	var sumDist, maxDist int64
	for _, di := range dist {
		sumDist += di
		if di > maxDist {
			maxDist = di
		}
	}
	fmt.Printf("%d\n%d\n", sumDist, maxDist)
}
